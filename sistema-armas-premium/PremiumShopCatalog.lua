-- PremiumShopCatalog.lua
-- ModuleScript para ReplicatedStorage.
-- El menu Tienda puede combinar estas entradas con sus categorias existentes.
-- Cada boton debe enviar itemId a PremiumWeaponRemotes.RequestPurchase:FireServer(itemId).
-- El precio real se consulta desde Roblox con el Game Pass configurado, no se inventa aqui.

local PremiumWeapons = require(script.Parent:WaitForChild("PremiumWeaponConfig"))

local ids = { "PrismPistol", "AuroraRifle", "EclipseMarksman" }
local Catalog = {
	categoryId = "PremiumWeapons",
	categoryName = "ARMAS PREMIUM",
}

function Catalog.GetEntries()
	local entries = {}
	for _, id in ipairs(ids) do
		local weapon = PremiumWeapons[id]
		table.insert(entries, {
			id = id,
			name = weapon.name,
			description = weapon.description,
			damage = weapon.damage,
			headDamage = weapon.headDamage,
			robux = true,
			gamePassId = weapon.gamePassId,
			color = weapon.color,
			accentColor = weapon.accentColor,
			glowColor = weapon.glowColor,
			buttonText = weapon.gamePassId > 0 and "COMPRAR CON ROBUX" or "PASE PENDIENTE",
			purchaseRemote = "PremiumWeaponRemotes.RequestPurchase",
		})
	end
	return entries
end

return Catalog
