-- PremiumShowcaseFloat.client.lua
-- Animacion local de exhibicion en VESTIBULO: giro lento y levitacion sutil.
-- Solo afecta modelos marcados PremiumShowcaseWeaponId; no cambia el arma real.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local displays = {}
local function register(instance)
	if not instance:IsA("Model") or not instance:GetAttribute("PremiumShowcaseWeaponId") then return end
	if displays[instance] then return end
	displays[instance] = {
		pivot = instance:GetPivot(),
		phase = math.random() * math.pi * 2,
	}
end

for _, instance in ipairs(Workspace:GetDescendants()) do register(instance) end
Workspace.DescendantAdded:Connect(register)
Workspace.DescendantRemoving:Connect(function(instance)
	displays[instance] = nil
end)

local elapsed = 0
local accumulator = 0
RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	accumulator += dt
	if accumulator < 1 / 12 then return end
	accumulator = 0

	for model, state in pairs(displays) do
		if model.Parent then
			local bob = math.sin(elapsed * 1.7 + state.phase) * 0.07
			local turn = elapsed * 0.24
			model:PivotTo(state.pivot * CFrame.new(0, bob, 0) * CFrame.Angles(0, turn, 0))
		end
	end
end)
