--!nonstrict
-- Instalar como Script en ServerScriptService, solo en CIUDAD.
-- Herramientas, permisos, munición, raycast y efectos son controlados por servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Config = require(ReplicatedStorage:WaitForChild("WeaponConfig"))

local remotes = ReplicatedStorage:FindFirstChild(Config.REMOTE_FOLDER)
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = Config.REMOTE_FOLDER
	remotes.Parent = ReplicatedStorage
end

local request = remotes:FindFirstChild(Config.REMOTE_EVENT) :: RemoteEvent?
if not request then
	request = Instance.new("RemoteEvent")
	request.Name = Config.REMOTE_EVENT
	request.Parent = remotes
end

local feedback = remotes:FindFirstChild(Config.REMOTE_FEEDBACK) :: RemoteEvent?
if not feedback then
	feedback = Instance.new("RemoteEvent")
	feedback.Name = Config.REMOTE_FEEDBACK
	feedback.Parent = remotes
end

local rankNames = {
	["Cadete"] = 1, ["Policía"] = 2, ["Policia"] = 2,
	["Oficial"] = 3, ["Primer Oficial"] = 4, ["PrimerOficial"] = 4,
	["Detective"] = 5, ["Cabo"] = 6, ["Sargento"] = 7,
	["Teniente"] = 8, ["Capitán"] = 9, ["Capitan"] = 9,
	["Comisario"] = 10, ["Comandante"] = 11,
	["Jefe de Policía"] = 12, ["JefeDePolicia"] = 12,
}

local lastShot: {[Player]: number} = {}
local lastRequest: {[Player]: number} = {}
local taseTokens: {[Humanoid]: number} = {}

local function rankIndex(player: Player): number
	local value = player:GetAttribute("RankIndex")
	if typeof(value) == "number" then
		return math.clamp(math.floor(value), 1, 12)
	end
	local rank = player:GetAttribute("Rank")
	if typeof(rank) == "number" then
		return math.clamp(math.floor(rank), 1, 12)
	end
	if typeof(rank) == "string" then
		return rankNames[rank] or 1
	end
	local rankValue = player:FindFirstChild("RankIndex") or player:FindFirstChild("Rank")
	if rankValue and (rankValue:IsA("IntValue") or rankValue:IsA("NumberValue")) then
		return math.clamp(math.floor(rankValue.Value), 1, 12)
	end
	if rankValue and rankValue:IsA("StringValue") then
		return rankNames[rankValue.Value] or 1
	end
	return 1
end

local function unlocked(player: Player, weapon)
	return rankIndex(player) >= weapon.minimumRank
end

local function findWeaponTool(container: Instance?, weaponId: string): Tool?
	if not container then return nil end
	for _, item in container:GetChildren() do
		if item:IsA("Tool") and item:GetAttribute("WeaponId") == weaponId then
			return item
		end
	end
	return nil
end

local function addPart(tool: Tool, handle: BasePart, name: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = handle.CFrame * offset
	part.Parent = tool
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = part
	weld.Parent = handle
	return part
end

local function makeTool(weapon)
	local tool = Instance.new("Tool")
	tool.Name = weapon.name
	tool.ToolTip = weapon.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool:SetAttribute("WeaponId", weapon.id)
	tool:SetAttribute("AmmoInMagazine", weapon.magazineSize)
	tool:SetAttribute("AmmoReserve", weapon.reserveSize)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 0.45, 1.15)
	handle.Color = weapon.color
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool

	if weapon.mode == "Taser" then
		addPart(tool, handle, "TaserBody", Vector3.new(0.65, 0.5, 0.8), CFrame.new(0, 0.12, -0.05), weapon.color, Enum.Material.SmoothPlastic)
		addPart(tool, handle, "TaserProngs", Vector3.new(0.18, 0.2, 0.35), CFrame.new(0, 0.2, -0.55), Color3.fromRGB(40, 40, 40), Enum.Material.Metal)
	elseif weapon.id == "Shotgun" then
		addPart(tool, handle, "ShotgunReceiver", Vector3.new(0.32, 0.42, 0.8), CFrame.new(0, 0.18, -0.35), Color3.fromRGB(45, 47, 50), Enum.Material.Metal)
		addPart(tool, handle, "ShotgunBarrel", Vector3.new(0.16, 0.16, 1.65), CFrame.new(0, 0.3, -1.35), Color3.fromRGB(25, 27, 30), Enum.Material.Metal)
		addPart(tool, handle, "ShotgunPump", Vector3.new(0.28, 0.22, 0.55), CFrame.new(0, 0.1, -0.95), Color3.fromRGB(90, 60, 38), Enum.Material.Wood)
		addPart(tool, handle, "ShotgunStock", Vector3.new(0.3, 0.38, 0.9), CFrame.new(0, -0.08, 0.75), Color3.fromRGB(90, 60, 38), Enum.Material.Wood)
	elseif weapon.id == "SMG" then
		addPart(tool, handle, "SMGReceiver", Vector3.new(0.34, 0.4, 0.85), CFrame.new(0, 0.17, -0.3), Color3.fromRGB(45, 47, 50), Enum.Material.Metal)
		addPart(tool, handle, "SMGBarrel", Vector3.new(0.14, 0.14, 0.65), CFrame.new(0, 0.22, -1), Color3.fromRGB(25, 27, 30), Enum.Material.Metal)
		addPart(tool, handle, "SMGMagazine", Vector3.new(0.22, 0.45, 0.28), CFrame.new(0, -0.3, -0.15), Color3.fromRGB(30, 32, 35), Enum.Material.Metal)
		addPart(tool, handle, "SMGStock", Vector3.new(0.25, 0.3, 0.65), CFrame.new(0, 0.12, 0.65), Color3.fromRGB(35, 38, 42), Enum.Material.Metal)
	elseif weapon.id == "Rifle" or weapon.id == "Sniper" then
		local sniper = weapon.id == "Sniper"
		addPart(tool, handle, "RifleReceiver", Vector3.new(0.38, 0.42, 0.8), CFrame.new(0, 0.16, -0.25), Color3.fromRGB(45, 47, 50), Enum.Material.Metal)
		addPart(tool, handle, "RifleBarrel", Vector3.new(0.14, 0.14, sniper and 2.3 or 1.5), CFrame.new(0, 0.24, sniper and -1.55 or -1.15), Color3.fromRGB(25, 27, 30), Enum.Material.Metal)
		addPart(tool, handle, "RifleMagazine", Vector3.new(0.24, 0.5, 0.32), CFrame.new(0, -0.3, -0.05), Color3.fromRGB(30, 32, 35), Enum.Material.Metal)
		addPart(tool, handle, "RifleStock", Vector3.new(0.28, 0.32, 0.85), CFrame.new(0, 0.05, 0.72), Color3.fromRGB(35, 38, 42), Enum.Material.Metal)
		if sniper then
			addPart(tool, handle, "Scope", Vector3.new(0.2, 0.22, 0.8), CFrame.new(0, 0.48, -0.35), Color3.fromRGB(20, 22, 25), Enum.Material.Metal)
		end
	else
		addPart(tool, handle, "PistolSlide", Vector3.new(0.28, 0.25, 0.8), CFrame.new(0, 0.28, -0.45), Color3.fromRGB(80, 83, 90), Enum.Material.Metal)
		addPart(tool, handle, "PistolGrip", Vector3.new(0.3, 0.55, 0.38), CFrame.new(0, -0.35, 0.22), Color3.fromRGB(25, 26, 29), Enum.Material.SmoothPlastic)
		addPart(tool, handle, "PistolBarrel", Vector3.new(0.14, 0.14, 0.42), CFrame.new(0, 0.2, -0.95), Color3.fromRGB(22, 23, 26), Enum.Material.Metal)
	end
	return tool
end

local function grantWeapons(player: Player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	local character = player.Character
	for _, weapon in Config.Weapons do
		local existing = findWeaponTool(backpack, weapon.id) or findWeaponTool(character, weapon.id)
		if unlocked(player, weapon) then
			if not existing then makeTool(weapon).Parent = backpack end
		elseif existing then
			existing:Destroy()
		end
	end
end

local function isNoWeaponZone(character: Model, position: Vector3): boolean
	if Workspace:GetAttribute("WeaponsDisabled") == true or character:GetAttribute("WeaponsDisabled") == true then
		return true
	end
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = { character }
	for _, part in Workspace:GetPartBoundsInBox(CFrame.new(position), Vector3.new(2, 3, 2), overlap) do
		if part:GetAttribute("NoWeapons") == true or CollectionService:HasTag(part, Config.NO_WEAPON_ZONE_TAG) then
			return true
		end
	end
	return false
end

local function protectedTarget(model: Model): boolean
	local current: Instance? = model
	while current and current ~= Workspace do
		if current:GetAttribute("NoWeaponDamage") == true or current:GetAttribute("NonCombatant") == true then
			return true
		end
		current = current.Parent
	end
	return false
end

local function applyTase(humanoid: Humanoid, duration: number)
	if humanoid.Health <= 0 then return end
	local token = (taseTokens[humanoid] or 0) + 1
	taseTokens[humanoid] = token
	if humanoid:GetAttribute("WeaponTased") ~= true then
		humanoid:SetAttribute("WeaponTaseOldWalkSpeed", humanoid.WalkSpeed)
		humanoid:SetAttribute("WeaponTaseOldJumpPower", humanoid.JumpPower)
		humanoid:SetAttribute("WeaponTaseOldJumpHeight", humanoid.JumpHeight)
		humanoid:SetAttribute("WeaponTaseOldAutoRotate", humanoid.AutoRotate)
	end
	humanoid:SetAttribute("WeaponTased", true)
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
	task.delay(duration, function()
		if taseTokens[humanoid] ~= token then return end
		taseTokens[humanoid] = nil
		if not humanoid.Parent then return end
		local oldWalkSpeed = humanoid:GetAttribute("WeaponTaseOldWalkSpeed")
		local oldJumpPower = humanoid:GetAttribute("WeaponTaseOldJumpPower")
		local oldJumpHeight = humanoid:GetAttribute("WeaponTaseOldJumpHeight")
		humanoid.WalkSpeed = typeof(oldWalkSpeed) == "number" and oldWalkSpeed or 16
		humanoid.JumpPower = typeof(oldJumpPower) == "number" and oldJumpPower or 50
		humanoid.JumpHeight = typeof(oldJumpHeight) == "number" and oldJumpHeight or 7.2
		humanoid.AutoRotate = humanoid:GetAttribute("WeaponTaseOldAutoRotate") ~= false
		for _, attribute in { "WeaponTased", "WeaponTaseOldWalkSpeed", "WeaponTaseOldJumpPower", "WeaponTaseOldJumpHeight", "WeaponTaseOldAutoRotate" } do
			humanoid:SetAttribute(attribute, nil)
		end
	end)
end

local function equippedWeapon(player: Player)
	local character = player.Character
	if not character then return nil end
	local tool = character:FindFirstChildOfClass("Tool")
	if not tool then return nil end
	local id = tool:GetAttribute("WeaponId")
	local weapon = typeof(id) == "string" and Config.Weapons[id] or nil
	if not weapon or not unlocked(player, weapon) then return nil end
	return tool, weapon, character
end

local function reload(player: Player, tool: Tool, weapon)
	if tool:GetAttribute("Reloading") == true then return end
	local magazine = tonumber(tool:GetAttribute("AmmoInMagazine")) or 0
	local reserve = tonumber(tool:GetAttribute("AmmoReserve")) or 0
	if magazine >= weapon.magazineSize or reserve <= 0 then return end
	tool:SetAttribute("Reloading", true)
	if weapon.reloadStyle == "Shell" then
		task.spawn(function()
			while tool.Parent and player.Parent and tool:GetAttribute("AmmoInMagazine") < weapon.magazineSize and tool:GetAttribute("AmmoReserve") > 0 do
				task.wait(weapon.reloadTime)
				local current = equippedWeapon(player)
				if current ~= tool then break end
				local currentMagazine = tonumber(tool:GetAttribute("AmmoInMagazine")) or 0
				local currentReserve = tonumber(tool:GetAttribute("AmmoReserve")) or 0
				if currentMagazine >= weapon.magazineSize or currentReserve <= 0 then break end
				tool:SetAttribute("AmmoInMagazine", currentMagazine + 1)
				tool:SetAttribute("AmmoReserve", currentReserve - 1)
			end
			if tool.Parent then tool:SetAttribute("Reloading", false) end
			if player.Parent then feedback:FireClient(player, "Reloaded") end
		end)
		return
	end
	task.delay(weapon.reloadTime, function()
		if not tool.Parent or not player.Parent then return end
		local current = equippedWeapon(player)
		if current ~= tool then
			tool:SetAttribute("Reloading", false)
			return
		end
		local currentMagazine = tonumber(tool:GetAttribute("AmmoInMagazine")) or 0
		local currentReserve = tonumber(tool:GetAttribute("AmmoReserve")) or 0
		local needed = math.max(0, weapon.magazineSize - currentMagazine)
		local loaded = math.min(needed, currentReserve)
		tool:SetAttribute("AmmoInMagazine", currentMagazine + loaded)
		tool:SetAttribute("AmmoReserve", currentReserve - loaded)
		tool:SetAttribute("Reloading", false)
		feedback:FireClient(player, "Reloaded")
	end)
end

local function hitTarget(player: Player, weapon, hitResult: RaycastResult): boolean
	local target = hitResult.Instance:FindFirstAncestorOfClass("Model")
	local humanoid = target and target:FindFirstChildOfClass("Humanoid")
	local ancestor = hitResult.Instance.Parent
	while not humanoid and ancestor and ancestor ~= Workspace do
		if ancestor:IsA("Model") then
			local candidate = ancestor:FindFirstChildOfClass("Humanoid")
			if candidate then target, humanoid = ancestor, candidate break end
		end
		ancestor = ancestor.Parent
	end
	if not (target and humanoid and humanoid.Health > 0) or protectedTarget(target) then return false end
	local targetPlayer = Players:GetPlayerFromCharacter(target)
	if targetPlayer == player then return false end
	if not Config.FRIENDLY_FIRE and targetPlayer and player.Team ~= nil and targetPlayer.Team == player.Team then return false end
	if isNoWeaponZone(target, target:GetPivot().Position) then return false end
	if weapon.mode == "Taser" then
		applyTase(humanoid, weapon.stunDuration)
	else
		local amount = weapon.damage
		if hitResult.Instance.Name == "Head" then amount = weapon.headDamage end
		humanoid:TakeDamage(amount)
	end
	return true
end

local function fire(player: Player, aimPosition: Vector3)
	local tool, weapon, character = equippedWeapon(player)
	if not (tool and weapon and character) then return end
	local now = os.clock()
	if now - (lastRequest[player] or 0) < 0.08 then return end
	lastRequest[player] = now
	if tool:GetAttribute("Reloading") == true then return end
	if isNoWeaponZone(character, character:GetPivot().Position) then
		feedback:FireClient(player, "Blocked")
		return
	end
	if now - (lastShot[player] or 0) < weapon.cooldown then return end
	local ammo = tonumber(tool:GetAttribute("AmmoInMagazine")) or 0
	if ammo <= 0 then
		feedback:FireClient(player, "Empty")
		return
	end
	if typeof(aimPosition) ~= "Vector3" or not (aimPosition.X == aimPosition.X and aimPosition.Y == aimPosition.Y and aimPosition.Z == aimPosition.Z) then return end

	local head = character:FindFirstChild("Head") :: BasePart?
	if not head then return end
	local offset = aimPosition - head.Position
	if offset.Magnitude < 1 or offset.Magnitude > 10000 then return end
	local direction = offset.Unit

	lastShot[player] = now
	tool:SetAttribute("AmmoInMagazine", ammo - 1)
	local origin = head.Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.IgnoreWater = true
	local pelletCount = weapon.pellets or 1
	local spread = math.rad(weapon.spreadDegrees or 0)
	local anyHit = false
	for _ = 1, pelletCount do
		local shotDirection = direction
		if spread > 0 then
			local right = direction:Cross(Vector3.yAxis)
			if right.Magnitude < 0.001 then right = direction:Cross(Vector3.xAxis) end
			right = right.Unit
			local up = right:Cross(direction).Unit
			local jitterX = (math.random() * 2 - 1) * math.tan(spread)
			local jitterY = (math.random() * 2 - 1) * math.tan(spread)
			shotDirection = (direction + right * jitterX + up * jitterY).Unit
		end
		local result = Workspace:Raycast(origin, shotDirection * weapon.range, params)
		local endpoint = result and result.Position or (origin + shotDirection * weapon.range)
		feedback:FireAllClients("Shot", player.UserId, origin, endpoint)
		if result and hitTarget(player, weapon, result) then anyHit = true end
	end
	if anyHit then feedback:FireClient(player, "Hit", weapon.mode) end
end

request.OnServerEvent:Connect(function(player: Player, action: unknown, aimPosition: unknown)
	if typeof(action) ~= "string" then return end
	local tool, weapon = equippedWeapon(player)
	if not tool or not weapon then return end
	if action == "Reload" then
		reload(player, tool, weapon)
	elseif action == "Fire" and typeof(aimPosition) == "Vector3" then
		fire(player, aimPosition)
	end
end)

local function bindPlayer(player: Player)
	local function setupCharacter()
		task.defer(function()
			local backpack = player:WaitForChild("Backpack", 10)
			if backpack then grantWeapons(player) end
		end)
	end
	player.CharacterAdded:Connect(setupCharacter)
	player:GetAttributeChangedSignal("RankIndex"):Connect(function() grantWeapons(player) end)
	player:GetAttributeChangedSignal("Rank"):Connect(function() grantWeapons(player) end)
	if player.Character then setupCharacter() end
end

for _, player in Players:GetPlayers() do bindPlayer(player) end
Players.PlayerAdded:Connect(bindPlayer)
Players.PlayerRemoving:Connect(function(player)
	lastShot[player] = nil
	lastRequest[player] = nil
end)

