-- VehicleProfiles.lua
-- Perfiles visual-only para vehiculos de CIUDAD.
-- Unidades: proporciones normalizadas respecto al largo total (L=1).
-- Estos perfiles NO cambian chasis, fisica, colisiones, controles ni aparicion.
-- Un constructor visual debe convertir las secciones de carroceria en MeshParts
-- suaves o geometria de malla equivalente, soldada al chasis existente.

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local Profiles = {
	FrenchPoliceSUV = {
		displayName = "SUV policial francesa",
		inspiration = "Proporciones de SUV europeo de servicio (familia Peugeot 5008); decoracion inspirada en Police Nationale/Gendarmerie.",
		category = "Police",
		silhouette = {
			lengthToWidth = 2.15,
			heightToLength = 0.30,
			hoodStart = 0.06,
			hoodEnd = 0.39,
			windshieldBase = 0.39,
			windshieldTop = 0.52,
			roofStart = 0.50,
			roofEnd = 0.76,
			rearSlopeEnd = 0.91,
			frontOverhang = 0.10,
			rearOverhang = 0.10,
			wheelbase = 0.62,
			wheelRadiusToLength = 0.105,
		},
		form = {
			body = "SUV mediano, hombros anchos, capot levemente descendente, parabrisas inclinado, techo alto casi horizontal y parte trasera vertical suavemente redondeada.",
			fenders = "Cuatro pasos de rueda integrados, semicirculares, con labios sutiles; no colocar ruedas fuera de la carroceria.",
			glass = "Parabrisas y ventanas laterales amplios, inclinados y continuos; pilares finos oscuros.",
			bumpers = "Parachoques integrados, volumen redondeado y proteccion negra inferior discreta.",
			lights = "Faros LED finos horizontales; pilotos traseros verticales envolviendo las esquinas.",
			wheels = "Llantas oscuras de cinco radios dobles, neumaticos negros con perfil visible.",
		},
		palette = {
			body = rgb(214, 220, 226),
			secondary = rgb(24, 45, 70),
			blue = rgb(22, 94, 176),
			red = rgb(213, 48, 51),
			glass = rgb(30, 43, 58),
			rubber = rgb(24, 25, 28),
			metal = rgb(150, 160, 170),
		},
		livery = "Carroceria gris claro/blanca con paneles azules sobrios en puertas y franja reflectante azul-roja fina. Texto generico POLICE legible en puertas y capot; sin escudos oficiales ni marcas reales.",
		equipment = "Barra LED compacta azul-roja, antena corta y espejos laterales; luces apagadas por defecto.",
	},
	CivilElectricSedan = {
		displayName = "Sedan electrico civil",
		inspiration = "Sedan electrico premium de lineas limpias, inspirado genericamente en berlinas Tesla, sin logotipo ni copia exacta.",
		category = "Civilian",
		silhouette = {
			lengthToWidth = 2.35,
			heightToLength = 0.255,
			hoodStart = 0.04,
			hoodEnd = 0.34,
			windshieldBase = 0.33,
			windshieldTop = 0.48,
			roofStart = 0.46,
			roofEnd = 0.78,
			rearSlopeEnd = 0.94,
			frontOverhang = 0.09,
			rearOverhang = 0.09,
			wheelbase = 0.70,
			wheelRadiusToLength = 0.095,
		},
		form = {
			body = "Sedan bajo de cuatro puertas, nariz limpia sin parrilla grande, capot liso, techo tipo arco de una sola curva y cola corta.",
			fenders = "Guardabarros suaves integrados; ruedas parcialmente cubiertas por el volumen de la carroceria.",
			glass = "Parabrisas amplio unido visualmente al techo; ventanas laterales estrechas con marco negro fino.",
			bumpers = "Frente y cola redondeados, superficies limpias sin piezas cuadradas sobresalientes.",
			lights = "Faros delgados continuos y luces traseras horizontales.",
			wheels = "Llantas aerodinamicas cerradas o de radios finos.",
		},
		palette = { body = rgb(190, 198, 208), secondary = rgb(45, 50, 58), glass = rgb(28, 39, 51), rubber = rgb(24, 25, 28), metal = rgb(120, 130, 140) },
		livery = "Pintura civil lisa; escoger colores neutros por variacion.",
	},
	CyberPickup = {
		displayName = "Pickup futurista angular",
		inspiration = "Tesla Cybertruck: conservar deliberadamente paneles planos de acero inoxidable, perfil triangular y aristas marcadas.",
		category = "Civilian",
		silhouette = {
			lengthToWidth = 2.05,
			heightToLength = 0.32,
			hoodStart = 0.04,
			hoodEnd = 0.32,
			windshieldBase = 0.32,
			windshieldTop = 0.48,
			roofStart = 0.47,
			roofEnd = 0.70,
			rearSlopeEnd = 0.74,
			frontOverhang = 0.09,
			rearOverhang = 0.10,
			wheelbase = 0.62,
			wheelRadiusToLength = 0.11,
		},
		form = {
			body = "Pickup alta con capot plano, parabrisas muy inclinado, techo casi plano y caja trasera abierta con paneles trapezoidales.",
			fenders = "Aletas poligonales planas que siguen el contorno de las ruedas.",
			glass = "Parabrisas amplio y muy inclinado; ventanillas triangulares/poligonales.",
			bumpers = "Parachoques rectos e integrados con el frente angular.",
			lights = "Una linea LED frontal horizontal; pilotos traseros verticales y discretos.",
			wheels = "Neumaticos anchos todoterreno con llanta oscura.",
		},
		palette = { body = rgb(150, 157, 164), secondary = rgb(64, 70, 77), glass = rgb(27, 38, 48), rubber = rgb(22, 23, 25), metal = rgb(180, 187, 193) },
		livery = "Acero gris satinado, sin emblemas de Tesla ni texto de marca.",
	},
	Civil4x4 = {
		displayName = "Todoterreno 4x4 civil",
		inspiration = "4x4 utilitario moderno de proporciones robustas, mezclando referencias generales de SUV todoterreno.",
		category = "Civilian",
		silhouette = {
			lengthToWidth = 2.0,
			heightToLength = 0.34,
			hoodStart = 0.04,
			hoodEnd = 0.35,
			windshieldBase = 0.35,
			windshieldTop = 0.48,
			roofStart = 0.47,
			roofEnd = 0.83,
			rearSlopeEnd = 0.94,
			frontOverhang = 0.09,
			rearOverhang = 0.09,
			wheelbase = 0.64,
			wheelRadiusToLength = 0.12,
		},
		form = {
			body = "SUV alto de cinco puertas, capot ancho con esquinas suavizadas, cabina cuadrada moderada, techo plano y porton trasero vertical.",
			fenders = "Aletines anchos con bordes redondeados y pasos de rueda grandes.",
			glass = "Ventanas grandes casi rectangulares con esquinas suaves; pilares gruesos.",
			bumpers = "Parachoques resistentes con protector inferior y ganchos discretos.",
			lights = "Faros cuadrados redondeados y pilotos traseros verticales.",
			wheels = "Ruedas grandes con neumaticos todoterreno y llantas de seis radios.",
		},
		palette = { body = rgb(75, 96, 75), secondary = rgb(43, 48, 43), glass = rgb(31, 42, 48), rubber = rgb(22, 23, 25), metal = rgb(128, 132, 124) },
		livery = "Acabado civil; colores alternativos arena, verde, blanco, negro y gris.",
	},
	ExoticSupercar = {
		displayName = "Superdeportivo exotico",
		inspiration = "Superdeportivo italiano de motor central, inspirado en proporciones y lenguaje aerodinamico Lamborghini, sin copiar logos ni modelo exacto.",
		category = "Civilian",
		silhouette = {
			lengthToWidth = 2.25,
			heightToLength = 0.22,
			hoodStart = 0.03,
			hoodEnd = 0.30,
			windshieldBase = 0.30,
			windshieldTop = 0.42,
			roofStart = 0.41,
			roofEnd = 0.61,
			rearSlopeEnd = 0.90,
			frontOverhang = 0.08,
			rearOverhang = 0.12,
			wheelbase = 0.62,
			wheelRadiusToLength = 0.105,
		},
		form = {
			body = "Coche muy bajo y ancho, morro en cuña, parabrisas inclinado, cabina compacta, hombros traseros anchos y difusor posterior visible.",
			fenders = "Guardabarros tensos y esculpidos sobre ruedas anchas; integrados en la carroceria, no cubos separados.",
			glass = "Parabrisas bajo y ventanas laterales angulosas.",
			bumpers = "Frente con tomas laterales profundas y labio bajo; parte trasera con difusor.",
			lights = "Faros geometricos finos en forma de Y abstracta; pilotos traseros angulosos.",
			wheels = "Llantas deportivas grandes de radios dobles y neumaticos de perfil bajo.",
		},
		palette = { body = rgb(184, 28, 38), secondary = rgb(30, 31, 36), glass = rgb(24, 34, 47), rubber = rgb(21, 22, 25), metal = rgb(126, 128, 133) },
		livery = "Pintura brillante roja, amarilla, verde lima, blanca o negra, con acentos oscuros; sin emblemas de marca.",
	},

	FrenchCompactHatch = {
		displayName = "Compacto urbano de cinco puertas",
		inspiration = "Hatchback europeo compacto inspirado generica y visualmente en Renault Clio; no copiar emblemas.",
		category = "Civilian",
		silhouette = { lengthToWidth = 2.18, heightToLength = 0.285, hoodStart = 0.05, hoodEnd = 0.34, windshieldBase = 0.34, windshieldTop = 0.49, roofStart = 0.47, roofEnd = 0.78, rearSlopeEnd = 0.93, frontOverhang = 0.09, rearOverhang = 0.08, wheelbase = 0.65, wheelRadiusToLength = 0.095 },
		form = {
			body = "Hatchback compacto de cinco puertas, capot corto esculpido, parabrisas inclinado, techo arqueado y cola corta.",
			fenders = "Guardabarros suaves, integrados y ligeramente marcados.",
			glass = "Parabrisas amplio, ventanas laterales compactas y luneta trasera inclinada.",
			bumpers = "Parachoques redondeados y del color de la carroceria con zona inferior oscura discreta.",
			lights = "Faros finos con firma vertical abstracta y pilotos traseros angulosos.",
			wheels = "Llantas compactas multirradio y neumaticos urbanos.",
		},
		palette = { body = rgb(40, 82, 135), secondary = rgb(31, 37, 46), glass = rgb(27, 39, 51), rubber = rgb(24, 25, 28), metal = rgb(139, 148, 157) },
		livery = "Acabado civil brillante; variar entre azul, rojo, blanco, plata y negro.",
	},
	RetroElectricHatch = {
		displayName = "Compacto electrico retrofuturista",
		inspiration = "Renault 5 E-Tech: reinterpretacion moderna de un hatchback urbano compacto, con faros geometricos y techo contrastante; sin logos.",
		category = "Civilian",
		silhouette = { lengthToWidth = 2.05, heightToLength = 0.30, hoodStart = 0.05, hoodEnd = 0.33, windshieldBase = 0.33, windshieldTop = 0.48, roofStart = 0.46, roofEnd = 0.77, rearSlopeEnd = 0.91, frontOverhang = 0.09, rearOverhang = 0.08, wheelbase = 0.63, wheelRadiusToLength = 0.10 },
		form = {
			body = "Hatchback electrico corto y ancho, con esquinas suaves, hombros visibles y silueta compacta de dos volumenes.",
			fenders = "Pasos de rueda anchos con moldura oscura, siguiendo la forma redondeada del arco.",
			glass = "Parabrisas amplio, techo negro contrastante y luneta trasera inclinada.",
			bumpers = "Morro corto limpio con panel frontal simple y parachoques redondeados.",
			lights = "Faros delanteros geometricos casi rectangulares con esquinas redondeadas; pilotos traseros verticales.",
			wheels = "Llantas compactas geometricas de varios radios.",
		},
		palette = { body = rgb(238, 190, 41), secondary = rgb(31, 35, 42), glass = rgb(28, 39, 51), rubber = rgb(24, 25, 28), metal = rgb(152, 158, 163) },
		livery = "Color vivo con techo negro y una linea de acento fina; permitir variaciones amarillo, rojo, azul y blanco.",
	},
	CityUtilityVan = {
		displayName = "Furgoneta urbana utilitaria",
		inspiration = "Furgoneta compacta Renault Kangoo: cabina practica, techo alto, gran volumen util y puertas laterales corredizas; sin logos.",
		category = "Civilian",
		silhouette = { lengthToWidth = 2.05, heightToLength = 0.36, hoodStart = 0.04, hoodEnd = 0.25, windshieldBase = 0.25, windshieldTop = 0.40, roofStart = 0.39, roofEnd = 0.86, rearSlopeEnd = 0.95, frontOverhang = 0.08, rearOverhang = 0.08, wheelbase = 0.66, wheelRadiusToLength = 0.10 },
		form = {
			body = "Furgoneta compacta de dos volumenes, morro corto, cabina alta, techo elevado casi plano y parte trasera vertical.",
			fenders = "Arcos de rueda redondeados con molduras protectoras discretas.",
			glass = "Parabrisas grande y alto; ventanas delanteras amplias y zona de carga con panel lateral o ventanillas pequenas.",
			bumpers = "Parachoques funcionales, redondeados y con proteccion inferior oscura.",
			lights = "Faros verticales compactos y pilotos traseros altos en los bordes del porton.",
			wheels = "Ruedas de perfil utilitario, proporcionadas al cuerpo alto.",
		},
		palette = { body = rgb(226, 228, 224), secondary = rgb(62, 70, 76), glass = rgb(32, 43, 53), rubber = rgb(24, 25, 28), metal = rgb(137, 145, 149) },
		livery = "Vehiculo civil de trabajo; variar entre blanco, plata, azul claro y verde.",
	},
	ClassicSportsCoupe = {
		displayName = "Coupe deportivo clasico moderno",
		inspiration = "Proporciones reconocibles de Porsche 911: capot largo y bajo, faros redondos, cabina arqueada y cola fastback ancha; reinterpretacion sin insignias.",
		category = "Civilian",
		silhouette = { lengthToWidth = 2.22, heightToLength = 0.235, hoodStart = 0.03, hoodEnd = 0.36, windshieldBase = 0.36, windshieldTop = 0.49, roofStart = 0.47, roofEnd = 0.69, rearSlopeEnd = 0.91, frontOverhang = 0.08, rearOverhang = 0.11, wheelbase = 0.61, wheelRadiusToLength = 0.10 },
		form = {
			body = "Coupe de dos puertas, capot largo y muy bajo, cabina compacta en arco continuo y techo fastback que cae hacia una parte trasera ancha.",
			fenders = "Aletas curvas prominentes, especialmente sobre las ruedas traseras.",
			glass = "Parabrisas inclinado, ventanas laterales sin marco grueso y luneta trasera curvada.",
			bumpers = "Parachoques integrados y suaves; zona trasera ancha con difusor discreto.",
			lights = "Faros delanteros circulares o ovalados elevados sobre el capot; barra trasera horizontal fina.",
			wheels = "Llantas deportivas multirradio; ruedas traseras ligeramente mas anchas.",
		},
		palette = { body = rgb(205, 45, 50), secondary = rgb(35, 37, 42), glass = rgb(25, 36, 48), rubber = rgb(21, 22, 25), metal = rgb(149, 151, 156) },
		livery = "Pintura deportiva brillante; variar entre rojo, azul oscuro, plata, amarillo y blanco.",
	},
}

local VehicleProfiles = {}

function VehicleProfiles.Get(name)
	return Profiles[name]
end

function VehicleProfiles.GetAll()
	return Profiles
end

local NpcProfileNames = {
	" CivilElectricSedan",
	"CyberPickup",
	"Civil4x4",
	"ExoticSupercar",
	"FrenchCompactHatch",
	"RetroElectricHatch",
	"CityUtilityVan",
	"ClassicSportsCoupe",
}

function VehicleProfiles.SelectNpcProfile(randomGenerator)
	local rng = randomGenerator or Random.new()
	local roll = rng:NextNumber()
	if roll < 0.05 then
		return "LegacyCurrent"
	end

	local normalizedRoll = (roll - 0.05) / 0.95
	local index = math.floor(normalizedRoll * #NpcProfileNames) + 1
	index = math.clamp(index, 1, #NpcProfileNames)
	return NpcProfileNames[index]
end

function VehicleProfiles.GetNpcProfileNames()
	return NpcProfileNames
end

function VehicleProfiles.GetScaledDimensions(name, lengthStuds)
	local profile = Profiles[name]
	assert(profile, ("Perfil de vehiculo desconocido: %s"):format(tostring(name)))
	local s = profile.silhouette
	return {
		length = lengthStuds,
		width = lengthStuds / s.lengthToWidth,
		height = lengthStuds * s.heightToLength,
		wheelRadius = lengthStuds * s.wheelRadiusToLength,
		wheelbase = lengthStuds * s.wheelbase,
	}
end

return VehicleProfiles
