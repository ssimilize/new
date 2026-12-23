--[[
	Api: THE CONTRACT between client and server, and between systems.

	Everything that crosses the network is declared here first. Server systems implement
	actions with `ctx.Net:Handle(name, handler)`; the kernel refuses to register an action
	that is not declared here, validates every payload against its schema before the
	handler runs, and rate-limits per player. Client code calls `ctx.Net:Request(name, payload)`.

	Naming: "<OwnerSystem>.<Verb>". The owner prefix must equal the system's Name; the
	kernel enforces it, so two teams can never implement the same action.

	Responses: every request returns { ok = true, data = any } or { ok = false, err = string }.
	If the owning system is not plugged in, the response is { ok = false, err = "NotAvailable" }.

	Changing this file is a contract change: announce it to every workstream.

	New systems declare their part of the contract in a file of their own,
	Kernel/ApiParts/<Lane>.luau, merged at the bottom of this file:

	  return function(T, Config, V)      -- V: the reusable validators below (V.id, V.pen, V.squad…)
	    return { Actions = {…}, Events = {…}, State = { profile = {…}, session = {…}, global = {…} }, Topics = {…} }
	  end
]]

local T = require(script.Parent.T)
local Config = require(script.Parent.Parent.Config)
local Locale = require(script.Parent.Parent.Locale)
local Parts = require(script.Parent.Parts)

local Api = {}

-- Reusable validators -------------------------------------------------------------
local id = T.id
local slot = T.integer(1, 8)
local flavor = T.enum(Config.Food.Ids)
local eggType = T.key(Config.Eggs.ById)
local regionId = T.key(Config.Regions.ById)
local stage = T.integer(1, Config.Regions.MaxStages)
local duration = T.enum({ "900", "3600", "14400", "28800" }) -- sent as strings (see note below)
local function maxSquadSize(): number
	local size = Config.Regions.SquadSize.base
	for _, step in Config.Regions.SquadSize.steps do
		size = math.max(size, step.size)
	end
	return size
end
local squad = T.array(id, maxSquadSize(), 1)
local pen = T.integer(1, Config.Economy.Pens.max)
local penOrZero = T.integer(0, Config.Economy.Pens.max) -- 0 = barn / storage

-- NOTE on numbers used as keys: expedition durations are sent as strings ("3600") so they
-- can be used as enum values; handlers convert with tonumber().

--[[
	Actions (client → server). Fields:
	  schema  validator for the payload (T.none when there is no payload)
	  rate    max calls per second per player (token bucket, burst = rate × 2, min burst 2)
	  returns human-readable description of `data` on success (documentation only)
]]
Api.Actions = {
	-- Settings (S1) ---------------------------------------------------------------
	["Settings.Set"] = {
		schema = T.struct({
			key = T.enum({ "music", "sfx", "lowGraphics", "hideBroadcasts", "colorBlind", "reducedMotion" }),
			value = T.boolean,
		}),
		rate = 4,
		returns = "nil",
	},
	-- 3.2: "auto" follows the player's Roblox language (Shared/Locale).
	["Settings.SetLanguage"] = { schema = T.struct({ language = T.enum(Locale.Choices) }), rate = 2, returns = "nil" },
	-- Glow-up P: the Graphics choice; "low" also sets lowGraphics (reduced motion), the others clear it.
	["Settings.SetGraphics"] = { schema = T.struct({ graphics = T.enum({ "auto", "high", "low" }) }), rate = 2, returns = "nil" },
	-- R2-A11Y: the Text size choice (Theme.TextScale, live, no rejoin).
	["Settings.SetTextSize"] = { schema = T.struct({ textSize = T.enum({ "normal", "large" }) }), rate = 2, returns = "nil" },

	-- Monsters (S2) ---------------------------------------------------------------
	["Monsters.Rename"] = { schema = T.struct({ id = id, name = T.string(20) }), rate = 1, returns = "{ name: string } (filtered)" },
	["Monsters.SetLocked"] = { schema = T.struct({ id = id, locked = T.boolean }), rate = 5, returns = "nil" },
	["Monsters.Feed"] = {
		schema = T.struct({ id = id, flavor = flavor, amount = T.optional(T.integer(1, 10)) }),
		rate = 8,
		returns = "{ meals: number, mood: number }",
	},
	["Monsters.LevelUp"] = { schema = T.struct({ id = id, times = T.integer(1, 10) }), rate = 8, returns = "{ lv: number }" },
	["Monsters.Grow"] = { schema = T.struct({ id = id }), rate = 4, returns = "{ growEndsAt: number }" },
	["Monsters.StarUp"] = { schema = T.struct({ id = id, fodder = id }), rate = 2, returns = "{ stars: number }" },
	["Monsters.Sell"] = { schema = T.struct({ ids = T.array(id, 50, 1) }), rate = 2, returns = "{ coins: number, sold: number }" },

	-- Hall of Fame (S2) -------------------------------------------------------------
	["HallOfFame.Retire"] = { schema = T.struct({ id = id }), rate = 1, returns = "{ stardust: number, legacy: number }" },
	["HallOfFame.BuyUpgrade"] = {
		schema = T.struct({ upgrade = T.key(Config.HallOfFame.UpgradeById) }),
		rate = 2,
		returns = "{ level: number }",
	},

	-- Rebirth (1.4) ---------------------------------------------------------------------
	["Rebirth.Rebirth"] = {
		schema = T.struct({ keep = T.array(id, Config.Rebirth.MaxHeirlooms, 1) }),
		rate = 0.5,
		returns = "{ stars: number, stardust: number, kept: number, theme: string }",
	},
	["Rebirth.BuySkill"] = {
		schema = T.struct({ skill = T.key(Config.Rebirth.SkillById) }),
		rate = 4,
		returns = "{ level: number }",
	},

	-- Accessories (1.5, Showtime) -------------------------------------------------------
	["Accessories.Buy"] = {
		schema = T.struct({ accessory = T.key(Config.Accessories.ById) }),
		rate = 3,
		returns = "{ owned: number }",
	},
	["Accessories.Equip"] = {
		schema = T.struct({ id = id, accessory = T.key(Config.Accessories.ById) }),
		rate = 6,
		returns = "{ slot: string, previous: string|false }",
	},
	["Accessories.Unequip"] = {
		schema = T.struct({ id = id, slot = T.enum(Config.Accessories.Slots) }),
		rate = 6,
		returns = "{ accessory: string }",
	},

	-- Monster Contests (1.5, Showtime) -------------------------------------------------
	["Contests.Enter"] = { schema = T.struct({ id = id }), rate = 2, returns = "{ entries: number }  -- again = switch monster" },
	["Contests.Withdraw"] = { schema = T.none, rate = 2, returns = "nil" },
	["Contests.Vote"] = {
		schema = T.struct({ entry = T.integer(1, Config.Contests.MaxEntries), stars = T.integer(1, 5) }),
		rate = 4,
		returns = "{ stars: number }  -- again = change your vote",
	},

	-- Arena (2.1) -------------------------------------------------------------------------
	["Arena.SetDefense"] = {
		schema = T.struct({ ids = T.array(id, Config.Arena.TeamSize, Config.Arena.TeamSize) }),
		rate = 1,
		returns = "{ rating: number }",
	},
	["Arena.Refresh"] = { schema = T.none, rate = 0.5, returns = "{ candidates: number }" },
	["Arena.Attack"] = {
		schema = T.struct({
			candidate = T.integer(1, Config.Arena.Candidates),
			ids = T.array(id, Config.Arena.TeamSize, Config.Arena.TeamSize),
		}),
		rate = 1,
		returns = "{ replay: BattleReplay, win, delta, rating, tier, rewards }",
	},
	["Arena.ClaimWeekly"] = { schema = T.none, rate = 1, returns = "{ tier: string, rewards: { Reward } }" },

	-- Raids (2.1) -------------------------------------------------------------------------
	["Raids.Open"] = {
		schema = T.struct({ raid = T.key(Config.Raids.ById), ids = T.array(id, Config.Raids.PerPlayer, 1) }),
		rate = 1,
		returns = "{ lobby: string }",
	},
	["Raids.Join"] = {
		schema = T.struct({ lobby = T.string(12, 2), ids = T.array(id, Config.Raids.PerPlayer, 1) }),
		rate = 1,
		returns = "{ members: number }",
	},
	["Raids.Leave"] = { schema = T.none, rate = 1, returns = "nil" },
	["Raids.Launch"] = { schema = T.none, rate = 0.5, returns = "{ win: boolean }  -- every member also gets Raids.Result" },

	-- Surf Shack (2.0, Summer Splash) ----------------------------------------------------
	["Surf.Start"] = { schema = T.none, rate = 0.5, returns = "{ run: number, seed: number, duration: number }" },
	["Surf.Finish"] = {
		schema = T.struct({
			run = T.integer(1),
			inputs = T.array(
				T.struct({ t = T.number(0, Config.Surf.Duration), lane = T.integer(1, Config.Surf.Lanes) }),
				Config.Surf.MaxInputs
			),
		}),
		rate = 1,
		returns = "{ score, shells, hits, survived, tokens, best }",
	},

	-- Racing (3.0) ------------------------------------------------------------------------
	["Racing.Start"] = {
		schema = T.struct({ id = id }),
		rate = 0.5,
		returns = "{ race: number, day: number, speed: number, ghosts: { { name, time } }, maxSeconds: number }",
	},
	["Racing.Finish"] = {
		schema = T.struct({
			race = T.integer(1),
			inputs = T.array(
				T.struct({ t = T.number(0, Config.Racing.MaxSeconds), a = T.enum({ "jump", "boost" }) }),
				Config.Racing.MaxInputs
			),
		}),
		rate = 1,
		returns = "{ time, finished, place, stumbles, rewards: { Reward }, cup, best, bestToday }",
	},

	-- Trading Hub (3.0) -------------------------------------------------------------------
	["TradingHub.Travel"] = { schema = T.none, rate = 0.5, returns = "{ teleporting: true }" },
	["TradingHub.Return"] = { schema = T.none, rate = 0.5, returns = "{ teleporting: true }" },
	["TradingHub.Post"] = {
		schema = T.struct({
			items = T.array(T.struct({ kind = T.enum({ "monster", "egg" }), id = id }), Config.TradingHub.MaxOffer, 1),
			wants = T.array(T.key(Config.TradingHub.WantsById), Config.TradingHub.MaxWants),
			note = T.integer(1, #Config.TradingHub.Notes),
		}),
		rate = 0.5,
		returns = "{ ad: string }",
	},
	["TradingHub.Remove"] = { schema = T.none, rate = 1, returns = "{}" },
	["TradingHub.Refresh"] = { schema = T.none, rate = 0.5, returns = "{ ads: number }" },
	["TradingHub.Meet"] = {
		schema = T.struct({ ad = T.string(80, 1) }),
		rate = 1,
		returns = "{ here: true, userId: number } | { teleporting: true }",
	},

	-- Workshop (3.0) ---------------------------------------------------------------------
	["Workshop.Create"] = {
		schema = T.struct({
			name = T.string(Config.Workshop.NameMax * 4),
			shape = T.key(Config.Accessories.ShapeSlots),
			color = T.enum(Config.Workshop.Palette),
			color2 = T.enum(Config.Workshop.Palette),
		}),
		rate = 0.5,
		returns = "{ design: string }",
	},
	["Workshop.Browse"] = { schema = T.struct({ tab = T.enum({ "top", "new", "mine" }) }), rate = 1, returns = "{ count: number }" },
	["Workshop.Like"] = { schema = T.struct({ design = T.string(40, 3) }), rate = 2, returns = "{ likes: number }" },
	["Workshop.Report"] = { schema = T.struct({ design = T.string(40, 3) }), rate = 1, returns = "{ hidden: boolean }" },
	["Workshop.Buy"] = { schema = T.struct({ design = T.string(40, 3) }), rate = 1, returns = "{ owned: number }" },
	["Workshop.Equip"] = { schema = T.struct({ id = id, design = T.string(40, 3) }), rate = 2, returns = "{ slot: string }" },
	["Workshop.Claim"] = { schema = T.none, rate = 0.5, returns = "{ ribbons: number }" },
	["Workshop.ModQueue"] = { schema = T.none, rate = 0.5, returns = "{ count: number }" },
	["Workshop.Moderate"] = {
		schema = T.struct({ design = T.string(40, 3), verdict = T.enum({ "restore", "remove" }) }),
		rate = 2,
		returns = "{ verdict: string }",
	},

	-- Riding (2.0) ------------------------------------------------------------------------
	["Riding.Mount"] = { schema = T.struct({ id = id }), rate = 2, returns = "{ speed: number }" },
	["Riding.Dismount"] = { schema = T.none, rate = 2, returns = "nil" },

	-- Sky Islands (2.0) -----------------------------------------------------------------
	["SkyIslands.Collect"] = {
		schema = T.struct({ crystal = T.integer(1, #Config.SkyIslands.Crystals) }),
		rate = 2,
		returns = "{ rewards: { Reward }, nextAt: number }",
	},

	-- Egg hunt (1.4, Spring Bloom) -----------------------------------------------------
	["EggHunt.Find"] = {
		schema = T.struct({ spot = T.integer(1, #Config.EggHunt.Spots) }),
		rate = 2,
		returns = "{ tokens: number, found: number, left: number, complete: boolean }",
	},

	-- Eggs & incubators (S3) --------------------------------------------------------
	["Eggs.Place"] = { schema = T.struct({ egg = id, slot = slot }), rate = 6, returns = "{ endsAt: number }" },
	["Eggs.PlaceAuto"] = { schema = T.none, rate = 2, returns = "{ placed: number }  -- fills empty slots with the best eggs" },
	["Eggs.Hatch"] = {
		schema = T.struct({ slot = slot, starter = T.optional(T.enum(Config.Eggs.Starter.lines)) }),
		rate = 6,
		returns = "{ monster: Monster }  -- `starter` picks the starter egg's line",
	},
	["Eggs.HatchAll"] = { schema = T.none, rate = 2, returns = "{ monsters: { Monster } }" },
	["Eggs.HatchRush"] = { schema = T.struct({ slot = slot }), rate = 1, returns = "{ endsAt: number }  -- rewarded ad" },

	-- Shop (S3) ---------------------------------------------------------------------
	["Shop.BuyEgg"] = {
		schema = T.struct({ egg = eggType, amount = T.integer(1, Config.Eggs.MaxBuyPerRequest) }),
		rate = 4,
		returns = "{ eggs: { string } }",
	},
	["Shop.BuyFood"] = { schema = T.struct({ flavor = flavor, amount = T.integer(1, 100) }), rate = 4, returns = "nil" },
	["Shop.BuyDecor"] = { schema = T.struct({ decor = T.key(Config.Decor.ById) }), rate = 2, returns = "nil" },
	["Shop.BuyTheme"] = { schema = T.struct({ theme = T.key(Config.Decor.PenThemeById) }), rate = 2, returns = "nil" },
	["Shop.ClaimFreeEgg"] = { schema = T.none, rate = 1, returns = "{ egg: string }  -- rewarded ad" },

	-- Ranch (S3) --------------------------------------------------------------------
	["Ranch.Collect"] = { schema = T.struct({ pen = pen }), rate = 10, returns = "{ coins: number }" },
	["Ranch.CollectAll"] = { schema = T.none, rate = 4, returns = "{ coins: number }" },
	["Ranch.Assign"] = { schema = T.struct({ id = id, pen = penOrZero }), rate = 10, returns = "nil  -- pen 0 = barn" },
	["Ranch.BuyPen"] = { schema = T.none, rate = 1, returns = "{ pen: number }" },
	["Ranch.Upgrade"] = {
		schema = T.struct({ target = T.enum({ "capacity", "jar", "incubatorSpeed", "barn", "garden" }), pen = T.optional(pen) }),
		rate = 2,
		returns = "{ level: number }",
	},
	["Ranch.PlaceDecor"] = {
		schema = T.struct({ decor = T.key(Config.Decor.ById), pen = penOrZero }),
		rate = 3,
		returns = "nil  -- pen 0 = take back to storage",
	},
	["Ranch.SetPenTheme"] = {
		schema = T.struct({ pen = pen, theme = T.key(Config.Decor.PenThemeById) }),
		rate = 2,
		returns = "nil",
	},
	["Ranch.Plant"] = { schema = T.struct({ plot = T.integer(1, 8), flavor = flavor }), rate = 6, returns = "{ readyAt: number }" },
	["Ranch.Harvest"] = {
		schema = T.struct({ plot = T.optional(T.integer(1, 8)) }),
		rate = 6,
		returns = "{ food: { [flavor]: number } }  -- nil plot = all",
	},

	-- Welcome Back (S3) ------------------------------------------------------------
	["WelcomeBack.Claim"] = { schema = T.struct({ double = T.boolean }), rate = 1, returns = "{ coins: number }" },

	-- Expeditions (S4) ------------------------------------------------------------
	["Expeditions.SetSquad"] = { schema = T.struct({ ids = squad }), rate = 4, returns = "nil" },
	["Expeditions.Fight"] = {
		schema = T.struct({ region = regionId, stage = stage, retry = T.optional(T.boolean) }),
		rate = 1,
		returns = "{ win: boolean, replay: BattleReplay, rewards: { Reward }, bounty: string? }",
	},
	["Expeditions.Start"] = {
		schema = T.struct({ slot = T.integer(1, 4), region = regionId, stage = stage, duration = duration, squad = squad }),
		rate = 3,
		returns = "{ endsAt: number }",
	},
	["Expeditions.Claim"] = { schema = T.struct({ slot = T.integer(1, 4) }), rate = 3, returns = "{ rewards: { Reward } }" },
	["Expeditions.ClaimAll"] = { schema = T.none, rate = 2, returns = "{ rewards: { Reward } }" },
	["Expeditions.Recall"] = {
		schema = T.struct({ slot = T.integer(1, 4) }),
		rate = 2,
		returns = "{ rewards: { Reward } }  -- partial loot, no duration bonus",
	},
	["Expeditions.OpenCaravan"] = {
		schema = T.struct({ region = regionId, stage = stage, duration = T.enum({ "14400", "28800" }) }),
		rate = 1,
		returns = "{ caravan: string }",
	},
	["Expeditions.JoinCaravan"] = { schema = T.struct({ caravan = id, slot = T.integer(1, 4), squad = squad }), rate = 2, returns = "nil" },
	["Expeditions.LeaveCaravan"] = { schema = T.struct({ caravan = id }), rate = 2, returns = "nil" },
	["Expeditions.LaunchCaravan"] = { schema = T.struct({ caravan = id }), rate = 1, returns = "{ endsAt: number }" },

	-- Boss (S4) -------------------------------------------------------------------
	["Boss.Join"] = { schema = T.none, rate = 1, returns = "nil" },
	["Boss.Cheer"] = { schema = T.struct({ taps = T.integer(1, Config.Boss.MaxTapsPerRequest) }), rate = 3, returns = "{ cheer: number }" },
	-- Titan (glow-up TT): a scheduled, cross-server titan invasion, on the same unlock as Boss.
	["Titan.Join"] = { schema = T.none, rate = 1, returns = "nil" },
	["Titan.Cheer"] = {
		schema = T.struct({ taps = T.integer(1, Config.Titan.MaxTapsPerRequest) }),
		rate = 3,
		returns = "{ cheer: number }",
	},

	-- Breeding (S5) ---------------------------------------------------------------
	["Breeding.Start"] = { schema = T.struct({ pod = T.integer(1, 2), a = id, b = id }), rate = 2, returns = "{ endsAt: number }" },
	["Breeding.Claim"] = {
		schema = T.struct({ pod = T.integer(1, 2) }),
		rate = 2,
		returns = "{ monster: Monster, hybridDiscovered: boolean, surges: number, targetMet: boolean }",
	},
	["Breeding.Cancel"] = { schema = T.struct({ pod = T.integer(1, 2) }), rate = 1, returns = "nil  -- fee is not refunded" },
	-- 3.9: the planner's goal; no stat clears it (grades C/B/A/S, checked by the handler too)
	["Breeding.SetTarget"] = {
		schema = T.struct({
			stat = T.optional(T.enum(Config.Genetics.Stats)),
			grade = T.optional(T.enum(Config.Breeding.TargetGrades)),
		}),
		rate = 2,
		returns = "{ target: { stat, grade } | false }",
	},

	-- Ranch Jobs (3.7) · see Config/Jobs and Logic/Jobs ---------------------------------
	["Jobs.Assign"] = {
		schema = T.struct({
			slot = T.integer(1, Config.Jobs.MaxSlots),
			job = T.enum(Config.Jobs.Ids),
			id = id,
			flavor = T.optional(flavor),
		}),
		rate = 2,
		returns = "nil",
	},
	["Jobs.Recall"] = { schema = T.struct({ slot = T.integer(1, Config.Jobs.MaxSlots) }), rate = 2, returns = "{ rewards: { Reward } }" },
	["Jobs.Collect"] = { schema = T.none, rate = 1, returns = "{ rewards: { Reward } }" },
	["Jobs.SetFlavor"] = {
		schema = T.struct({ slot = T.integer(1, Config.Jobs.MaxSlots), flavor = flavor }),
		rate = 2,
		returns = "{ rewards: { Reward } }  -- the forager's stored food, paid before the change",
	},

	-- Kitchen & Pantry (3.10) · see Config/Kitchen and Logic/Kitchen -------------------
	["Kitchen.Cook"] = {
		schema = T.struct({ recipe = T.key(Config.Kitchen.ById), slot = T.optional(T.integer(1, Config.Kitchen.MaxSlots)) }),
		rate = 3,
		returns = "{ slot: number, readyAt: number }",
	},
	["Kitchen.Collect"] = { schema = T.none, rate = 2, returns = "{ dishes: { [dishId]: number } }" },
	["Kitchen.Serve"] = {
		schema = T.struct({ id = id, dish = T.key(Config.Kitchen.ById) }),
		rate = 4,
		returns = "{ effect: 'meals'|'mood'|'bond'|'job'|'loot'|'royal' }",
	},
	["Kitchen.PlantGolden"] = { schema = T.struct({ plot = T.integer(1, 8) }), rate = 3, returns = "{ readyAt: number }" },
	-- Fishing Pond (3.10) · see Config/Fishing and Logic/Fishing -------------------------
	["Fishing.Start"] = {
		schema = T.none,
		rate = 1,
		returns = "{ run: number, seed: number, bonus: number, season: string, duration: number, casts: number, bait: number }",
	},
	["Fishing.Finish"] = {
		schema = T.struct({
			run = T.integer(1),
			inputs = T.array(T.struct({ t = T.number(0, Config.Fishing.Duration), down = T.boolean }), Config.Fishing.MaxInputs),
		}),
		rate = 1,
		returns = "{ caught, fish, rarity, weight, time, rewards: { Reward }, best, first }",
	},
	["Fishing.Sell"] = {
		schema = T.struct({ fish = T.key(Config.Fishing.ById), amount = T.integer(1, 9999) }),
		rate = 4,
		returns = "{ coins: number }",
	},
	["Fishing.SetBuddy"] = { schema = T.struct({ id = id }), rate = 2, returns = "nil" },
	-- Dig Site (3.11) · see Config/DigSite and Logic/DigSite ------------------------------
	["DigSite.Start"] = {
		schema = T.none,
		rate = 2,
		returns = "{ dig: number, left: number, tiles: { DugTile }, digs: number, shovels: number, resumed: boolean }",
	},
	["DigSite.Tap"] = {
		schema = T.struct({ dig = T.integer(1), tile = T.integer(1, Config.DigSite.Tiles) }),
		rate = 6,
		returns = "{ tile, find: { kind, fossil?, piece?, duplicate?, complete?, id?, amount? }?, hint, left, done, rewards: { Reward }, missed: { number }? }",
	},
	-- Museum Exhibits (3.12) · see Config/Exhibits and Logic/Exhibits ------------------------
	["Exhibits.Donate"] = {
		schema = T.struct({ set = T.enum(Config.Exhibits.Ids), item = T.string(48, 1) }),
		rate = 6,
		returns = "{ set: string, item: string }",
	},
	["Exhibits.Claim"] = {
		schema = T.struct({ set = T.enum(Config.Exhibits.Ids) }),
		rate = 2,
		returns = "{ set: string, step: number, rewards: { Reward }, title: itemId? }",
	},

	-- Observatory & Star Charts (3.12) · see Config/Observatory and Logic/Observatory ------
	["Observatory.Start"] = {
		schema = T.struct({ chart = T.key(Config.Observatory.ById) }),
		rate = 2,
		returns = "{ id: number, chart: string, stars: { { x: number, y: number } }, order: { number }, left: number, limit: number }",
	},
	["Observatory.Submit"] = {
		schema = T.struct({
			id = T.integer(1),
			taps = T.array(
				T.struct({ star = T.integer(1, Config.Observatory.MaxStars), t = T.number(0, 600) }),
				Config.Observatory.MaxStars,
				1
			),
		}),
		rate = 2,
		returns = "{ success: boolean, why: string?, chart: string, progress: number, charted: boolean, left: number }",
	},
	-- Bug Catching Meadow (3.13) · see Config/Bugs and Logic/Bugs --------------------------
	["Bugs.Start"] = {
		schema = T.none,
		rate = 2,
		returns = "{ id: number, path: { delay, duration, twist, freq, bob, phase, total }, left: number, lure: number }",
	},
	["Bugs.Submit"] = {
		schema = T.struct({ id = T.integer(1), t = T.number(0, Config.Bugs.MaxT) }),
		rate = 2,
		returns = "{ caught: boolean, bug: string?, rarity: number?, first: boolean, left: number }",
	},
	["Bugs.Lure"] = { schema = T.none, rate = 2, returns = "{ lure: number }" },
	["Bugs.Sell"] = {
		schema = T.struct({ bug = T.key(Config.Bugs.ById), amount = T.integer(1, 9999) }),
		rate = 4,
		returns = "{ coins: number }",
	},
	-- Trial Tower (3.12) · see Config/TrialTower and Logic/TrialTower ------------------------
	["TrialTower.Fight"] = {
		schema = T.none,
		rate = 2,
		returns = "{ win, floor, best, record, replay: BattleReplay, rewards: { Reward }, left, retries, spent: 'attempt' | 'retry' | nil }",
	},

	-- Treasure Maps (3.13) · see Config/TreasureMaps and Logic/TreasureMaps ----------------
	["TreasureMaps.Dig"] = {
		schema = T.struct({ map = T.integer(1) }),
		rate = 2,
		returns = "{ win, map, region, replay: BattleReplay, rewards: { Reward }, maps }",
	},

	-- Weekly goals (3.8) · see Config/Weekly and Logic/Weekly --------------------------
	["Weekly.Claim"] = {
		schema = T.struct({ step = T.integer(1, #Config.Weekly.Chest) }),
		rate = 2,
		returns = "{ rewards: { Reward } }",
	},
	-- Gene Lab (3.10) · see Config/GeneLab and Logic/GeneLab ------------------------------------
	-- Tune: the weaker gene of `stat` on an owned, free Adult gains +1 on a seeded success roll.
	["GeneLab.Tune"] = {
		schema = T.struct({ id = id, stat = T.enum(Config.Genetics.Stats) }),
		rate = 2,
		returns = "{ success: boolean, stat: string, gene: number, cost: number, chance: number, tunesLeft: number }",
	},
	-- Lock: the Adult's next baby gets its better gene of `stat` (Star Shards, replaces a lock).
	["GeneLab.Lock"] = {
		schema = T.struct({ id = id, stat = T.enum(Config.Genetics.Stats) }),
		rate = 2,
		returns = "{ stat: string, cost: number }",
	},
	-- Travelling Merchant (3.11) · see Config/Merchant and Logic/Merchant ----------------------
	-- Buy: one of this visit's offers, paid the `pay`-th way (all or nothing), up to its limit.
	["Merchant.Buy"] = {
		schema = T.struct({ offer = T.enum(Config.Merchant.Ids), pay = T.integer(1, 2) }),
		rate = 3,
		returns = "{ offer: string, pay: string, amount: number, bought: number, left: number, total: number? }",
	},
	-- Reroll: a Trait Scroll rerolls one visible trait of an owned, free monster.
	["Merchant.Reroll"] = {
		schema = T.struct({ id = id, slot = T.integer(1, Config.Traits.VisibleSlots) }),
		rate = 2,
		returns = "{ trait: number, old: number, scrolls: number }",
	},

	-- Dojo (3.11) · see Config/Techniques and Logic/Dojo ------------------------------------------
	-- Train: an owned, free Adult learns (lv 1) or levels up a technique of its element(s).
	["Dojo.Train"] = {
		schema = T.struct({ id = id, tech = T.enum(Config.Techniques.Ids) }),
		rate = 2,
		returns = "{ tech: string, lv: number, cost: number, readyAt: number }",
	},
	-- Forget: drops a learned technique (no refund).
	["Dojo.Forget"] = {
		schema = T.struct({ id = id, tech = T.enum(Config.Techniques.Ids) }),
		rate = 2,
		returns = "{ tech: string }",
	},
	-- Collect: the finished training lands on the monster's `tech`.
	["Dojo.Collect"] = { schema = T.none, rate = 2, returns = "{ id: string, tech: string, lv: number }" },

	-- Apiary & Honey (3.12) · see Config/Apiary and Logic/Apiary ----------------------------------
	-- Assign: a free Adult from the barn tends an open, empty beehive (busy tag "apiary").
	["Apiary.Assign"] = { schema = T.struct({ hive = T.integer(1, Config.Apiary.MaxHives), id = id }), rate = 2, returns = "nil" },
	-- Unassign: collects that hive's honey and frees its keeper.
	["Apiary.Unassign"] = {
		schema = T.struct({ hive = T.integer(1, Config.Apiary.MaxHives) }),
		rate = 2,
		returns = "{ honey: { [kind]: number } }",
	},
	-- Collect: every hive's whole honey (and any Royal Jelly found) into the store.
	["Apiary.Collect"] = { schema = T.none, rate = 1, returns = "{ honey: { [kind]: number } }" },
	-- Sell: honey or Royal Jelly for coins (Config.Apiary.SellSeconds of ranch income each).
	["Apiary.Sell"] = {
		schema = T.struct({ kind = T.enum(Config.Apiary.AllIds), amount = T.integer(1, Config.Apiary.StoreCap) }),
		rate = 4,
		returns = "{ coins: number }",
	},

	-- Stray Monsters (3.13) · see Config/Strays and Logic/Strays ----------------------------------
	["Strays.Start"] = {
		schema = T.struct({ slot = T.integer(0) }),
		rate = 2,
		returns = "{ slot: number, line: string, rarity: number, favourite: string, hints: { string } }  -- uses the stray's one attempt",
	},
	["Strays.Submit"] = {
		schema = T.struct({
			slot = T.integer(0),
			choices = T.array(T.enum({ "wait", table.unpack(Config.Food.Ids) }), Config.Strays.Rounds, Config.Strays.Rounds),
		}),
		rate = 2,
		returns = "{ befriended: boolean, correct: number, answers: { string }, line: string, rarity: number, id: string?, gene: string? }",
	},
	-- Hot Springs & Spa (3.13) · see Config/Spa and Logic/Spa ----------------------------------
	-- Soak: a free Teen/Adult from the barn soaks in an open, empty pool (busy tag "spa"); the bath
	-- salt (honey through the Apiary + food) is paid now.
	["Spa.Soak"] = {
		schema = T.struct({ pool = T.integer(1, Config.Spa.MaxPools), id = id, soak = T.enum(Config.Spa.Ids) }),
		rate = 2,
		returns = "{ endsAt: number }",
	},
	-- Collect: a finished soak frees the monster and starts its buff (Config.Spa.BuffHours).
	["Spa.Collect"] = {
		schema = T.struct({ pool = T.integer(1, Config.Spa.MaxPools) }),
		rate = 2,
		returns = "{ soak: string, endsAt: number }",
	},
	-- Cancel: ends a soak early; the salt is lost.
	["Spa.Cancel"] = { schema = T.struct({ pool = T.integer(1, Config.Spa.MaxPools) }), rate = 2, returns = "nil" },

	-- Ranch Orders (3.8) · see Config/Orders and Logic/Orders --------------------------------
	["Orders.Fill"] = {
		schema = T.struct({ index = T.integer(1, Config.Orders.PerDay + 1), id = T.optional(id) }), -- 3.9: PerDay + 1 is the favourite buyer order
		rate = 2,
		returns = "{ rewards: { Reward } }  -- id: the monster a monster order takes",
	},
	["Orders.Reroll"] = { schema = T.struct({ index = T.integer(1, Config.Orders.PerDay) }), rate = 1, returns = "nil" },

	-- Social (S5) ------------------------------------------------------------------
	["Social.Pet"] = { schema = T.struct({ owner = T.userId, id = id }), rate = 4, returns = "{ friendship: number, left: number }" },
	["Social.Like"] = { schema = T.struct({ owner = T.userId }), rate = 2, returns = "{ likes: number }" },

	-- Trade (S5) ------------------------------------------------------------------
	["Trade.Request"] = { schema = T.struct({ target = T.userId }), rate = 1, returns = "nil" },
	["Trade.Respond"] = { schema = T.struct({ from = T.userId, accept = T.boolean }), rate = 2, returns = "nil" },
	["Trade.SetOffer"] = {
		schema = T.struct({ items = T.array(T.struct({ kind = T.enum({ "monster", "egg" }), id = id }), Config.Social.Trade.maxItems) }),
		rate = 4,
		returns = "nil",
	},
	["Trade.SetReady"] = { schema = T.struct({ ready = T.boolean }), rate = 4, returns = "nil" },
	["Trade.Confirm"] = { schema = T.none, rate = 2, returns = "nil" },
	["Trade.Cancel"] = { schema = T.none, rate = 2, returns = "nil" },

	-- Quests (S6) -----------------------------------------------------------------
	["Quests.ClaimDaily"] = { schema = T.struct({ index = T.integer(1, 5) }), rate = 2, returns = "{ rewards: { Reward } }" },
	["Quests.ClaimAchievement"] = { schema = T.struct({ id = id }), rate = 2, returns = "{ rewards: { Reward } }" },
	["Quests.Ack"] = { schema = T.struct({ step = id }), rate = 2, returns = "nil  -- acknowledges an `ack` tutorial step" },
	["Quests.ClaimPass"] = {
		schema = T.struct({ tier = T.integer(1, 100), track = T.enum({ "free", "premium" }) }),
		rate = 3,
		returns = "{ rewards: { Reward } }",
	},
	["Quests.Redeem"] = { schema = T.struct({ code = T.string(30, 1) }), rate = 1, returns = "{ rewards: { Reward } }" },

	-- Clubs (S5, update 1.2) ------------------------------------------------------------
	["Clubs.Create"] = {
		schema = T.struct({
			name = T.string(40, 1),
			tag = T.string(8, 1),
			color = T.integer(1, #Config.Clubs.Colors),
			emblem = T.key(Config.Clubs.EmblemById),
			open = T.boolean,
		}),
		rate = 0.2,
		returns = "{ id: string }  -- the new club's code; costs Config.Clubs.CreateCost",
	},
	["Clubs.Join"] = { schema = T.struct({ code = T.string(12, 1) }), rate = 0.5, returns = "{ id, name }" },
	["Clubs.JoinPlayer"] = {
		schema = T.struct({ userId = T.userId }),
		rate = 0.5,
		returns = "{ id, name }  -- an open club of a player here",
	},
	["Clubs.Leave"] = { schema = T.none, rate = 0.5, returns = "nil" },
	["Clubs.Kick"] = { schema = T.struct({ userId = T.userId }), rate = 1, returns = "nil" },
	["Clubs.SetRole"] = {
		schema = T.struct({ userId = T.userId, role = T.enum({ "owner", "officer", "member" }) }),
		rate = 1,
		returns = "nil  -- owner only; 'owner' hands the club over",
	},
	["Clubs.Settings"] = {
		schema = T.struct({
			open = T.optional(T.boolean),
			color = T.optional(T.integer(1, #Config.Clubs.Colors)),
			emblem = T.optional(T.key(Config.Clubs.EmblemById)),
		}),
		rate = 1,
		returns = "nil",
	},
	["Clubs.ClaimGoal"] = { schema = T.struct({ goal = T.key(Config.Clubs.GoalById) }), rate = 2, returns = "{ rewards: { Reward } }" },
	["Clubs.AttackBoss"] = { schema = T.none, rate = 1, returns = "{ damage: number, hp: number }" },
	["Clubs.ClaimBoss"] = { schema = T.none, rate = 1, returns = "{ rewards: { Reward } }" },
	["Clubs.ClaimWar"] = { schema = T.none, rate = 1, returns = "{ league: string, rewards: { Reward } }" },
	["Clubs.SetBanner"] = {
		schema = T.struct({ design = T.string(40) }),
		rate = 1,
		returns = "{ banner: { design, name, shape, color, color2 } | false }",
	},
	["Clubs.Refresh"] = { schema = T.none, rate = 0.2, returns = "nil  -- re-reads (and writes) your club now" },

	-- Market (S5, update 1.3) · see Config/Market and ARCHITECTURE §8 -------------------
	["Market.List"] = {
		schema = T.struct({
			kind = T.enum({ "monster", "egg" }),
			id = id,
			price = T.integer(Config.Market.MinPrice, Config.Market.MaxPrice),
			club = T.optional(T.boolean),
		}),
		rate = 1,
		returns = "{ listing: Listing }  -- the item leaves your profile (escrow)",
	},
	["Market.Cancel"] = {
		schema = T.struct({ listing = T.string(40, 1) }),
		rate = 2,
		returns = "{ returned: boolean }  -- false: it went to your mailbox",
	},
	["Market.Buy"] = {
		schema = T.struct({ listing = T.string(40, 1), price = T.integer(Config.Market.MinPrice, Config.Market.MaxPrice) }),
		rate = 2,
		returns = "{ kind: string, id: string }  -- the new monster or egg id; `price` must match the listing",
	},
	["Market.Browse"] = {
		schema = T.struct({
			kind = T.optional(T.enum({ "monster", "egg" })),
			key = T.optional(T.string(40, 3)),
			sort = T.optional(T.enum({ "price", "-price", "new" })),
			club = T.optional(T.boolean),
			page = T.optional(T.integer(1, 50)),
		}),
		rate = 3,
		returns = "{ listings: { Listing }, page: number, more: boolean }",
	},
	["Market.Mine"] = { schema = T.none, rate = 2, returns = "{ listings: { Listing } }" },
	["Market.Collect"] = { schema = T.none, rate = 1, returns = "{ coins: number, items: { { kind, id } }, left: number }" },
	["PriceHistory.Get"] = {
		schema = T.struct({ key = T.string(40, 3) }),
		rate = 3,
		returns = "{ key, days = { { day, count, low, high, avg } }, last: number?, suggest: number? }  -- oldest day first; club sales excluded",
	},

	-- Monetization (S6) ------------------------------------------------------------
	["Monetization.RefreshPasses"] = {
		schema = T.none,
		rate = 0.2,
		returns = "{ passes: { [key]: boolean } }  -- after a client purchase prompt closes",
	},
	-- Asked before a product prompt: fails with why it can't be bought now (owned, off season).
	["Monetization.CanBuy"] = { schema = T.struct({ product = T.key(Config.Monetization.ProductByKey) }), rate = 2, returns = "nil" },
	-- VIP Rancher: one crate per UTC day (Config.Monetization.VipCrate); also fires Rewards.Granted.
	["Monetization.ClaimVipCrate"] = { schema = T.none, rate = 1, returns = "{ rewards: { Reward }, day: number }" },

	-- Login streak + reminders (glow-up) ---------------------------------------------
	["LoginStreak.Claim"] = {
		schema = T.none,
		rate = 1,
		returns = "{ day, streak, track, shieldUsed, restarted, milestone: number (0 = none), items: { Reward } }",
	},
	["Reminders.SetOptIn"] = { schema = T.struct({ on = T.boolean }), rate = 1, returns = "{ on: boolean }" },

	-- Mastery (3.3 endgame, Config/Mastery) --------------------------------------------------
	-- Rerolls one visible trait slot for Star Shards (a seeded roll; odds in Logic/Mastery).
	["Mastery.Reroll"] = {
		schema = T.struct({ id = id, slot = T.integer(1, Config.Traits.VisibleSlots + 1) }),
		rate = 2,
		returns = "{ trait: number, cost: number, rerolls: number }",
	},
	["Mastery.Buy"] = {
		schema = T.struct({ item = T.key(Config.Mastery.ShopById) }),
		rate = 2,
		returns = "{ item: string, level: number }",
	},
	-- item "" takes the kind off.
	["Mastery.Equip"] = {
		schema = T.struct({ kind = T.enum(Config.Mastery.EquipKinds), item = T.string(40, 0) }),
		rate = 3,
		returns = "nil",
	},

	-- Community (glow-up L) · Config.Community, Systems/Community -----------------------------
	-- A trick by the player's nearest own pen monster; everyone on the server sees Community.Trick.
	["Community.Trick"] = {
		schema = T.struct({ id = id, trick = T.key(Config.Community.TrickById) }),
		rate = 1,
		returns = "{ state: string }",
	},
	["Community.ClaimGroup"] = { schema = T.none, rate = 0.5, returns = "{ rewards: { Reward } }  -- once per account, group members" },
	["Community.ClaimPremium"] = { schema = T.none, rate = 0.5, returns = "{ rewards: { Reward } }  -- once per UTC day, Premium" },
	["Community.Balcony"] = { schema = T.struct({ enter = T.boolean }), rate = 1, returns = "nil  -- VIP balcony up / down" },

	-- Gifts (glow-up L) · Config.Community.Gifts, Systems/Gifts --------------------------------
	-- Two steps: Prepare checks everything and returns a token for the confirm dialog; Send spends it.
	["Gifts.Prepare"] = {
		schema = T.struct({
			to = T.userId,
			kind = T.enum(Config.Community.Gifts.kinds),
			item = T.string(40, 1),
			amount = T.integer(1, Config.Community.Gifts.maxFood),
		}),
		rate = 2,
		returns = "{ token: string, name: string|false, kind, item, amount, left: number }",
	},
	["Gifts.Send"] = { schema = T.struct({ token = T.string(40, 1) }), rate = 1, returns = "{ left: number }" },
	-- Picks the friend a Ranch Pass gift (product ranchPassGift) goes to; then Monetization.CanBuy.
	["Gifts.PassTarget"] = { schema = T.struct({ to = T.userId }), rate = 1, returns = "{ name: string|false }" },

	-- Companions (glow-up T) · Config.Companions, Systems/Companions -----------------------------
	-- The monsters walking with the player, in formation order ({} sends them all home).
	["Companions.Set"] = {
		schema = T.struct({ ids = T.array(id, Config.Companions.MaxSlots, 0) }),
		rate = 2,
		returns = "{ ids: { monsterId } }",
	},

	-- Decor placement (glow-up Z) · Config/Decor, Logic/DecorLayout, Systems/Decor -----------------
	-- The whole plot layout from placement mode; the server re-checks ownership, bounds, overlaps, cap.
	["Decor.Save"] = {
		schema = T.struct({
			layout = T.array(
				T.struct({
					id = T.key(Config.Decor.ById),
					x = T.integer(-64, 64),
					z = T.integer(-64, 64),
					rot = T.integer(0, 7),
				}),
				Config.Decor.Layout.capMax,
				0
			),
		}),
		rate = 0.5,
		returns = "{ count: number }",
	},

	-- Codex milestones (glow-up O) · Config/Codex, Logic/Codex, Systems/Codex -----------------------
	-- Each milestone once per account; gems via Rewards.Granted, titles and the aura via Mastery.
	["Codex.Claim"] = {
		schema = T.struct({ milestone = T.string(48, 1) }),
		rate = 2,
		returns = "{ milestone: string, gems: number, items: { itemId } }",
	},

	-- Bond (glow-up Q) · Config.Bond, Systems/Bond ---------------------------------------------
	-- A finished care gesture on an own pen monster; the kind must be off its cooldown for that monster.
	["Bond.Care"] = {
		schema = T.struct({ id = id, kind = T.enum(Config.Bond.KindIds) }),
		rate = 1,
		returns = "{ hearts: number, points: number, gained: boolean, learned: trickId|false }",
	},

	-- Postcards (glow-up X) · Config/Postcards, Logic/Postcards, Systems/Postcards --------------
	-- ★ keeps a postcard in the album for good (at most Config.Postcards.maxFavourites).
	["Postcards.Favourite"] = { schema = T.struct({ card = id, on = T.boolean }), rate = 3, returns = "{ fav: boolean, kept: boolean }" },
	-- An own postcard to a Roblox friend's album (Gifts' sender gates, Config.Postcards.Send caps).
	["Postcards.Send"] = { schema = T.struct({ card = id, to = T.userId }), rate = 1, returns = "{ left: number }" },
	-- Visits (glow-up Y) · Config.Visits, Systems/Visits ---------------------------------------
	-- A Roblox friend's ranch: here (plot), their server (teleport) or their snapshot (showcase).
	["Visits.Visit"] = {
		schema = T.struct({ userId = T.userId, snapshot = T.optional(T.boolean) }),
		rate = 0.5,
		returns = "{ mode: 'here'|'teleport'|'showcase', plot: number?, name: string? }",
	},
	["Visits.Leave"] = { schema = T.none, rate = 2, returns = "nil  -- close the Visiting Showcase" },
	-- Like the ranch in the showcase (mailed to its owner); once per ranch per UTC day.
	["Visits.Like"] = { schema = T.none, rate = 1, returns = "{ paid: boolean, counted: boolean }" },
	-- Live races (glow-up LR) · Config.LiveRace, Logic/LiveRace, Systems/LiveRace -------------------
	-- Join rides the current mount (Riding); Progress reports the rider's position, the server checks it.
	["LiveRace.Join"] = { schema = T.none, rate = 1, returns = "{ heat: number, lane: number }" },
	["LiveRace.Leave"] = { schema = T.none, rate = 1, returns = "nil" },
	["LiveRace.Progress"] = {
		schema = T.struct({ heat = T.integer(1), x = T.number(-2000, 2000), z = T.number(-2000, 2000), drift = T.boolean }),
		rate = 8,
		returns = "{ accepted: boolean, x, z, progress, lap, meter, finished: boolean }",
	},
	["LiveRace.Jump"] = { schema = T.struct({ heat = T.integer(1) }), rate = 4, returns = "{ ok: boolean }" },
	["LiveRace.Boost"] = { schema = T.struct({ heat = T.integer(1) }), rate = 2, returns = "{ meter: number, seconds: number }" },
	-- Racing gear (glow-up LR) · Systems/RaceGear: cosmetic; item "" takes the kind off.
	["RaceGear.Equip"] = {
		schema = T.struct({ kind = T.enum(Config.LiveRace.GearKinds), item = T.string(40, 0) }),
		rate = 3,
		returns = "nil",
	},

	-- R2 Design Weeks (Systems/Workshop/DesignWeek.luau) -------------------------------------
	["Workshop.Enter"] = { schema = T.struct({ design = T.string(40, 3) }), rate = 0.5, returns = "{ design: string, theme: string }" },
	["Workshop.Vote"] = { schema = T.struct({ design = T.string(40, 3) }), rate = 2, returns = "{ votes: number }" },
	["Workshop.Theme"] = { schema = T.none, rate = 1, returns = "{ count: number }" },

	-- R2-STREAMING: added at the end of this table, appended block, not reordering anything above.
	-- Pre-streams the world around a far destination (Sky Islands, the Stampede Arena) before the
	-- client moves its own character there locally, so it never lands in the void. Yields on the
	-- server for Player:RequestStreamAroundAsync; the client awaits the reply before it teleports.
	["World.StreamAround"] = {
		schema = T.struct({ x = T.number(-1000, 1000), y = T.number(-200, 500), z = T.number(-1000, 1000) }),
		rate = 1,
		returns = "nil",
	},

	-- R2-ONBOARDING · tutorial chapter two (Systems/Quests, Config/Quests Tutorial2/ScreenCards/WhatsNew)
	["Quests.Signal"] = {
		schema = T.struct({ id = T.enum({ "open:Care", "open:Decorate", "open:Codex", "open:Boss", "dive" }) }),
		rate = 4,
		returns = "{ first: boolean }  -- a client-observed action with no gameplay bus topic (screen opened, dive)",
	},
	["Quests.AckWhatsNew"] = { schema = T.none, rate = 1, returns = 'nil  -- the one-time "What\'s new" card was acked' },
}

--[[
	Events (server → client). `payload` documents the table shape.
	Clients listen with ctx.Net:On(name, fn). Anything the client must never miss
	(e.g. the Welcome Back summary) is in replicated state instead of an event.
]]
Api.Events = {
	["Kernel.Notify"] = "{ text: string, kind: 'info'|'success'|'error'|'reward' }",
	["Rewards.Granted"] = "{ source: string, items: { Reward } }",
	["Progression.LevelUp"] = "{ level: number, unlocks: { string } }",
	["Eggs.Hatched"] = "{ slot: number, monster: Monster, egg: string }",
	["Monsters.Evolved"] = "{ id: string, fromForm: string, toForm: string, stage: number }",
	["Weather.Mutated"] = "{ id: string, mutation: string, result: 'added'|'combined' }",
	["Boss.Result"] = "{ rank: number, share: number, damage: number, rewards: { Reward }, egg: boolean }",
	["Boss.Starting"] = "{ bossId: string, startsAt: number }  -- to everyone as the lobby opens",
	["Boss.Started"] = "{ bossId: string, startsAt: number, endsAt: number }  -- to everyone: the horn",
	["Titan.Result"] = "{ won: boolean, damage: number, rewards: { Reward }, egg: boolean }",
	["Titan.Starting"] = "{ titanId: string, startsAt: number }  -- to everyone as the lobby opens",
	["Titan.Started"] = "{ titanId: string, startsAt: number, endsAt: number }  -- to everyone: the horn",
	["Social.Broadcast"] = "{ kind: string, text: string, userId: number, appearance: Appearance? }",
	["Trade.Incoming"] = "{ from: number, name: string }",
	["Trade.Completed"] = "{ received: { { kind: string, appearance: Appearance? } } }",
	["Quests.StepDone"] = "{ step: string, rewards: { Reward } }",
	["HallOfFame.Retired"] = "{ appearance: Appearance, stardust: number }",
	["Raids.Result"] = "{ raid: string, replay: BattleReplay, win: boolean, rewards: { Reward } }",
	["Market.MailCollected"] = "{ coins: number, items: { { kind, id } }, sold: { { key, price, proceeds, name? } }, returned: number }",
	["Community.Trick"] = "{ owner: number, id: string, trick: string }  -- to everyone on the server",
}

--[[
	Replicated state (read-only on the client). Root paths:
	  profile.<SystemName>.*   the player's own save section of each system
	  session.<SystemName>.*   per-player data that is not saved
	  global.<SystemName>.*    server-wide data, the same for every player

	Declared roots per system (the kernel only lets a system write under its own name):
]]
Api.State = {
	profile = {
		Currency = "{ coins, gems, stardust, friendship, treats, ribbons, tokens = { [eventId]: n }, food = { sweet, spicy, savory, sour } }",
		Progression = "{ level, xp }",
		Settings = "{ music, sfx, lowGraphics, hideBroadcasts, language, graphics, colorBlind, textSize, reducedMotion }",
		Monsters = "{ list = { [id]: Monster }, codex = { [lineId]: { forms = { [formId]: true }, variants = { [n]: true }, count } }, nextId }",
		HallOfFame = "{ entries = { Statue }, legacy = { [element]: pct }, upgrades = { [upgradeId]: level }, starShards }",
		Rebirth = "{ stars, skills = { [skillId]: level }, lastAt, dust }",
		Eggs = "{ list = { [id]: { type, source, t } }, slots = { { egg: id|false, type: string|false, startedAt, endsAt } }, nextId, pity = { starlit, royal } }",
		Shop = "{ window, bought = { [eggType]: n }, decor = { [decorId]: n owned }, themes = { [themeId]: true } }",
		Ranch = "{ pens = { Pen }, incubatorTier, barnTier, garden = { tier, plots = { { flavor|false, readyAt } } } }",
		Expeditions = "{ cleared = { [regionId]: highestStage }, slots = { Slot }, squad = { id }, bounty = { week, list = { { region, stage, name, line, seed, done } }, count } }",
		Breeding = "{ pods = { Pod }, daily = { day, counts = { [monsterId]: n } }, discovered = { [lineId]: true }, target = { stat, grade } | false, milestones = { [stat]: grade } }",
		Jobs = "{ slots = { { job, monster, since, carry, rolled, flavor, seed } } }  -- see Logic/Jobs",
		GeneLab = "{ day, tunes, attempts }  -- 3.10: tunes used on UTC `day`, lifetime attempts (the roll seed)",
		Dojo = "{ training = false | { id, tech, lv, startedAt, readyAt }, trained }  -- 3.11: the Dojo mat (Logic/Dojo)",
		Fishing = "{ day, casts, bait, fish = { [fishId]: n }, log = { [fishId]: { n, best } }, buddy, week, weekBest, weekFish, total, best }  -- 3.10",
		DigSite = "{ day, digs, shovels, n, open = false | { id, left, tiles = { { t, hint?, kind?, fossil?, piece?, id?, amount?, duplicate? } } }, pieces = { [fossilId]: { [pieceId]: true } }, total }  -- 3.11 (secret is private)",
		Observatory = "{ night, used, n, charts = { [chartId]: observations }, seen }  -- 3.12 (secret is private)",
		Strays = "{ tried, seen, day, adopted, met = { [lineId]: n }, friends = { [lineId]: n }, total }  -- 3.13: Stray Monsters (secret is private)",
		Bugs = "{ day, swings, n, lure, jar = { [bugId]: n }, log = { [bugId]: n }, total }  -- 3.13 (secret is private)",
		Exhibits = "{ filled = { [setId]: { [itemId]: true } }, paid = { [setId]: step } }  -- 3.12: Museum Exhibits",
		TrialTower = "{ week, best, record, day, used, retries, paid = { [floor]: true }, fights, cleared }  -- 3.12, see Logic/TrialTower",
		TreasureMaps = "{ pieces, maps = { { id, region, stage, seed } }, made, rolls, digs, opened }  -- 3.13, see Logic/TreasureMaps",
		Weekly = "{ week, goals = { { id, progress } }, claimed = { bool, bool, bool } }  -- 3.8, see Logic/Weekly",
		Kitchen = "{ slots = { { recipe, startedAt, readyAt } }, pantry = { [dishId]: n }, golden, seeds, harvests, boosts = { [monsterId]: { job = { { from, to } }, loot } }, cooked }  -- 3.10, see Logic/Kitchen",
		Orders = "{ day, list = { { id, kind, stat?, grade?, twoStats?, genesMin?, food?, amount?, difficulty, seed, egg?, buyer, favourite?, filled } }, rerolls, rep = { [buyerId] = points }, gifts = { [buyerId] = level }, favDay }  -- see Logic/Orders",
		Social = "{ day, petsGiven, likesGiven = { ['u'..userId]: true }, likes }",
		Quests = "{ tutorial = { step, progress }, daily = { day, list = { { id, progress, claimed } } }, achievements = { [id]: { progress, claimed } }, codes = { [code]: true }, pass, passCredit }",
		Monetization = "{ ads = { day, counts = { [placement]: n } }, once = { [productKey]: true }, vip = { day, opened } }",
		Leaderboards = "{ week, stampede }  -- this week's Stampede damage",
		Events = "{ event, day, earned, login }  -- event tokens earned today (daily cap)",
		EggHunt = "{ round, found = { spotIndex }, day, finds, total }",
		Accessories = "{ owned = { [accessoryId]: n } }  -- in storage; worn ones are Monster.acc",
		Contests = "{ shows, wins, podiums, best, votes }",
		SkyIslands = "{ taken = { [crystalIndex as string]: unix }, day, count, total }",
		Surf = "{ best, runs }",
		Racing = "{ day, rewarded, week, cup, races, wins, best, bestDay, bestToday }",
		Workshop = "{ designs = { designId }, made = { week, n }, copies = { [designId]: { n, name, shape, slot, color, color2, creatorName } }, liked = { [designId]: true }, next }",
		Arena = "{ defense = { id }, attempts = { day, n }, week, bestTier, lastTier, claimed, seasonOf, seasonBest, seasonPaid }",
		Raids = "{ day, rewarded, wins, runs }",
		Market = "{ listings = { listingId }, stats = { sold, bought, earned, spent } }",
		Clubs = "{ id: string|false, claimed = { week, goals = { [goalId]: true }, boss }, attacks = { day, n }, war = { day, n, claimed } }",
		LoginStreak = "{ last, streak, pos, track, cycles, total, best, shield, shieldWeek, savedDay }  -- see Logic/LoginStreak",
		Reminders = "{ on: boolean, asked: boolean, askedAt, stampede: boolean }",
		Mastery = "{ level, xp, total, lines = { [lineId]: points }, rerolls = { [monsterId]: n }, owned = { [itemId]: true }, perks = { [perkId]: level }, equipped = { aura, flourish, plinth, title }, ladder = { season, xp, line, tier }, week = { id, xp, line } }",
		Community = "{ invitedBy: userId|0, invites = { week, count }, invitesTotal, group: boolean, premiumDay }",
		Gifts = "{ day, sent, to = { ['u'..userId]: n }, totalSent, totalReceived }",
		Companions = "{ ids = { monsterId } }  -- glow-up T: who walks with the player",
		Codex = "{ claimed = { [milestoneId]: unix }, owed = { itemId } }  -- glow-up O (badges private)",
		Bond = "{ list = { [monsterId]: { pts, pet: unix?, brush: unix?, play: unix? } }, cares }  -- see Systems/Bond",
		Postcards = "{ cards = { [cardId]: Card }, seq, day, sent, to = { ['u'..userId]: n }, totalSent, totalReceived }  -- glow-up X (Logic/Postcards)",
		Visits = "{ day, liked = { ['u'..userId]: true }, paidCount, got, week, weekLikes, received }  -- glow-up Y (paid private)",
		Decor = "{ layout = { { id, x, z, rot } }, migrated, starter }  -- glow-up Z: plot-local grid units, rot × 45°",
		RaceGear = "{ owned = { [gearId]: true }, equipped = { saddle, trail, banner }, races, live, podiums, wins, duels }  -- glow-up LR",
		Tourists = "{ slot, count, book = { { at, stars, who, good, gi, bad, bi } } }  -- 3.10: Ranch Tourists (Logic/Tourists)",
		Merchant = "{ visit, bought = { [offerId]: n }, scrolls, rerolls, trades }  -- 3.11: Travelling Merchant (Logic/Merchant)",
		Seasons = "{ last }  -- 3.11: the last Ranch Season this player saw (Logic/Seasons)",
		Apiary = "{ hives = { { monster, at, stored = { [kind]: n } } }, store = { [kind]: n }, collects, made }  -- 3.12: Apiary & Honey (Logic/Apiary)",
		Spa = "{ pools = { { monster, soak, at, endsAt } }, buffs = { [monsterId]: { soak, from, endsAt } }, soaks }  -- 3.13: Hot Springs & Spa (Logic/Spa)",
		-- R2 Design Weeks: added to profile.Workshop (see Api.State.profile.Workshop above).
		Workshop_DesignWeek = "profile.Workshop also has: designWeek = { week, entered: designId|false }, votesToday = { day, n }",
	},
	session = {
		Eggs = "{ slotCount, speed }",
		Ranch = "{ income, rates = { [pen]: coinsPerSec }, caps = { [pen]: seconds }, capacity, used }",
		Breeding = "{ podCount, breedsPerDay }",
		Jobs = "{ slotCount }",
		Kitchen = "{ slotCount, fish, fishing }  -- 3.10: fish = Fishing:FishCount (0 without Fishing); fishing = Fishing is plugged in",
		Apiary = "{ hives, extra }  -- 3.12: open beehives; extra storage hours (Observatory perk hive_hours)",
		Strays = "{ unlocked, nextAt, left, stray = false | { slot, line, rarity, arriveAt, leavesAt, tried } }  -- 3.13: the stray on the plot now (never its mood)",
		Spa = "{ pools, apiary }  -- 3.13: open spa pools; the Apiary is plugged in (bath salts need honey)",
		Merchant = "{ shovels }  -- 3.11: the Dig Site is plugged in and unlocked (the merchant's shovel offers)",
		Monetization = "{ passes = { [passKey]: boolean }, paidRandomAllowed: boolean }",
		Social = "{ friendBoost: number, friendsHere: number }",
		WelcomeBack = "{ pending: boolean, awaySeconds, coins, items = { { kind, text, icon? } } }",
		Trade = "{ status: 'none'|'outgoing'|'incoming'|'open'|'countdown', partner = { userId, name }, mine = TradeSide, theirs = TradeSide, endsAt }",
		Expeditions = "{ caravan = { id, host, region, stage, duration, members = { { userId, name } } }? }",
		Boss = "{ joined: boolean, damage, cheer }",
		Titan = "{ joined: boolean, damage, cheer }",
		Clubs = "{ club: ClubView | false }  -- see Systems/Clubs header",
		Market = "{ mail = { coins, items } }  -- mail waiting that could not be collected yet (e.g. ranch full)",
		Contests = "{ entered: monsterId|false, votes = { [entryIndex]: stars } }  -- this show",
		Riding = "{ mount: monsterId|false, speed: number }",
		Raids = "{ lobby: string|false }",
		TradingHub = "{ ad: adId|false, postedAt }",
		Workshop = "{ tab: 'top'|'new'|'mine', gallery = { { id, name, creatorName, shape, slot, color, color2, likes, copies, mine, liked } }, moderator: boolean, queue = { view + reports, creatorId } }",
		Arena = "{ rating, tier, attemptsLeft, season, candidates = { { name, rating, bot, done, team = { { line, form, look } } } } }",
		Reminders = "{ available: boolean, prompt: boolean }  -- prompt = show Roblox's notification opt-in now",
		Tourists = "{ score, stars, parts = { [categoryId]: 0..1 }, tip, nextAt, unlocked }  -- 3.10: the ranch's Appeal and the next tourist",
		Visits = "{ showcase: RanchSnapshot | false }  -- glow-up Y: the friend's ranch in this player's Visiting Showcase (Logic/Visits)",
		LiveRace = "{ heat: number|false, meter, lap, progress, strikes, finished, dq, result = { place, time, finished, field, rewards, cup, dq }|false }  -- glow-up LR",
		-- R2 Design Weeks: added to session.Workshop (see Api.State.session.Workshop above).
		Workshop_DesignWeek = "session.Workshop also has: theme = { id, name, endsAt, entered: designId|false, votesLeft, entries = { { id, name, creatorName, shape, slot, color, color2, votes, mine, voted } } }, featured = { DesignView + featured: true }",
	},
	global = {
		Shop = "{ window, endsAt, stock = { [eggType]: n } }",
		Weather = "{ id, endsAt, nextRollAt, night: boolean, phaseEndsAt, summonedBy: string? }",
		Boss = "{ state: 'idle'|'lobby'|'active', bossId, startsAt, endsAt, hp, maxHp, board = { { userId, name, damage } }, squads = { { userId, looks = { { line, form, stage, rarity, variant } } } } }",
		Titan = "{ state: 'idle'|'lobby'|'active'|'fallen'|'retreated', titanId, startsAt, endsAt, hp, maxHp, servers, players, participants, poolOk, board = { { userId, name, damage } } }  -- hp/maxHp/servers/players are the SHARED pool; board is this server's top 10",
		Plots = "{ ['1'..'6' as numbers]: PublicPlot }  -- array of 6",
		Expeditions = "{ caravans = { [caravanId]: CaravanLobby } }",
		Events = "{ id: string|false, name, endsAt, token = { name, glyph, color } | false }  -- the running seasonal event",
		EggHunt = "{ active: boolean, round, endsAt, spots = { spotIndex } }  -- eggs hidden this round (Config.EggHunt.Spots)",
		Raids = "{ lobbies = { [lobbyId]: { id, raid, host, hostName, expiresAt, members = { { userId, name, power } } } } }",
		TradingHub = "{ mode: 'main'|'hub', ads = { { id, userId, name, jobId, here, offer = { { kind, appearance?, egg? } }, wants = { wantId }, note, postedAt, expiresAt } }, refreshedAt }",
		Riding = "{ riders = { ['u'..userId]: { appearance, speed } } }",
		Contests = "{ state: 'idle'|'entry'|'runway'|'results', show, theme, endsAt, nextAt, entries = { { userId, name, appearance } }, current, results = { { userId, name, appearance, score, votes, rank } } }",
		Clubs = "{ here = { ['u'..userId]: { clubId, tag, color, emblem, name, open, banner } }, ladder = { week, at, rows = { { rank, clubId, name, tag, color, emblem, points } } } }",
		Monetization = "{ vip = { ['u'..userId]: true } }  -- VIP Rancher owners in this server (chat tags)",
		Community = "{ premium = { ['u'..userId]: true } }  -- Roblox Premium members in this server (nameplate badge)",
		Leaderboards = "{ week, endsAt, season, server = { [boardId]: { Row } }, global = { [boardId]: { Row } }, champions = { [boardId]: { userId, name } | false }, globalAt }  -- Row = { userId, name, value, label? }",
		Mastery = "{ here = { ['u'..userId]: { flourish: string|false, title: string|false, plinth: string|false } } }  -- equipped prestige cosmetics of players in this server",
		Companions = "{ walkers = { ['u'..userId]: { { id, appearance } } } }  -- glow-up T: each player's companions, drawn by every client",
		HallOfFame = "{ plaza = { ['u'..userId]: { slot, name, appearance, rarity } } }  -- glow-up O: best statues on the hub plaza (<= Config.Codex.Plaza.max)",
		Bond = "{ here = { ['u'..userId]: { best = { { id, hearts, form, variant, name } }, plates = { { id, hearts, name } } } } }  -- ranch gate best friends + pen nameplates",
		Visits = "{ crown = { userId, plot, likes, name } | false, stage = { week, userId, name, likes, monsters = { Appearance } } | false }  -- glow-up Y",
		LiveRace = "{ state: 'idle'|'lobby'|'countdown'|'running'|'podium', heat, lobbyEndsAt, goAt, podiumEndsAt, laps, racers = { { userId, name, appearance, lane, progress, lateral, finished, dq } }, ghosts = { { name, time, lane } }, results = { { name, place, time|false, ghost, userId, dq, appearance? } }|false }  -- glow-up LR",
		RaceGear = "{ here = { ['u'..userId]: { saddle, trail, banner } } }  -- glow-up LR: equipped racing gear in this server",
		Tourists = "{ walk = { ['u'..userId]: { n, at, stars } } }  -- 3.10: each player's last tourist, walked onto their plot by every client",
	},
}

--[[
	Bus topics (server-side, system ↔ system). Publish with ctx.Bus:Publish(topic, player, detail).
	`detail` is always a table so new fields can be added without breaking subscribers.
	Quests and Analytics subscribe to most of these.
]]
Api.Topics = {
	PlayerReady = "(player, { firstJoin: boolean, awaySeconds: number })",
	PlayerLeaving = "(player, {})",
	CurrencyChanged = "(player, { currency: string, delta: number, reason: string, balance: number })",
	RanchXP = "(player, { amount: number, reason: string })",
	LevelUp = "(player, { level: number })",
	MonsterCreated = "(player, { id: string, source: 'hatch'|'breed'|'trade'|'reward'|'starter' })",
	MonsterRemoved = "(player, { id: string, reason: 'sell'|'retire'|'fuse'|'trade'|'market'|'rebirth'|'order', acc: { [slot]: accessoryId }?, line: string?, rarity: number? })",
	MonsterChanged = "(player, { id: string, fields: { string }? })",
	MonsterFed = "(player, { id: string, flavor: string })",
	MonsterLeveled = "(player, { id: string, lv: number })",
	MonsterEvolved = "(player, { id: string, stage: number, form: string })",
	EggAdded = "(player, { id: string, type: string, source: string })",
	EggBought = "(player, { type: string, amount: number })",
	EggHatched = "(player, { id: string, egg: string, rarity: number, variant: number })",
	JarCollected = "(player, { coins: number })",
	PenChanged = "(player, { pen: number })",
	StageCleared = "(player, { region: string, stage: number, first: boolean, squad: { id }? })",
	ExpeditionStarted = "(player, { slot: number, duration: number })",
	ExpeditionClaimed = "(player, { slot: number, duration: number, region: string, stage: number, squad: { id }, loot: { Reward } })",
	BossJoined = "(player, {})",
	BossEnded = "(nil, { bossId: string, won: boolean })",
	BossDamage = "(player, { damage: number, rank: number })  -- per participant when a Stampede ends",
	TitanJoined = "(player, {})",
	TitanEnded = "(nil, { titanId: string, won: boolean })",
	TitanDamage = "(player, { damage: number, won: boolean })  -- per participant when a titan invasion ends",
	Bred = "(player, { id: string, hybrid: boolean, discovery: boolean })",
	JobsCollected = "(player, { rewards: { Reward } })  -- 3.7: what the Job Board paid out",
	GeneTuned = "(player, { stat: string, success: boolean })  -- 3.10: every Gene Lab tune, success or not",
	SkillTrained = "(player, { monsterId: string, skill: string, level: number })  -- 3.11: a Dojo training collected",
	BountyDefeated = "(player, { region: string, stage: number })  -- 3.9: an Expedition Bounty's first win",
	TouristVisited = "(player, { stars: number })  -- 3.10: one Ranch Tourist visited (online or while away)",
	DishCooked = "(player, { dish: string, count: number })  -- 3.10: dishes collected from the Kitchen into the Pantry",
	FossilFound = "(player, { fossil: string, piece: string, complete: boolean })  -- 3.11: a new fossil piece dug up at the Dig Site",
	DigFinished = "(player, { finds: number })  -- 3.11: a dig at the Dig Site ended (taps used up or every find dug up)",
	HoneyCollected = "(player, { kind: string, amount: number })  -- 3.12: honey collected from the Apiary's hives (every kind collected in one tap)",
	ExhibitDonated = "(player, { set: string, item: string })  -- 3.12: a Museum exhibit filled (donated or placed automatically)",
	TowerFloorCleared = "(player, { floor: number, best: number })  -- 3.12: a Trial Tower floor won (best = this week's highest floor)",
	StarCharted = "(player, { chart: string })  -- 3.12: an Observatory star chart finished",
	StrayBefriended = "(player, { line: string, rarity: number })  -- 3.13: a Stray Monster befriended and adopted",
	BugCaught = "(player, { bug: string, rarity: number })  -- 3.13: a bug caught in the Bug Catching Meadow",
	TreasureOpened = "(player, { region: string })  -- 3.13: a Treasure Map's chest opened (its guardian beaten)",
	SpaSoaked = "(player, { monsterId: string, soak: string })  -- 3.13: a Hot Springs soak finished and collected",
	StarSighted = "(player, { chart: string })  -- 3.12: a successful Observatory sighting (the weekly goal stars_5)",
	MerchantBought = "(player, { item: string, pay: string })  -- 3.11: a Travelling Merchant purchase (item = offer id, pay = coins|gems|amber|fish|dishes|honey)",
	FishCaught = "(player, { fish: string, rarity: string, weight: number, seasonal: boolean })  -- 3.10: a catch at the Fishing Pond (weight in kg; seasonal: 3.11)",
	SeasonChanged = "(player, { season: string })  -- 3.11: on join when the last season seen differs, and at the turnover",
	OrderFilled = "(player, { index: number, kind: 'monster'|'goods', difficulty: string, buyer: string, monster: string?, rewards: { Reward } })  -- 3.8: Ranch Orders",
	Mutated = "(player, { id: string, mutation: string })",
	WeatherChanged = "(nil, { id: string })",
	Retired = "(player, { rarity: number, element: string })",
	Rebirthed = "(player, { stars: number, dust: number, kept: number })",
	EggFound = "(player, { spot: number, round: number, complete: boolean })",
	AccessoryGained = "(player, { id: string, amount: number, source: 'shop'|'reward' })",
	CrystalCollected = "(player, { crystal: number })",
	Mounted = "(player, { id: string, speed: number })",
	SurfRun = "(player, { score: number, shells: number })",
	RaceFinished = "(player, { place: number, time: number, day: number, cup: number, live: boolean, riders: number })  -- live: glow-up LR",
	HubTravel = "(player, { to: 'hub'|'main'|'server' })",
	HubAdPosted = "(player, {})",
	DesignPublished = "(player, { design: string })",
	DesignBought = "(player, { design: string, creator: number })",
	ArenaBattle = "(player, { won: boolean, rating: number, squad: { id }? })",
	RaidFinished = "(player, { raid: string, win: boolean, squad: { id }? })",
	ContestEntered = "(player, { show: number, theme: string })",
	ContestVoted = "(player, {})",
	ContestPlaced = "(player, { rank: number, entries: number, theme: string, score: number })",
	PetGiven = "(player, { owner: number })",
	PetReceived = "(player, { from: number, id: string })",
	TradeCompleted = "(player, { partner: number })",
	PassesChanged = "(player, { passes: { [key]: boolean } })",
	AdWatched = "(player, { placement: string })",
	Purchase = "(player, { product: string, robux: number })",
	RateModifiersChanged = "(player, {})",
	WelcomeItem = "(player, { kind: string, text: string, icon: string? })",
	PlotChanged = "(player, {})",
	ClubJoined = "(player, { club: string })",
	ClubWarClaimed = "(player, { league: string, week: number })",
	MarketListed = "(player, { listing: string, key: string, price: number, club: boolean })",
	MarketBought = "(player, { listing: string, key: string, kind: string, price: number, club: boolean })",
	MarketSold = "(nil, { listing, key, kind, price, proceeds, buyer, seller, club })  -- on the buyer's server",
	StreakClaimed = "(player, { day: number, streak: number, track: number, shieldUsed: boolean, restarted: boolean })",
	RanchXPOverflow = "(player, { amount: number, reason: string })  -- Ranch XP earned at the level cap (Mastery banks it)",
	MasteryGained = "(player, { xp: number, line: string?, points: number? })",
	GiftSent = "(player, { kind: string, to: number })",
	InviteJoined = "(player, { inviter: number })  -- the invitee, on their first join",
	CodexClaimed = "(player, { milestone: string, kind: 'element'|'egg'|'region'|'total'|'fish'|'fossil'|'bug' })  -- glow-up O (fish: 3.10, fossil: 3.11, bug: 3.13)",
	BondRaised = "(player, { id: string, hearts: number, points: number, kind: string, heartUp: boolean })",
	RanchLiked = "(player, { owner: number })  -- glow-up Y: Social.Like at a gate on this server (Visits pays and crowns)",
	-- R2-ONBOARDING · republished by Quests.Signal for a tutorial chapter two step with no
	-- gameplay topic of its own (a screen opened, the Deep Reef dive).
	TutorialSignal = "(player, { id: string })",
}

-- Shared shapes (documentation) -----------------------------------------------------
Api.Shapes = {
	Reward = "{ kind: 'coins'|'gems'|'food'|'treats'|'stardust'|'ribbons'|'friendship'|'token'|'egg'|'xp'|'decor'|'monster'|'accessory'|'bait'|'amber'|'shovel', id: string?, amount: number, rarity: number? }",
	Monster = "see ARCHITECTURE.md → Monster record",
	Listing = "see ARCHITECTURE.md §8 → Listing (client view)",
	Appearance = "see Logic/Appearance.luau",
	BattleReplay = "see Logic/BattleSim.luau",
	RanchSnapshot = "see Logic/Visits.luau (glow-up Y)",
}

-- Parts -----------------------------------------------------------------------------
-- One file per work lane (see Kernel/Parts). A name declared twice is an error.
local V = {
	id = id,
	slot = slot,
	flavor = flavor,
	eggType = eggType,
	regionId = regionId,
	stage = stage,
	duration = duration,
	squad = squad,
	pen = pen,
	penOrZero = penOrZero,
}
for _, part in Parts.All(script.Parent, "ApiParts") do
	local contract = part.value(T, Config, V)
	local label = "ApiParts." .. part.name
	Parts.Merge(Api.Actions, contract.Actions, label)
	Parts.Merge(Api.Events, contract.Events, label)
	Parts.Merge(Api.Topics, contract.Topics, label)
	for scope, roots in contract.State or {} do
		Parts.Merge(Api.State[scope], roots, label .. ".State." .. scope)
	end
end

return Api
