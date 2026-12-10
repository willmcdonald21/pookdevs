# Plan: Starter quests and a better currency store

## Context
On 2026-12-09 you asked for ways to keep new players engaged in their first session, and for better Robux currency options in the store. You chose:
- **Guided starter quests**, replacing the text-wall welcome.
- **Coin packs that scale with the bakery.** The fixed 100 / 400 / 1,200 coins meant little once upgrades cost 2,000–48,000.
- **A first-purchase bonus.**
- **A short-on-coins offer.**

BakerySystem and BakeryClient are at Luau's 200-local limit, so the new logic lives in two new ModuleScripts. Neither big script gains a top-level local.

## Starter quests
`Config.StarterQuests` sets the quests and their rewards, which are paid straight into the save and aren't raised by passes or boosts:

| # | Quest | Reward |
|---|---|---|
| 1 | Bake a batch of cookies at the oven | 10 coins |
| 2 | Put your treats in a display case | 10 coins |
| 3 | Check out a customer: tap E at the register | 15 coins |
| 4 | Sell 5 treats | 20 coins + 1 Star |
| 5 | Unpack the ingredient crate outside your door | 10 coins |
| 6 | Buy ingredients at the grocery store on the square | 15 coins |
| 7 | Buy an upgrade in the Shop ("Show me" opens the Shop) | 25 coins |
| 8 | Buy and place a decoration ("Show me" opens Decorate) | 2 Stars |
| 9 | Pack a delivery order | 3 Stars |
| 10 | Reach Bakery Level 2 (the bar shows XP) | 5 Stars, then a "You're a real baker!" popup |

How it works:
- **Server (`StarterQuests`):** BakerySystem keeps the module at `progress.quests`.
  - **Where progress is counted:** `addGoalProgress` already runs for Bake, Sell and Ship, so it counts those. Stock is counted where a case is filled, Crate where the crate is unpacked, Grocery at the grocery store, Checkout at the register prompt, Upgrade at a Shop upgrade, Decorate where a newly bought piece is placed, and Level in `progress.addXp`.
  - **Toasts:** "Quest complete! +…" shows on the next `syncStats`.
  - **Client data:** the quest index and count go to the client as `state.Quest`.
- **Save:**
  - `StarterQuest` is the quest being worked on, past the end once all are done. `StarterQuestCount` is how far along it is. Both are for the player, not per restaurant.
  - A save that finished the old tutorial (`TutorialDone`) starts with the quests done.
- **Client (`QuestCard`):**
  - **Layout:** a card under the toast shows "Quest 3 of 8", the task, the reward, a progress bar, and "Show me" when the quest has a menu.
  - **Behaviour:** it pops when a quest changes and hides while a menu is open or the player is decorating.
  - **Welcome popup:** now two lines pointing at the card.

## Currency store
- **Scaling coin packs:** `Config.ProductAmount(product, recipesUnlocked, firstBonus)` is shared by the server's payout and the store's text, so they always match.
  - **Formula:** the Coin Bag, Sack and Chest pay `Minutes` × coins a minute, where coins a minute is the best known recipe's price × 60 / `CustomerInterval`.
  - **Minutes:** 20, 75 and 240. The bigger packs give more per Robux.
  - **Minimums:** 100, 400 and 1,200 coins.
  - **Rounding:** to tens, fifties or hundreds.
  - **Store text:** "1,850 coins · about 20 min of sales".
- **First-purchase bonus:**
  - **Payout:** a player's first coin or Star pack pays `Config.FirstPurchaseBonus.Multiplier` (2) times as much.
  - **Saving:** `FirstBonusUsed` is set in the same save as the receipt, so a retried receipt can't pay the bonus twice. Saves that already have receipts count as used.
  - **Store:** a gold banner, and each row says "…, doubled to … on your first pack!".
- **Short-on-coins offer:**
  - **When it shows:** `buy` or `buyWithStars` fails, the starter quests are done, Robux purchases can be saved, and the player hasn't had an offer this visit (player attribute `OfferShown`).
  - **What it does:** `progress.offer` sends a popup event that picks the smallest pack covering the shortfall, or the biggest if none does.
  - **Buttons:** "<price> Robux" and "Not now". `queuePopup` gained an optional second button for this.

## Files
- `Config.luau`: `StarterQuests`, `QuestRewardText`, coin products with `Minutes` and `Floor`, `CoinsPerMinute`, `ProductAmount`, `FirstPurchaseBonus`
- `PlayerData.luau`: `StarterQuest`, `StarterQuestCount`, `FirstBonusUsed`
- `PurchaseHandler.luau`: pays `ProductAmount` and the first bonus, and passes the amount to the thank-you callback
- `BakerySystem.server.luau`: the quest hooks, `progress.offer`, and `Quest` and `FirstBonus` in the state
- `BakeryClient.client.luau`: store text and banner, the two-button popup, the Offer popup, the shorter welcome, and requiring QuestCard
- New: `StarterQuests.luau` (ServerScriptService), `QuestCard.luau` (StarterPlayerScripts)

## To test in Studio (throwaway save)
1. **Script size:** compile BakerySystem and BakeryClient with `loadstring` in Edit mode.
2. **Fresh save:**
   - All 10 quests: the card, its bar, the toasts and rewards.
   - "Show me" for the Shop and Decorate.
   - The card hiding in menus.
   - The last popup.
   - The card gone after a rejoin.
3. **Old save:** an old save with `TutorialDone` shows no card.
4. **Simulated receipts through `PurchaseHandler.Process`:**
   - The Coin Bag pays 100 at Cookie only, and 20 × the recipe price × 3.33 later.
   - The first pack pays double, the second doesn't, and resending the first pays nothing.
5. **Short-on-coins offer:**
   - Buying something too dear after the quests shows the offer once, with the right pack.
   - The next shortfall that visit shows only the "You need" toast.
6. **Published game:** the real purchase window.

## What you'll need to do
- Copy the two new ModuleScripts into Studio (ServerScriptService › StarterQuests, StarterPlayerScripts › QuestCard), and paste the five changed scripts.
- Change the Coin Bag, Sack and Chest descriptions in Creator Hub (see `creator-hub-setup.md`).
- File → Save to Roblox.
