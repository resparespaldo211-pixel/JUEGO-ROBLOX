--!nonstrict
-- GruposConfig (ModuleScript) - ServerScriptService - lugar VESTÍBULO
-- AJUSTES del sistema de grupos policiales (VESTÍBULO).
-- Todas las patrullas comparten estas reglas. Cada líder elige 1, 2, 3 o 4.

return {
	-- Máximo de integrantes por grupo, INCLUIDO el líder.
	MAX_INTEGRANTES = 4,

	-- Qué pasa cuando el LÍDER abandona el grupo (y quedan más integrantes):
	--   true  = el liderazgo pasa al integrante que lleva más tiempo en el grupo.
	--   false = el grupo se disuelve para todos.
	-- Si el líder abandona y no queda nadie, el grupo desaparece siempre.
	TRANSFERIR_LIDERAZGO = true,

	-- Distancia máxima (studs) a la patrulla para crear/unirse/pulsar su botón.
	-- El servidor la comprueba; debe ser algo mayor que el alcance del botón (12).
	DISTANCIA_MAXIMA = 20,

	-- Segundos mínimos entre dos acciones del mismo jugador (anti-spam).
	ESPERA_ENTRE_ACCIONES = 0.4,

	-- Cartel sobre cada patrulla con el líder y los integrantes.
	MOSTRAR_CARTEL = true,
	DISTANCIA_CARTEL = 80,   -- studs desde los que se ve el cartel
}
