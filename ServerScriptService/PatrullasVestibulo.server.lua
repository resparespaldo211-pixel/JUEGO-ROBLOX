--!nonstrict
-- PatrullasVestibulo (Script) - ServerScriptService - lugar VESTÍBULO
-- FASE 1: oculta los discos de neón que crea LobbyHub (se ven las patrullas).
-- FASE 2: oculta los carteles flotantes antiguos y pone un aviso de interacción
-- en cada patrulla. Solo responde al PULSAR el botón; por ahora muestra un mensaje
-- (grupos y teletransporte quedan para fases siguientes). La activación por pisar
-- los círculos está apagada en LobbyHub (CIRCULOS_ACTIVOS = false).
-- FASE 3: sistema de grupos. Cada patrulla de tipo "grupo" gestiona un grupo
-- independiente (líder + integrantes). Crear, unirse, abandonar y cerrar se validan
-- AQUÍ en el servidor; el estado se envía a todos los clientes (GruposUI).
-- Ajustes en ServerScriptService.GruposConfig. SIN teletransporte (Fase 4).

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent:WaitForChild("GruposConfig"))

-- Remotos (se crean al arrancar para que el cliente los encuentre)
local remotos = ReplicatedStorage:FindFirstChild("GruposRemotes")
if not remotos then
	remotos = Instance.new("Folder")
	remotos.Name = "GruposRemotes"
	remotos.Parent = ReplicatedStorage
end
local function remoto(clase, nombre)
	local r = remotos:FindFirstChild(nombre)
	if not r then
		r = Instance.new(clase)
		r.Name = nombre
		r.Parent = remotos
	end
	return r
end
local AccionGrupo = remoto("RemoteEvent", "AccionGrupo")     -- cliente -> servidor
local EstadoGrupos = remoto("RemoteEvent", "EstadoGrupos")   -- servidor -> todos
local PedirEstado = remoto("RemoteFunction", "PedirEstado")  -- estado inicial

-- AJUSTES
local OCULTAR_CIRCULOS = true      -- true = los discos de neón desaparecen
local OCULTAR_CARTELES = true      -- true = se ocultan los carteles flotantes antiguos
local TIEMPO_MAXIMO_ESPERA = 20    -- segundos máximos de espera a que carguen las cosas
local DISTANCIA_AVISO = 12         -- studs desde el centro de la patrulla para ver el aviso
local TEXTO_GRUPO = "CREAR GRUPO"
local TEXTO_SOLO = "JUGAR EN SOLITARIO"
local MENSAJE_SOLO = "La partida en solitario todavía no está disponible."
local DURACION_MENSAJE = 3         -- segundos que se ve el mensaje

----------------------------------------------------------------
-- Mensaje en la pantalla del jugador que pulsa el botón
----------------------------------------------------------------
local turnos = setmetatable({}, { __mode = "k" })

local function mostrarMensaje(jugador, texto)
	local playerGui = jugador:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end

	local pantalla = playerGui:FindFirstChild("AvisoPatrullas")
	if not pantalla then
		pantalla = Instance.new("ScreenGui")
		pantalla.Name = "AvisoPatrullas"
		pantalla.ResetOnSpawn = false

		local etiqueta = Instance.new("TextLabel")
		etiqueta.Name = "Texto"
		etiqueta.AnchorPoint = Vector2.new(0.5, 0)
		etiqueta.Position = UDim2.new(0.5, 0, 0.14, 0)
		etiqueta.Size = UDim2.new(0.8, 0, 0, 48)
		etiqueta.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
		etiqueta.BackgroundTransparency = 0.25
		etiqueta.TextColor3 = Color3.new(1, 1, 1)
		etiqueta.Font = Enum.Font.GothamBold
		etiqueta.TextSize = 18
		etiqueta.TextWrapped = true
		etiqueta.Parent = pantalla
		Instance.new("UICorner", etiqueta).CornerRadius = UDim.new(0, 8)
		local limite = Instance.new("UISizeConstraint", etiqueta)
		limite.MaxSize = Vector2.new(480, 48)

		pantalla.Parent = playerGui
	end

	pantalla.Texto.Text = texto
	pantalla.Enabled = true
	turnos[jugador] = (turnos[jugador] or 0) + 1
	local miTurno = turnos[jugador]
	task.delay(DURACION_MENSAJE, function()
		if turnos[jugador] == miTurno and pantalla.Parent then
			pantalla.Enabled = false
		end
	end)
end

----------------------------------------------------------------
-- Discos y carteles antiguos de LobbyHub
----------------------------------------------------------------
local function ocultarCartel(objeto)
	-- Solo se desactiva (no se borra): LobbyHub sigue actualizando su texto sin errores.
	if OCULTAR_CARTELES and objeto:IsA("BillboardGui") then
		objeto.Enabled = false
	end
end

local function ocultarAntiguo(pad)
	if not (pad:IsA("BasePart") and (pad.Name == "CirculoGrupo" or pad.Name == "CirculoSolitario")) then return end
	if OCULTAR_CIRCULOS then
		pad.Transparency = 1
		pad:SetAttribute("SustituidoPorPatrulla", true)
	end
	for _, hijo in pad:GetChildren() do ocultarCartel(hijo) end
	pad.ChildAdded:Connect(ocultarCartel)
end

----------------------------------------------------------------
-- FASE 3: GRUPOS (estado autoritativo del servidor)
----------------------------------------------------------------
local patrullasGrupo = {}   -- [nombrePatrulla] = Model
local ordenPatrullas = {}   -- nombres en orden de registro
local grupos = {}           -- [nombrePatrulla] = { lider = Player, miembros = {Player...} }
local grupoDe = {}          -- [Player] = nombrePatrulla  (un jugador -> un solo grupo)
local ultimaAccion = {}     -- [Player] = os.clock()
local carteles = {}         -- [nombrePatrulla] = TextLabel

-- Todas las patrullas usan el mismo límite global. El líder elige 1, 2, 3 o 4.
local function limiteDe(nombre)
	local g = grupos[nombre]
	return math.clamp(tonumber(g and g.max) or 1, 1, Config.MAX_INTEGRANTES or 4)
end

local function etiquetaPatrulla(nombre)
	local matricula = nombre:match("_(%d+)_")
	return matricula and ("Patrulla PN-000" .. matricula) or nombre
end

-- Estado PRIVADO de un grupo: solo se envía a sus propios integrantes
local function construirEstadoPrivado(nombre)
	local g = grupos[nombre]
	if not g then return nil end
	local info = { nombre = nombre, etiqueta = etiquetaPatrulla(nombre), max = limiteDe(nombre), lider = g.lider.UserId, miembros = {} }
	for _, m in g.miembros do
		table.insert(info.miembros, { id = m.UserId, nombre = m.DisplayName, lider = (m == g.lider) })
	end
	return info
end

local function escapar(t)
	return (t:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- Parte PÚBLICA (sobre la patrulla, sin recuadro): línea 1 = "n/max", línea 2 = líder.
-- Nunca muestra la lista de integrantes.
local function actualizarCartel(nombre)
	local texto = carteles[nombre]
	if not texto then return end
	local g = grupos[nombre]
	local patrulla = patrullasGrupo[nombre]
	if patrulla then
		patrulla:SetAttribute("GrupoMiembros", g and #g.miembros or 0)
		patrulla:SetAttribute("GrupoMax", limiteDe(nombre))
		local aviso = patrulla:FindFirstChild("AvisoPatrulla", true)
		if aviso then aviso.ActionText = g and "UNIRSE AL GRUPO" or TEXTO_GRUPO end
	end
	if not g then
		texto.Parent.Enabled = false
		return
	end
	texto.Text = ('<font size="42"><b>%d/%d</b></font>\n<font size="24">%s</font>'):format(#g.miembros, limiteDe(nombre), escapar(g.lider.DisplayName))
	texto.Parent.Enabled = Config.MOSTRAR_CARTEL ~= false
end

local function enviarPrivado(j)
	if typeof(j) ~= "Instance" then return end   -- (los jugadores de prueba no son Instance)
	local n = grupoDe[j]
	EstadoGrupos:FireClient(j, (n and construirEstadoPrivado(n)) or false)
end

local function publicar()
	for _, nombre in ordenPatrullas do actualizarCartel(nombre) end
	for _, j in Players:GetPlayers() do enviarPrivado(j) end
end

local function avisarMiembros(g, texto, excepto)
	for _, m in g.miembros do
		if m ~= excepto then mostrarMensaje(m, texto) end
	end
end

local function disolver(nombre, motivo)
	local g = grupos[nombre]
	if not g then return end
	grupos[nombre] = nil
	for _, m in g.miembros do
		if grupoDe[m] == nombre then grupoDe[m] = nil end
		if motivo and m.Parent then mostrarMensaje(m, motivo) end
	end
end

local function estaCerca(jugador, nombre)
	local patrulla = patrullasGrupo[nombre]
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart")
	if not (patrulla and raiz) then return false end
	return (raiz.Position - patrulla:GetPivot().Position).Magnitude <= (Config.DISTANCIA_MAXIMA or 20)
end

local function crearGrupo(jugador, nombre)
	if grupoDe[jugador] then return false, "Ya perteneces a un grupo. Abandónalo primero." end
	if grupos[nombre] then return false, "Esta patrulla ya tiene un grupo." end
	if not estaCerca(jugador, nombre) then return false, "Acércate a la patrulla." end
	grupos[nombre] = { lider = jugador, miembros = { jugador }, max = 1 }
	grupoDe[jugador] = nombre
	return true, "Grupo creado. Eres el líder de " .. etiquetaPatrulla(nombre) .. "."
end

local function unirseGrupo(jugador, nombre)
	local g = grupos[nombre]
	if grupoDe[jugador] == nombre then return false, "Ya estás en este grupo." end
	if grupoDe[jugador] then return false, "Ya perteneces a otro grupo. Abandónalo primero." end
	if not g then return false, "Esta patrulla no tiene grupo. Puedes crearlo." end
	if #g.miembros >= limiteDe(nombre) then return false, "El grupo está completo." end
	if not estaCerca(jugador, nombre) then return false, "Acércate a la patrulla." end
	table.insert(g.miembros, jugador)
	grupoDe[jugador] = nombre
	avisarMiembros(g, jugador.DisplayName .. " se unió al grupo.", jugador)
	return true, "Te uniste al grupo de " .. g.lider.DisplayName .. "."
end

local function abandonarGrupo(jugador, silencioso)
	local nombre = grupoDe[jugador]
	local g = nombre and grupos[nombre]
	grupoDe[jugador] = nil
	if not g then return false, "No perteneces a ningún grupo." end
	local i = table.find(g.miembros, jugador)
	if i then table.remove(g.miembros, i) end
	if #g.miembros == 0 then
		grupos[nombre] = nil
	elseif g.lider == jugador then
		if Config.TRANSFERIR_LIDERAZGO ~= false then
			g.lider = g.miembros[1]   -- el que lleva más tiempo
			avisarMiembros(g, jugador.DisplayName .. " se fue. Nuevo líder: " .. g.lider.DisplayName .. ".")
		else
			disolver(nombre, "El líder abandonó: el grupo se ha disuelto.")
		end
	else
		avisarMiembros(g, jugador.DisplayName .. " abandonó el grupo.")
	end
	return true, "Has abandonado el grupo."
end

local function establecerTamano(jugador, nombre, tamano)
	local g = grupos[nombre]
	if not g then return false, "Ese grupo ya no existe." end
	if g.lider ~= jugador then return false, "Solo el líder puede elegir el tamaño." end
	if typeof(tamano) ~= "number" or tamano % 1 ~= 0 or tamano < 1 or tamano > (Config.MAX_INTEGRANTES or 4) then
		return false, "Elige un tamaño entre 1 y 4 jugadores."
	end
	if tamano < #g.miembros then return false, "Ya hay más integrantes que el tamaño elegido." end
	g.max = tamano
	return true, ("Grupo configurado para %d jugador(es)."):format(tamano)
end

local function cerrarGrupo(jugador, nombre)
	local g = grupos[nombre]
	if not g then return false, "Ese grupo ya no existe." end
	if g.lider ~= jugador then return false, "Solo el líder puede cerrar el grupo." end
	disolver(nombre, "El líder cerró el grupo.")
	return true, "Has cerrado el grupo."
end

local ACCIONES = {
	crear = crearGrupo,
	unirse = unirseGrupo,
	abandonar = function(j) return abandonarGrupo(j) end,
	cerrar = function(j, nombre) return cerrarGrupo(j, grupoDe[j] or nombre) end,
	tamano = function(j, nombre, tamano) return establecerTamano(j, nombre, tamano) end,
}

local function ejecutar(jugador, accion, nombre, extra)
	-- Validación de lo que llega del cliente
	if typeof(accion) ~= "string" or not ACCIONES[accion] then return end
	if accion == "crear" or accion == "unirse" then
		if typeof(nombre) ~= "string" or not patrullasGrupo[nombre] then return end
	end
	local ahora = os.clock()
	if ultimaAccion[jugador] and ahora - ultimaAccion[jugador] < (Config.ESPERA_ENTRE_ACCIONES or 0.4) then return end
	ultimaAccion[jugador] = ahora

	local ok, texto
	if accion == "tamano" then
		ok, texto = ACCIONES[accion](jugador, grupoDe[jugador], extra)
	else
		ok, texto = ACCIONES[accion](jugador, nombre)
	end
	if texto then mostrarMensaje(jugador, texto) end
	if ok then publicar() end
end

AccionGrupo.OnServerEvent:Connect(ejecutar)
PedirEstado.OnServerInvoke = function(j)
	local n = grupoDe[j]
	return (n and construirEstadoPrivado(n)) or false
end

-- Al pulsar el aviso de una patrulla: crea o se une según el estado.
local function avisoGrupo(jugador, nombre)
	if grupoDe[jugador] == nombre then
		mostrarMensaje(jugador, "Ya estás en este grupo. Usa el panel para gestionarlo.")
	elseif grupos[nombre] then
		ejecutar(jugador, "unirse", nombre)
	else
		ejecutar(jugador, "crear", nombre)
	end
end

local function crearCartel(patrulla, base)
	local cartel = Instance.new("BillboardGui")
	cartel.Name = "CartelGrupo"
	cartel.Size = UDim2.fromOffset(260, 90)
	cartel.StudsOffset = Vector3.new(0, 7, 0)
	cartel.MaxDistance = Config.DISTANCIA_CARTEL or 80
	cartel.Enabled = false
	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1          -- sin recuadro
	texto.RichText = true
	texto.TextColor3 = Color3.new(1, 1, 1)
	texto.TextStrokeTransparency = 0
	texto.TextStrokeColor3 = Color3.new(0, 0, 0)
	texto.Font = Enum.Font.GothamBold
	texto.TextSize = 24
	texto.Parent = cartel
	cartel.Adornee = base
	cartel.Parent = base
	carteles[patrulla.Name] = texto
end

local function registrarPatrullaGrupo(patrulla, base)
	if patrullasGrupo[patrulla.Name] then return end
	patrullasGrupo[patrulla.Name] = patrulla
	table.insert(ordenPatrullas, patrulla.Name)
	table.sort(ordenPatrullas)
	crearCartel(patrulla, base)
	publicar()
end

Players.PlayerRemoving:Connect(function(jugador)
	if grupoDe[jugador] then
		abandonarGrupo(jugador)
		publicar()
	end
	ultimaAccion[jugador] = nil
end)

----------------------------------------------------------------
-- Aviso de interacción en cada patrulla
----------------------------------------------------------------
local function ponerAviso(patrulla)
	local tipo = patrulla:GetAttribute("TipoCirculo")
	if tipo ~= "grupo" and tipo ~= "solo" then return end
	-- Las patrullas antiguamente marcadas como "solo" ahora ofrecen exactamente
	-- las mismas opciones de grupo que todas las demás.

	local base = patrulla.PrimaryPart or patrulla:WaitForChild("Colision", TIEMPO_MAXIMO_ESPERA)
	if not base then
		warn("PatrullasVestibulo: falta la pieza Colision en " .. patrulla.Name)
		return
	end
	if base:FindFirstChild("PuntoInteraccion") then return end

	local punto = Instance.new("Attachment")
	punto.Name = "PuntoInteraccion"
	punto.Parent = base

	local matricula = patrulla.Name:match("_(%d+)_")

	local aviso = Instance.new("ProximityPrompt")
	aviso.Name = "AvisoPatrulla"
	aviso.ActionText = TEXTO_GRUPO
	aviso.ObjectText = matricula and ("Patrulla PN-000" .. matricula) or "Patrulla"
	aviso.MaxActivationDistance = DISTANCIA_AVISO
	aviso.RequiresLineOfSight = false   -- la carrocería no debe tapar el aviso
	aviso.HoldDuration = 0
	aviso.Parent = punto

	-- Registrar TODAS las patrullas, incluidas las que antes eran "solo".
	registrarPatrullaGrupo(patrulla, base)
	patrulla:SetAttribute("TipoCirculo", "grupo")

	aviso.Triggered:Connect(function(jugador)
		avisoGrupo(jugador, patrulla.Name)
	end)
end

local patrullas = Workspace:WaitForChild("PatrullasVestibulo", TIEMPO_MAXIMO_ESPERA)
if patrullas then
	for _, patrulla in patrullas:GetChildren() do task.spawn(ponerAviso, patrulla) end
	patrullas.ChildAdded:Connect(ponerAviso)
else
	warn("PatrullasVestibulo: no existe la carpeta workspace.PatrullasVestibulo")
end

local lobby = Workspace:WaitForChild("Lobby", TIEMPO_MAXIMO_ESPERA)
if lobby then
	for _, hijo in lobby:GetChildren() do ocultarAntiguo(hijo) end
	lobby.ChildAdded:Connect(ocultarAntiguo)
else
	warn("PatrullasVestibulo: no apareció la carpeta Lobby")
end
