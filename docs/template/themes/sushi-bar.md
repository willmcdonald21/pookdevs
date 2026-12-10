# Sushi Bar (working title): theme spec

> Status: **spec only, not built.** Anything marked *(proposal)* is a placeholder for the owner to change. Build it with the checklist in `../README.md` section 6.

## Identity
- **Game name:** *(proposal)* Sushi Street / Kaiten Town / Rollin' Sushi
- **Folder / repo:** `C:\Users\PC\OneDrive\Dev\<game-slug>` *(slug follows the chosen name)*
- **One-line pitch:** Roll sushi, load the conveyor belt and watch the town's customers grab plates as they go by.
- **Restaurant word:** Sushi Bar · **Dish word:** Sushi / plate · **Make verb:** Roll
- **Premium currency:** *(proposal)* Pearls

## Signature feature: the conveyor belt (kaiten)

**What the player does**
- Buys belt pieces (straight, corner and the belt motor) in Decorate and places them on the grid like furniture to build a closed loop.
- Places Belt Stools along the belt, or a Belt Booth for groups.
- Rolls sushi at the Sushi Counter, then loads plates onto the belt from the counter end. The Stocker employee (renamed *Server*) does this too.
- Plates circle the loop. A seated customer's thought bubble shows the dish they want, and they grab it the moment it passes in front of them.
- If the dish they want hasn't come round within their patience, they grab whatever else is passing, like Sweetopia's customers who settle for another treat.
- Empty plates stack up in front of the customer. When they leave, the stack is counted and they pay for it, at the checkout or automatically *(proposal: automatic, which keeps the register for take-away customers)*.

**Plate colour = price tier.** Each dish has a fixed plate colour that the player can't change:

| Plate | Tier |
|---|---|
| Green | cheapest |
| Blue | |
| Red | |
| Silver | |
| Gold | |
| Black (lacquer) | top tier |

Customers see the colour from across the room. Higher tiers suit richer customers *(proposal: a golden customer only takes silver or better)*.

**Belt upgrades** (new `Config.Upgrades` entries): Belt Speed (plates come round faster, so customers are served faster) and Belt Capacity (plate spacing). How long the belt is depends on the pieces placed, so a longer belt holds more plates.

**Combo** *(proposal)*: a customer who takes 3 or more plates of the same colour in a row gives a tip. This rewards loading the belt in colour runs.

**Why it fits only this theme:** kaiten belts are what make a sushi bar recognisable. In a bakery or pizzeria they would make no sense.

**Deliberately not here: free dish customizing.** That is Sweetopia's Treat Designer. Sushi rolls have a fixed look, and the only visual identity of a plate is its tier colour.

### How it plugs into the core (follows the contract in `../README.md` section 4)

| Piece | Plan |
|---|---|
| Config | `Config.Belt = {Speed, Spacing, PlateColors = {Green, Blue, …} (append-only), Pieces, Patience, ComboSize, ComboTip}`. Each recipe gets `Plate = "<colour Id>"` |
| Belt pieces | `Config.Items` entries with `Belt = {Kind = "Straight" | "Corner" | "Motor"}`, placed through the existing `Place` remote and `Layout.Check`. The new rule in `Layout` is that belt pieces snap edge-to-edge |
| Shared module `Belt.luau` | `Path(placed)` walks the placed pieces into an ordered loop and returns `{points, length}`, or `nil` if the loop is open. `Clean(raw)` checks a load request. `Position(slot, now, speed, length)` gives a plate's position, so the server and every client agree without sending positions each frame. `Publish(plotModel, belt)` sets the `Belt` JSON, `BeltStamp` and `BeltStart` attributes |
| Server | A `belt` table in BakerySystem (respecting the 200-local limit). It loads plates from the tray (`LoadBelt` remote), lets a seated customer take a plate (`belt.take`), and has the Server employee refill gaps through `runEmployee`'s Stocker branch. `shopAt` gets a belt path for customers sent to a belt seat (`seats.*` already handles sitting) |
| Save field | `Belt = { ["<slot>"] = recipeIndex }` added to `RESTAURANT_FIELDS`, cleaned in `clean()`. The belt pieces are already saved in `Placed` |
| Client | `BeltClient.luau` animates the plate models along the path from the published attributes. `BeltPanel.luau` is a `function(ctx)` factory for the load menu, which picks dishes from the tray to load in order. Thought bubbles show the plate colour ring |
| Hook points | `refreshCase` (sushi cases still work for take-away), `updateCarriedTray`, `showTreat` (draws the plate under the dish), `shopAt`/`seats` (belt customers), `claimPlot`/`releasePlot` (`Publish`) |
| Doc | `docs/conveyor-belt-plan.md` in the new repo |

**Open design question:** does the belt replace display cases entirely, or do cases stay for take-away customers?
- *Recommendation:* keep one starter sushi case for take-away, and make the belt the main way to sell.
- *Reason:* the existing customer and checkout code keeps working as-is, and the belt is added on top.

## Stations
| Station Id | Replaces | Look |
|---|---|---|
| SushiCounter | Oven | Wooden counter with a cutting board, rice tub and knife rack |
| MasterCounter | LuxuryOven | Black-lacquer counter with gold trim, rolls 15% faster |
| RecipeScroll | UpgradeStation (Cookbook) | Hanging scroll on a stand |
| Fridge | PantryShelf | Glass-front fridge with ingredient trays |
| Checkout | Checkout | Wooden register with a maneki-neko cat |
| PackingStation | PackingStation | Bento delivery packing |

## Ingredients *(proposal)*
Rice, Nori, Salmon, Tuna, Cucumber and Avocado (six, like Sweetopia). Shrimp, Eel and Crab could unlock later with the menu.

## Menu *(proposal; append-only once live)*
| # | Dish | Plate | Unlock |
|---|---|---|---|
| 1 | Cucumber Maki | Green | free |
| 2 | Tamago Nigiri | Green | coins |
| 3 | Salmon Nigiri | Blue | coins |
| 4 | California Roll | Blue | coins |
| 5 | Tuna Nigiri | Red | coins |
| 6 | Spicy Tuna Roll | Red | level 6 |
| 7 | Ebi Tempura Roll | Red | level 7 |
| 8 | Unagi Nigiri | Silver | level 8 |
| 9 | Rainbow Roll | Silver | level 10 |
| 10 | Dragon Roll | Gold | level 12 |
| 11 | Toro Nigiri | Gold | level 13 |
| 12 | Omakase Platter | Black | level 15 |

Prices and make times keep Sweetopia's curve, from 1 coin and 5 s up to 100 coins and 50 s.

## Upgrades
- **Kept from Sweetopia, renamed:** Oven → Knife Skills (make time), Batch → Big Rolls (batch size), Tray → Serving Board, Pantry → Bigger Fridge, Ingredients → Fresh Fish (price bonus).
- **New:** Belt Speed, Belt Capacity.

## Employees
- **Jobs:** Itamae (makes sushi), Server (loads the belt and stocks), Cashier.
- **Uniform:** an indigo happi coat and headband.
- **Staff names** *(proposal)*: Miso, Nori, Wasabi, Mochi, Yuzu, Ponzu…

## Boosts
| Sweetopia | Sushi bar *(proposal)* |
|---|---|
| Bake Sale | Happy Hour |
| Flyers | Paper-lantern flyers |
| Bakery Buzz | Lunch Rush |
| 2x Boost | 2x Boost |

## Decor, rooms and outside
- **Seating:** low tables, tatami booths, belt stools, a bar counter.
- **Wall pieces:** noren curtains, paper lanterns, wave prints, a maneki-neko shelf.
- **Storage room:** Walk-in Fridge, which replaces the Sweet Stash.
- **Garden:** bonsai, bamboo, stone lantern, a raked-gravel patch; the deluxe piece is a Koi Pond.
- **Floors:** bamboo, tatami, slate and dark wood.

## Look and sound
- **Palette:** indigo, vermilion red, cream and natural wood, with gold for premium. Font *(proposal)*: FredokaOne kept for continuity.
- **Plaza centrepiece:** a koi pond with a red arched bridge, which replaces the fountain. Petals change from cherry to maple *(proposal)*.
- **Sounds:** belt hum, plate clink, and a "irasshaimase!" chime when a customer enters.

## Store
The same pass and product set as Sweetopia, with new Creator Hub IDs, re-themed names and new icons (`art/store/build_icons.py`).

## Open questions for the owner
- Game name and premium currency name.
- Does the belt fully replace display cases? (The recommendation above keeps one take-away case.)
- Should belt customers pay automatically by plate stack, or queue at the register?
- Is the colour combo tip in or out?
