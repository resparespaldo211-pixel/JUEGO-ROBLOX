--!nonstrict
-- LobbyUI  (LocalScript)
-- USO: en el LUGAR "Lobby".
-- Ubicación: StarterPlayer > StarterPlayerScripts > LobbyUI
--
-- Muestra el panel "TAMAÑO DEL GRUPO" (2, 3 o 4 jugadores) al líder de un
-- círculo de CREAR GRUPO. El servidor decide cuándo mostrarlo u ocultarlo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("LobbyRemotes")
local PickerVisible = remotes:WaitForChild("PickerVisible")
local ChooseSize = remotes:WaitForChild("ChooseSize")

local gui = Instance.new("ScreenGui")
gui.Name = "SelectorGrupo"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 360, 0, 150)
panel.Position = UDim2.new(0.5, -180, 1, -200)
panel.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
panel.BackgroundTransparency = 0.1
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundTransparency = 1
title.Text = "TAMAÑO DEL GRUPO"
title.Font = Enum.Font.GothamBlack
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(120, 180, 255)
title.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, 0, 0, 20)
hint.Position = UDim2.new(0, 0, 0, 34)
hint.BackgroundTransparency = 1
hint.Text = "Quédate en el círculo. Tus amigos solo tienen que acercarse."
hint.Font = Enum.Font.GothamMedium
hint.TextSize = 12
hint.TextColor3 = Color3.new(1, 1, 1)
hint.Parent = panel

local OPTIONS = {
	{ size = 2, name = "DÚO" },
	{ size = 3, name = "TRÍO" },
	{ size = 4, name = "ESCUADRA" },
}
local buttons = {}

for index, option in OPTIONS do
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0, 100, 0, 70)
	button.Position = UDim2.new(0, 20 + (index - 1) * 112, 0, 66)
	button.BackgroundColor3 = Color3.fromRGB(40, 44, 64)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBlack
	button.TextSize = 22
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Text = ("%d\n%s"):format(option.size, option.name)
	button.Parent = panel
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 10)

	button.Activated:Connect(function()
		ChooseSize:FireServer(option.size)
	end)
	buttons[option.size] = button
end

local function highlight(selected)
	for size, button in buttons do
		if size == selected then
			button.BackgroundColor3 = Color3.fromRGB(60, 130, 255)
		else
			button.BackgroundColor3 = Color3.fromRGB(40, 44, 64)
		end
	end
end

PickerVisible.OnClientEvent:Connect(function(visible, size)
	panel.Visible = visible
	highlight(size)
end)
