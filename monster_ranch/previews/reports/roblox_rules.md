# What Roblox asks, and what one child can do to another

Read on 25 December 2026 (UTC). Code of the working tree of that hour, read and not run; about twenty others edit it, so line numbers may move by a few.
Nothing was tried in a published place and nothing in Studio.

Marks: **D** documented by Roblox (page opened). **C** reported by the community. **S** only a search summary was seen. **U** not verified. **Code** = read in our code.
The date of a Roblox docs page is its `last_updated`: all docs pages below say 18 December 2026 unless another date is given.

## Short answer

Nothing in the design is forbidden for children. Six things must be done before a release:

1. **The switch "Enable Mesh / Image APIs".** It is off by default in a published game. Our monsters, land, clothes and pictures are made with these APIs, so without it most of the world would not be drawn.
2. **The memory limit of those APIs has never been measured on a phone.** Studio has no limit, so it cannot show the fault. Needs a published test version and a real phone.
3. **Naming a monster** is allowed every 2 seconds. Roblox asks for once in 60 seconds, by name, for pet names.
4. **A hidden or blocked person still reaches her** through the letterbox, the light at the gate and the blanket.
5. **A new game starts with players of 16 and older only.** Children come after 100 plays by engaged players, with ID, two-step verification, a fee or subscription, and the questionnaire.
6. **"Erase this player"** has to be answered in the saves of others too: names and user ids stand there.

Good already: the filter call is right and refuses when Roblox does not answer; no web requests, no links; Roblox's own chat; no username is shown; nobody can take a monster or a thing from someone else; no random things for Robux while the shop is closed; no drawing or writing on walls; photos stay on her own device.

## A. What Roblox asks

Paths are relative to `monster_ranch/`.

| # | Rule | Source | Do we keep it? | Where | What to change |
|---|---|---|---|---|---|
| A1 | EditableMesh and EditableImage "fail by default in published games"; the owner switches them on. | D [1][2] | **Not yet** (owner step) | `core/client/Critters/Shapes.luau:290,387`, `Critters/Skins.luau:79`, `Hero/Live.luau:46`, `World/Skins.luau:52`, `UI/Paint.luau:37`, `systems/land/src/client/Mesh.luau:19` | Switch on (step 4 of the owner's list). Add one check at start that says so in the console if creating fails. |
| A2 | Strict memory budget on the client; creating returns nil when it is full. Server and Studio have no limit. Roblox gives no number. Community: about 8 at once. A mesh or picture turned into fixed content with `CreateDataModelContentAsync` does not count; in published games since 18 May 2026. | D [1][2][3], C [4] | **Not known** | same files | Turn everything that no longer changes into fixed content and destroy the editable one. Then measure on a cheap phone in a published test version, with several players in Toon. |
| A3 | `CreateEditableImageAsync` / `CreateEditableMeshAsync` only load assets that belong to the owner of the game, or are shared with it (or with the player). | D [1][2] | **Not checked** | `core/client/Critters/Skins.luau:79-83` loads the textures of the monsters by id | Compare the owner of the uploaded ids with the account that will publish; share them if they differ. |
| A4 | Text a player writes: filter it, **and** at most one submission per player every 60 seconds, counted on the server. Pet names are named as an example. Without a filter the game is taken down. | D [5][6][7] | Filter **yes**, 60 s **no** (one every 2 s, bursts of 2) | `systems/friends/src/shared/Contract.luau:18`, `systems/friends/src/server/init.luau:797-819`, `core/server/Adapters.luau:754-764` | One clock per player, saved, 60 s for all monsters together. `rate = 1/60` is not enough: the bucket holds 2 tokens (`core/server/RateLimiter.luau:20`) and is forgotten on rejoining. |
| A5 | Stored text is filtered again when it is read. | D [5] | **No** | `systems/friends/src/server/init.luau:815` saves it; never filtered again | Filter on load and when it changes owner. If the filter fails or changes it: show the family's name. |
| A6 | Text from a player reaching another needs `PolicyService.IsContentSharingAllowed` for both. | D [8] | **No** | `core/server/Adapters.luau:686-697` knows only the paid-random rule. The name travels with a swap: `systems/folk/src/server/Swaps.luau:73`, `systems/friends/src/server/init.luau:677-705` | **Simplest: a swapped monster loses its given name.** Then no text of one player reaches another, and A5 and A6 become small. |
| A7 | Fixed phrases between players: filtered, at most one in 10 seconds, no full stop or exclamation mark at the end; Quick Words by May 2027. | D [9][6] | **Mostly no** | "Come!", "Yes!", "I am here!": `systems/hud/src/client/Pals.luau:25-29`; times `systems/hud/src/shared/Pals.luau:15-21` | Take the "!" away in three languages, one clock of 10 s for all of them, or show only her face and a paw. Whether a card with a face counts as a preset system is **U**. |
| A8 | Chat only through TextChatService. | D [6] | **Yes**, Roblox's own chat | `default.project.json` sets nothing else; `systems/hud/src/client/Roblox.luau:30` only hides it while filming | Nothing. Bubbles are Roblox's. Kids accounts and accounts without an age check have no chat, so the game must work without words: it does. |
| A9 | Questionnaire: answer truthfully, again after an update that changes an answer. No rating = not playable. Wrong answers are moderated. | D [10] | **To do** | see "Answers" below | Expected label: **Mild** (our judgement, U until Roblox says so). |
| A10 | Free creation (drawing, writing, pixels) shown to others is 16+ only. Building with ready-made pieces and dressing up are not free creation. | D [10], C [11] | **Yes** | homes and outfits use fixed pieces; `systems/hero_studio/src/server/init.luau` rebuilds every code and drops unknown pieces | Never add signs with own text, painting or pixel pictures for this audience. |
| A11 | Same rule, one doubtful place: 4 to 8 notes played on the piano become the tune the whole server hears. | Rule D [10], our case **U** | Probably yes | `systems/jelly/src/server/init.luau:59-69` | Keep it, but let the first tune come back after a few minutes, and let nobody replace it for 60 s. |
| A12 | Photos and videos of the game shown to other players inside the game are 16+ only. | D [10] | **Yes** | `systems/hud/src/client/Screens/Photo.luau:35-58`, `systems/friends/src/client/Photos.luau:43`: own device, Roblox asks first | Never show a photo to another player. |
| A13 | Paid random items: show the odds, block where restricted, no trading of them where not allowed. | D [12] | **Yes while the shop is closed** (`content/Release.luau` closes Shop) | Check exists: `core/server/Adapters.luau:687-695`; no check for trading in `Swaps.luau` or the post | Before the shop opens: odds in percent, `IsPaidItemTradingAllowed`, bought things not swappable or postable. Eggs that cost no Robux need no odds. |
| A14 | No simulated gambling. | D [10][13] | **Yes**, one word is risky | "JACKPOT!" with a coin sound at every fifth gum ball, `systems/decor/src/shared/Acts/jelly.luau:291-304`, used at home through `systems/home/src/client/World/Rows.luau:31`; words in `systems/decor/src/shared/Text.luau:203,456` | Costs nothing and wins nothing, so not gambling. Still: say "GUM STORM!" and use another sound. |
| A15 | Swaps and gifts between players are allowed. | No page forbids unpaid ones; paid ones D [12] | **Yes** | `systems/folk/src/server/Swaps.luau` | Nothing: both look 5 s, both shake, the last monster never goes. |
| A16 | Delete a player's data when Roblox asks. Templates with `{UserId}` cover keys only. | D [14][15] | **Half** | Own save: store `MonsterRanch2_Profiles_v1`, key `player_{UserId}` (`core/server/Data.luau:38`). Not covered: weekly dream boards `MonsterRanch2_LB_dream_<week>` keyed by user id (`core/server/Adapters.luau:636-643`, `systems/dreams/src/server/init.luau:278`) and the saves of others, B12 | Store no display names, only ids, with an end date; delete old boards. Whether an expiry is enough for ids in others' saves is **U**. |
| A17 | Collect no personal data; none in names or text. | D [13] | **Yes** | no form, no field but the name; `HttpEnabled` false (`default.project.json:648`) | Nothing. |
| A18 | Teleports only from the server. | D [16] | **Yes**, one place, wild teleports nobody to another | `core/server/Adapters.luau:799-845` | Nothing. "Allow third party teleports" stays off. |
| A19 | Links to other sites: none inside the game. Social links only on the game's page. | D [17][13] | **Yes** | a search over `content core systems` found none | Nothing. |
| A20 | Pictures and names of players. | No rule against avatar pictures was found (**U**) | **Yes** | `rbxthumb` heads only; `DisplayName` only | Nothing. |
| A21 | Other people's brands. | D [13] | **No** | `previews/reports/names.md`: 7 names to change, 15 to judge | Change the seven before anything goes public. |
| A22 | Who may play: see below. | D [18][19][20] | **To do** | - | Owner's list. |

### Who may play a new game

- First only players who are 16 or older with an age check, and trusted friends. D [18], help page of 23 December 2026.
- For 5 to 15: 100 different engaged players of 16+ within 60 days (it was 250 until autumn 2026) D [18][20], **or** a review for 50,000 Robux. Also ID (owner 18+), two-step verification, and Plus or Premium for two months in a row **or** 1,000 Robux per game. D [18][19]
- When the 1,000 Robux come back, the pages disagree: after three months in good standing [18], 90 days after it may be played by children [19], or after 60 days with 25 engaged players [23]. All D.
- Roblox Kids (5 to 8) sees Minimal and Mild. Roblox Select (9 to 15) up to Moderate. D [18]
- Before release: up to 10 early testers without the full questionnaire. D [18] That is the way to measure A2.
- Our market report 05, section 4.2, still says 250: out of date.

**Consequence:** the first 100 must be engaged players of 16+. The start has to be worth something to them as well.

### Answers for the questionnaire

Read from the code. Examples of each class are in [10].

| Question | Honest answer | Because |
|---|---|---|
| Violence | Yes: mild, unrealistic, **repeated**, no blood | play fights in the ring with friends and monsters, Suction Night, powers |
| Fear | Yes: mild | giants at dusk, Suction Night, dark dreams |
| Crude humour | Yes: mild | burps, sneezes, "Look what came up!" (`systems/hero_studio/src/client/Words.luau:8,13`) |
| Blood, alcohol, romance, strong language, gambling | No | none found. "Kiss" exists only as a noise of noses and a face. Not every dream was read. |
| Players draw or write freely | No | A10. Monster names are filtered text, not drawing; A6 makes it clean |
| Players share photos or videos in the game | No | A12 |
| Players meet and talk | Yes: Roblox chat, blocking, reporting | A8 |
| Paid random items | No, while the shop is closed | A13 |

Do not call the game a "hangout" in title or description: social hangouts have their own, older age class. D [10]

## B. What one child can do to another

How bad: **3** fix before release, **2** fix soon, **1** small, **0** fine.

| # | What | How bad | Where | What to change |
|---|---|---|---|---|
| B1 | **Post from someone I hid.** One present a day in my letterbox; the box holds a few, so strangers can also fill it. No check of hidden, of the gate or of "Who may ask". On emptying it says "From <display name>". No way to refuse. | **3** | `systems/home/src/server/init.luau:1118-1149`; toast `systems/home/src/client/World/Box.luau:123` | Refuse when hidden or the gate would not open (`Home:Open`); one line. |
| B2 | **Light at my gate from someone I hid.** Her face hangs there till dawn; three strangers take the places of friends. The client hides the faces of hidden ones, the place stays taken. | **3** | same file `:1393-1435`; `systems/home/src/client/World/Beacons.luau:32` | Same check. When someone is hidden, her light flies home. |
| B3 | **Blanket on my sleeping monster.** No check of hidden; her name and id are saved in my home until I take it off. | 2 | same file `:1521-1545` | Same check. Id only, no name. |
| B4 | **Invited, then hidden:** the invitation stays. She may not come in, but until she is put out (up to 3 s) and after "show again" she may still build and pocket. | 2 | `systems/home/src/server/init.luau:466-468` (`May`), `:351-366` (`Open`) | Hiding takes the invitation back and undoes the last ten minutes, as un-inviting does (`:1314` on). |
| B5 | **Thrown out, she walks in again at once.** The gate is open to all at first, and nothing remembers it. | **3** | `:369-395`, default gate `:95` | Whoever was put out stays out until tomorrow or until invited. |
| B6 | **A rider I cannot shake off.** Only the rider steps down. I can only shrink. Hiding her does not end it. | **3** | `systems/mount/src/server/init.luau:571-575`; hidden only stops new climbs `:454-466` | A jump twice or a button "Down you go". Hiding puts her down. |
| B7 | **Roblox friends need not ask:** they climb up, walk into my fight, appear beside me anywhere. Only hiding or a shut gate stops it. | 2 | climb `systems/mount/src/server/init.luau:485-497`; fight `systems/ring/src/server/init.luau:1009-1018`; beside `systems/hud/src/server/Pals.luau:227-281` | "Who may ask: Nobody" should also mean nobody comes beside me. That setting now stops only the word "Come!", and only on the client (`systems/hud/src/client/Pals.luau:346`). |
| B8 | **Knock at night ignores "Who may ask".** One question; no or silence gives ten minutes of quiet. A hidden person's knock is answered "later" by the client and never seen, but that takes her quiet time away, so she can block the bell for others. | 2 | `systems/night/src/server/init.luau:475-540`; client `systems/night/src/client/init.luau:99-125` | Refuse on the server: hidden, `asks`. Better: use the ask of Folk. |
| B9 | **The call to the night** goes to all Roblox friends on the server, hidden or not. | 2 | `systems/night/src/server/init.luau:389-404` | Leave out who is hidden. |
| B10 | **Asking again and again** (swap, play fight, ride). One question at a time, one press says no, then ten minutes of quiet from her. Kept when she leaves and returns to the same server, not on another server. | 1 | `systems/folk/src/server/Asks.luau:53-81` | "No" for good exists: hide, or "Who may ask: Nobody". After three no in a row: quiet for the day. |
| B11 | **Hiding.** One press, both ways, saved, nobody is told; people blocked on Roblox count as well. But: "show" brings back everybody at once, and the 101st pushes out the oldest. It does not end a swap that is running. | 2 | `systems/hud/src/server/init.luau:45-110`; page `systems/hud/src/client/Screens/Settings.luau` | A row of faces to bring back one. Hiding ends a running swap. |
| B12 | **Names and faces that stay.** Display name in letterbox and blanket; user id with a face on my wall (first hill together, nights won) that I cannot take down; ids in swaps, invitations, hides. | 2 | `systems/home/src/server/init.luau:1143,1541,1498-1499`; `systems/night/src/server/init.luau:544-563` | Id instead of name. Hiding takes the picture down. |
| B13 | **A rude or private monster name reaching someone.** Filtered when given. The new owner of a swapped monster sees it; no code was found that shows it to others who only stand near, though it is sent to all clients. | 2 | A4 to A6; sent in `systems/friends/src/server/init.luau:150-168`, `systems/ring/src/server/init.luau:216-226`, `systems/work/src/server/Day.luau:280-293` | Take it off at the swap, and do not send it to others. |
| B14 | **Lifting someone up against her will.** Not possible: only who asked is lifted. | 0 | `systems/mount/src/server/init.luau:556-570` | - |
| B15 | **Blocking a door or standing on her.** Players do not collide. Not possible with the own body. | 0, one part U | `systems/mount/src/client/init.luau:806-812`, `Rooms.luau:15-23` | U: whether a thing of the land grown large can stand before someone's gate. Try it with two clients. |
| B16 | **Standing on a thing so that others cannot change its size.** The owner of a thing at home always can. | 1 | `systems/mount/src/server/init.luau:605-640` | Perhaps 30 s at most for things of the land. |
| B17 | **Following** on foot. Possible, as everywhere on Roblox. Hiding makes her body invisible on my screen. Strangers cannot jump to me. | 1 | `systems/hud/src/server/Pals.luau:59` | - |
| B18 | **Taking monsters, eggs or things.** Not possible alone. An invited guest may put things away; they go into the owner's bag, and un-inviting puts the last ten minutes back. | 0 | `systems/home/src/server/init.luau:882-923,1252-1328`; `Swaps.luau` | - |
| B19 | **Talking a small child into a bad swap.** Both shake after 5 s; swapping back within a day needs the other to agree. | 1 | `systems/folk/src/server/Swaps.luau` | One-sided return within 10 minutes, if both are still there. |
| B20 | **Rude outfits or signs by feelings.** Fixed pieces, fixed movements, no words. Changes of clothes and dances are sent to hidden ones too. | 0 | `systems/hero_studio/src/server/init.luau` (`Moved`), `systems/hero/src/server/init.luau:20` | - |
| B21 | **The frog's tune** for the whole server, again and again. | 1 | A11 | A11 |
| B22 | **Hearts on the stage.** Only kind ones, one a day per person. | 0 | `systems/hero_studio/src/server/Show.luau` | - |
| B23 | **Real names.** The username is nowhere shown in the open world. The display name stands in toasts (home, night, races, plush) and on the ranch list. | 0 | `systems/home/src/server/init.luau:2131`, `systems/ring/src/server/init.luau:960-966`, `systems/night/src/server/init.luau:631` | Nothing required. |

**Can a request be refused with one press, and does it stay refused?** Yes with one press everywhere. For good only by hiding her or by "Nobody", and B1, B2, B3, B8, B9 walk past that today.
One helper would end the whole group: `Hud:Hidden(a, b)` asked in the server function of every action that names another player, and one topic "Hud.Hid" which mount (rider down), home (invitation, light, picture), folk (swap) and night listen to.

## Only the owner of the account can do this

In this order. Prices and conditions: [18][19].

1. Decide **which account or group** publishes, for good. All uploaded pictures and sounds must belong to it or be shared with it (A3).
2. On that account: **age check with ID**, and **two-step verification**. In 2024/25 Roblox also asked for ID before it allowed the Mesh / Image switch (D [21], and [3] of March 2026 still speaks of it).
3. **Robux or subscription:** 1,000 Robux for this game (returned under conditions), or Plus / Premium for two months in a row. If the subscription is the way, start it now.
4. Publish as a test version. Creator Dashboard, the game, Configure, Settings: **Enable Mesh / Image APIs on**. Leave third party teleports and HTTP off. No link to other sites.
5. Invite up to **10 early testers**, one with a cheap phone. Look for missing monsters or land (A2).
6. Fill in the **questionnaire** with the answers above. Expected: Mild. Do not choose less to reach more children.
7. Set up **right to be forgotten** for the game: template `player_{UserId}` in `MonsterRanch2_Profiles_v1`. Read the messages Roblox sends about it.
8. Release for 16+. After 100 engaged players, Roblox proposes ratings; read and accept them. For Australia the IARC questionnaire must be accepted by 2 February 2027, or children there lose the game (D [10][22]).
9. Before the shop ever opens: A13, and the questionnaire again.

## Could not verify

- The real size of the client memory budget (A2), and whether today's code stays within it. This is the largest open risk.
- Whether ID is still a condition of the Mesh / Image switch: the present docs do not repeat it, older posts do.
- Whether uploaded ids belong to the account that will publish (A3).
- Whether the piano tune (A11) and the cards with a word (A7) fall under the rules named.
- Whether ids in other players' saves with an end date satisfy a deletion request (A16).
- Whether old systems that are switched off (clubs, mail, market) write anything in the open world: none seen, not proven.
- The label itself. Roblox's reviewers decide.

## Sources

All opened on 25 December 2026. Docs pages carry `last_updated` 18 December 2026.

1. EditableMesh: https://create.roblox.com/docs/reference/engine/classes/EditableMesh
2. EditableImage: https://create.roblox.com/docs/reference/engine/classes/EditableImage
3. CreateDataModelContentAsync, staff post of 27 March 2026, updated 18/19 May 2026: https://devforum.roblox.com/t/4541898
4. Community on the limit of 8, January and February 2026: https://devforum.roblox.com/t/4219561
5. Text filtering: https://create.roblox.com/docs/ui/text-filtering
6. Chat guidelines: https://create.roblox.com/docs/chat/guidelines
7. Temporary text limits (at least 24 hours, 60 s rule): https://create.roblox.com/docs/ui/temporary-limits
8. PolicyService: https://create.roblox.com/docs/reference/engine/classes/PolicyService
9. Preset systems: https://create.roblox.com/docs/chat/preset-system-guidelines
10. Content ratings: https://create.roblox.com/docs/production/promotion/content-ratings
11. Free-form creation, forum threads of 17 June, 8 October and 29 November 2026: https://devforum.roblox.com/t/4687562 , https://devforum.roblox.com/t/4922037 , https://devforum.roblox.com/t/5009197 ; staff recap of 11 December 2026 (D): https://devforum.roblox.com/t/5027988
12. Paid random items: https://create.roblox.com/docs/production/monetization/paid-random-items
13. Community Standards (no date on the page): https://about.roblox.com/community-standards
14. Right to be forgotten: https://create.roblox.com/docs/production/publishing/RTBF-and-creators
15. Its automation for data stores: https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten
16. Teleport: https://create.roblox.com/docs/projects/teleport
17. Social links: https://create.roblox.com/docs/production/promotion/social-media-links
18. How to publish games, help page, updated 23 December 2026: https://en.help.roblox.com/hc/en-us/articles/203313890-How-to-Publish-Games-on-Roblox
19. Kids and Select: https://create.roblox.com/docs/production/publishing/kids-and-select
20. From 250 to 100, staff post of 12 October 2026, updated 19 November 2026: https://devforum.roblox.com/t/4930524
21. ID for the Mesh / Image switch, staff post of 20 November 2024, updated 16 January 2025: https://devforum.roblox.com/t/3267293
22. IARC ratings in Australia, staff post of 10 November 2026: https://devforum.roblox.com/t/4985897
23. Publish games and places: https://create.roblox.com/docs/production/publishing/publish-games-and-places
