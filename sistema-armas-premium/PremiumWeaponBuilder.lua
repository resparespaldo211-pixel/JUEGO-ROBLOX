-- PremiumWeaponBuilder.lua
-- Construye modelos visuales por piezas y un efecto de boca para las armas premium.
-- No contiene logica de daño ni compras.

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

local function buildGeometry(parent, handle, weapon, baseCFrame, anchored)
	local metal = Enum.Material.Metal
	local smooth = Enum.Material.SmoothPlastic
	local neon = Enum.Material.Neon
	local c = weapon.color
	local a = weapon.accentColor
	local g = weapon.glowColor

	if weapon.geometry == "PrismPistol" then
		addPart(parent, handle, baseCFrame, "PrismSlide", Vector3.new(0.34, 0.25, 0.95), CFrame.new(0, 0.20, -0.22), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "PrismTopRail", Vector3.new(0.13, 0.035, 0.60), CFrame.new(0, 0.35, -0.31), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "PrismGrip", Vector3.new(0.30, 0.55, 0.38), CFrame.new(0, -0.30, 0.24), Color3.fromRGB(28, 31, 43), smooth, anchored)
		addPart(parent, handle, baseCFrame, "PrismGripPanelL", Vector3.new(0.035, 0.36, 0.26), CFrame.new(-0.17, -0.30, 0.24), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "PrismGripPanelR", Vector3.new(0.035, 0.36, 0.26), CFrame.new(0.17, -0.30, 0.24), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "PrismMuzzle", Vector3.new(0.19, 0.18, 0.34), CFrame.new(0, 0.17, -0.82), a, metal, anchored)
	elseif weapon.geometry == "AuroraRifle" then
		addPart(parent, handle, baseCFrame, "AuroraReceiver", Vector3.new(0.40, 0.42, 0.94), CFrame.new(0, 0.16, -0.20), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "AuroraBarrel", Vector3.new(0.15, 0.15, 1.65), CFrame.new(0, 0.22, -1.30), Color3.fromRGB(22, 27, 38), metal, anchored)
		addPart(parent, handle, baseCFrame, "AuroraEnergyRail", Vector3.new(0.16, 0.045, 1.12), CFrame.new(0, 0.41, -0.68), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "AuroraSideL", Vector3.new(0.045, 0.20, 0.63), CFrame.new(-0.22, 0.17, -0.20), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "AuroraSideR", Vector3.new(0.045, 0.20, 0.63), CFrame.new(0.22, 0.17, -0.20), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "AuroraMagazine", Vector3.new(0.24, 0.50, 0.30), CFrame.new(0, -0.25, -0.06), a, metal, anchored)
		addPart(parent, handle, baseCFrame, "AuroraStock", Vector3.new(0.30, 0.31, 0.73), CFrame.new(0, 0.07, 0.73), c, smooth, anchored)
		addPart(parent, handle, baseCFrame, "AuroraMuzzle", Vector3.new(0.22, 0.20, 0.25), CFrame.new(0, 0.22, -2.13), g, neon, anchored)
	elseif weapon.geometry == "EclipseMarksman" then
		addPart(parent, handle, baseCFrame, "EclipseReceiver", Vector3.new(0.42, 0.43, 0.90), CFrame.new(0, 0.16, -0.15), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseBarrel", Vector3.new(0.14, 0.14, 2.45), CFrame.new(0, 0.24, -1.70), Color3.fromRGB(22, 21, 28), metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseScope", Vector3.new(0.24, 0.27, 0.88), CFrame.new(0, 0.50, -0.38), a, metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseScopeLensFront", Vector3.new(0.20, 0.20, 0.04), CFrame.new(0, 0.50, -0.84), g, neon, anchored)
		addPart(parent, handle, baseCFrame, "EclipseScopeLensRear", Vector3.new(0.18, 0.18, 0.04), CFrame.new(0, 0.50, 0.08), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "EclipseRail", Vector3.new(0.14, 0.035, 1.15), CFrame.new(0, 0.40, -0.48), a, neon, anchored)
		addPart(parent, handle, baseCFrame, "EclipseMagazine", Vector3.new(0.23, 0.48, 0.30), CFrame.new(0, -0.27, -0.05), c, metal, anchored)
		addPart(parent, handle, baseCFrame, "EclipseStock", Vector3.new(0.29, 0.30, 0.88), CFrame.new(0, 0.05, 0.76), c, smooth, anchored)
		addPart(parent, handle, baseCFrame, "EclipseMuzzle", Vector3.new(0.20, 0.20, 0.28), CFrame.new(0, 0.24, -2.99), g, neon, anchored)
	else
		error("Geometria premium desconocida: " .. tostring(weapon.geometry))
	end

	local flash = addPart(parent, handle, baseCFrame, "PremiumMuzzleFlash", Vector3.new(0.35, 0.35, 0.24), weapon.geometry == "PrismPistol" and CFrame.new(0, 0.17, -1.02) or weapon.geometry == "AuroraRifle" and CFrame.new(0, 0.22, -2.28) or CFrame.new(0, 0.24, -3.15), weapon.tracerColor, neon, anchored)
	flash.Transparency = 1
	flash:SetAttribute("CosmeticOnly", true)
	local light = Instance.new("PointLight")
	light.Color = weapon.tracerColor
	light.Range = 9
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
	handle.Size = Vector3.new(0.38, 0.44, 1.20)
	handle.Color = weapon.color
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
	model.Parent = parent

	local handle = addPart(model, nil, displayCFrame, "Handle", Vector3.new(0.38, 0.44, 1.20), CFrame.identity, weapon.color, Enum.Material.Metal, true)
	buildGeometry(model, handle, weapon, displayCFrame, true)
	model.PrimaryPart = handle
	return model
end

return Builder
