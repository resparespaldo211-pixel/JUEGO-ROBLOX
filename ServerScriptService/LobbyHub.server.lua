--!nonstrict
-- LobbyHub  (Script)
-- USO: en el LUGAR "Lobby" (el lugar de inicio de la experiencia).
-- Ubicación: ServerScriptService > LobbyHub
--
-- Qué hace:
--  * Construye el lobby con 4 círculos "CREAR GRUPO" y 1 círculo "JUGAR EN SOLITARIO".
--  * CREAR GRUPO: el primero que se para en un círculo vacío es el LÍDER y elige
--    el tamaño (2, 3 o 4 jugadores) con un panel en pantalla (script LobbyUI).
--    Los demás se unen con solo acercarse y pararse en el mismo círculo.
--    Cuando el grupo está completo hay cuenta atrás y viajan a SU PROPIA partida.
--  * JUGAR EN SOLITARIO: párate 5 segundos y viajas a una partida tuya.
--  * Salir del círculo = salir del grupo (si sale el líder, pasa al siguiente).
--
-- IMPORTANTE: pon aquí el número (PlaceId) del lugar "Partida".
-- El teletransporte NO funciona dentro de Studio, solo en el juego publicado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")

-- RANGOS: el tamaño de grupo que puedes liderar depende de tu rango (ver RankConfig)
local RankConfig = require(ReplicatedStorage:WaitForChild("RankConfig"))

------------------------------------------------------------------
-- AJUSTES
------------------------------------------------------------------
local MATCH_PLACE_ID = 70478775847429   -- PlaceId de "Partida" (VESTÍBULO, la ciudad)
local SOLO_COUNTDOWN = 5          -- segundos de pie en el círculo solitario
local GROUP_COUNTDOWN = 8         -- cuenta atrás cuando el grupo está completo
local PAD_RADIUS = 10             -- tamaño de los círculos (studs)
local CIRCULOS_ACTIVOS = false    -- false = pisar un círculo no hace nada (ahora mandan las patrullas)

local GROUP_COLOR = Color3.fromRGB(70, 140, 255)
local SOLO_COLOR = Color3.fromRGB(80, 200, 120)
local MODE_NAMES = { [1] = "SOLITARIO", [2] = "DÚO", [3] = "TRÍO", [4] = "ESCUADRA" }

local ROW_Z = 45
local SOLO_X = -85
local GROUP_X = { -40, 0, 40, 80 }

------------------------------------------------------------------
-- REMOTES (para el panel de tamaño de grupo)
------------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "LobbyRemotes"
remotes.Parent = ReplicatedStorage

local PickerVisible = Instance.new("RemoteEvent")   -- servidor -> cliente
PickerVisible.Name = "PickerVisible"
PickerVisible.Parent = remotes

local ChooseSize = Instance.new("RemoteEvent")      -- cliente -> servidor
ChooseSize.Name = "ChooseSize"
ChooseSize.Parent = remotes

------------------------------------------------------------------
-- CONSTRUCCIÓN DEL LOBBY
------------------------------------------------------------------
for _, descendant in workspace:GetDescendants() do
	if descendant:IsA("SpawnLocation") then
		descendant:Destroy()
	end
end

local folder = Instance.new("Folder")
folder.Name = "Lobby"
folder.Parent = workspace

local function makePart(name, size, position, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = position
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

makePart("LobbySuelo", Vector3.new(230, 1, 140), Vector3.new(0, 0.5, 10), Color3.fromRGB(30, 32, 45), Enum.Material.Slate)
makePart("NeonAzul", Vector3.new(230, 0.3, 1), Vector3.new(0, 1.1, -59), Color3.fromRGB(60, 130, 255), Enum.Material.Neon)
makePart("NeonRojo", Vector3.new(230, 0.3, 1), Vector3.new(0, 1.1, 79), Color3.fromRGB(255, 70, 70), Enum.Material.Neon)

-- Cartel grande con título y reglas
local sign = makePart("LobbyCartel", Vector3.new(140, 36, 1), Vector3.new(0, 19, -62), Color3.fromRGB(15, 15, 25))
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Back   -- se ve desde el lado +Z (donde están los jugadores)
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 20
gui.Parent = sign

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0.28, 0)
title.Position = UDim2.new(0, 0, 0.04, 0)
title.BackgroundTransparency = 1
title.Text = "POLICÍA CORRUPTO"
title.TextScaled = true
title.Font = Enum.Font.GothamBlack
title.TextColor3 = Color3.fromRGB(120, 180, 255)
title.Parent = gui

local rules = Instance.new("TextLabel")
rules.Size = UDim2.new(0.92, 0, 0.6, 0)
rules.Position = UDim2.new(0.04, 0, 0.34, 0)
rules.BackgroundTransparency = 1
rules.TextWrapped = true
rules.TextScaled = true
rules.Font = Enum.Font.GothamMedium
rules.TextColor3 = Color3.new(1, 1, 1)
rules.Text = "CREAR GRUPO: párate en un círculo y elige 2, 3 o 4 jugadores.\nTus amigos solo tienen que acercarse al mismo círculo.\nCuando el grupo esté completo empieza la cuenta atrás.\n¿Prefieres ir solo? Usa JUGAR EN SOLITARIO."
rules.Parent = gui

-- Punto de aparición
local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Anchored = true
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(0, 1.5, 0)
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(60, 130, 255)
spawn.Material = Enum.Material.Neon
spawn.Transparency = 0.4
spawn.Parent = folder

------------------------------------------------------------------
-- AVISOS AL JUGADOR (se crean en su propia pantalla)
------------------------------------------------------------------
local tokens = {}

local function tell(player, text)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end

	local aviso = playerGui:FindFirstChild("LobbyAviso")
	if not aviso then
		aviso = Instance.new("ScreenGui")
		aviso.Name = "LobbyAviso"
		aviso.ResetOnSpawn = false
		aviso.Parent = playerGui

		local label = Instance.new("TextLabel")
		label.Name = "Aviso"
		label.Size = UDim2.new(0, 480, 0, 40)
		label.Position = UDim2.new(0.5, -240, 0.14, 0)
		label.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
		label.BackgroundTransparency = 0.25
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Font = Enum.Font.GothamBold
		label.TextSize = 18
		label.Parent = aviso
		Instance.new("UICorner", label).CornerRadius = UDim.new(0, 8)
	end

	local label = aviso.Aviso
	label.Text = text
	label.Visible = true
	tokens[player] = (tokens[player] or 0) + 1
	local mine = tokens[player]
	task.delay(4, function()
		if tokens[player] == mine and label.Parent then
			label.Visible = false
		end
	end)
end

------------------------------------------------------------------
-- CÍRCULOS
------------------------------------------------------------------
local booths = {}
local soloBooth = nil
local membership = {}      -- [player] = booth (solo grupos)
local blocked = {}         -- [player] = booth al que no pudo entrar
local blockedReason = {}   -- [player] = último motivo mostrado
local soloTime = {}        -- [player] = segundos en el círculo solitario
local soloShown = {}       -- [player] = último número mostrado
local soloDone = {}        -- [player] = true hasta que salga del círculo

local function createBooth(kind, x)
	local center = Vector3.new(x, 1.1, ROW_Z)
	local color = (kind == "solo") and SOLO_COLOR or GROUP_COLOR

	local pad = Instance.new("Part")
	pad.Name = (kind == "solo") and "CirculoSolitario" or "CirculoGrupo"
	pad.Shape = Enum.PartType.Cylinder
	pad.Size = Vector3.new(0.4, PAD_RADIUS * 2, PAD_RADIUS * 2)
	pad.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
	pad.Anchored = true
	pad.CanCollide = false
	pad.Color = color
	pad.Material = Enum.Material.Neon
	pad.Transparency = 0.35
	pad.Parent = folder

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 320, 0, 80)
	billboard.StudsOffset = Vector3.new(0, 11, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = pad

	local main = Instance.new("TextLabel")
	main.Size = UDim2.new(1, 0, 0.6, 0)
	main.BackgroundTransparency = 1
	main.Font = Enum.Font.GothamBlack
	main.TextSize = 28
	main.TextColor3 = color
	main.TextStrokeTransparency = 0
	main.Parent = billboard

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.4, 0)
	sub.Position = UDim2.new(0, 0, 0.6, 0)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamMedium
	sub.TextSize = 18
	sub.TextColor3 = Color3.new(1, 1, 1)
	sub.TextStrokeTransparency = 0
	sub.Parent = billboard

	return { kind = kind, center = center, members = {}, leader = nil, size = nil, label = main, sub = sub, counting = false }
end

local function updateLabel(booth, mainOverride, subOverride)
	local main, sub
	if booth.kind == "solo" then
		main = "JUGAR EN SOLITARIO"
		sub = ("Párate aquí %d segundos"):format(SOLO_COUNTDOWN)
	elseif not booth.leader then
		main = "CREAR GRUPO"
		sub = "Elige 2, 3 o 4 jugadores"
	elseif not booth.size then
		main = "ELIGE EL TAMAÑO"
		sub = ""
	else
		main = ("%s  %d/%d"):format(MODE_NAMES[booth.size], #booth.members, booth.size)
		sub = (#booth.members < booth.size) and "Acércate para unirte" or ""
	end
	booth.label.Text = mainOverride or main
	booth.sub.Text = subOverride or sub
end

soloBooth = createBooth("solo", SOLO_X)
updateLabel(soloBooth)
table.insert(booths, soloBooth)

for _, x in GROUP_X do
	local booth = createBooth("group", x)
	updateLabel(booth)
	table.insert(booths, booth)
end

------------------------------------------------------------------
-- TELETRANSPORTE
------------------------------------------------------------------
local function sendToMatch(members, size)
	if #members == 0 then return end

	if MATCH_PLACE_ID == 0 then
		warn("LobbyHub: falta poner el PlaceId de la partida en MATCH_PLACE_ID.")
		for _, member in members do
			tell(member, "Falta configurar el número del lugar 'Partida'.")
		end
		return
	end

	if RunService:IsStudio() then
		warn("LobbyHub: el teletransporte no funciona en Studio. Prueba en el juego publicado.")
		for _, member in members do
			tell(member, "En Studio no hay teletransporte. Se probaría en el juego publicado.")
		end
		return
	end

	for _, member in members do
		tell(member, "¡Viajando a tu partida!")
	end

	local options = Instance.new("TeleportOptions")
	options.ShouldReserveServer = true
	options:SetTeleportData({ mode = MODE_NAMES[size], size = size })

	local ok, err = pcall(function()
		TeleportService:TeleportAsync(MATCH_PLACE_ID, members, options)
	end)
	if not ok then
		warn("LobbyHub: no se pudo teletransportar:", err)
		for _, member in members do
			tell(member, "No se pudo iniciar la partida. Inténtalo otra vez.")
		end
	end
end

------------------------------------------------------------------
-- LÓGICA DE GRUPOS
------------------------------------------------------------------
local function tellMembers(booth, text)
	for _, member in booth.members do
		tell(member, text)
	end
end

local function resetBooth(booth)
	for _, member in booth.members do
		membership[member] = nil
	end
	booth.members = {}
	booth.leader = nil
	booth.size = nil
end

local function startCountdown(booth)
	if booth.counting then return end
	booth.counting = true

	task.spawn(function()
		for t = GROUP_COUNTDOWN, 1, -1 do
			if not booth.size or #booth.members < booth.size then
				booth.counting = false
				updateLabel(booth)
				tellMembers(booth, "Cuenta cancelada: el grupo ya no está completo.")
				return
			end
			updateLabel(booth, ("%s  ¡%d!"):format(MODE_NAMES[booth.size], t), "")
			tellMembers(booth, ("Tu partida empieza en %d"):format(t))
			task.wait(1)
		end

		if booth.size and #booth.members >= booth.size then
			local members = table.clone(booth.members)
			local size = booth.size
			if booth.leader and booth.leader.Parent then
				PickerVisible:FireClient(booth.leader, false)
			end
			resetBooth(booth)
			sendToMatch(members, size)
		end
		booth.counting = false
		updateLabel(booth)
	end)
end

local function removeFromBooth(player, silent)
	local booth = membership[player]
	if not booth then return end

	local index = table.find(booth.members, player)
	if index then
		table.remove(booth.members, index)
	end
	membership[player] = nil

	if booth.leader == player then
		if not silent then
			PickerVisible:FireClient(player, false)
		end
		if #booth.members == 0 then
			booth.leader = nil
			booth.size = nil
		else
			booth.leader = booth.members[1]
			PickerVisible:FireClient(booth.leader, true, booth.size)
			tell(booth.leader, "Ahora eres el líder del grupo.")
		end
	end

	if not booth.counting then
		updateLabel(booth)
	end
	if not silent then
		tell(player, "Saliste del grupo.")
	end
end

-- Devuelve true si entró, o false y el motivo
local function tryJoin(player, booth)
	if not booth.leader then
		booth.leader = player
		booth.members = { player }
		membership[player] = booth
		tell(player, "Eres el líder. Elige el tamaño del grupo.")
		PickerVisible:FireClient(player, true, nil)
		updateLabel(booth)
		return true
	elseif not booth.size then
		return false, "El líder está eligiendo el tamaño del grupo."
	elseif #booth.members < booth.size then
		table.insert(booth.members, player)
		membership[player] = booth
		tell(player, ("Te uniste al grupo (%d/%d)"):format(#booth.members, booth.size))
		if not booth.counting then
			updateLabel(booth)
		end
		if #booth.members >= booth.size then
			startCountdown(booth)
		end
		return true
	end
	return false, "Ese grupo está lleno. Prueba otro círculo."
end

-- El líder elige el tamaño desde el panel
ChooseSize.OnServerEvent:Connect(function(player, size)
	if typeof(size) ~= "number" then return end
	size = math.floor(size)
	if size < 2 or size > 4 then return end

	local booth = membership[player]
	if not booth or booth.kind ~= "group" or booth.leader ~= player then return end

	-- RANGOS: límite de liderazgo (Sargento = 3 agentes, Capitán = hasta 5)
	if RankConfig.ENFORCE_TEAM_LIMITS then
		local maxTeam = player:GetAttribute("Perk_maxTeam") or RankConfig.BASE_TEAM
		if size > maxTeam then
			local needed = RankConfig.Ranks[RankConfig.MinRankForTeam(size)]
			tell(player, ("Para liderar un grupo de %d necesitas el rango %s."):format(size, needed.title))
			return
		end
	end

	if booth.counting then
		tell(player, "La cuenta atrás ya empezó.")
		return
	end
	if #booth.members > size then
		tell(player, "Ya hay más jugadores en el grupo que ese tamaño.")
		return
	end

	booth.size = size
	updateLabel(booth)
	PickerVisible:FireClient(player, true, size)
	tell(player, ("Grupo de %d jugadores. Esperando al resto..."):format(size))

	if #booth.members >= size then
		startCountdown(booth)
	end
end)

------------------------------------------------------------------
-- DETECCIÓN DE JUGADORES EN LOS CÍRCULOS
------------------------------------------------------------------
local function findBooth(root)
	if not CIRCULOS_ACTIVOS then return nil end
	for _, booth in booths do
		local dx = root.Position.X - booth.center.X
		local dz = root.Position.Z - booth.center.Z
		local flat = math.sqrt(dx * dx + dz * dz)
		if flat <= PAD_RADIUS and math.abs(root.Position.Y - booth.center.Y) < 8 then
			return booth
		end
	end
	return nil
end

task.spawn(function()
	while true do
		task.wait(0.25)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local found = root and findBooth(root) or nil

			if found and found.kind == "solo" then
				-- Círculo solitario: cada jugador tiene su propio contador
				if membership[player] then
					removeFromBooth(player)
				end
				blocked[player] = nil
				blockedReason[player] = nil

				if not soloDone[player] then
					soloTime[player] = (soloTime[player] or 0) + 0.25
					local remaining = SOLO_COUNTDOWN - math.floor(soloTime[player])
					if remaining ~= soloShown[player] and remaining > 0 then
						soloShown[player] = remaining
						tell(player, ("Partida en solitario en %d"):format(remaining))
					end
					if soloTime[player] >= SOLO_COUNTDOWN then
						soloDone[player] = true
						soloTime[player] = nil
						soloShown[player] = nil
						sendToMatch({ player }, 1)
					end
				end
			else
				-- Fuera del círculo solitario
				if soloTime[player] then
					tell(player, "Cancelaste la partida en solitario.")
				end
				soloTime[player] = nil
				soloShown[player] = nil
				soloDone[player] = nil

				local current = membership[player]
				if found ~= current then
					if current then
						removeFromBooth(player)
					end
					if found then
						local ok, reason = tryJoin(player, found)
						if not ok and (blocked[player] ~= found or blockedReason[player] ~= reason) then
							blocked[player] = found
							blockedReason[player] = reason
							tell(player, reason)
						end
					end
				end
				if found == nil then
					blocked[player] = nil
					blockedReason[player] = nil
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	removeFromBooth(player, true)
	membership[player] = nil
	blocked[player] = nil
	blockedReason[player] = nil
	soloTime[player] = nil
	soloShown[player] = nil
	soloDone[player] = nil
	tokens[player] = nil
end)
