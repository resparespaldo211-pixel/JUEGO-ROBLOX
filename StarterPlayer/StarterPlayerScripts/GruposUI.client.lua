--!nonstrict
-- GruposUI (LocalScript) - StarterPlayerScripts - lugar VESTÍBULO
-- FASE 3 (privado): solo MUESTRA lo que el servidor envía a ESTE jugador.
--  * Pantalla privada (solo si perteneces a un grupo): si eres líder, la lista de integrantes.
--  * Avisos de las patrullas: se ocultan localmente si ya estás en un grupo o está completo.
-- No hay panel público ni nombres flotantes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local jugador = Players.LocalPlayer
local remotos = ReplicatedStorage:WaitForChild("GruposRemotes")
local AccionGrupo = remotos:WaitForChild("AccionGrupo")
local EstadoGrupos = remotos:WaitForChild("EstadoGrupos")
local PedirEstado = remotos:WaitForChild("PedirEstado")

local estado = false   -- false = sin grupo; tabla = mi grupo (privado)

local gui = Instance.new("ScreenGui")
gui.Name = "GrupoPrivado"
gui.ResetOnSpawn = false
gui.Parent = jugador:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = UDim2.new(1, -12, 0.5, 0)
panel.Size = UDim2.fromOffset(220, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
panel.BackgroundTransparency = 0.2
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local relleno = Instance.new("UIPadding", panel)
relleno.PaddingTop, relleno.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
relleno.PaddingLeft, relleno.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
local orden = Instance.new("UIListLayout", panel)
orden.Padding = UDim.new(0, 6)
orden.SortOrder = Enum.SortOrder.LayoutOrder

local function etiqueta(nombre, n, fuente, tam, color)
	local t = Instance.new("TextLabel")
	t.Name = nombre
	t.LayoutOrder = n
	t.Size = UDim2.new(1, 0, 0, 0)
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.BackgroundTransparency = 1
	t.Font = fuente
	t.TextSize = tam
	t.TextColor3 = color
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.Parent = panel
	return t
end
local titulo = etiqueta("Titulo", 1, Enum.Font.GothamBlack, 18, Color3.fromRGB(255, 210, 90))
local sub = etiqueta("Sub", 2, Enum.Font.GothamMedium, 13, Color3.fromRGB(190, 195, 210))
local lista = etiqueta("Integrantes", 3, Enum.Font.GothamMedium, 15, Color3.new(1, 1, 1))

local selector = Instance.new("Frame")
selector.Name = "SelectorTamano"
selector.LayoutOrder = 4
selector.Size = UDim2.new(1, 0, 0, 66)
selector.BackgroundTransparency = 1
selector.Visible = false
selector.Parent = panel

local selectorTitulo = Instance.new("TextLabel")
selectorTitulo.Size = UDim2.new(1, 0, 0, 22)
selectorTitulo.BackgroundTransparency = 1
selectorTitulo.Font = Enum.Font.GothamBold
selectorTitulo.TextSize = 12
selectorTitulo.TextColor3 = Color3.fromRGB(190, 195, 210)
selectorTitulo.Text = "TAMAÑO DEL GRUPO"
selectorTitulo.Parent = selector

local botones = {}
for n = 1, 4 do
	local b = Instance.new("TextButton")
	b.Name = "Jugadores" .. n
	b.Size = UDim2.new(0.22, 0, 0, 34)
	b.Position = UDim2.new((n - 1) * 0.26, 0, 0, 26)
	b.BackgroundColor3 = Color3.fromRGB(45, 75, 120)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = tostring(n)
	b.Parent = selector
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	b.Activated:Connect(function()
		AccionGrupo:FireServer("tamano", estado and estado.nombre, n)
	end)
	botones[n] = b
end

local salir = Instance.new("TextButton")
salir.Name = "Salir"
salir.LayoutOrder = 5
salir.Size = UDim2.new(1, 0, 0, 30)
salir.BackgroundColor3 = Color3.fromRGB(120, 45, 45)
salir.BorderSizePixel = 0
salir.Font = Enum.Font.GothamBold
salir.TextSize = 14
salir.TextColor3 = Color3.new(1, 1, 1)
salir.Text = "SALIR DEL GRUPO"
salir.Parent = panel
Instance.new("UICorner", salir).CornerRadius = UDim.new(0, 8)
salir.Activated:Connect(function()
	AccionGrupo:FireServer("abandonar")
end)

local function refrescar()
	if not estado then
		panel.Visible = false
		return
	end
	local soyLider = (estado.lider == jugador.UserId)
	selector.Visible = soyLider
	for n, b in botones do
		b.BackgroundColor3 = (estado.max == n) and Color3.fromRGB(35, 125, 85) or Color3.fromRGB(45, 75, 120)
	end
	titulo.Text = soyLider and "ERES EL LÍDER" or "TU GRUPO"
	titulo.TextColor3 = soyLider and Color3.fromRGB(255, 210, 90) or Color3.fromRGB(150, 200, 255)
	sub.Text = ("%s · %d/%d"):format(estado.etiqueta, #estado.miembros, estado.max)
	selectorTitulo.Text = soyLider and "ELIGE: 1, 2, 3 o 4 JUGADORES" or "TAMAÑO DEL GRUPO"
	local lineas = {}
	for _, m in estado.miembros do
		local marca = m.lider and "★ " or "• "
		local yo = (m.id == jugador.UserId) and " (tú)" or ""
		table.insert(lineas, marca .. m.nombre .. yo)
	end
	lista.Text = table.concat(lineas, "\n")
	panel.Visible = true
end

local function recibir(nuevo)
	estado = (typeof(nuevo) == "table" and nuevo.miembros) and nuevo or false
	refrescar()
end
EstadoGrupos.OnClientEvent:Connect(recibir)
task.spawn(function()
	local ok, inicial = pcall(function() return PedirEstado:InvokeServer() end)
	if ok then recibir(inicial) end
end)

-- Avisos (solo local): oculta el aviso si ya estás en un grupo o la patrulla está completa
local function actualizarAvisos()
	local carpeta = Workspace:FindFirstChild("PatrullasVestibulo")
	if not carpeta then return end
	for _, modelo in carpeta:GetChildren() do
		if modelo:GetAttribute("TipoCirculo") == "grupo" then
			local aviso = modelo:FindFirstChild("AvisoPatrulla", true)
			if aviso then
				local n = modelo:GetAttribute("GrupoMiembros") or 0
				local max = modelo:GetAttribute("GrupoMax") or 4
				local visible = (not estado) and n < max
				if aviso.Enabled ~= visible then aviso.Enabled = visible end
			end
		end
	end
end

while true do
	actualizarAvisos()
	task.wait(0.25)
end
