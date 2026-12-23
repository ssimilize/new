--[[
	Config: all game content and tuning numbers, as plain data.

	Designers edit these tables; systems read them. Nothing in Config may require
	Roblox services or runtime state. Colours are hex strings so the same data works
	on the server, the client and in Lune tests.

	A new module needs no line here: every other ModuleScript in this folder is added under
	its own name (Config.Crafts is Config/Crafts.luau). Only the modules in DIRECT are left
	out; their readers require them by path.
]]

local Config: { [string]: any } = {
	Rarities = require(script.Rarities),
	Elements = require(script.Elements),
	Species = require(script.Species),
	Traits = require(script.Traits),
	Genetics = require(script.Genetics),
	Jobs = require(script.Jobs),
	Weekly = require(script.Weekly), -- 3.8 · Weekly goals
	Orders = require(script.Orders), -- 3.8: Ranch Orders
	Bounties = require(script.Bounties), -- 3.9: Expedition Bounties
	Tourists = require(script.Tourists), -- 3.10: Ranch Tourists
	Kitchen = require(script.Kitchen), -- 3.10: Kitchen & Pantry
	GeneLab = require(script.GeneLab), -- 3.10: the Gene Lab
	Fishing = require(script.Fishing), -- 3.10: Fishing Pond
	DigSite = require(script.DigSite), -- 3.11: Dig Site & Fossils
	Observatory = require(script.Observatory), -- 3.12: Observatory & Star Charts
	Merchant = require(script.Merchant), -- 3.11: the Travelling Merchant
	Exhibits = require(script.Exhibits), -- 3.12: Museum Exhibits
	Bugs = require(script.Bugs), -- 3.13: Bug Catching Meadow
	Apiary = require(script.Apiary), -- 3.12: Apiary & Honey
	Spa = require(script.Spa), -- 3.13: Hot Springs & Spa
	Seasons = require(script.Seasons), -- 3.11: Ranch Seasons
	Techniques = require(script.Techniques), -- 3.11: Dojo techniques
	TrialTower = require(script.TrialTower), -- 3.12: the Trial Tower
	TreasureMaps = require(script.TreasureMaps), -- 3.13: Treasure Maps
	Strays = require(script.Strays), -- 3.13: Stray Monsters
	Mutations = require(script.Mutations),
	Weather = require(script.Weather),
	Eggs = require(script.Eggs),
	Food = require(script.Food),
	Economy = require(script.Economy),
	Unlocks = require(script.Unlocks),
	Regions = require(script.Regions),
	Boss = require(script.Boss),
	Titan = require(script.Titan), -- glow-up TT: scheduled cross-server titan invasions
	Breeding = require(script.Breeding),
	HallOfFame = require(script.HallOfFame),
	Rebirth = require(script.Rebirth),
	Accessories = require(script.Accessories),
	Contests = require(script.Contests),
	Decor = require(script.Decor),
	Quests = require(script.Quests),
	Monetization = require(script.Monetization),
	Social = require(script.Social),
	Leaderboards = require(script.Leaderboards),
	Events = require(script.Events),
	EggHunt = require(script.EggHunt),
	SkyIslands = require(script.SkyIslands),
	Riding = require(script.Riding),
	Surf = require(script.Surf),
	Arena = require(script.Arena),
	Raids = require(script.Raids),
	Racing = require(script.Racing),
	LiveRace = require(script.LiveRace), -- glow-up LR: live races on the track, racing gear
	TradingHub = require(script.TradingHub),
	Workshop = require(script.Workshop),
	Clubs = require(script.Clubs),
	Market = require(script.Market),
	World = require(script.World),
	Sounds = require(script.Sounds),
	Flags = require(script.Flags),
	LoginStreak = require(script.LoginStreak),
	Reminders = require(script.Reminders),
	Mastery = require(script.Mastery), -- 3.3 endgame
	-- Glow-up L: emotes and tricks, gifts, invites, group reward, Premium perks, VIP balcony
	Community = require(script.Community),
	Ambience = require(script.Ambience),
	Companions = require(script.Companions), -- glow-up T: a monster at your side
	Quality = require(script.Quality), -- glow-up P: automatic quality levels, particle budget, distance LOD
	-- Glow-up R: pens that grow (fence tiers, upgrade props, theme props, habitats, Feed Garden)
	Pens = require(script.Pens),
	-- Glow-up O: Codex milestones, the Codex Museum and the Hall of Fame plaza
	Codex = require(script.Codex),
	-- Glow-up Q: bond hearts, care gestures, bond tricks
	Bond = require(script.Bond),
	Postcards = require(script.Postcards), -- glow-up X: postcards from expeditions
	-- Glow-up W: the Titanic size tier and numbered limited editions
	Titanic = require(script.Titanic),
	Editions = require(script.Editions),
	-- Glow-up Y: likes that pay, the crown, ranch visits and snapshots, Ranch of the Week
	Visits = require(script.Visits),
	-- Glow-up DR: the Deep Reef you dive into, swimming and swimming mounts
	DeepReef = require(script.DeepReef),
	-- R2-CLOCKWORK: Clockwork Canyon's landmark and walk-in area (appended block, see RULES)
	Clockwork = require(script.Clockwork),
	-- R2-ABYSS: Sunken Abyss's descent point and walk-in area (appended block, see RULES)
	Abyss = require(script.Abyss),
}

-- Client-only art and staging tables, required where they are used.
local DIRECT = {
	BattleStage = true,
	Cinematics = true,
	DecorArt = true,
	PenLife = true,
	Photo = true,
	PropMeshes = true,
	Vfx = true,
	VfxSprites = true,
}
for _, module in script:GetChildren() do
	if module:IsA("ModuleScript") and Config[module.Name] == nil and not DIRECT[module.Name] then
		Config[module.Name] = require(module)
	end
end

return Config
