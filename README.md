# JUEGO ROBLOX - VESTÍBULO (Place ID 77282301482262)

Scripts del lugar VESTÍBULO para revisión. Copia de solo lectura exportada de Roblox Studio;
la fuente de verdad sigue siendo el juego en Roblox Studio.

## Estructura (ubicación en Roblox Studio)

| Archivo | Tipo | Ubicación en Studio |
|---|---|---|
| ServerScriptService/LobbyHub.server.lua | Script | ServerScriptService.LobbyHub |
| ServerScriptService/PatrullasVestibulo.server.lua | Script | ServerScriptService.PatrullasVestibulo |
| ServerScriptService/GruposConfig.lua | ModuleScript | ServerScriptService.GruposConfig |
| ReplicatedStorage/RankConfig.lua | ModuleScript | ReplicatedStorage.RankConfig |
| StarterPlayer/StarterPlayerScripts/LobbyUI.client.lua | LocalScript | StarterPlayer.StarterPlayerScripts.LobbyUI |
| StarterPlayer/StarterPlayerScripts/GruposUI.client.lua | LocalScript | StarterPlayer.StarterPlayerScripts.GruposUI |

## Dependencias

- LobbyHub requiere ReplicatedStorage.RankConfig.
- PatrullasVestibulo requiere ServerScriptService.GruposConfig.
- LobbyUI usa ReplicatedStorage.LobbyRemotes (lo crea LobbyHub).
- GruposUI usa ReplicatedStorage.GruposRemotes (lo crea PatrullasVestibulo).

No incluye claves, tokens ni datos privados. No incluye CIUDAD ni las carpetas Respaldo_* de ServerStorage.
