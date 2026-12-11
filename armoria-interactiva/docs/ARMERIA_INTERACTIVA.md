# Armería interactiva: paquete independiente

Este paquete contiene únicamente la armería; no incluye el sistema de disparo, herramientas, rangos ni armas como bonus. Claude puede revisar e instalarlo sin analizar esos otros sistemas.

## Ubicaciones

- **Vestíbulo:** muro interactivo en el lateral derecho. `ArmoryMode = "Purchase"`.
- **CIUDAD:** mismo muro y diseño en la pared de la armería del tercer piso. `ArmoryMode = "Equip"`.

La construcción usa una cuadrícula de 3 × 2, placas color beige, placas de texto oscuras, encabezado `ARMERÍA`, y modelos de exhibición de las seis armas. En cada mapa se coloca un `BasePart` invisible `Workspace.ArmoryAnchor`, orientado hacia el jugador. El script construye el muro delante de ese ancla.

## Archivos

- `ReplicatedStorage/ArmoryConfig.lua`: nombres de ancla, DataStore, dinero y prompts.
- `ReplicatedStorage/ArmoryCatalogConfig.lua`: las seis armas, orden y precios editables.
- `ServerScriptService/ArmoryWall.server.lua`: construye el muro, compra, guarda la propiedad y aplica la selección.
- `StarterPlayer/StarterPlayerScripts/ArmoryClient.client.lua`: avisos de compra y equipamiento.

Instala ambos ModuleScripts, el Script y el LocalScript en VESTÍBULO y CIUDAD. Configura el atributo `ArmoryMode` del ancla según la ubicación. Los Places deben pertenecer a la misma experiencia y compartir DataStore; habilita acceso a API Services al probar en Studio.

## Integración mínima con los sistemas del juego

- La compra descuenta dinero limpio. El adaptador busca `CleanMoney`, `DineroLimpio` o `Dinero Limpio` como atributo o NumberValue/IntValue. Claude debe confirmar el campo real del juego y conectar el descuento al guardado económico existente.
- La propiedad se expone en el atributo de servidor `OwnedWeaponIds` como una lista JSON de IDs. Al equipar, el servidor fija `EquippedWeaponId` al ID seleccionado.
- El sistema de armas de CIUDAD debe leer esos atributos y conceder al jugador la herramienta correspondiente. Este paquete no crea herramientas de combate ni permite disparar.
- Los precios del catálogo son valores iniciales para revisión; no representan una decisión final de balance.

Las armas se compran con dinero del juego y se equipan en CIUDAD. La compra de armas queda separada de rangos, bonus y tienda de Robux.

