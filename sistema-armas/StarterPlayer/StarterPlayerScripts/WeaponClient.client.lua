--!nonstrict
-- Instalar como LocalScript en StarterPlayerScripts, solo en CIUDAD.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("WeaponConfig"))
local remotes = ReplicatedStorage:WaitForChild(Config.REMOTE_FOLDER)
local request = remotes:WaitForChild(Config.REMOTE_EVENT) :: RemoteEvent
local feedback = remotes:WaitForChild(Config.REMOTE_FEEDBACK) :: RemoteEvent

local screen: ScreenGui? = nil
local ammoLabel: TextLabel? = nil
local reloadButton: TextButton? = nil
local activeTool: Tool? = nil
local connections = {}
local boundTools = setmetatable({}, { __mode = "k" })
local lastLocalShot = 0
local isFiring = false

local function disconnectTool()
	isFiring = false
	for _, connection in connections do connection:Disconnect() end
	table.clear(connections)
	activeTool = nil
	if screen then screen.Enabled = false end
end

local function makeInterface()
	if screen then return end
	local gui = Instance.new("ScreenGui")
	gui.Name = "WeaponHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Enabled = false

	local panel = Instance.new("Frame")
	panel.Name = "AmmoPanel"
	panel.AnchorPoint = Vector2.new(1, 1)
	panel.Position = UDim2.new(1, -24, 1, -100)
	panel.Size = UDim2.fromOffset(210, 76)
	panel.BackgroundColor3 = Color3.fromRGB(18, 22, 31)
	panel.BackgroundTransparency = 0.12
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 130, 205)
	stroke.Transparency = 0.25
	stroke.Parent = panel

	local label = Instance.new("TextLabel")
	label.Name = "Ammo"
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(14, 8)
	label.Size = UDim2.new(1, -110, 1, -16)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 17
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextWrapped = true
	label.Parent = panel

	local button = Instance.new("TextButton")
	button.Name = "Reload"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -10, 0.5, 0)
	button.Size = UDim2.fromOffset(82, 44)
	button.BackgroundColor3 = Color3.fromRGB(40, 105, 190)
	button.Text = "RECARGAR"
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 12
	button.Font = Enum.Font.GothamBold
	button.Parent = panel
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
	button.Activated:Connect(function()
		if activeTool then request:FireServer("Reload") end
	end)

	gui.Parent = player:WaitForChild("PlayerGui")
	screen, ammoLabel, reloadButton = gui, label, button
end

local function updateAmmo()
	if not (activeTool and ammoLabel) then return end
	local weaponId = activeTool:GetAttribute("WeaponId")
	local weapon = typeof(weaponId) == "string" and Config.Weapons[weaponId] or nil
	if not weapon then return end
	local magazine = tonumber(activeTool:GetAttribute("AmmoInMagazine")) or 0
	local reserve = tonumber(activeTool:GetAttribute("AmmoReserve")) or 0
	local reloading = activeTool:GetAttribute("Reloading") == true
	ammoLabel.Text = reloading and (weapon.name .. "\nRECARGANDO…") or (weapon.name .. "\n" .. magazine .. " / " .. reserve)
	if reloadButton then reloadButton.Text = reloading and "…" or "RECARGAR" end
end

local function aimPoint(range: number): Vector3?
	local camera = Workspace.CurrentCamera
	if not camera then return nil end
	local ray
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		ray = camera:ViewportPointToRay(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	else
		local mouse = UserInputService:GetMouseLocation()
		ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	end
	return ray.Origin + ray.Direction * range
end

local function renderShot(origin: Vector3, endpoint: Vector3)
	local distance = (endpoint - origin).Magnitude
	if distance < 0.1 then return end
	local tracer = Instance.new("Part")
	tracer.Name = "WeaponTracer"
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.CanTouch = false
	tracer.CanQuery = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = Color3.fromRGB(255, 220, 110)
	tracer.Size = Vector3.new(0.035, 0.035, distance)
	tracer.CFrame = CFrame.lookAt(origin, endpoint) * CFrame.new(0, 0, -distance / 2)
	tracer.Parent = Workspace
	Debris:AddItem(tracer, 0.075)
end

local function bindTool(tool: Instance)
	if not tool:IsA("Tool") or not tool:GetAttribute("WeaponId") then return end
	if boundTools[tool] then return end
	boundTools[tool] = true
	tool.Equipped:Connect(function()
		disconnectTool()
		activeTool = tool
		makeInterface()
		if screen then screen.Enabled = true end
		updateAmmo()
		local function fireOnce()
			local now = os.clock()
			local weaponId = tool:GetAttribute("WeaponId")
			local weapon = typeof(weaponId) == "string" and Config.Weapons[weaponId] or nil
			if not weapon or now - lastLocalShot < weapon.cooldown then return weapon end
			local target = aimPoint(weapon.range)
			if target then
				lastLocalShot = now
				request:FireServer("Fire", target)
			end
			return weapon
		end
		table.insert(connections, tool.Activated:Connect(function()
			local weapon = fireOnce()
			if not (weapon and weapon.automatic) or isFiring then return end
			isFiring = true
			task.spawn(function()
				while isFiring and activeTool == tool do
					local currentWeapon = fireOnce()
					if not currentWeapon then break end
					task.wait(currentWeapon.cooldown)
				end
				isFiring = false
			end)
		end))
		table.insert(connections, tool.Deactivated:Connect(function() isFiring = false end))
		for _, attribute in { "AmmoInMagazine", "AmmoReserve", "Reloading" } do
			table.insert(connections, tool:GetAttributeChangedSignal(attribute):Connect(updateAmmo))
		end
	end)
	tool.Unequipped:Connect(disconnectTool)
end

local function bindContainer(container: Instance)
	for _, child in container:GetChildren() do bindTool(child) end
	container.ChildAdded:Connect(bindTool)
end

bindContainer(player:WaitForChild("Backpack"))
if player.Character then bindContainer(player.Character) end
player.CharacterAdded:Connect(function(character) bindContainer(character) end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not activeTool then return end
	if input.KeyCode == Enum.KeyCode.R then request:FireServer("Reload") end
end)

feedback.OnClientEvent:Connect(function(kind: string, a: any, b: any, c: any)
	if kind == "Shot" then
		local shooterId, origin, endpoint = a, b, c
		if typeof(origin) == "Vector3" and typeof(endpoint) == "Vector3" then renderShot(origin, endpoint) end
		if shooterId == player.UserId and ammoLabel then updateAmmo() end
	elseif kind == "Blocked" and ammoLabel then
		ammoLabel.Text = "No puedes usar armas aquí"
		task.delay(1.2, updateAmmo)
	elseif kind == "Empty" and ammoLabel then
		ammoLabel.Text = "Sin munición · pulsa R"
		task.delay(1.2, updateAmmo)
	elseif kind == "Hit" and ammoLabel then
		ammoLabel.Text = (a == "Taser") and "Objetivo inmovilizado" or "Impacto confirmado"
		task.delay(0.8, updateAmmo)
	end
end)

makeInterface()

