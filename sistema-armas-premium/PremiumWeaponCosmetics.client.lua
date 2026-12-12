-- PremiumWeaponCosmetics.client.lua
-- Animaciones cosmeticas locales; no alteran cadencia, trayectoria ni daño.
-- Instalar como LocalScript en StarterPlayerScripts junto al WeaponClient actual.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local PremiumWeapons = require(ReplicatedStorage:WaitForChild("PremiumWeaponConfig"))
local bound = setmetatable({}, { __mode = "k" })
local activeTweens = setmetatable({}, { __mode = "k" })

local function getProfile(tool)
	local id = tool:GetAttribute("WeaponId")
	return typeof(id) == "string" and PremiumWeapons[id] or nil
end

local function tweenGrip(tool, target, duration)
	local previous = activeTweens[tool]
	if previous then previous:Cancel() end
	local tween = TweenService:Create(tool, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Grip = target,
	})
	activeTweens[tool] = tween
	tween:Play()
	return tween
end

local function flashMuzzle(tool, profile)
	local flash = tool:FindFirstChild("PremiumMuzzleFlash", true)
	if not (flash and flash:IsA("BasePart")) then return end
	flash.Color = profile.tracerColor
	flash.Transparency = 0.05
	local light = flash:FindFirstChildOfClass("PointLight")
	if light then
		light.Color = profile.tracerColor
		light.Brightness = 2.5
		light.Range = 9
	end
	task.delay(0.055, function()
		if flash.Parent then flash.Transparency = 1 end
		if light and light.Parent then light.Brightness = 0 end
	end)
end

local function animateShot(tool, profile, baseGrip)
	flashMuzzle(tool, profile)
	local recoil = math.rad(profile.recoilDegrees or 2)
	local kicked = baseGrip * CFrame.new(0, 0, 0.08) * CFrame.Angles(-recoil, 0, 0)
	tweenGrip(tool, kicked, 0.045)
	task.delay(0.055, function()
		if tool.Parent then tweenGrip(tool, baseGrip, 0.09) end
	end)
end

local function bindTool(instance)
	if not instance:IsA("Tool") or bound[instance] then return end
	local profile = getProfile(instance)
	if not profile then return end
	bound[instance] = true
	local baseGrip = instance.Grip
	local firing = false

	instance.Equipped:Connect(function()
		baseGrip = instance.Grip
		local raise = baseGrip * CFrame.new(0, -0.07, 0) * CFrame.Angles(math.rad(-4), 0, 0)
		tweenGrip(instance, raise, 0.11)
		task.delay(0.12, function()
			if instance.Parent then tweenGrip(instance, baseGrip, 0.12) end
		end)
	end)

	instance.Activated:Connect(function()
		if firing then return end
		firing = true
		task.spawn(function()
			repeat
				animateShot(instance, profile, baseGrip)
				if not profile.automatic then break end
				task.wait(profile.cooldown)
			until not firing or not instance.Parent
			firing = false
		end)
	end)

	instance.Deactivated:Connect(function()
		firing = false
	end)

	instance:GetAttributeChangedSignal("Reloading"):Connect(function()
		if instance:GetAttribute("Reloading") ~= true then return end
		local reloadPose = baseGrip * CFrame.new(0, -0.12, 0.04) * CFrame.Angles(math.rad(18), 0, math.rad(-6))
		tweenGrip(instance, reloadPose, 0.22)
		task.delay(profile.reloadTime, function()
			if instance.Parent then tweenGrip(instance, baseGrip, 0.20) end
		end)
	end)

	instance.Unequipped:Connect(function()
		firing = false
		local light = instance:FindFirstChild("PremiumMuzzleFlash", true)
		if light and light:IsA("BasePart") then
			light.Transparency = 1
			local pointLight = light:FindFirstChildOfClass("PointLight")
			if pointLight then pointLight.Brightness = 0 end
		end
	end)
end

local function bindContainer(container)
	for _, child in ipairs(container:GetChildren()) do bindTool(child) end
	container.ChildAdded:Connect(bindTool)
end

bindContainer(player:WaitForChild("Backpack"))
if player.Character then bindContainer(player.Character) end
player.CharacterAdded:Connect(bindContainer)
