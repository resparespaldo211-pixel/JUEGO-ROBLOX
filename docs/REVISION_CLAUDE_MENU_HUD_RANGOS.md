# Paquete de revisión: menú, HUD y beneficios de rangos

Rama de trabajo: feature/menu-hud-rangos-review

## Alcance
Este repositorio es una exportación parcial del Place VESTÍBULO. No contiene el sistema de economía, la gestión de jugadores, los scripts de CIUDAD ni el sistema de armas en desarrollo. Por eso esta propuesta separa la interfaz visual de la conexión real de datos: el HUD solo presenta atributos replicados y no modifica dinero ni permisos.

## Diseño solicitado
- Menú con pestañas EQUIPOS, JUGADORES, TIENDA y TUTORIAL. No crear pestaña SERVIDORES.
- HUD persistente en esquina superior derecha: dinero limpio, dinero sucio, reputación y sospecha.
- Estilo oscuro/navy con detalles dorados y azules, tarjetas grandes, usando equipos y uniformes propios del juego. En JUGADORES usar avatares reales de Roblox.
- El menú no debe vender ni conceder artículos por sí mismo: las compras deben conectarse al sistema de compras autorizado del servidor.
- El HUD lee atributos replicados (CleanMoney, DirtyMoney, Reputation, Suspicion; se admiten alias españoles en la capa visual). Claude debe mapearlos a los nombres reales de la economía.

## Beneficios acordados
1. Cadete: rango de inicio, uniforme de formación.
2. Policía: táser desbloqueado y vehículos policiales; mejoras normales pequeñas.
3. Oficial: desbloquea pistola normal.
4. Primer Oficial: mejora pequeña de velocidad (alternancia).
5. Detective: ropa civil, automóvil civil/de incógnito con sirena, libreta e investigación. No tiene uniforme policial propio.
6. Cabo: mejora pequeña de velocidad (alternancia) y coordinación básica.
7. Sargento: mejora pequeña de resistencia, gestión/supervisión.
8. Teniente: mejora pequeña de velocidad (alternancia) y coordinación.
9. Capitán: dos policías asignados como escoltas.
10. Comisario (premium): dos policías asignados como escoltas; mejora de atributos superior a la normal, pero moderada.
11. Comandante (premium): no aumenta velocidad en este ascenso; recibe un aumento de resistencia algo mayor.
12. Jefe de Policía (premium): dos guardias militares; mayores aumentos de velocidad y resistencia, manteniendo equilibrio.

La velocidad aumenta alternando un rango sí y otro no a partir de Policía. La resistencia mejora en cada ascenso. Solo los rangos premium reciben incrementos superiores a los normales. Los números exactos de porcentajes son valores iniciales de balance y deben probarse en juego.

## Reglas económicas
- Salarios progresivos en rangos normales.
- Comisario, Comandante y Jefe de Policía no superan el multiplicador salarial de Capitán; no hay plus salarial por pagar.
- Los precios y Game Pass IDs existentes no se modifican aquí.
- Los desbloqueos de armas deben validarse en servidor. Policía = táser; Oficial = pistola normal. No inventar más armas hasta coordinar con el sistema de armas de Claude.

## Revisión obligatoria de Claude
1. Confirmar que RankConfig es realmente compartido y está sincronizado entre CIUDAD y VESTÍBULO antes de sustituirlo.
2. Integrar los nuevos stats con el servicio que aplica salud/velocidad; StatsFor usa máximos acumulados, no sumas.
3. Conectar HUD a la fuente real de economía/reputación/sospecha y comprobar que el cliente solo lee valores replicados.
4. Conectar EQUIPOS y JUGADORES a los sistemas reales; revisar privacidad y rendimiento de listas.
5. Conectar TIENDA al flujo de compra de servidor y verificar Game Pass IDs antes de habilitar botones.
6. Crear/instanciar los dos escoltas policiales para Capitán y Comisario, y los dos guardias militares para Jefe, sin duplicarlos al reaparecer.
7. Validar vehículo civil con sirena y vestuario civil de Detective.
8. Coordinar con el sistema de armas en curso: no duplicar herramientas ni permisos.
9. Probar en ambos Places, en servidor de prueba y con varios jugadores. No publicar directamente desde esta rama.

## Importante
Los scripts actuales exportados corresponden al VESTÍBULO. No se debe instalar la interfaz en CIUDAD hasta verificar la jerarquía y las dependencias de ese Place. Esta rama es una propuesta para revisión, no una publicación ni una instalación en Roblox Studio.
