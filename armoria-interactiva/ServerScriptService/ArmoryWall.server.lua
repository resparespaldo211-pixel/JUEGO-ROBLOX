--!nonstrict
-- Instalar en VESTÍBULO y CIUDAD. Crea el muro a partir de Workspace.ArmoryAnchor.
-- Atributo ArmoryMode: Purchase en VESTÍBULO; Equip en el tercer piso de CIUDAD.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Catalog = require(ReplicatedStorage:WaitForChild("ArmoryCatalogConfig"))
local ArmoryConfig = require(ReplicatedStorage:WaitForChild("ArmoryConfig"))
local inventoryStore = DataStoreService:GetDataStore(ArmoryConfig.DATASTORE_NAME)
local inventoryByPlayer = {}
local loaded = {}
local busy = {}

local remotes = ReplicatedStorage:FindFirstChild("ArmoryRemotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "ArmoryRemotes"
	remotes.Parent = ReplicatedStorage
end
local notice = remotes:FindFirstChild("Notice")
if not notice then
	notice = Instance.new("RemoteEvent")
	notice.Name = "Notice"
	notice.Parent = remotes
end

local function notify(player: Player, text: string)
	notice:FireClient(player, text)
end

local function listOwned(owned)
	local ids = {}
	for id, hasWeapon in owned do
		if hasWeapon and Catalog.Weapons[id] then table.insert(ids, id) end
	end
	table.sort(ids)
	return ids
end

local function publishOwned(player: Player)
	player:SetAttribute("OwnedWeaponIds", HttpService:JSONEncode(listOwned(inventoryByPlayer[player] or {})))
end

local function loadInventory(player: Player)
	local ok, data = pcall(function()
		return inventoryStore:GetAsync(tostring(player.UserId))
	end)
	if not ok then
		loaded[player] = false
		warn("ArmoryWall: no se pudo cargar inventario para " .. player.UserId)
		return false
	end
	local clean = {}
	if typeof(data) == "table" then
		for id, owned in data do
			if owned == true and Catalog.Weapons[id] then clean[id] = true end
		end
	end
	inventoryByPlayer[player] = clean
	loaded[player] = true
	publishOwned(player)
	return true
end

local function getCash(player: Player)
	for _, name in ArmoryConfig.MONEY_NAMES do
		local attribute = player:GetAttribute(name)
		if typeof(attribute) == "number" then
			return attribute, function(value) player:SetAttribute(name, value) end
		end
		local valueObject = player:FindFirstChild(name)
		local leaderstats = player:FindFirstChild("leaderstats")
		if not valueObject and leaderstats then valueObject = leaderstats:FindFirstChild(name) end
		if valueObject and (valueObject:IsA("IntValue") or valueObject:IsA("NumberValue")) then
			return valueObject.Value, function(value) valueObject.Value = value end
		end
	end
	return nil, nil
end

local function saveOwnership(player: Player, weaponId: string)
	local ok, result = pcall(function()
		return inventoryStore:UpdateAsync(tostring(player.UserId), function(data)
			local stored = typeof(data) == "table" and data or {}
			stored[weaponId] = true
			return stored
		end)
	end)
	if not ok or typeof(result) ~= "table" or result[weaponId] ~= true then return false end
	local current = inventoryByPlayer[player] or {}
	current[weaponId] = true
	inventoryByPlayer[player] = current
	publishOwned(player)
	return true
end

local function makePart(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

local function makeDisplayWeapon(parent: Instance, anchor: BasePart, weapon, center: Vector3)
	local model = Instance.new("Model")
	model.Name = weapon.id .. "Display"
	model.Parent = parent
	local dark = Color3.fromRGB(32, 34, 37)
	local metal = Color3.fromRGB(66, 70, 75)
	local wood = Color3.fromRGB(96, 65, 42)
	local function piece(name, size, x, y, z, color)
		return makePart(model, name, size, anchor.CFrame * CFrame.new(center.X + x, center.Y + y, center.Z + z), color, color == wood and Enum.Material.Wood or Enum.Material.Metal)
	end
	if weapon.id == "Taser" then
		piece("Body", Vector3.new(0.65, 0.38, 0.8), 0, 0, 0, Color3.fromRGB(238, 185, 35))
		piece("Handle", Vector3.new(0.24, 0.6, 0.35), 0, -0.32, 0.18, dark)
		piece("Prongs", Vector3.new(0.18, 0.16, 0.35), 0, 0.12, -0.5, metal)
	elseif weapon.id == "Pistol" then
		piece("Slide", Vector3.new(0.3, 0.25, 1.05), 0, 0.17, -0.16, metal)
		piece("Grip", Vector3.new(0.3, 0.58, 0.38), 0, -0.28, 0.25, dark)
	elseif weapon.id == "Shotgun" then
		piece("Receiver", Vector3.new(0.35, 0.34, 0.8), 0, 0, 0.05, metal)
		piece("LongBarrel", Vector3.new(0.14, 0.14, 1.8), 0, 0.12, -1.05, dark)
		piece("Pump", Vector3.new(0.28, 0.22, 0.55), 0, -0.02, -0.7, wood)
		piece("Stock", Vector3.new(0.26, 0.32, 0.85), 0, 0, 0.82, wood)
	elseif weapon.id == "SMG" then
		piece("Receiver", Vector3.new(0.35, 0.36, 0.85), 0, 0, 0, metal)
		piece("Barrel", Vector3.new(0.14, 0.14, 0.9), 0, 0.1, -0.82, dark)
		piece("Magazine", Vector3.new(0.22, 0.48, 0.3), 0, -0.34, -0.08, dark)
		piece("Stock", Vector3.new(0.25, 0.25, 0.7), 0, 0, 0.75, metal)
	elseif weapon.id == "Rifle" then
		piece("Receiver", Vector3.new(0.38, 0.38, 0.85), 0, 0, 0, metal)
		piece("Barrel", Vector3.new(0.14, 0.14, 1.7), 0, 0.1, -1.12, dark)
		piece("Magazine", Vector3.new(0.23, 0.48, 0.32), 0, -0.34, -0.05, dark)
		piece("Stock", Vector3.new(0.28, 0.3, 0.85), 0, 0, 0.8, metal)
	else -- Sniper
		piece("Receiver", Vector3.new(0.38, 0.38, 0.9), 0, 0, 0, metal)
		piece("LongBarrel", Vector3.new(0.13, 0.13, 2.35), 0, 0.12, -1.45, dark)
		piece("Magazine", Vector3.new(0.23, 0.45, 0.3), 0, -0.32, 0, dark)
		piece("Stock", Vector3.new(0.28, 0.3, 0.9), 0, 0, 0.82, metal)
		piece("Scope", Vector3.new(0.22, 0.24, 0.75), 0, 0.35, -0.28, dark)
	end
	return model
end

local function buildWall(anchor: BasePart)
	if anchor:GetAttribute("ArmoryBuilt") then return end
	local mode = anchor:GetAttribute("ArmoryMode") or ArmoryConfig.MODE_PURCHASE
	if mode ~= ArmoryConfig.MODE_PURCHASE and mode ~= ArmoryConfig.MODE_EQUIP then
		warn("ArmoryWall: ArmoryMode debe ser Purchase o Equip")
		return
	end
	anchor:SetAttribute("ArmoryBuilt", true)
	local wall = Instance.new("Model")
	wall.Name = "ArmoryInteractiveWall"
	wall.Parent = workspace
	local frame = anchor.CFrame
	local boardColor = Color3.fromRGB(205, 190, 160)
	local black = Color3.fromRGB(18, 19, 22)
	local header = makePart(wall, "ArmoryHeader", Vector3.new(15.1, 0.9, 0.22), frame * CFrame.new(0, 3.72, -0.24), black, Enum.Material.SmoothPlastic)
	local headerGui = Instance.new("SurfaceGui")
	headerGui.Face = Enum.NormalId.Front
	headerGui.CanvasSize = Vector2.new(900, 180)
	headerGui.Parent = header
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundTransparency = 1
	title.Text = "ARMERÍA"
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 70
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Parent = headerGui

	local slots = {}
	local ids = Catalog.Order
	for index, id in ids do
		local weapon = Catalog.Weapons[id]
		local column = (index - 1) % 3
		local row = math.floor((index - 1) / 3)
		local x = (column - 1) * 5.05
		local y = 1.55 - row * 3.15
		local tile = makePart(wall, "Tile_" .. id, Vector3.new(4.85, 2.92, 0.24), frame * CFrame.new(x, y, -0.22), boardColor, Enum.Material.SmoothPlastic)
		makeDisplayWeapon(wall, anchor, weapon, Vector3.new(x, y + 0.2, -0.52))
		local namePlate = makePart(wall, "Label_" .. id, Vector3.new(4.15, 0.55, 0.08), frame * CFrame.new(x, y - 0.98, -0.39), black, Enum.Material.SmoothPlastic)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(600, 100)
		gui.Parent = namePlate
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = string.upper(weapon.name) .. "\n$" .. tostring(weapon.cashPrice)
		label.Font = Enum.Font.GothamBold
		label.TextSize = 27
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextWrapped = true
		label.Parent = gui
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ArmoryPrompt_" .. id
		prompt.ObjectText = weapon.name
		prompt.MaxActivationDistance = ArmoryConfig.PROMPT_DISTANCE
		prompt.HoldDuration = ArmoryConfig.PROMPT_HOLD_DURATION
		prompt.RequiresLineOfSight = false
		prompt.Parent = tile
		slots[id] = { weapon = weapon, prompt = prompt, label = label }
	end

	local function refreshSlot(id: string)
		local slot = slots[id]
		if not slot then return end
		if mode == ArmoryConfig.MODE_PURCHASE then
			slot.prompt.ActionText = "COMPRAR · $" .. tostring(slot.weapon.cashPrice)
		else
			slot.prompt.ActionText = "EQUIPAR"
		end
	end

	for id, slot in slots do
		refreshSlot(id)
		slot.prompt.Triggered:Connect(function(player)
			if busy[player] then return end
			if not loaded[player] then
				if not loadInventory(player) then notify(player, "No se pudo cargar tu armería. Inténtalo de nuevo.") return end
			end
			local owned = inventoryByPlayer[player] or {}
			if mode == ArmoryConfig.MODE_PURCHASE then
				if owned[id] then notify(player, "Ya tienes esta arma.") return end
				local balance, setBalance = getCash(player)
				if typeof(balance) ~= "number" or not setBalance then
					notify(player, "Falta conectar el dinero limpio del jugador.")
					return
				end
				if balance ~= balance or balance < slot.weapon.cashPrice then notify(player, "No tienes suficiente dinero limpio.") return end
				busy[player] = true
				setBalance(balance - slot.weapon.cashPrice)
				local saved = saveOwnership(player, id)
				if not saved then
					setBalance(balance)
					notify(player, "No se pudo guardar la compra; no se cobró el dinero.")
				else
					notify(player, "Compraste " .. slot.weapon.name .. ". Equípala en la armería de CIUDAD.")
				end
				busy[player] = nil
			else
				if not owned[id] then notify(player, "Compra esta arma en la armería del lobby primero.") return end
				player:SetAttribute("EquippedWeaponId", id)
				notify(player, "Equipaste " .. slot.weapon.name .. ".")
			end
		end)
	end

	Players.PlayerAdded:Connect(function(player)
		loadInventory(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(loadInventory, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		inventoryByPlayer[player] = nil
		loaded[player] = nil
		busy[player] = nil
	end)
end

local anchor = workspace:WaitForChild(ArmoryConfig.ANCHOR_NAME, 30)
if anchor and anchor:IsA("BasePart") then
	buildWall(anchor)
else
	warn("ArmoryWall: coloca un BasePart ArmoryAnchor en el lateral derecho del lobby o en el muro de armería del tercer piso de CIUDAD")
end

