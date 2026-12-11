--!nonstrict
-- Instalar en VESTÍBULO y CIUDAD para los avisos de compra y equipamiento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local notice = ReplicatedStorage:WaitForChild("ArmoryRemotes"):WaitForChild("Notice")
local screen = Instance.new("ScreenGui")
screen.Name = "ArmoryNotice"
screen.ResetOnSpawn = false
screen.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0.12, 0)
label.Size = UDim2.new(0.8, 0, 0, 54)
label.BackgroundColor3 = Color3.fromRGB(18, 19, 22)
label.BackgroundTransparency = 0.08
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamBold
label.TextSize = 17
label.TextWrapped = true
label.Visible = false
label.Parent = screen
Instance.new("UICorner", label).CornerRadius = UDim.new(0, 8)

local sequence = 0
notice.OnClientEvent:Connect(function(message)
	sequence += 1
	local current = sequence
	label.Text = tostring(message)
	label.Visible = true
	task.delay(3, function()
		if sequence == current then label.Visible = false end
	end)
end)

