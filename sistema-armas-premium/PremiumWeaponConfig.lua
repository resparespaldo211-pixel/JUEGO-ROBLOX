-- PremiumWeaponConfig.lua
-- Perfiles de tres armas premium de compra permanente mediante Game Pass.
-- El ID 0 es un marcador: reemplazarlo por el ID real de cada pase creado
-- para esta experiencia antes de activar compras.
-- Daño de referencia de las armas actuales: rifle de precision 65 torso / 95 cabeza.
-- Estas estadisticas son una propuesta inicial escalonada y requieren balanceo
-- contra la salud real de jugadores y NPC en CIUDAD antes de activarse.

local PremiumWeapons = {
	PrismPistol = {
		id = "PrismPistol",
		name = "Prisma Víbora",
		description = "Pistola premium compacta, brillante y de gran impacto.",
		premium = true,
		gamePassId = 0,
		mode = "Firearm",
		geometry = "PrismPistol",
		range = 210,
		cooldown = 0.42,
		magazineSize = 10,
		reserveSize = 60,
		reloadTime = 1.65,
		spreadDegrees = 0.65,
		damage = 70,
		headDamage = 100,
		color = Color3.fromRGB(28, 230, 219),
		accentColor = Color3.fromRGB(242, 48, 196),
		glowColor = Color3.fromRGB(115, 58, 255),
		tracerColor = Color3.fromRGB(60, 255, 224),
		recoilDegrees = 3.5,
	},
	AuroraRifle = {
		id = "AuroraRifle",
		name = "Aurora Vértice",
		description = "Rifle automático premium con daño elevado y acabado cian-magenta.",
		premium = true,
		gamePassId = 0,
		mode = "Firearm",
		geometry = "AuroraRifle",
		automatic = true,
		range = 285,
		cooldown = 0.18,
		magazineSize = 24,
		reserveSize = 96,
		reloadTime = 2.15,
		spreadDegrees = 0.9,
		damage = 78,
		headDamage = 112,
		color = Color3.fromRGB(22, 38, 72),
		accentColor = Color3.fromRGB(39, 224, 255),
		glowColor = Color3.fromRGB(242, 48, 196),
		tracerColor = Color3.fromRGB(60, 220, 255),
		recoilDegrees = 2.4,
	},
	EclipseMarksman = {
		id = "EclipseMarksman",
		name = "Eclipse Solar",
		description = "Rifle de precisión premium de impacto extremo y detalles dorados.",
		premium = true,
		gamePassId = 0,
		mode = "Firearm",
		geometry = "EclipseMarksman",
		range = 500,
		cooldown = 1.15,
		magazineSize = 6,
		reserveSize = 30,
		reloadTime = 2.55,
		spreadDegrees = 0.08,
		damage = 90,
		headDamage = 130,
		color = Color3.fromRGB(31, 26, 48),
		accentColor = Color3.fromRGB(255, 190, 43),
		glowColor = Color3.fromRGB(255, 91, 42),
		tracerColor = Color3.fromRGB(255, 186, 55),
		recoilDegrees = 6,
	},
}

return PremiumWeapons
