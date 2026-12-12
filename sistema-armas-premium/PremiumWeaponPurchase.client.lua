-- PremiumWeaponPurchase.client.lua
-- LocalScript de StarterPlayerScripts.
-- La UI de la armeria llama RequestPurchase:FireServer(weaponId); el servidor
-- valida el arma/pase y solo entonces devuelve la orden de mostrar el prompt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("PremiumWeaponRemotes")
local promptClient = remotes:WaitForChild("PromptClient")
local noticeClient = remotes:WaitForChild("NoticeClient")

promptClient.OnClientEvent:Connect(function(weaponId, passId)
	if typeof(weaponId) ~= "string" or typeof(passId) ~= "number" or passId <= 0 then return end
	local ok, err = pcall(function()
		MarketplaceService:PromptGamePassPurchase(player, passId)
	end)
	if not ok then
		warn("No se pudo abrir la compra del pase de arma:", err)
	end
end)

noticeClient.OnClientEvent:Connect(function(message)
	if typeof(message) == "string" then
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "Armería premium",
				Text = message,
				Duration = 4,
			})
		end)
	end
end)
