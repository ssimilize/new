# Review: cheaters (every message a client can send)

Read only: no spec, probe or Studio was run. "unproven" stands where a step was not followed to its end.

## 1. My friend is gone after a swap, and the other one has both (lost)
`systems/folk/src/server/Swaps.luau:293-305`, `systems/friends/src/server/init.luau:538`
The victim opened the deal (`a`), the thief accepted (`b`). Both lay a friend down, the victim shakes, the thief sends `Ring.Challenge { key = <a wild one near> }` and then `Folk.Shake {}`. `Move(a, one, b)` works because only the giver is checked for a fight; `Move(b, two, a)` gives nil "team" because b fights; the way home `Move(b, first, a)` fails for the same reason, `assert(home)` throws, and both saves are already asked for. It can also happen by accident, when somebody starts a ring with the blanket open.
Mend: in `Shake`, before `_carry`, refuse while `Mount:Busy(a)` or `Mount:Busy(b)`; and ask for both directions (a dry `Friends:MayMove`) before the first `Move`.
Lane: folk (the dry check: wild)

## 2. "Not just now." at the mill for everybody, as long as one player likes (stuck)
`systems/mount/src/server/init.luau:280-285` and `:399-413`
`Mount.Walk { x, y, z, r, on = "s_mill" }` is believed within 90 studs of the thing, and the block then refuses every wish of all others on that key. Story things are one key for the whole server, so nobody can finish that land's story; the same works on `h_<owner>_<n>` (the owner cannot change her own house), `m_..`, `p_..` and sleeping `w_..`. An honest player who stands on the mill does it too.
Mend: skip the loop when `look.mine`, and when the wisher owns the body; take `on` only within the thing's own half width plus a few studs.
Lane: body

## 3. A stranger hops into the first fight on the bridge, makes it harder and takes a friend home (wrong)
`systems/ring/src/server/init.luau:874-888` (Join), `:834` (Challenge has the check), `:456`; `systems/ring/src/server/Bout.luau:96-100`
`Ring.Join { fight }` asks neither for `fight.first` nor for the wild one's `only`, which Challenge does ask for. The newcomer's foe needs one more star and is no longer patient; at the end `own = fight.first` goes to everybody in it, so the stranger gets the first friend with full trust too, once for each newcomer or fresh second account.
Mend: in Join, fail when `fight.first` or when `Wild:Get(foe.key).only` is somebody else; and `own` only for `fight.bout.rules.owner`.
Lane: ring

## 4. A whole book of pages, with its lights and clothes, in one evening from a friend (wrong)
`systems/friends/src/server/init.luau:550`, `systems/folk/src/server/Swaps.luau:241-248` and `:339-361`
Only presents are limited to three a day; swaps are not, and `Folk.Return { n }` or a second swap brings everything back after five seconds. Each pass writes the page for good, and with it `pages_25/50/75`, the home lights of a family, and at the next arrival the `friend/<line>` clothes (`hero_studio/src/server/Wild.luau`, `come`). Two accounts can pass a full collection through.
Mend: write the page of a swapped friend only when she still has it the next game day; or count swaps with a page new to the taker against the same daily limit.
Lane: folk (page: wild)

## 5. "Your friend's hands are full of light." although I never asked for any (stuck for 90 s, again and again)
`systems/big/src/server/init.luau:594-606`
`Big.Lend { user = <anybody on the server>, n = 8 }` asks for no distance and no yes. The eight count as borrowed by the victim, so for 90 s she can borrow from nobody and take no light out of things; when they fly home `fit` may pop her body smaller. It can be repeated at once.
Mend: in the handler, `Mount:Near` both ways; and a player may send lent lights back, or refuse them.
Lane: body

## 6. The weather I made is wiped away by a trick (lost)
`systems/powers/src/server/init.luau:269-271`, `systems/land/src/server/init.luau`, `Land:SetWeather`
`Powers.Cast` as a hill with updraft, cloud or comet calls `Land:SetWeather` directly, past `Clouds:Rain`, which is meant to be the one door. A rain somebody filled a cloud for (240 s, 480 s with two) becomes 45 s of the caster's sky and then the sky's own; `global.Clouds.rain` and `Maker` still say it rains. One hill can do it every 8 s, so nobody in that land dyes an egg or makes a look.
Mend: in `cast`, leave the sky alone while `Clouds:Busy(land)`, that is while a made weather hangs or rests.
Lane: tools

## 7. Strangers are in my dream and it ends early (wrong)
`systems/dreams/src/server/init.luau:878-889` (Enter), `:811-835` (call)
The README says "everybody who comes by"; `Dreams.Enter { dream = "d3" }` works from anywhere on the map, and the ids are in global.open. Whoever is inside may send `Dreams.Call { dream, id }` with the sleepers of others: each use costs one call, and when the last one is gone `wakeAll` ends the dream. The next floor is also made for whoever has the fewest lights.
Mend: in Enter, `Mount:Near(player, row.bed.x, row.bed.z, ..)`; in call, only sleepers with `sleeper.user == player.UserId`, or all once the owner has left.
Lane: dreams

## 8. Fruit, buns and leaves without end from one round of play (wrong)
`systems/work/src/server/Day.luau:384-405` and `:356-369`, `systems/work/src/shared/Tables.luau:307-319`
"Once a game day" is kept as `joined` in the row of the place, and `Work.Show` makes a new row without it. `Work.Join`, six seconds, `Work.Joined` (a small work is done at once), `Work.Fetch`, ride the same friend there again, `Work.Show`: again. With two friends taking turns the hours of a great work are kept and `helps` (three at most) begins again, so eight rounds make an eight-hour one.
Mend: keep `joined` and `helps` by place in the save, not in the row; at the least copy both from `old` in `Show`.
Lane: games

## 9. A friend set down stands where its player never was (wrong)
`systems/friends/src/server/init.luau:83-91`, `:485-500`, `:687-698`
`Friends.Set { id }` takes the place from the HumanoidRootPart, which the client owns, not from `Mount:Where`. So a friend, with its size, can stand anywhere: behind the cork's hill, at a cord of Plush, in a dream's gate, as the hill of a lost baby. All of them ask `Friends:Out`.
Mend: `where` reads `Mount:Where(player)`, and falls back to the body only when Mount has nothing yet.
Lane: wild

## 10. The living bridge is taken for the whole evening (stuck while the other one stays)
`systems/tasks/src/server/Kinds/Bridge.luau:41-60` and `:71-85`, `systems/tasks/src/shared/Lie.luau`
`Tasks.Begin` at the gap and then nothing: without a hold the state rests, and nothing in Tick ends a rest. Everybody else reads "Somebody lies there already." The cork has `IDLE` for exactly this, but there `on = true` is never idle: `Act "hold"` once keeps a place on the rope, and with enough lights costs all a notch when he breathes in.
Mend: in Bridge.Tick, `up()` after 20 s without holding; in Cork, count the breaths somebody held through and take her off after three.
Lane: games

## 11. One thing, many keys: emptied wild ones and pocketed toys are full again (wrong)
`systems/wild/src/server/init.luau:125`, `systems/land/src/shared/Things.luau:740`, `systems/home/src/shared/Rules.luau:49`
The number of a key goes through `tonumber`, so `w_007` and `w_7` are the same body with two entries in Big's ledger, and `t_toon_07` is not "gone" when `t_toon_7` is. `Home.Pocket { key = "t_toon_07" }`, `"t_toon_007"` .. gives the same toy about thirty times while it still stands there for all; `Big.Size` on the other spelling takes the natural lights once more (the cap of 8 borrowed still holds).
Mend: in each of the three, `if tostring(tonumber(n)) ~= n then return nil end`.
Lane: wild, land, home

## 12. Everybody's phone dresses one hero seven times a second (slow, cost unproven)
`systems/hero_studio/src/shared/Contract.luau` (Save 3/s, Wear 4/s), `src/client/init.luau:189-198`, `core/client/Hero/Walker.luau:153`
Two outfits sent in turn change `global.HeroStudio.looks` each time, and every client calls `Walker:Look` for each change without a pause. The number of messages is proved; what one new look costs on a phone was not measured.
Mend: on the server, tell the new look at most once a second, the last one wins.
Lane: studio

## 13. A name that no save can hold (lost, unproven)
`packages/T.luau:41-53`, `systems/friends/src/server/init.luau:592-605`
`T.string` counts bytes and does not look whether they are valid UTF-8. If the text filter lets such a name through, the DataStore refuses the whole profile and every later save of that player fails; after a swap the partner's save holds, so a friend would be there twice. What the filter does with it was not tried.
Mend: `if not utf8.len(value) then return false, "bad text" end` in `T.string`.
Lane: engine

## 14. Three small ones (wrong)
- `Ring.Duel { user }` and `Folk.Offer { user }` take the one place for a question that a player has, for 25 s, again and again: nobody else can ask her. Mend: one asker waits 60 s before asking the same player again. `systems/ring/src/server/init.luau:890`, `systems/folk/src/server/Swaps.luau:161-177`. Lane: ring, folk
- `Leap.Jump` and `Leap.Land { flight, stars = 60 }` pay up to 60 stars without catching any, with no limit a day; a robot between two seesaws makes some thousands an hour (all steps of the home cost about 100,000). Mend: full pay for the first ten flights a day, then a tenth. `systems/leap/src/server/init.luau:149-158`. Lane: tools
- `Wild:Meet` knows "first today" only in the memory of its server: changing servers pays the same meetings again. Mend: keep it in the save with the day. `systems/wild/src/server/init.luau:282`. Lane: wild

## Read and found sound
1. Net, T, RateLimiter: every action has a schema and a rate; nan, inf, tables with holes and unknown keys are refused; a handler that throws answers only its own caller.
2. Big's ledger: lending in a circle, leaving in the middle, running out; Bag; Hold (one hand, once); Home Place, Make, Step, Copy (a lost answer never pays twice).
3. Clouds, Hills, Toon, Jelly, Plush, Nests, Chain, Stowaway, Dew, Settings: place and size are the server's, stars once a day or once for each thing; loud, but nothing to gain.
4. Mount: teleporting and speeding are cut by the travel budget; lent speed ends by itself; only the height is free, and nothing found pays for height alone.
5. HeroStudio Save, Buy and Move, Story's films, Village's wishes, Folk's cups and camps, task solutions: judged and paid by the server.
