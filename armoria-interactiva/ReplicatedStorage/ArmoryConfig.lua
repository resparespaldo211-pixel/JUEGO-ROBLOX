--!nonstrict
-- Ajustes compartidos de la armería. El modo se configura como atributo del ancla
-- Workspace.ArmoryAnchor: "Purchase" en VESTÍBULO y "Equip" en CIUDAD.

return {
	ANCHOR_NAME = "ArmoryAnchor",
	DATASTORE_NAME = "WeaponOwnership_v1",
	MONEY_NAMES = { "CleanMoney", "DineroLimpio", "Dinero Limpio" },
	MODE_PURCHASE = "Purchase",
	MODE_EQUIP = "Equip",
	PROMPT_DISTANCE = 12,
	PROMPT_HOLD_DURATION = 0.25,
}

