-- PremiumShowcase.server.lua
-- Script de ServerScriptService instalado SOLO en VESTIBULO.
-- Coloca Workspace.PremiumWeaponShowcaseAnchor junto a la armeria, orientado al pasillo.
-- El ancla es invisible y define el centro y frente de la fila de tres pedestales.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PremiumWeapons = require(ReplicatedStorage:WaitForChild("PremiumWeaponConfig"))
local Builder = require(ReplicatedStorage:WaitForChild("PremiumWeaponBuilder"))
local remotes = ReplicatedStorage:WaitForChild("PremiumWeaponRemotes")
local serverPromptRequest = remotes:WaitForChild("ServerRequestPrompt")

local anchor = Workspace:WaitForChild("PremiumWeaponShowcaseAnchor", 30)
if not (anchor and anchor:IsA("BasePart")) then
	warn("PremiumShowcase: falta Workspace.PremiumWeaponShowcaseAnchor junto a la armeria del lobby")
	return
end

local oldFolder = Workspace:FindFirstChild("PremiumWeaponShowcases")
if oldFolder then oldFolder:Destroy() end

local folder = Instance.new("Folder")
folder.Name = "PremiumWeaponShowcases"
folder.Parent = Workspace

local weaponIds = { "PrismPistol", "AuroraRifle", "EclipseMarksman" }
local spacing = 7.1

for index, weaponId in ipairs(weaponIds) do
	local weapon = PremiumWeapons[weaponId]
	if weapon then
		local xOffset = (index - (#weaponIds + 1) / 2) * spacing
		local standCFrame = anchor.CFrame * CFrame.new(xOffset, 0, 0)
		local _, prompt = Builder.BuildDisplayStand(weapon, folder, standCFrame)
		prompt.Triggered:Connect(function(player)
			serverPromptRequest:Fire(player, weaponId)
		end)
	end
end

anchor.Transparency = 1
anchor.CanCollide = false
anchor.CanTouch = false
anchor.CanQuery = false
