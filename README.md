# Squishy World

A cute, colorful Roblox collecting simulator. Collect adorable squishy characters, discover rare variations, earn coins, unlock new worlds and complete your collection.

## Visual style

Pastel pink, lavender, baby blue, mint green and soft yellow. Rounded shapes, cute faces, soft lighting and a friendly kawaii atmosphere. All characters and environments are original designs.

## Project structure

```
src/
  shared/
    GameConfig.luau      # Central game configuration: rarities, squishies, economy
  server/
  client/
```

Scripts are plain Luau files. To use them in Roblox Studio, create the corresponding
Script or ModuleScript in the Explorer and paste the file contents in.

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
