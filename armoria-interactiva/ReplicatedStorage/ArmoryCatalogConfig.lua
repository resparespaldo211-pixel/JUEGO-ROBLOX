--!nonstrict
-- Catálogo independiente de la armería. Los precios son iniciales y ajustables.

return {
	Order = { "Taser", "Pistol", "Shotgun", "SMG", "Rifle", "Sniper" },
	Weapons = {
		Taser = { id = "Taser", name = "Táser", cashPrice = 500 },
		Pistol = { id = "Pistol", name = "Pistola reglamentaria", cashPrice = 900 },
		Shotgun = { id = "Shotgun", name = "Escopeta reglamentaria", cashPrice = 1800 },
		SMG = { id = "SMG", name = "Subfusil", cashPrice = 2600 },
		Rifle = { id = "Rifle", name = "Rifle de patrulla", cashPrice = 4000 },
		Sniper = { id = "Sniper", name = "Rifle de precisión", cashPrice = 5500 },
	},
}

