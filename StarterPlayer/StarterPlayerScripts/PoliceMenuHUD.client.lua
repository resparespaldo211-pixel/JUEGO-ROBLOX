--!strict
-- PoliceMenuHUD.client.lua
-- StarterPlayer > StarterPlayerScripts
-- Presentación inicial del menú principal y HUD. Solo lectura: no concede
-- dinero, rangos, armas, vehículos ni compras. Los valores vienen del servidor.
-- Instalar en VESTÍBULO y, tras revisar dependencias, en CIUDAD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local RankConfig = require(ReplicatedStorage:WaitForChild("RankConfig"))

local COLORS = {
	bg = Color3.fromRGB(12, 17, 29),
	panel = Color3.fromRGB(20, 29, 46),
	card = Color3.fromRGB(27, 39, 59),
	blue = Color3.fromRGB(55, 125, 220),
	gold = Color3.fromRGB(218, 176, 82),
	text = Color3.fromRGB(240, 244, 250),
	muted = Color3.fromRGB(155, 171, 194),
	green = Color3.fromRGB(74, 190, 132),
	red = Color3.fromRGB(220, 92, 92),
}

local function make(className: string, props: {[string]: any}, parent: Instance): Instance
	local obj = Instance.new(className)
	for key, value in pairs(props) do
		(obj :: any)[key] = value
	end
	obj.Parent = parent
	return obj
end

local function corner(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent: Instance, color: Color3, transparency: number?)
	make("UIStroke", {
		Color = color,
		Transparency = transparency or 0.35,
		Thickness = 1,
	}, parent)
end

local function label(parent: Instance, text: string, size: number, color: Color3, bold: boolean?)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
	}, parent)
end

local function formatNumber(value: number): string
	return tostring(math.floor(value + 0.5))
end

local function readValue(attributeNames: {string}, leaderstatNames: {string}): number
	for _, name in ipairs(attributeNames) do
		local value = player:GetAttribute(name)
		if typeof(value) == "number" then
			return value
		end
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		for _, name in ipairs(leaderstatNames) do
			local item = stats:FindFirstChild(name)
			if item and (item:IsA("IntValue") or item:IsA("NumberValue")) then
				return item.Value
			end
		end
	end
	return 0
end

local gui = make("ScreenGui", {
	Name = "PoliceMainMenuHUD",
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	DisplayOrder = 20,
}, playerGui) :: ScreenGui

-- HUD permanente, esquina superior derecha.
local hud = make("Frame", {
	Name = "StatusHUD",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 18),
	Size = UDim2.fromOffset(258, 132),
	BackgroundColor3 = COLORS.bg,
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
}, gui)
corner(hud, 12)
stroke(hud, COLORS.gold, 0.25)

local hudTitle = label(hud, "ESTADO DEL JUGADOR", 12, COLORS.gold, true)
hudTitle.Position = UDim2.fromOffset(13, 7)
hudTitle.Size = UDim2.new(1, -26, 0, 20)

local hudRows = {}
local hudFields = {
	{ key = "clean", title = "Dinero limpio", attrs = {"CleanMoney", "DineroLimpio"}, stats = {"DineroLimpio", "CleanMoney"}, color = COLORS.green },
	{ key = "dirty", title = "Dinero sucio", attrs = {"DirtyMoney", "DineroSucio"}, stats = {"DineroSucio", "DirtyMoney"}, color = COLORS.red },
	{ key = "rep", title = "Reputación", attrs = {"Reputation", "Reputacion"}, stats = {"Reputacion", "Reputation"}, color = COLORS.blue },
	{ key = "sus", title = "Sospecha", attrs = {"Suspicion", "Sospecha"}, stats = {"Sospecha", "Suspicion"}, color = COLORS.gold },
}

for i, field in ipairs(hudFields) do
	local row = make("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(13, 29 + (i - 1) * 24),
		Size = UDim2.new(1, -26, 0, 22),
	}, hud)
	local nameLabel = label(row, field.title, 12, COLORS.muted, false)
	nameLabel.Size = UDim2.new(0.65, 0, 1, 0)
	local valueLabel = label(row, "0", 13, field.color, true)
	valueLabel.AnchorPoint = Vector2.new(1, 0)
	valueLabel.Position = UDim2.new(1, 0, 0, 0)
	valueLabel.Size = UDim2.new(0.35, 0, 1, 0)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	hudRows[field.key] = { label = valueLabel, field = field }
end

local function refreshHUD()
	for _, entry in pairs(hudRows) do
		local field = entry.field
		entry.label.Text = formatNumber(readValue(field.attrs, field.stats))
	end
end

for _, field in ipairs(hudFields) do
	for _, name in ipairs(field.attrs) do
		player:GetAttributeChangedSignal(name):Connect(refreshHUD)
	end
end
refreshHUD()

-- Botón de acceso al menú.
local menuButton = make("TextButton", {
	Name = "OpenMenu",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 160),
	Size = UDim2.fromOffset(258, 42),
	BackgroundColor3 = COLORS.blue,
	BorderSizePixel = 0,
	Text = "☰   MENÚ PRINCIPAL",
	TextColor3 = COLORS.text,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = true,
}, gui) :: TextButton
corner(menuButton, 10)

local window = make("Frame", {
	Name = "MainMenu",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.53),
	Size = UDim2.new(0.82, 0, 0.76, 0),
	BackgroundColor3 = COLORS.bg,
	BorderSizePixel = 0,
	Visible = false,
}, gui) :: Frame
window.Size = UDim2.new(0.82, 0, 0.76, 0)
window.ClipsDescendants = true
corner(window, 16)
stroke(window, COLORS.gold, 0.18)
make("UISizeConstraint", { MinSize = Vector2.new(560, 390), MaxSize = Vector2.new(1050, 720) }, window)

local header = make("Frame", {
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 0, 62),
}, window)
local heading = label(header, "POLICÍA CORRUPTA", 22, COLORS.gold, true)
heading.Position = UDim2.fromOffset(22, 0)
heading.Size = UDim2.new(1, -90, 1, 0)

local close = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -16, 0.5, 0),
	Size = UDim2.fromOffset(38, 38),
	BackgroundColor3 = COLORS.card,
	BorderSizePixel = 0,
	Text = "✕",
	TextColor3 = COLORS.text,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
}, header) :: TextButton
corner(close, 9)

local tabs = make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 74),
	Size = UDim2.new(1, -32, 0, 42),
}, window)
local tabLayout = make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, tabs)

local content = make("ScrollingFrame", {
	Name = "Content",
	Position = UDim2.fromOffset(16, 126),
	Size = UDim2.new(1, -32, 1, -142),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, window)
corner(content, 12)
local contentPadding = make("UIPadding", {
	PaddingTop = UDim.new(0, 14),
	PaddingBottom = UDim.new(0, 14),
	PaddingLeft = UDim.new(0, 14),
	PaddingRight = UDim.new(0, 14),
}, content)
local contentLayout = make("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 10),
}, content)

local tabButtons: {[string]: TextButton} = {}
local currentTab = "EQUIPOS"

local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if child ~= contentLayout and child ~= contentPadding then
			child:Destroy()
		end
	end
end

local function addCard(titleText: string, bodyText: string, iconText: string?)
	local card = make("Frame", {
		BackgroundColor3 = COLORS.card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -4, 0, 84),
	}, content)
	corner(card, 10)
	local icon = label(card, iconText or "◆", 24, COLORS.gold, true)
	icon.Position = UDim2.fromOffset(14, 8)
	icon.Size = UDim2.fromOffset(42, 64)
	local title = label(card, titleText, 15, COLORS.text, true)
	title.Position = UDim2.fromOffset(64, 9)
	title.Size = UDim2.new(1, -78, 0, 25)
	local body = label(card, bodyText, 12, COLORS.muted, false)
	body.Position = UDim2.fromOffset(64, 34)
	body.Size = UDim2.new(1, -78, 0, 42)
	return card
end

local function showEquipos()
	clearContent()
	local title = label(content, "DEPARTAMENTOS Y EQUIPOS", 16, COLORS.gold, true)
	title.Size = UDim2.new(1, 0, 0, 28)
	local teams = Teams:GetChildren()
	table.sort(teams, function(a, b) return a.Name < b.Name end)
	if #teams == 0 then
		addCard("Equipos todavía no configurados", "Claude debe conectar aquí los departamentos reales del juego. No se crean equipos ficticios.", "⚑")
	else
		for _, team in ipairs(teams) do
			addCard(team.Name, "Equipo disponible en este servidor.", "⚑")
		end
	end
end

local function showJugadores()
	clearContent()
	local title = label(content, "JUGADORES EN ESTA PARTIDA", 16, COLORS.gold, true)
	title.Size = UDim2.new(1, 0, 0, 28)
	for _, target in ipairs(Players:GetPlayers()) do
		local card = make("Frame", {
			BackgroundColor3 = COLORS.card,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -4, 0, 76),
		}, content)
		corner(card, 10)
		local avatar = make("ImageLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 8),
			Size = UDim2.fromOffset(58, 58),
			Image = "",
		}, card) :: ImageLabel
		corner(avatar, 29)
		task.spawn(function()
			local ok, image = pcall(function()
				return Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and avatar.Parent then avatar.Image = image end
		end)
		local name = label(card, target.DisplayName, 14, COLORS.text, true)
		name.Position = UDim2.fromOffset(80, 10)
		name.Size = UDim2.new(1, -92, 0, 24)
		local username = label(card, "@" .. target.Name, 11, COLORS.muted, false)
		username.Position = UDim2.fromOffset(80, 36)
		username.Size = UDim2.new(1, -92, 0, 20)
	end
end

local function showTienda()
	clearContent()
	local title = label(content, "TIENDA Y RANGOS PREMIUM", 16, COLORS.gold, true)
	title.Size = UDim2.new(1, 0, 0, 28)
	addCard("Comisario", "Rango premium. Dos policías escoltas y mejoras moderadas. Compra conectada pendiente de validar por el servidor.", "🏅")
	addCard("Comandante", "Rango premium. Más resistencia, sin aumento de velocidad en este ascenso.", "💠")
	addCard("Jefe de Policía", "Rango premium. Dos guardias militares y las mayores mejoras de atributos.", "👑")
	addCard("Compras protegidas", "No se realizan compras desde esta interfaz. Claude debe conectar los Game Pass y validar la propiedad en el servidor.", "🔒")
end

local function showTutorial()
	clearContent()
	local title = label(content, "TUTORIAL", 16, COLORS.gold, true)
	title.Size = UDim2.new(1, 0, 0, 28)
	addCard("1. Elige tu equipo", "Entra al departamento disponible y revisa sus funciones.", "1")
	addCard("2. Sube de rango", "Completa las actividades y desbloquea beneficios. Los rangos premium no deben saltarse las validaciones del servidor.", "2")
	addCard("3. Revisa tus permisos", "El táser se desbloquea en Policía y la pistola normal en Oficial.", "3")
	addCard("4. Vigila tu estado", "El HUD muestra dinero limpio, dinero sucio, reputación y sospecha.", "4")
end

local renderers = {
	EQUIPOS = showEquipos,
	JUGADORES = showJugadores,
	TIENDA = showTienda,
	TUTORIAL = showTutorial,
}

local function selectTab(name: string)
	currentTab = name
	for tabName, button in pairs(tabButtons) do
		button.BackgroundColor3 = tabName == name and COLORS.blue or COLORS.card
		button.TextColor3 = COLORS.text
	end
	renderers[name]()
end

for index, name in ipairs({"EQUIPOS", "JUGADORES", "TIENDA", "TUTORIAL"}) do
	local button = make("TextButton", {
		LayoutOrder = index,
		Size = UDim2.new(0.25, -7, 1, 0),
		BackgroundColor3 = COLORS.card,
		BorderSizePixel = 0,
		Text = name,
		TextColor3 = COLORS.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
	}, tabs) :: TextButton
	corner(button, 9)
	button.Activated:Connect(function() selectTab(name) end)
	tabButtons[name] = button
end

menuButton.Activated:Connect(function()
	window.Visible = not window.Visible
	if window.Visible then selectTab(currentTab) end
end)
close.Activated:Connect(function() window.Visible = false end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.M then
		window.Visible = not window.Visible
		if window.Visible then selectTab(currentTab) end
	end
end)

Players.PlayerAdded:Connect(function()
	if window.Visible and currentTab == "JUGADORES" then showJugadores() end
end)
Players.PlayerRemoving:Connect(function()
	if window.Visible and currentTab == "JUGADORES" then task.defer(showJugadores) end
end)

selectTab("EQUIPOS")
