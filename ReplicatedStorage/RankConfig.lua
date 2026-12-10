--!nonstrict
-- RankConfig  (ModuleScript)
-- Ubicación: ReplicatedStorage > RankConfig
-- IMPORTANTE: IGUAL en el Lobby ("Policía corrupta") y en la Ciudad ("VESTÍBULO").
-- Si cambias algo aquí, cámbialo en los dos lugares.
--
-- v2: los rangos se COMPRAN con DINERO LIMPIO (en orden). JEFE DE POLICÍA se compra con Game Pass.
--     Aquí está todo configurable: precios, salarios, recompensas y el ID del Game Pass.

local RankConfig = {}

------------------------------------------------------------------
-- AJUSTES GENERALES
------------------------------------------------------------------
RankConfig.DATASTORE_NAME = "PoliciaCorrupto_Rangos_v2"  -- mismo en los dos lugares (todos empiezan de cero como CADETE)
RankConfig.GAMEPASS_ID = 0            -- <<< PON AQUÍ EL ID DEL GAME PASS DE "JEFE DE POLICÍA" (0 = sin configurar)
RankConfig.GAMEPASS_ID_COMISARIO = 0   -- <<< ID del Game Pass de COMISARIO (299 Robux). 0 = sin configurar (no se puede comprar)
RankConfig.GAMEPASS_ID_COMANDANTE = 0  -- <<< ID del Game Pass de COMANDANTE (599 Robux). 0 = sin configurar
-- (el de JEFE DE POLICÍA, 1999 Robux, es GAMEPASS_ID). Los precios reales se fijan en Creator Dashboard; robuxPrice solo es el texto que se muestra.
RankConfig.BOSS_SALARY = 4000         -- salario del JEFE DE POLICÍA cada 10 min (configurable)
RankConfig.SALARY_INTERVAL = 600      -- segundos entre salarios (10 minutos)
RankConfig.BASE_WALKSPEED = 16
RankConfig.BASE_HEALTH = 100
RankConfig.ENFORCE_TEAM_LIMITS = true
RankConfig.BASE_TEAM = 2

------------------------------------------------------------------
-- RECOMPENSAS (el servidor solo paga cuando la actividad se completa; una vez por 'clave' única)
------------------------------------------------------------------
RankConfig.CleanRewards = {            -- DINERO LIMPIO (policía)
	patrullaje = 3000,         -- patrullaje diario: igual para TODOS los rangos
	iniciacion = 25000,        -- recompensa ÚNICA de la iniciación de Cadete (OJO: POLICÍA cuesta 50000, esto solo no alcanza)
	servicio = 5000,
	investigacion = 4000,
	evidencias = 1000,
	detencion = 2000,
	multa = 500,
	mision_especial = 8000,
	operacion = 12000,
}
RankConfig.DirtyRewards = {            -- DINERO SUCIO (economía criminal, separado del policial)
	trabajo_sencillo = 2000,
	encargo = 4000,
	mision = 7000,
	contrato = 10000,
	operacion = 15000,
	gran_operacion = 25000,
}

-- Valores de los que parte todo jugador
RankConfig.DEFAULT_STATS = {
	healthBonus = 0,
	speedBonus = 0,
	taser = false,
	sidearm = false,
	civilianClothes = false,
	detectiveCivilCarSiren = false,
	policeEscort = 0,
	cooldownReduction = 0,
	missionTimeReduction = 0,
	damageReduction = 0,
	precisionBonus = 0,
	salaryBonus = 0,
	clueSpeed = 0,
	maxTeam = 2,
	manageAgents = 0,          -- agentes que puedes gestionar (Sargento 2, Capitán 4)
	inventoryExtra = 0,
	radioLevel = 0,
	equipmentTier = 1,
	authority = 0,
	policeVehicles = false,
	forensics = false,
	investigationVision = false,
	canInvestigate = false,    -- Libreta de detective
	supervise = false,         -- supervisar agentes asignados
	specialOps = false,
	admin = false,             -- privilegios administrativos
	militaryEscort = false,    -- escolta militar (solo JEFE DE POLICÍA)
	fullControl = false,
}

------------------------------------------------------------------
-- LOS 12 RANGOS (orden oficial)
--   Cadete > Policía > Oficial > Primer Oficial > Detective > Cabo > Sargento > Teniente > Capitán > Comisario > Comandante > Jefe de Policía
--   PREMIUM (Game Pass propio cada uno): Comisario (299 R$) se compra DIRECTO desde cualquier rango (directBuy = true, salta los normales);
--   Comandante (599 R$) exige tener Comisario; Jefe de Policía (1.999 R$) exige tener Comandante. Orden obligatorio entre los tres.
--   OJO: "Policía" es el rango (antes "Patrullero"). La categoría de NPC "Patrullero" NO es este rango.
--   price  = dinero LIMPIO necesario (nil + robux=true => Game Pass)
--   salary = dinero limpio cada SALARY_INTERVAL
------------------------------------------------------------------
RankConfig.Ranks = {
	{ id = "Cadete", title = "Cadete", name = "CADETE", price = 0, salary = 1500, glyph = "🔰", rim = Color3.fromRGB(120, 150, 190),
		perks = { { "🔰", "Rango inicial y uniforme de formación" } }, stats = {} },
	{ id = "Policia", title = "Policía", name = "POLICÍA", price = 50000, salary = 1800, glyph = "🛡️", rim = Color3.fromRGB(150, 175, 205),
		perks = { { "⚡", "Pequeño aumento de velocidad" }, { "❤️", "Pequeño aumento de resistencia" }, { "⚡", "Desbloquea el táser" }, { "🚓", "Acceso a vehículos policiales" } },
		stats = { healthBonus = 0.02, speedBonus = 0.01, taser = true, policeVehicles = true, radioLevel = 1 } },
	{ id = "Oficial", title = "Oficial", name = "OFICIAL", price = 75000, salary = 2200, glyph = "👮", rim = Color3.fromRGB(60, 140, 255),
		perks = { { "🔫", "Desbloquea la pistola normal" }, { "❤️", "Aumento pequeño de resistencia" }, { "🦺", "Uniforme de Oficial" } },
		stats = { healthBonus = 0.04, sidearm = true, policeVehicles = true, precisionBonus = 0.10, damageReduction = 0.10 } },
	{ id = "PrimerOficial", title = "Primer Oficial", name = "PRIMER OFICIAL", price = 87500, salary = 2400, glyph = "🔷", rim = Color3.fromRGB(60, 170, 230),
		perks = { { "⚡", "Pequeño aumento de velocidad" }, { "❤️", "Aumento pequeño de resistencia" } },
		stats = { healthBonus = 0.06, speedBonus = 0.02 } },
	{ id = "Detective", title = "Detective", name = "DETECTIVE", price = 100000, salary = 2600, glyph = "🕵️", rim = Color3.fromRGB(60, 200, 200),
		perks = { { "👔", "Vestuario civil; no tiene uniforme policial propio" }, { "🚘", "Vehículo civil/de incógnito equipado con sirena" }, { "📓", "Libreta de detective e investigaciones" }, { "🔍", "Investigación y análisis forense" } },
		stats = { healthBonus = 0.08, clueSpeed = 0.30, forensics = true, investigationVision = true, canInvestigate = true, civilianClothes = true, detectiveCivilCarSiren = true } },
	{ id = "Cabo", title = "Cabo", name = "CABO", price = 112500, salary = 2800, glyph = "🔶", rim = Color3.fromRGB(130, 205, 210),
		perks = { { "⚡", "Pequeño aumento de velocidad" }, { "❤️", "Aumento pequeño de resistencia" }, { "👥", "Coordina pequeños grupos" } },
		stats = { healthBonus = 0.10, speedBonus = 0.03, authority = 1 } },
	{ id = "Sargento", title = "Sargento", name = "SARGENTO", price = 125000, salary = 3000, glyph = "🎖️", rim = Color3.fromRGB(200, 205, 215),
		perks = { { "❤️", "Aumento pequeño de resistencia" }, { "👥", "Gestiona hasta 2 agentes" }, { "📋", "Supervisa agentes asignados" } },
		stats = { healthBonus = 0.12, manageAgents = 2, supervise = true } },
	{ id = "Teniente", title = "Teniente", name = "TENIENTE", price = 150000, salary = 3500, glyph = "⭐", rim = Color3.fromRGB(230, 190, 70),
		perks = { { "⚡", "Pequeño aumento de velocidad" }, { "❤️", "Aumento pequeño de resistencia" }, { "🏛️", "Mayor autoridad y coordinación" } },
		stats = { healthBonus = 0.14, speedBonus = 0.04, radioLevel = 2, authority = 2, missionTimeReduction = 0.20 } },
	{ id = "Capitan", title = "Capitán", name = "CAPITÁN", price = 200000, salary = 4000, glyph = "🌟", rim = Color3.fromRGB(255, 205, 60),
		perks = { { "❤️", "Aumento pequeño de resistencia" }, { "👮", "Dos policías asignados como escoltas" }, { "👥", "Gestiona hasta 4 agentes" }, { "⚙️", "Equipamiento de mando" } },
		stats = { healthBonus = 0.16, policeEscort = 2, manageAgents = 4, supervise = true, equipmentTier = 2 } },
	{ id = "Comisario", title = "Comisario", name = "COMISARIO", robux = true, robuxPrice = 299, directBuy = true, passKey = "GAMEPASS_ID_COMISARIO", salary = 4000, glyph = "🏅", rim = Color3.fromRGB(255, 215, 90),
		perks = { { "⚡", "Aumento de velocidad superior al normal" }, { "❤️", "Aumento de resistencia superior al normal" }, { "👮", "Dos policías asignados como escoltas" }, { "🗂️", "Privilegios administrativos y operaciones especiales" } },
		stats = { healthBonus = 0.20, speedBonus = 0.06, policeEscort = 2, admin = true, specialOps = true, authority = 3 } },
	{ id = "Comandante", title = "Comandante", name = "COMANDANTE", robux = true, robuxPrice = 599, passKey = "GAMEPASS_ID_COMANDANTE", salary = 4000, glyph = "💠", rim = Color3.fromRGB(255, 228, 120),
		perks = { { "❤️", "Aumento de resistencia superior al normal" }, { "➖", "No aumenta la velocidad en este ascenso" }, { "🛡️", "Autoridad de mando avanzada" } },
		stats = { healthBonus = 0.22, authority = 4 } },
	{ id = "JefeDePolicia", title = "Jefe de Policía", name = "JEFE DE POLICÍA", robux = true, robuxPrice = 1999, passKey = "GAMEPASS_ID", salary = nil, glyph = "👑", rim = Color3.fromRGB(255, 240, 150),
		perks = { { "⚡", "Mayor aumento de velocidad de todos los rangos" }, { "❤️", "Mayor aumento de resistencia de todos los rangos" }, { "🪖", "Dos guardias militares asignados" }, { "🌐", "Máxima autoridad policial" } },
		stats = { healthBonus = 0.26, speedBonus = 0.08, fullControl = true, militaryEscort = true, authority = 5, equipmentTier = 3 } },
}

------------------------------------------------------------------
-- FUNCIONES
------------------------------------------------------------------
-- Ventajas ACUMULADAS hasta un rango (números: manda el más alto; sí/no: basta con que uno lo dé)
local cache = {}
function RankConfig.StatsFor(index)
	index = math.clamp(math.floor(index or 1), 1, #RankConfig.Ranks)
	if cache[index] then return cache[index] end
	local result = table.clone(RankConfig.DEFAULT_STATS)
	for i = 1, index do
		for key, value in RankConfig.Ranks[i].stats do
			if type(value) == "boolean" then
				result[key] = result[key] or value
			else
				result[key] = math.max(result[key] or 0, value)
			end
		end
	end
	cache[index] = result
	return result
end

function RankConfig.SalaryFor(index)
	local rank = RankConfig.Ranks[index]
	if not rank then return 0 end
	if rank.robux then
		if rank.id == "JefeDePolicia" then return RankConfig.BOSS_SALARY end
		return rank.salary or 0   -- Comandante: sin sueldo definido todavía
	end
	return rank.salary or 0
end

-- ID del Game Pass de un rango premium (0 si no es premium o no está configurado)
function RankConfig.PassIdFor(index)
	local rank = RankConfig.Ranks[index]
	if not rank or not rank.robux or not rank.passKey then return 0 end
	local id = RankConfig[rank.passKey]
	return type(id) == "number" and id or 0
end

-- Primer rango que permite liderar un grupo de 'size' agentes
function RankConfig.MinRankForTeam(size)
	for i = 1, #RankConfig.Ranks do
		if RankConfig.StatsFor(i).maxTeam >= size then return i end
	end
	return #RankConfig.Ranks
end

return RankConfig
