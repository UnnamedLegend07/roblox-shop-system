# Roblox Shop & Uniform System

Shop, Money, & Uniform System for INA 1940s (Indian Military Roleplay).
A WWII-era historical roleplay game I am building with a small team (BichhuGang) in Roblox.

## What it does

- **Money** - server-side currency with DataStore persistence, autosave, and earn-over-time
- **Shop** - in-game items bought with money, gamepass purchases, redeemable codes
- **Uniforms & accessories** - server-validated equipping of uniform presets and accessories
- **Client UI** - tabbed, draggable panels built entirely in code (no .rbxmx dependencies)

## Why it's structured this way

- All asset IDs, prices, and codes live in one shared config module (AssetConfig), so client and server can never disagree about what an item is or costs
- The server is split into single-responsibility scripts (money / shop / uniforms) that communicate through one remotes module
- The client only ever displays state; every purchase, code, and equip is validated server-side
- If a player's data fails to load, the system refuses to save for them - so a DataStore outage can't wipe anyone's progress
- Codes have a per-player cooldown to stop brute-forcing

## ! WARNING !
 
   **The code dosent contain actual game asset IDs and no item models and asset to protect devolopment and game asset privacy. Devolopers are requested to Use it with their own items and Asset ID .**

## Project structure

```
src/
  shared/    AssetConfig (gitignored) + AssetConfig.example
  server/    MoneyServer, ShopServer, UniformServer, Remotes
  client/    MainGui (the full shop UI)
```

## Running it

Requires [Rojo](https://rojo.space). To serve the project into Roblox Studio:

```
rojo serve default.project.json
```

Then connect from the Rojo plugin in Studio. The real AssetConfig.luau is gitignored - copy AssetConfig.example.luau, rename it, and fill in your own asset IDs and codes.

## Status / roadmap

- [x] Money + DataStore persistence
- [x] Shop, codes, uniforms, accessories
- [x] Config-driven items (single source of truth)
- [ ] More features coming soon - next up: security systems to prevent exploiters and unauthorized purchases

## Team

Built with INA_1940s & the BichhuGang team:
- **Pro2021Gaming** (me) - Scripts & systems
- **PhonixDash** - Manager
- **RationGlue** - 3D model creator
- **Earthian** - Assets & Community Manager
- **Erex** - GFX, animation, character physics


This program is open to all, and you can use it. If you find any bug or mistake, please tell me or contact me.

---

Thank you.