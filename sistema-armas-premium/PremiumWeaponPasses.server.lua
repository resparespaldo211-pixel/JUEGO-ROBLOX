-- PremiumWeaponPasses.server.lua
-- Script de ServerScriptService. La propiedad de cada arma se verifica en Roblox,
-- no se confia en atributos escritos por el cliente y no se usa ProcessReceipt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

local PremiumWeapons = require(ReplicatedStorage:WaitForChild("PremiumWeaponConfig"))

local remoteFolder = ReplicatedStorage:FindFirstChild("PremiumWeaponRemotes")
if not remoteFolder then
	remoteFolder = Instance.new("Folder")
	remoteFolder.Name = "PremiumWeaponRemotes"
	remoteFolder.Parent = ReplicatedStorage
end

local function getRemote(name)
	local remote = remoteFolder:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remoteFolder
	end
	return remote
end

local requestPurchase = getRemote("RequestPurchase")
local promptClient = getRemote("PromptClient")
local noticeClient = getRemote("NoticeClient")
local serverPromptRequest = remoteFolder:FindFirstChild("ServerRequestPrompt")
if not serverPromptRequest then
	serverPromptRequest = Instance.new("BindableEvent")
	serverPromptRequest.Name = "ServerRequestPrompt"
	serverPromptRequest.Parent = remoteFolder
end

local ownedByPlayer = {}
local lastRequestAt = {}

local function publishOwned(player)
	local ids = {}
	for id, owned in pairs(ownedByPlayer[player] or {}) do
		if owned == true then table.insert(ids, id) end
	end
	table.sort(ids)
	player:SetAttribute("PremiumOwnedWeaponIds", HttpService:JSONEncode(ids))
end

local function ownsPass(player, weapon)
	local passId = tonumber(weapon.gamePassId) or 0
	if passId <= 0 then return false end
	local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
	return ok and owns == true
end

local function refreshPlayer(player)
	local owned = {}
	for id, weapon in pairs(PremiumWeapons) do
		if ownsPass(player, weapon) then owned[id] = true end
	end
	ownedByPlayer[player] = owned
	publishOwned(player)
end

local function findWeaponByPass(passId)
	for id, weapon in pairs(PremiumWeapons) do
		if tonumber(weapon.gamePassId) == passId and passId > 0 then
			return id, weapon
		end
	end
	return nil, nil
end

local function requestPassPrompt(player, weaponId)
	if not player or not player:IsA("Player") or typeof(weaponId) ~= "string" then return end
	local now = os.clock()
	if now - (lastRequestAt[player] or 0) < 0.75 then return end
	lastRequestAt[player] = now

	local weapon = PremiumWeapons[weaponId]
	if not weapon then return end
	local passId = tonumber(weapon.gamePassId) or 0
	if passId <= 0 then
		noticeClient:FireClient(player, "El pase de " .. weapon.name .. " aún no está configurado.")
		return
	end
	if (ownedByPlayer[player] or {})[weaponId] then
		noticeClient:FireClient(player, "Ya tienes " .. weapon.name .. ". Equípala en la armería de CIUDAD.")
		return
	end
	promptClient:FireClient(player, weaponId, passId)
end

requestPurchase.OnServerEvent:Connect(requestPassPrompt)
serverPromptRequest.Event:Connect(requestPassPrompt)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, purchasedPassId, wasPurchased)
	if not wasPurchased or not player or not player.Parent then return end
	local weaponId, weapon = findWeaponByPass(purchasedPassId)
	if not weapon then return end

	-- Roblox actualiza la cache de propiedad cuando termina el prompt.
	local owned = ownsPass(player, weapon)
	if not owned then
		noticeClient:FireClient(player, "No se pudo confirmar la compra de " .. weapon.name .. ".")
		return
	end

	ownedByPlayer[player] = ownedByPlayer[player] or {}
	ownedByPlayer[player][weaponId] = true
	publishOwned(player)
	noticeClient:FireClient(player, "Compra confirmada: " .. weapon.name .. ". Equípala en la armería de CIUDAD.")
end)

local function bindPlayer(player)
	task.spawn(refreshPlayer, player)
end

Players.PlayerAdded:Connect(bindPlayer)
for _, player in ipairs(Players:GetPlayers()) do bindPlayer(player) end
Players.PlayerRemoving:Connect(function(player)
	ownedByPlayer[player] = nil
	lastRequestAt[player] = nil
end)
