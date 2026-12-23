# Core Loop

The idle earn loop: coins accrue every second at a rate set by bought upgrades, bent by a soft
cap. It is the example system; a new game replaces it in its prototype milestone.

## Layout
- `src/shared/Core.luau`: pure logic (no Roblox API), runs in Roblox and in Lune.
- `src/server/init.luau`: owns each player's state, ticks once a second, takes buy requests.
- `src/client/init.luau`: shows coins and upgrade buttons; holds no game state.

## API (`Core`)
`newState()`, `rate(content, levels)`, `rawRate(content, levels)`, `cost(upgrade, level)`,
`buy(state, content, id) -> (ok, reason)` (reasons: unknown, maxed, poor),
`tick(state, content, dt) -> earned`, `validate(content) -> (ok, reason)`.

## Events
- `ReplicatedStorage.Systems.CoreLoop.BuyUpgrade` (RemoteEvent, client to server, upgrade id).
- Player attributes `Coins`, `CoinRate`, `Upgrade_<id>` (server to client).

## Data it owns
- Per player, server only: `{ coins, earned, levels }`, dropped when the player leaves (not saved;
  persistence belongs to a save system).
- Reads `content/Upgrades.luau`; add a row there to add an upgrade, no code change.

## Test
`lune run scripts/test -- core_loop`

## Preview
`lune run systems/core_loop/preview/make` writes `preview/preview.json`, `income.json`
(coins/s over 30 minutes for two buying strategies) and `upgrade_costs.json`.
