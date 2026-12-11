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
	Shotgun = {
		id = "Shotgun",
		name = "Escopeta reglamentaria",
		minimumRank = 4, -- Primer Oficial
		mode = "Shotgun",
		range = 85,
		cooldown = 0.9,
		magazineSize = 6,
		reserveSize = 30,
		reloadTime = 0.65,
		reloadStyle = "Shell",
		pellets = 7,
		spreadDegrees = 5,
		damage = 9,
		headDamage = 12,
		color = Color3.fromRGB(55, 58, 61),
	},
	SMG = {
		id = "SMG",
		name = "Subfusil",
		minimumRank = 6, -- Cabo
		mode = "Firearm",
		automatic = true,
		range = 160,
		cooldown = 0.105,
		magazineSize = 24,
		reserveSize = 96,
		reloadTime = 2,
		spreadDegrees = 2.5,
		damage = 10,
		headDamage = 13,
		color = Color3.fromRGB(40, 43, 48),
	},
	Rifle = {
		id = "Rifle",
		name = "Rifle de patrulla",
		minimumRank = 8, -- Teniente
		mode = "Firearm",
		automatic = true,
		range = 300,
		cooldown = 0.15,
		magazineSize = 30,
		reserveSize = 120,
		reloadTime = 2.2,
		spreadDegrees = 0.8,
		damage = 21,
		headDamage = 28,
		color = Color3.fromRGB(49, 52, 56),
	},
	Sniper = {
		id = "Sniper",
		name = "Rifle de precisión",
		minimumRank = 9, -- Capitán
		mode = "Firearm",
		range = 500,
		cooldown = 1,
		magazineSize = 5,
		reserveSize = 25,
		reloadTime = 2.5,
		spreadDegrees = 0.1,
		damage = 65,
		headDamage = 95,
		color = Color3.fromRGB(47, 50, 55),
	},
}

return WeaponConfig

