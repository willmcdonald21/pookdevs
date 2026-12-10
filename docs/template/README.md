# pookdevs game template

Sweetopia is game #1 and the reference build. Every new pookdevs game, such as a sushi bar, a pizzeria or an ice-cream parlour, is a copy of this repo that has been re-themed. Each game keeps the shared **core engine**, swaps in its own **theme pack**, and adds at least one **signature feature** that belongs to that game alone.

> **For Claude:** when asked to "make an X-themed game", follow the [New-game checklist](#6-new-game-checklist). Write the theme spec in `themes/` before writing any code.
> Find code by searching for its name, e.g. `grep -n "local function claimPlot"`. Line numbers drift.

Files in this folder:
| File | What it is |
|---|---|
| `README.md` | This blueprint |
| `theme-spec-template.md` | The form every new game fills in first |
| `themes/sweetopia.md` | The bakery, filled in, as the worked reference |
| `themes/sushi-bar.md` | The next game, filled in, with the conveyor belt as its signature |

---

## 1. The core loop (shared by every game)

```
ingredients (crate, grocery store)
  → make dishes at a station (oven / sushi counter / pizza oven…)
  → carry them on a tray → stock the displays
  → customers walk in from the plaza, pick a dish, queue, pay, sit
  → coins + level XP
  → upgrades, recipes, decor (Charm brings more customers), employees, expansion
  → max level + 2 employees → open a new restaurant (prestige, +20% customers)
```

Coins are per restaurant. The premium currency (Sugar Stars in Sweetopia) belongs to the player, along with game passes and Robux products.

## 2. Core engine: keep it, rename only

The Luau is a Rojo-style layout that gets pasted into Studio. See the repo README for where each file goes.

| Subsystem | Where (search for these names) | Notes |
|---|---|---|
| Economy helpers | `BakerySystem`: `salePrice`, `coinMultiplier`, `rushPower`, `earn` | Generic |
| Level / XP | `progress.learn`, `progress.addXp`; `Config.BakeryLevel` | Rename `BakeryLevel`/`BakeryXp` → `Level`/`Xp` (needs a save migration in a copied game only) |
| Daily goals, streak, offline sales | `ensureGoals`, `addGoalProgress`, `dailyStreakDay`, `sellWhileAway`; `Config.Goals`, `Config.DailyRewards` | Goal kind `Bake` → `Make` |
| Tray, hotbar, pantry shelf | `updateCarriedTray`, `refreshHotbar`, `updatePantryShelf` | Generic |
| Stations, layout, expansion, paint | `setUpStation`, `placeStations`, `applyExpansion`, `applyPaint`; `Layout.luau` | The rules engine is generic. `Layout.Stations` is theme data |
| Display cases / stock | `refreshCase`, `stockCase`, `addCase` | The "display" can be a case, a shelf, or the sushi belt |
| Placed items, sell, inventory | `buildPlaced`, `storePlaced`, `sellOne`, `Place` remote | Generic |
| Stash room | `stash.*`; `Config.Stash` | The name lives in Config. Some strings hardcode "Sweet Stash" |
| Exterior and garden | `exterior.*`; `Config.Exterior`, `Config.Garden` | The `'s Bakery` / `Empty Bakery` strings |
| Shop purchases | `Purchase` remote, `buy`, `buyWithStars` | `kind == "LuxuryOven"` → second station |
| Grocery, crate, deliveries | `BuyGroceries`, `runCrates`, `makeOrder`/`fillOrder` | Generic |
| Customers, checkout line, seats | `buildCustomer`, `walkCustomer`, `shopAt`, `checkout.*`, `seats.*` | Generic. `shopAt` picks a stocked display |
| Townsfolk and plaza | `runPerson`, `runCrowd`, `setUpTown`; `PlazaClient` | Needs `Workspace.Town`, `Baseplate`, `GroceryStore`, `Plots` |
| Customer spawner, boosts | `runCustomerSpawner`, `runBakeSale`, flyers (`runFlyers`), Buzz | Rename only |
| Employees | `setUpEmployees`, `runEmployee`, `EmployeeAction` remote | Job strings `Baker`/`Stocker`/`Cashier` are hardcoded in `runEmployee` |
| Co-op (Bake Together) | `startCoBaking`, `askToCoBake`, the `CoBake*` remotes | Rename only |
| Friend Boost, invites | `addFriendPairs`, `checkInvites`; DataStore `Referrals_v1` | Rename the DataStore per game |
| Prestige / new restaurants | `progress.canOpen/showcase/switch/...`, `OpenRestaurant` remote | Generic |
| Plot lifecycle | `claimPlot`, `releasePlot`, `applyExclusiveItems`, `setUpPlot`, `onPlayerAdded` | Generic |
| Saving | `PlayerData.luau`: `clean()`, `RESTAURANT_FIELDS`, session lock (`claimSave`) | A new game needs a new DataStore name |
| Robux | `PurchaseHandler.luau` | Fully generic. New IDs go in Config |
| Building models | `ItemBuilder.luau` (part lists: Box/Disc/Plate/Ball) | Generic. Rename the `"TreatArt"` decal name if the game has no art |
| Client UI | `BakeryClient`: `style`, `label`, `button`, `addRow`, `panels.*`, `setPanel` | Every menu is code-built in one shared panel |
| Client modules | `LevelBadge`, `ExteriorPanel` (`function(ctx)` factories) | The pattern to copy for new UI |

## 3. Theme pack: replace for every game

| Area | Where | Replace with |
|---|---|---|
| Ingredients | `Config.Ingredients` | `{Id, Name, Color, BundlePrice, Parts}` |
| Menu | `Config.Recipes` | `{Name, Price, BakeScale, UnlockCost/UnlockLevel, Ingredients, Parts}`. **Array index is the save key: append only, never reorder** |
| Upgrades | `Config.Upgrades` (Ids `Oven`, `Batch`, `Tray`, `Pantry`, `Ingredients`) | Same stats, themed names and text |
| Employees | `Config.Employees` (Jobs, Names), `Config.Wardrobe` | Themed job names and staff names. The uniform colour lives in the server |
| Decor | `Config.Items` (+ garden plants) | Themed furniture, wall pieces, plants and pass items |
| Paint and floors | `Config.Paints`, `Config.PaintTargets`, `Config.Floors` | Palette that fits the theme |
| Rooms and exterior text | `Config.Stash`, `Config.Garden`, `Config.Exterior`, `Config.LuxuryOven` | Names and details |
| Store | `Config.Passes`, `Config.Products`, `Config.StarterPack`, `art/store/` | **New** GamePass/Product IDs from the new game's Creator Hub, and new icons |
| Sounds | `Config.Sounds`, animation IDs in BakeryClient | Themed sounds |
| Layout | `Layout.luau` constants (`MinX`, `MinZ`, `Entrance`), `Layout.Stations`, `Stash`, `Garden` | The station list and Path names in the plot model |
| World | `tools/build_*.luau`, the place file | The station model (oven → counter), town flavour, fountain → theme centrepiece |
| Look | BakeryClient colour locals (`PINK`, `BROWN`, `CREAM`…, `FONT`), server `Color3.fromRGB` and `FredokaOne` calls, `Config` palette locals | The theme's palette and font |
| Words | All UI strings (titles, tutorial, toasts, popups, prompt text) | Themed copy |

**What the world must contain.** Plots are not built by code. Each plot model in the place file needs these parts: `Floor`, `Walls` (`BackWall`, `LeftWall`, `RightWall`), `Sign`, `Spots` (including `PlayerSpawn`), `Placed`, the main station model (`Oven` in Sweetopia), `UpgradeStation` (the recipe-book counter), `Checkout` (with `Register`), `PackingStation`, plus the `Helpers` folder. The town needs `Workspace.Plots/Plot1..6`, `Town` (`Plaza`), `GroceryStore`, `Baseplate` and `SpawnLocation`. In ServerStorage it needs `TownsfolkLooks` and `StashRoom`. Start a new game from the latest place file, then run the builders.

## 4. The signature feature slot

Every game must have at least one mechanic that **no other pookdevs game has**. It is the game's twist: it's why players pick it over a copy, and Roblox discovery penalises "template games without a twist". A signature fits the theme and would feel wrong anywhere else.

### Signature registry
Never copy a registered signature into another game. When a game is copied from this repo, **delete the previous game's signature modules**, then add the new game's own.

| Game | Repo / folder | Signature feature(s) | Modules |
|---|---|---|---|
| Sweetopia (bakery) | `pookdevs` | **Treat Designer**: free recolouring of pastry, frosting and filling, toppings (sprinkles, cherries, cream, candles) and drawing on the top on a 25×25 canvas | `TreatDesign`, `TreatArt`, `TreatCustomizer` |
| Sushi bar (working title) | *(not built yet)* | **Conveyor belt (kaiten)**: a placeable belt loop; plate colour = price tier | *(planned)* `Belt`, `BeltClient`, `BeltPanel` |

Add a row here whenever a new game's spec is written.

### The contract a signature feature follows
This is the shape the Treat Designer already uses, so the core only needs a few hooks:

1. **Config block**: `Config.<Feature>` holds all its settings. Palettes in it are append-only when their order is saved.
2. **Shared ModuleScript** (ReplicatedStorage), used by both server and client:
   - `Clean(raw, …)` checks anything the client sends and returns the stored form, or `nil` for "default".
   - `Build(…)` / `Definition(…)` produces part lists for `ItemBuilder` when the feature changes how things look.
   - `Publish(plotModel, data)` puts the state on the plot as JSON plus a `<Feature>Stamp` counter attribute, so clients redraw.
   - `CleanAll(saved)` is used by `PlayerData.clean`.
3. **One RemoteEvent** made with `remote("<Action>")`. The server checks ownership, unlock state, co-op rules and a rate limit, then calls `Clean`.
4. **One save field** added to `RESTAURANT_FIELDS` in `PlayerData.luau`, cleaned in `clean()` (per restaurant, so prestige keeps it separate).
5. **Client UI factory** (StarterPlayerScripts ModuleScript): `return function(ctx) … return {open = …, refresh = …} end`. BakeryClient hands it `ctx = {gui, panel, colours, style, label, button, addRow, myPlot, currentPanel, …}`. Don't add top-level locals to BakeryClient. Put the result in `panels.<feature>`.
6. **Hook points in the core.** Search for these and route them through the feature:
   - `refreshCase` (what a display shows)
   - `updateCarriedTray` and `setHelperTray` (what a tray shows)
   - client `showTreat` (hotbar, menus, thought bubbles)
   - `claimPlot` / `releasePlot` (`Publish` on claim, clear on release)
   - `shopAt` (where a customer gets their dish), only if the feature changes how customers shop
7. **Doc**: `docs/<feature>-plan.md` in the game's repo, using the same "Built and tested" style as the other plans.

### Removing Sweetopia's signature from a copy
1. Delete `TreatDesign.luau`, `TreatArt.luau` and `TreatCustomizer.luau`.
2. Delete `Config.TreatDesign`, `Config.TreatColors` and `GetTreatColor`, and drop `Role`/`Top` from the recipe part lists.
3. Remove `"TreatDesigns"` from `RESTAURANT_FIELDS` and from `clean()`.
4. Remove the `DesignTreat` remote block and the `TreatDesign.Publish` calls in `claimPlot`/`releasePlot`.
5. Replace `TreatDesign.Build(idx, TreatDesign.For(...), scale, cf)` with `ItemBuilder.Build(Config.Recipes[idx], scale, cf)`. This happens in `refreshCase`, `updateCarriedTray` and the helper-tray calls.
6. Client side: remove the 🎨 Customize button in `panels.Cookbook` and the `panels.treatDesigner` setup. Point `showTreat` at `ItemBuilder`. Remove the `DesignStamp` listener.
7. ItemBuilder: the `Art` part kind and the `"TreatArt"` decal can stay unused or be removed.

## 5. Rename map

Rename in this order, then search for leftovers: `grep -rniE "bake|bakery|treat|oven|sweet|sugar|pastry|frosting"`.

| Sweetopia term | Neutral concept | Sushi bar example |
|---|---|---|
| Sweetopia | Game name | *(game name)* |
| Bakery, `'s Bakery`, `Empty Bakery`, `BakeryHud` | Restaurant | Sushi Bar, `'s Sushi Bar` |
| Treat(s) | Dish | Sushi / plate |
| Bake, `Bake` remote, "What should we bake?" | Make | Roll / Prepare |
| Oven (station Id, upgrade Id, `makeOven`, `OvenPaintCoins`) | Main station | Sushi Counter |
| LuxuryOven, `BakeTimeScale` | Second station | Master Chef's Counter |
| `BakeScale`, `BakeTime` | Make time | Prep time |
| `BakeryLevel`, `BakeryXp` | Restaurant level | Sushi Bar Level |
| `BakeryName` | Sign name | same field, renamed |
| Sugar Stars | Premium currency | e.g. Pearls |
| Baker / Stocker / Cashier jobs | Maker / Stocker / Cashier | Itamae / Server / Cashier |
| Cookbook (`UpgradeStation`) | Recipe book | Recipe Scroll |
| Pantry | Ingredient store | Fridge |
| Bake Sale | Hourly sale boost | Happy Hour |
| Bakery Buzz | Paid rush boost | Lunch Rush |
| Bake Together, `CoBake*` | Co-op | Roll Together |
| The Sweet Stash, Stash Shelf | Storage room | Walk-in Fridge |
| Display case | Display | Belt / sushi case |
| Pink apron, pink flyers | Uniform / flyer colour | Indigo happi coat, red lanterns |
| `PlayerData_v1`, `Referrals_v1` | DataStore names | `SushiPlayerData_v1`, `SushiReferrals_v1` |
| Fountain, cherry trees | Plaza centrepiece | Koi pond, red bridge, lanterns |

## 6. New-game checklist

1. **Spec first.** Copy `theme-spec-template.md` to `themes/<game-slug>.md` and fill it in. Confirm the signature feature with the owner, check it isn't in the registry, then add its registry row.
2. **Copy the repo** to a sibling folder, `C:\Users\PC\OneDrive\Dev\<game-slug>`. Copy `src/`, `tools/`, `art/` (store icons get redrawn), `docs/template/` and the README. Not `backups/` or `.git`. Start a new git repo.
3. **Strip Sweetopia's signature** (section 4).
4. **Rename pass** (section 5). Code, strings and comments. Keep the `remote()` names consistent between server and client.
5. **Config data.** Ingredients, Recipes, Upgrades text, Employees, Wardrobe, Items/decor, Paints, Floors, Stash, Garden, Exterior, Passes, Products, Sounds. Start the menu small. It is append-only after launch.
6. **Layout and stations.** `Layout.Stations` Ids and Paths, plus any map constants that change.
7. **World.** Adapt `tools/build_*.luau` (station model, recipe-book counter, fridge shelf, town and centrepiece, greenery, townsfolk). List the builder order in the README.
8. **Look.** Palette and font tokens in BakeryClient, the server and Config. Store icons via `art/store/build_icons.py`.
9. **Signature feature(s)**, following the contract in section 4, with its own plan doc.
10. **Fresh identity.** New DataStore names. New placeId in the README. New GamePass/Product IDs (Creator Hub, see `docs/creator-hub-setup.md`). Clear `Config.FreePasses` except the owner.
11. **README** for the new game in the same style as Sweetopia's: one long paragraph describing the game, the Contents table, and restore steps.
12. **Test in Studio.** Join, make each dish, stock, sell, checkout, employees, decorate, expand, prestige and the signature feature. Write a "Built and tested / Not tested" section.

## 7. Gotchas

- **200-local limit.** `BakerySystem` and `BakeryClient` are full. New server code goes into tables (`progress`, `stash`, `exterior`) or `do` blocks. New client UI goes into ModuleScripts handed `ctx`.
- **Append-only arrays.** Recipe indices key the `Tray`, `Stock`, `Goals` and designs in saves. Palette orders, such as `TreatColors`, are baked into saved strings.
- **No array holes in saves.** Use string keys (`tostring(index)`), as `Placed`/`Stock` do.
- **Plots come from the place file.** Code only restyles them, so keep the part names in section 3.
- **Showcase plots** (prestige) use stand-in owners with negative UserIds. Anything new that sends to a client must skip non-Player owners.
- **EditableImage** (drawing features) needs Game Settings → Security → *Allow Mesh / Image APIs*.
- **Studio quirks.** ProximityPrompts sometimes don't show in Studio. Test those paths in a live server.
