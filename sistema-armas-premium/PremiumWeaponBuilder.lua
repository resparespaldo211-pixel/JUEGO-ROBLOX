-- PremiumWeaponBuilder.lua
-- Construye modelos visuales futuristas y pedestales circulares para exhibicion.
-- No contiene logica de daño, propiedad ni compra.

local Builder = {}

local function addPart(parent, handle, baseCFrame, name, size, offset, color, material, anchored, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	part.Shape = shape or Enum.PartType.Block
	part.CFrame = baseCFrame * offset
	part.Anchored = anchored
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = not anchored
	part.Parent = parent

	if not anchored and handle then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = part
		weld.Parent = handle
	end
	return part
end

local function addEnergyCore(parent, handle, weapon, baseCFrame, anchored, offset, size, shape)
	local core = addPart(parent, handle, baseCFrame, "PremiumEnergyCore", size, offset, weapon.glowColor, Enum.Material.Neon, anchored, shape or Enum.PartType.Ball)
	local light = Instance.new("PointLight")
	light.Color = weapon.glowColor
	light.Range = 8
	light.Brightness = 1.2
	light.Shadows = false
	light.Parent = core
	return core
end

local function buildGeometry(parent, handle, weapon, baseCFrame, anchored)
	local metal = Enum.Material.Metal
	local smooth = Enum.Material.SmoothPlastic
	local neon = Enum.Material.Neon
	local c = weapon.color
	local a = weapon.accentColor
	local g = weapon.glowColor

	if weapon.geometry == "PrismPistol" then
		addPart(parent, handle, baseCFrame, "PrismSlide", Vector3.new(0.38, 0.29, 1.05), CFrame.new(0, 0.20, -0.22), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "PrismTopRail", Vector3.new(0.15, 0.045, 0.66), CFrame.new(0, 0.37, -0.31), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "PrismDarkFrame", Vector3.new(0.41, 0.16, 0.71), CFrame.new(0, 0.02, -0.30), Color3.fromRGB(20, 22, 33), smooth, anchored)
		addPart(parent, handle, baseCFrame, "PrismGrip", Vector3.new(0.32, 0.58, 0.40), CFrame.new(0, -0.30, 0.24), Color3.fromRGB(25, 28, 43), smooth, anchored)
		addPart(parent, handle, baseCFrame, "PrismGripPanelL", Vector3.new(0.04, 0.39, 0.29), CFrame.new(-0.18, -0.30, 0.24), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "PrismGripPanelR", Vector3.new(0.04, 0.39, 0.29), CFrame.new(0.18, -0.30, 0.24), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "PrismMuzzle", Vector3.new(0.22, 0.20, 0.34), CFrame.new(0, 0.17, -0.87), Color3.fromRGB(17, 22, 35), metal, anchored)
		addEnergyCore(parent, handle, weapon, baseCFrame, anchored, CFrame.new(0.21, 0.17, -0.22), Vector3.new(0.26, 0.26, 0.26))
	elseif weapon.geometry == "AuroraRifle" then
		addPart(parent, handle, baseCFrame, "AuroraReceiver", Vector3.new(0.44, 0.46, 1.02), CFrame.new(0, 0.16, -0.20), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "AuroraBarrel", Vector3.new(0.17, 0.17, 1.70), CFrame.new(0, 0.22, -1.32), Color3.fromRGB(18, 21, 33), metal, anchored)
		addPart(parent, handle, baseCFrame, "AuroraEnergyRail", Vector3.new(0.18, 0.055, 1.16), CFrame.new(0, 0.42, -0.68), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "AuroraSideL", Vector3.new(0.05, 0.23, 0.68), CFrame.new(-0.24, 0.16, -0.20), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "AuroraSideR", Vector3.new(0.05, 0.23, 0.68), CFrame.new(0.24, 0.16, -0.20), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "AuroraMagazine", Vector3.new(0.26, 0.54, 0.32), CFrame.new(0, -0.27, -0.06), Color3.fromRGB(18, 26, 44), metal, anchored)
		addPart(parent, handle, baseCFrame, "AuroraStock", Vector3.new(0.33, 0.34, 0.77), CFrame.new(0, 0.07, 0.75), c, smooth, anchored)
		addEnergyCore(parent, handle, weapon, baseCFrame, anchored, CFrame.new(0.26, 0.17, -0.22) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(0.22, 0.40, 0.40), Enum.PartType.Cylinder)
	elseif weapon.geometry == "EclipseMarksman" then
		addPart(parent, handle, baseCFrame, "EclipseReceiver", Vector3.new(0.46, 0.47, 0.98), CFrame.new(0, 0.16, -0.15), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseBarrel", Vector3.new(0.15, 0.15, 2.48), CFrame.new(0, 0.24, -1.72), Color3.fromRGB(19, 18, 29), metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseScope", Vector3.new(0.27, 0.30, 0.93), CFrame.new(0, 0.51, -0.38), a, metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseScopeLensFront", Vector3.new(0.22, 0.22, 0.05), CFrame.new(0, 0.51, -0.88), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "EclipseScopeLensRear", Vector3.new(0.20, 0.20, 0.05), CFrame.new(0, 0.51, 0.10), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "EclipseRail", Vector3.new(0.16, 0.045, 1.22), CFrame.new(0, 0.41, -0.48), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "EclipseMagazine", Vector3.new(0.25, 0.52, 0.31), CFrame.new(0, -0.28, -0.05), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseStock", Vector3.new(0.31, 0.33, 0.91), CFrame.new(0, 0.05, 0.77), c, smooth, anchored)
		addEnergyCore(parent, handle, weapon, baseCFrame, anchored, CFrame.new(0.27, 0.19, -0.17), Vector3.new(0.28, 0.28, 0.28))
	else
		error("Geometria premium desconocida: " .. tostring(weapon.geometry))
	end

	local muzzleOffset
	if weapon.geometry == "PrismPistol" then
		muzzleOffset = CFrame.new(0, 0.17, -1.06)
	elseif weapon.geometry == "AuroraRifle" then
		muzzleOffset = CFrame.new(0, 0.22, -2.20)
	else
		muzzleOffset = CFrame.new(0, 0.24, -3.00)
	end
	local flash = addPart(parent, handle, baseCFrame, "PremiumMuzzleFlash", Vector3.new(0.40, 0.40, 0.28), muzzleOffset, weapon.tracerColor, neon, anchored)
	flash.Transparency = 1
	flash:SetAttribute("CosmeticOnly", true)
	local light = Instance.new("PointLight")
	light.Color = weapon.tracerColor
	light.Range = 10
	light.Brightness = 0
	light.Parent = flash
end

function Builder.BuildTool(weapon)
	assert(weapon and weapon.premium == true, "BuildTool requiere una definicion premium")
	local tool = Instance.new("Tool")
	tool.Name = weapon.name
	tool.ToolTip = weapon.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool:SetAttribute("WeaponId", weapon.id)
	tool:SetAttribute("PremiumWeapon", true)
	tool:SetAttribute("AmmoInMagazine", weapon.magazineSize)
	tool:SetAttribute("AmmoReserve", weapon.reserveSize)
	tool:SetAttribute("TracerColor", weapon.tracerColor)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.40, 0.46, 1.25)
	handle.Color = Color3.fromRGB(22, 24, 34)
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool

	buildGeometry(tool, handle, weapon, handle.CFrame, false)
	return tool
end

function Builder.BuildDisplayModel(weapon, parent, displayCFrame)
	assert(weapon and weapon.premium == true, "BuildDisplayModel requiere una definicion premium")
	local model = Instance.new("Model")
	model.Name = weapon.id .. "PremiumDisplay"
	model:SetAttribute("PremiumShowcaseWeaponId", weapon.id)
	model.Parent = parent

	local handle = addPart(model, nil, displayCFrame, "Handle", Vector3.new(0.40, 0.46, 1.25), CFrame.identity, Color3.fromRGB(22, 24, 34), Enum.Material.Metal, true)
	buildGeometry(model, handle, weapon, displayCFrame, true)
	model.PrimaryPart = handle
	if weapon.displayScale and weapon.displayScale ~= 1 then
		model:ScaleTo(weapon.displayScale)
	end
	return model
end

function Builder.BuildDisplayStand(weapon, parent, baseCFrame)
	assert(weapon and weapon.premium == true, "BuildDisplayStand requiere una definicion premium")
	local stand = Instance.new("Model")
	stand.Name = weapon.id .. "RobuxShowcase"
	stand:SetAttribute("PremiumWeaponId", weapon.id)
	stand.Parent = parent

	local function disk(name, diameter, thickness, height, color, material)
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(thickness, diameter, diameter)
		part.CFrame = baseCFrame * CFrame.new(0, height, 0) * CFrame.Angles(0, 0, math.rad(90))
		part.Color = color
		part.Material = material
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Parent = stand
		return part
	end

	disk("LowerNeonRing", 5.65, 0.18, 0.12, weapon.glowColor, Enum.Material.Neon)
	disk("DarkPedestal", 5.38, 0.28, 0.28, Color3.fromRGB(16, 18, 27), Enum.Material.Metal)
	disk("UpperNeonRing", 4.96, 0.08, 0.46, weapon.accentColor, Enum.Material.Neon)
	local top = disk("DisplayPad", 4.74, 0.16, 0.55, Color3.fromRGB(27, 30, 42), Enum.Material.Metal)

	local displayCFrame = baseCFrame
		* CFrame.new(0, 0.62 + (weapon.displayHoverHeight or 1.5), 0)
		* CFrame.Angles(0, 0, math.rad(weapon.displayTiltDegrees or -5))
	local display = Builder.BuildDisplayModel(weapon, stand, displayCFrame)
	display:SetAttribute("PremiumShowcaseWeaponId", weapon.id)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Buy_" .. weapon.id
	prompt.ActionText = "COMPRAR CON ROBUX"
	prompt.ObjectText = weapon.name
	prompt.MaxActivationDistance = 11
	prompt.HoldDuration = 0.25
	prompt.RequiresLineOfSight = false
	prompt.Parent = top
	return stand, prompt, display
end

return Builder
