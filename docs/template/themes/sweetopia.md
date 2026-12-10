# Sweetopia: theme spec (reference)

Game #1 and the template source. This file records Sweetopia's choices in the theme-spec form, so later games can see what each blank looks like when it's filled in. The repo README holds the full description.

## Identity
- **Game name:** Sweetopia (formerly Bakery Tycoon), placeId 124037168545233
- **Folder / repo:** `C:\Users\PC\OneDrive\Dev\pookdevs`
- **One-line pitch:** Bake treats, stock the cases and sell to townsfolk around a spring plaza
- **Restaurant word:** Bakery · **Dish word:** Treat · **Make verb:** Bake
- **Premium currency:** Sugar Stars

## Signature feature(s)
- **Treat Designer.** Every known recipe has a 🎨 Customize button in the Cookbook that opens a popup with a turning preview and three tabs:
  - **Colours:** recolour pastry, frosting and filling from 18 colours.
  - **Toppings:** sprinkles, 0–4 cherries, 0–6 cream dollops, 0–5 candles.
  - **Draw:** a 25×25 frosting drawing on the top.
- A saved design shows everywhere the treat does: cases, trays, hotbar, menus and thought bubbles.
- **Why only this theme:** cakes and pastries are decorated freely, so this is what a bakery is about.
- **Modules:** `TreatDesign` (shared), `TreatArt` and `TreatCustomizer` (client).
- **Remote:** `DesignTreat`.
- **Save field:** `TreatDesigns`.
- **Config:** `Config.TreatDesign`, `Config.TreatColors`, and the `Role`/`Top` fields on recipe parts.
- **Plan:** `docs/treat-designer-plan.md`.

## Stations
Oven (retro range), LuxuryOven (gold, 5,000 coins, bakes 15% faster), Cookbook counter (`UpgradeStation`), PantryShelf (jars), Checkout (cash register), PackingStation (deliveries).

## Ingredients
Flour, Sugar, Eggs, Butter, Milk, Berries. They come from the free crate and the grocery store, in bundles of 5.

## Menu
- **Free:** Cookie.
- **Bought in the Cookbook:** Cupcake, Donut, Pie, Birthday Cake.
- **Learned by level:** Croissant (6), Cinnamon Roll (7), Macaron (8), Éclair (10), Cheesecake (12), Strawberry Shortcake (13), Wedding Cake (15).
- **Prices and times:** sales go from 1 coin to 100, and batch times from 5 s to 50 s.

## Employees
Cashier, Baker and Stocker, up to 2 hired (200 and 600 coins), trained for 1,000. They wear the pink bakery apron and a name tag.

## Boosts
Bake Sale (free, hourly), flyers, Bakery Buzz (3 Stars), 2x Boost (Robux).

## Rooms and outside
- **Storage room:** The Sweet Stash, with Stash Shelves.
- **Outside:** the sign name, exterior colours, and a garden with luxury plants.

## Look
- **Colours and font:** pink, brown and cream with FredokaOne.
- **Plaza:** a spring park with a three-tier fountain and cherry trees.
