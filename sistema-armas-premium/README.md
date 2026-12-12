# Paquete independiente: armas premium de Robux

Este paquete prepara codigo revisable para tres armas premium, sus modelos visuales, compra con Game Pass y opciones para exhibirlas en el lobby y listarlas en la tienda existente. No reemplaza los scripts activos de CIUDAD ni altera el juego por si solo. La fuente de verdad sigue en Roblox Studio; el repo disponible solo contiene una exportacion del VESTIBULO. Integra este paquete con los scripts actuales antes de activarlo.

## Diseno visual y exhibicion

La imagen de referencia marca el estilo: arma futurista grande, oscura y llamativa, con nucleo de energia luminoso, acentos neon, destellos y presencia de objeto premium. Las tres armas comparten ese lenguaje visual pero tienen siluetas y paletas propias:

- **Prisma Vipera**: pistola compacta con carcasa turquesa metalizada, nervaduras fucsia, camara de energia violeta y destello cian.
- **Aurora Vertice**: rifle automatico largo azul noche/negro, railes cian, reactor central magenta-violeta y lineas luminosas.
- **Eclipse Solar**: rifle de precision grafito/obsidiana, nucleo violeta, anillos dorados, mira luminosa y fogonazo naranja.

En VESTIBULO, mostrar cada arma encima de su propio pedestal circular iluminado junto a la armeria. Las armas flotan y giran suavemente sobre la plataforma; cada pedestal tiene un ProximityPrompt para comprarla con Robux. El menu Tienda existente debe incluir tambien las tres armas como articulos premium. Ambos puntos de compra llaman al mismo flujo de validacion y al mismo Game Pass; no dupliques ni la compra ni la concesion.

El paquete incluye `PremiumWeaponBuilder.BuildDisplayStand()` para el pedestal y modelo 3D, `PremiumShowcase.server.lua` para crear tres exhibidores desde un ancla, y `PremiumShowcaseFloat.client.lua` para su movimiento local. En Studio coloca un Part invisible `Workspace.PremiumWeaponShowcaseAnchor` junto a la armeria, con el eje local X alineado con la fila y orientado hacia el pasillo. El script genera los tres circulos a ambos lados del centro del ancla.

## Potencia propuesta

La referencia de las armas actuales en `sistema-armas/ReplicatedStorage/WeaponConfig.lua` es el rifle de precision con 65 de daño al torso y 95 a la cabeza.

| Arma premium | Tipo | Daño torso/cabeza | Identidad visual |
|---|---|---:|---|
| Prisma Vipera | Pistola semiautomatica | 70 / 100 | Turquesa, fucsia y nucleo violeta |
| Aurora Vertice | Rifle automatico | 78 / 112 | Azul noche, cian y reactor magenta |
| Eclipse Solar | Rifle de precision | 90 / 130 | Obsidiana, dorado y energia naranja |

Cadencia, cargador, reserva, alcance, recarga, dispersion y escala de exhibicion estan en `PremiumWeaponConfig.lua`. Los valores propuestos superan el dano por impacto del arma normal actual mas fuerte y aumentan por nivel. Verifica los valores frente a la salud real de jugadores y NPC en CIUDAD antes de activarlos; un impacto a la cabeza puede eliminar de un disparo a personajes con salud estandar.

`PremiumWeaponCosmetics.client.lua` agrega movimientos locales de equipar, retroceso y recarga, junto con fogonazo y luz de boca. Estos efectos son cosmeticos. El servidor mantiene control exclusivo de alcance, impacto, daño y municion.

## Compra permanente con Robux

Cada arma se desbloquea de forma permanente con su propio Game Pass. Crea tres pases para esta experiencia, define el precio en Roblox Creator Dashboard y sustituye los valores `gamePassId = 0` en `PremiumWeaponConfig.lua` por los IDs reales. El valor cero desactiva la compra; no uses IDs inventados.

El servidor comprueba la propiedad con `UserOwnsGamePassAsync` y solo publica `PremiumOwnedWeaponIds` despues de verificar el pase. El cliente solo solicita que se abra el prompt. La compra se confirma en `PromptGamePassPurchaseFinished`. Los Game Pass son adecuados para desbloqueos permanentes; no se usa `ProcessReceipt`.

## Integracion con la tienda y armeria actuales

1. Instala `PremiumWeaponConfig` como ModuleScript en ReplicatedStorage, `PremiumWeaponBuilder` en ReplicatedStorage y los scripts client/server en las ubicaciones indicadas.
2. Instala `PremiumWeaponPasses.server.lua` en ServerScriptService tanto en VESTIBULO como en CIUDAD. En ambos Places de la misma experiencia consulta el mismo Game Pass y expone propiedad al servidor.
3. Instala `PremiumShowcase.server.lua` solo en VESTIBULO y crea el ancla `PremiumWeaponShowcaseAnchor` junto a la armeria. Instala `PremiumShowcaseFloat.client.lua` solo en StarterPlayerScripts del VESTIBULO.
4. Integra las tres definiciones con `WeaponConfig.Weapons` y usa `PremiumWeaponBuilder.BuildTool(weapon)` para construir las herramientas. El servicio de armas debe combinar `OwnedWeaponIds` con `PremiumOwnedWeaponIds` al validar permiso y conceder armas.
5. En el muro de compra de VESTIBULO, mostrar que las tres se compran con Robux, y conectar los prompts al remoto `PremiumWeaponRemotes.RequestPurchase`. Los pedestales ya usan el mismo validador server-side mediante `ServerRequestPrompt`.
6. En CIUDAD, la armeria permite equiparlas solo cuando el servidor confirma la propiedad del pase.
7. Agrega `PremiumShopCatalog` a la categoria o seccion apropiada del **menu Tienda que ya existe**. Usa sus nombres, descripciones, colores, IDs y el texto de compra. Cada boton envia el ID de arma a `PremiumWeaponRemotes.RequestPurchase`; el sistema de Roblox muestra el precio real del pase. No crees una segunda tienda ni un flujo de compra separado.
8. Incorpora trazadores del color de cada arma y el script `PremiumWeaponCosmetics.client.lua`; las animaciones nunca deben modificar la cadencia ni el daño decidido por el servidor.
9. Prueba propiedad, compra simulada, jugador que ya posee un pase, reaparicion, equipamiento en CIUDAD, pedestales/prompts en VESTIBULO y botones del menu Tienda.
10. Limita los cambios a las tres armas premium, sus puntos de compra/exhibicion y la conexion estrictamente necesaria con la armeria y tienda existentes. No cambies armas normales, armas NPC, rangos, economia, ciudad, lobby ni otros sistemas. No publiques la experiencia.

## Archivos

- `PremiumWeaponConfig.lua`: estadisticas, IDs de pase, paletas y descripciones.
- `PremiumWeaponBuilder.lua`: herramientas, modelos de exhibicion y pedestales circulares.
- `PremiumWeaponPasses.server.lua`: validacion de propiedad y prompts de compra.
- `PremiumWeaponPurchase.client.lua`: prompt y avisos.
- `PremiumWeaponCosmetics.client.lua`: destellos, retroceso y animaciones cosmeticas.
- `PremiumShowcase.server.lua`: exhibidores fisicos del lobby y prompts de compra.
- `PremiumShowcaseFloat.client.lua`: giro y levitacion local de los modelos.
- `PremiumShopCatalog.lua`: entradas para integrar en el menu Tienda existente.

## Estado

El codigo del paquete y los exhibidores estan en una rama separada para revision. Todavia se necesita integrarlos con los scripts activos del juego y cargar los tres IDs de Game Pass. Hasta completar y verificar esos pasos en Studio, las armas no estan disponibles para compra dentro de la experiencia.
