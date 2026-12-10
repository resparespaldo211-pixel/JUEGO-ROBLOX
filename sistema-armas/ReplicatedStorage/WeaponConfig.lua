--!strict
-- Instalar como ModuleScript en ReplicatedStorage (solo en CIUDAD).
-- La autorización siempre se vuelve a comprobar en el servidor.

local WeaponConfig = {}

WeaponConfig.REMOTE_FOLDER = "WeaponRemotes"
WeaponConfig.REMOTE_EVENT = "WeaponRequest"
WeaponConfig.REMOTE_FEEDBACK = "WeaponFeedback"
WeaponConfig.NO_WEAPON_ZONE_TAG = "NoWeaponZone"
WeaponConfig.FRIENDLY_FIRE = false

WeaponConfig.Weapons = {
	Taser = {
		id = "Taser",
		name = "Táser",
		minimumRank = 2, -- Policía
		mode = "Taser",
		range = 70,
		cooldown = 1.5,
		magazineSize = 1,
		reserveSize = 8,
		reloadTime = 1.25,
		stunDuration = 3,
		color = Color3.fromRGB(245, 196, 44),
	},
	Pistol = {
		id = "Pistol",
		name = "Pistola reglamentaria",
		minimumRank = 3, -- Oficial
		mode = "Firearm",
		range = 250,
		cooldown = 0.24,
		magazineSize = 12,
		reserveSize = 48,
		reloadTime = 1.8,
		damage = 25,
		headDamage = 40,
		color = Color3.fromRGB(45, 48, 55),
	},
}

return WeaponConfig

