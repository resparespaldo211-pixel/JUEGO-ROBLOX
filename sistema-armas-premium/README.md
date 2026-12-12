# Paquete independiente: armas premium de Robux

Este paquete prepara el codigo de tres armas premium y sus modelos visuales para revision e integracion. No reemplaza ni modifica los scripts actuales de CIUDAD; la fuente de verdad de juego sigue en Roblox Studio. El repositorio visible actualmente contiene una exportacion del VESTIBULO, por eso este paquete queda aislado en su carpeta y necesita integrarse con el sistema de armas activo antes de funcionar en la experiencia.

## Las tres armas

La referencia de las armas actuales en `sistema-armas/ReplicatedStorage/WeaponConfig.lua` es: rifle de precision con 65 de daño al torso y 95 a la cabeza.

| Arma premium | Tipo visual | Daño torso/cabeza | Rasgo principal |
|---|---|---:|---|
| Prisma Víbora | Pistola semiautomatica | 70 / 100 | Compacta, turquesa, fucsia y violeta |
| Aurora Vértice | Rifle automatico | 78 / 112 | Azul noche, cian y magenta |
| Eclipse Solar | Rifle de precision | 90 / 130 | Obsidiana, dorado y naranja |

Cadencia, cargador, reserva, alcance, recarga y dispersion estan en `PremiumWeaponConfig.lua`. Los valores propuestos superan el dano por impacto del rifle de precision actual y aumentan por nivel. Verifica los valores frente a la salud real de jugadores y NPC en CIUDAD antes de activarlos, porque los impactos a la cabeza de estas armas pueden eliminar con un solo disparo personajes con salud estandar.

Cada modelo visual tiene receptor, piezas de acento y una boca luminosa con color propio. `PremiumWeaponCosmetics.client.lua` agrega animaciones locales de equipar, retroceso y recarga, mas fogonazo y luz de boca. Son efectos cosmeticos; el servidor sigue controlando el impacto, el alcance, el daño y la municion.

## Compra permanente con Robux

Cada arma esta disenada para desbloquearse permanentemente con su propio Game Pass. En Roblox Creator Dashboard crea tres pases para esta experiencia, define ahi sus precios en Robux y reemplaza los tres valores `gamePassId = 0` por los IDs reales en `PremiumWeaponConfig.lua`. El valor 0 desactiva la compra; no uses IDs inventados.

El servidor consulta propiedad con `UserOwnsGamePassAsync` y solo publica el atributo `PremiumOwnedWeaponIds` despues de verificar el pase. El cliente solo solicita que se abra el prompt; no concede armas. La compra se confirma en el evento del servidor `PromptGamePassPurchaseFinished`. Los Game Pass se eligieron porque cada arma es un desbloqueo permanente. No se usa un Developer Product ni se cambia `ProcessReceipt`.

## Archivos

- `PremiumWeaponConfig.lua`: IDs pendientes, daño y estadisticas progresivas, colores y perfiles.
- `PremiumWeaponBuilder.lua`: generador para el Tool y el modelo estatico de exhibicion.
- `PremiumWeaponPasses.server.lua`: validacion de propiedad y control del prompt desde servidor.
- `PremiumWeaponPurchase.client.lua`: abre el prompt de compra y muestra avisos.
- `PremiumWeaponCosmetics.client.lua`: efectos visuales y animaciones locales.

## Integracion necesaria con el arsenal existente

1. Crear los tres pases en Creator Dashboard y colocar sus IDs reales. Hasta entonces, el prompt de compra debe mostrarse desactivado o informar que el pase esta pendiente.
2. Instalar `PremiumWeaponConfig` como ModuleScript en ReplicatedStorage, el constructor como ModuleScript y los scripts server/client en sus ubicaciones indicadas.
3. Incorporar las tres definiciones a la tabla `WeaponConfig.Weapons` del sistema actual. Mantener el ID unico de cada arma.
4. En `WeaponService.makeTool`, usar `PremiumWeaponBuilder.BuildTool(weapon)` para las definiciones con `premium = true`. El servicio debe incluir las armas premium al conceder herramientas.
5. Combinar la propiedad actual `OwnedWeaponIds` con `PremiumOwnedWeaponIds` al validar disparo y concesion. La posesion del pase se calcula en servidor; no confies en datos de cliente.
6. En el muro de la armeria del lobby, mostrar las tres nuevas armas y pedir su pase a traves de `PremiumWeaponRemotes.RequestPurchase`. No descontar dinero del juego por ellas.
7. En el muro de la armeria de CIUDAD, permitir equiparlas solo si el jugador posee el Game Pass correspondiente. Los pases son validos en ambos Places si forman parte de la misma experiencia.
8. Usar `PremiumWeaponBuilder.BuildDisplayModel` para mostrar las armas en el muro. Si se amplia el muro, reacomodar sus espacios sin tapar pasillos.
9. Ajustar el evento de disparo del cliente para leer `PremiumWeaponConfig` y mostrar trazadores con el color de cada arma. Las animaciones de `PremiumWeaponCosmetics` no deben abrir fuego ni modificar la cadencia del servidor.
10. Comprobar que la salud/daño, municion, cadencia, distancia, zonas seguras, propiedad del pase y equipamiento se validan en servidor. Probar compra simulada, entrada de jugador que ya posee un pase, reaparicion y cambio entre lobby y CIUDAD.
11. No cambiar armas normales, armas de NPC, sistemas de rango, economia, lobby, ciudad u otros sistemas. No publicar la experiencia.

## Nota de revision

El paquete es una implementacion independiente de definiciones, construccion visual, compra y efectos locales; aun requiere que se integren los pasos de la seccion anterior con los scripts activos de Studio. Los IDs y precios de pases deben configurarse por la propietaria en Creator Dashboard. No afirmar que las armas funcionan en la experiencia hasta completar y probar esa integracion.
