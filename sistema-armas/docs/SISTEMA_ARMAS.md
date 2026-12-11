# Sistema de armas para CIUDAD

Implementación autocontenida para la exportación parcial del juego. Incluye táser, pistola reglamentaria, escopeta, subfusil, rifle de patrulla y rifle de precisión. Las herramientas se construyen con piezas básicas al entrar; no dependen de modelos, sonidos ni paquetes externos.

## Instalación en Roblox Studio

1. En el Place CIUDAD, crea `ReplicatedStorage.WeaponConfig` como ModuleScript y pega `ReplicatedStorage/WeaponConfig.lua`.
2. Crea `ServerScriptService.WeaponService` como Script y pega `ServerScriptService/WeaponService.server.lua`.
3. Crea `StarterPlayer.StarterPlayerScripts.WeaponClient` como LocalScript y pega `StarterPlayer/StarterPlayerScripts/WeaponClient.client.lua`.
4. No instales estos scripts en VESTÍBULO. El cliente no concede herramientas ni aplica daño.
5. Comprueba que el servicio de rangos del servidor mantiene el atributo `RankIndex` con índices del 1 al 12. Como alternativas, el servicio lee un atributo `Rank` numérico o textual, o un valor `RankIndex`/`Rank` dentro del jugador. Si no encuentra rango, trata al jugador como Cadete.
6. Para proteger maniquíes, escoltas u otros NPC no combatientes, pon `NoWeaponDamage = true` o `NonCombatant = true` como atributo en su Model.
7. Para zonas seguras, etiqueta sus Parts con `NoWeaponZone` mediante CollectionService, o usa el atributo `NoWeapons = true`. El atributo `WeaponsDisabled = true` en Workspace o en el personaje bloquea el disparo por completo.

## Reglas iniciales

| Arma | Rango mínimo | Alcance | Daño | Cargador | Reserva | Recarga |
|---|---:|---:|---:|---:|---:|---:|
| Táser | Policía (2) | 70 studs | Inmoviliza 3 s | 1 | 8 | 1,25 s |
| Pistola reglamentaria | Oficial (3) | 250 studs | 25 torso / 40 cabeza | 12 | 48 | 1,8 s |
| Escopeta reglamentaria | Primer Oficial (4) | 85 studs | 7 perdigones de 9 torso / 12 cabeza | 6 cartuchos | 30 | 0,65 s por cartucho |
| Subfusil | Cabo (6) | 160 studs | 10 torso / 13 cabeza | 24 | 96 | 2 s |
| Rifle de patrulla | Teniente (8) | 300 studs | 21 torso / 28 cabeza | 30 | 120 | 2,2 s |
| Rifle de precisión | Capitán (9) | 500 studs | 65 torso / 95 cabeza | 5 | 25 | 2,5 s |

Los disparos usan raycasts validados por el servidor. La escopeta genera siete rayos con dispersión aleatoria de servidor; el subfusil y el rifle de patrulla disparan en automático mientras se mantiene pulsado. El rifle de precisión es semiautomático. El táser no quita vida. Las herramientas se conceden automáticamente por rango y se eliminan si el rango baja. La munición vuelve a sus valores iniciales al reaparecer.

## Controles

- PC: clic para disparar y `R` para recargar.
- Móvil: toca la herramienta para disparar al centro de la cámara; el botón en pantalla recarga.
- El HUD muestra munición y estado de recarga.

## Seguridad y límites de integración

- El servidor comprueba rango, herramienta equipada, cadencia, munición, recarga, distancia, zonas seguras, equipo aliado y objetivo antes de afectar al Humanoid.
- El cliente solo envía la posición a la que apunta. No decide daño, impacto, alcance, munición ni permisos.
- El fuego amigo está desactivado inicialmente para jugadores del mismo Team. Se puede ajustar en `WeaponConfig.FRIENDLY_FIRE`.
- No se añade compra con Robux, tienda de armas, skins, arresto, sonido ni modelos artísticos. Los valores de daño/alcance son iniciales y deben balancearse en una sesión privada de Studio.
- El repositorio solo contiene scripts exportados del VESTÍBULO. Este paquete queda listo para instalar en CIUDAD, pero subirlo a GitHub no lo instala ni lo publica en Roblox.

