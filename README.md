# Squishy World

A cute, colorful Roblox collecting simulator. Collect adorable squishy characters, discover rare variations, earn coins, unlock new worlds and complete your collection.

## Visual style

Pastel pink, lavender, baby blue, mint green and soft yellow. Rounded shapes, cute faces, soft lighting and a friendly kawaii atmosphere. All characters and environments are original designs.

## Project structure

```
src/
  shared/
    GameConfig.luau                        # ReplicatedStorage > GameConfig (ModuleScript)
  server/
    ServerScriptService/
      SaveSystem.luau                      # ServerScriptService > SaveSystem (ModuleScript)
      CoinSystem.server.luau               # ServerScriptService > CoinSystem (Script)
      DiscoverySystem.server.luau          # ServerScriptService > DiscoverySystem (Script)
  client/
    StarterPlayerScripts/
      ClientController.client.luau         # StarterPlayerScripts > ClientController (LocalScript)
```

To use the scripts in Roblox Studio, create each object in the Explorer at the location
shown above and paste the file contents in. File suffixes mean: `.server` = Server Script,
`.client` = LocalScript, no suffix = ModuleScript.

## Setup in Roblox Studio

1. **ReplicatedStorage**: add a ModuleScript named `GameConfig` (contents of `src/shared/GameConfig.luau`).
2. **ServerScriptService**: add ModuleScript `SaveSystem`, Script `CoinSystem` and Script `DiscoverySystem`.
3. **StarterPlayerScripts**: add LocalScript `ClientController`.
4. **Workspace**: create a folder named `Coins` and add coin parts (BaseParts) inside it.
5. **Workspace**: add a part named `DiscoveryStation`.

`CoinSystem` and `DiscoverySystem` automatically add ProximityPrompts to these parts,
so no manual prompt setup is needed. The `Remotes` folder with RemoteEvents is created
automatically in ReplicatedStorage.

## Systems

### SaveSystem

- Loads player data (`Coins`, `Discovered`) from DataStoreService on join.
- New players start with `StartingCoins`.
- Autosaves every `AutosaveSeconds`, on leave, and on server shutdown (`BindToClose`).
- Pushes data to the client through the `DataUpdate` RemoteEvent.
- Other server scripts access data via `SaveSystem.GetData(player)` and
  `SaveSystem.NotifyUpdate(player)`.

### CoinSystem

- Adds a "Collect coin" ProximityPrompt to every part in `Workspace.Coins`.
- Server validates distance before awarding `CoinValue` coins.
- A collected coin respawns after `CoinRespawnSeconds`.

### DiscoverySystem

- Adds a "Discover squishy" ProximityPrompt to `Workspace.DiscoveryStation`.
- Costs `DiscoveryCost` coins (server-side validation).
- Rolls a rarity using the weights in `GameConfig.Rarities`, then picks a random
  squishy of that rarity. Duplicates increase the owned count.
- Reports the result to the client through the `DiscoveryResult` RemoteEvent.

### ClientController

- Keeps a local copy of coins and collection for future GUI work.
- Prints discoveries and data updates to the Output window.

## Testing in Roblox Studio

1. Enable **Game Settings > Security > Enable Studio Access to API Services** (needed for DataStore in Studio playtests).
2. Press Play.
3. Walk to a coin part and hold **E** to collect it; coins appear in Output.
4. Walk to `DiscoveryStation` and hold **E** to discover a squishy (costs 25 coins).
5. Stop and replay: coins and collection are restored from the DataStore.

## Core gameplay loop

1. Enter Squishy World (starting world: **Candy Island**).
2. Receive your first squishy.
3. Explore and collect coins.
4. Spend coins at the Squishy Discovery Station.
5. Reveal a new squishy based on configurable rarity probabilities.
6. Build your collection, unlock new worlds and complete collections.

## Rarity levels

Common → Uncommon → Rare → Epic → Legendary

## Development approach

Build gradually: basic gameplay first, then discovery, coins, collection UI,
character models, saving, new worlds, and only later monetization.
