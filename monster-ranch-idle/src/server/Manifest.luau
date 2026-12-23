--[[
	Manifest: the systems plugged into the server kernel.

	A system is built and tested on its own (see docs/DEVELOPMENT_PLAN.md) and becomes part
	of the game only when its folder name is listed here. Order does not matter: the kernel
	sorts by each system's declared Dependencies. Remove a line to unplug a system; any
	client request for its actions then returns "NotAvailable".

	A work lane lists its new systems in a file of its own: ManifestParts/<Lane>.luau
	returning { "SystemA", "SystemB" } (see Shared.Kernel.Parts).
]]

local Parts = require(game:GetService("ReplicatedStorage").Shared.Kernel.Parts)

local Manifest = {
	Systems = {
		-- S1 · Economy core
		"Currency",
		"Progression",
		"Rewards",
		"Settings",
		-- S2 · Monsters
		"Monsters",
		-- S3 · Ranch & eggs
		"Eggs",
		"Shop",
		"Ranch",
		"WelcomeBack",
		-- S4 · Adventure
		"Expeditions",
		"Boss",
		"Titan", -- glow-up TT: scheduled cross-server titan invasions
		-- S5 · Social & world
		"Breeding",
		"Weather",
		"Social",
		"Trade",
		"Plots",
		"Leaderboards",
		"Clubs",
		"Market",
		"PriceHistory",
		-- S6 · Live-ops & money
		"Monetization",
		"Quests",
		"HallOfFame",
		"Events",
		-- 1.4 · Rebirth + Spring Bloom
		"Rebirth",
		"EggHunt",
		-- 1.5 · Showtime
		"Accessories",
		"Contests",
		-- 2.0 · Light & Void
		"SkyIslands",
		"Riding",
		"Surf",
		-- 2.1 · Arena & Raids
		"Arena",
		"Raids",
		-- 3.0 · Year Two
		"Racing",
		"TradingHub",
		"Workshop",
		-- Glow-up · daily login streak + offline reminders
		"LoginStreak",
		"Reminders",
		-- 3.3 · Endgame (Ranch Mastery, Line Mastery, Star Shard shop, Mythic Ladder)
		"Mastery",
		-- Glow-up L · emotes and tricks, gifts, invites, group reward, Premium perks, VIP balcony
		"Community",
		"Gifts",
		-- Glow-up T · a monster at your side
		"Companions",
		-- Glow-up O · Codex milestones that pay
		"Codex",
		-- Glow-up Q · bond hearts and care gestures
		"Bond",
		-- Glow-up X · postcards from expeditions (the Market mailbox sends them to friends)
		"Postcards",
		-- Glow-up W · numbered limited editions of event monsters
		"Editions",
		-- Glow-up Y · likes that pay, the crown, ranch visits and Ranch of the Week
		"Visits",
		-- Glow-up Z · build your ranch (free decor placement)
		"Decor",
		-- Glow-up LR · live races on the track, racing gear
		"LiveRace",
		"RaceGear",
		-- 3.7 · Ranch Jobs
		"Jobs",
		-- 3.8 · Weekly goals
		"Weekly",
		-- 3.8 · Ranch Orders
		"Orders",
		-- 3.10 · Ranch Tourists
		"Tourists",
		-- 3.10 · Kitchen & Pantry
		"Kitchen",
		-- 3.10 · Gene Lab
		"GeneLab",
		-- 3.10 · Fishing Pond
		"Fishing",
		-- 3.11 · Dig Site & Fossils
		"DigSite",
		-- 3.11 · Travelling Merchant
		"Merchant",
		-- 3.12 · Museum Exhibits
		"Exhibits",
		-- 3.12 · Apiary & Honey
		"Apiary",
		-- 3.13 · Hot Springs & Spa (after Apiary, Bond and Jobs: registers with them in Start)
		"Spa",
		-- 3.13 · Bug Catching Meadow
		"Bugs",
		-- 3.11 · Ranch Seasons
		"Seasons",
		-- 3.12 · Observatory & Star Charts
		"Observatory",
		-- 3.11 · Dojo
		"Dojo",
		-- 3.12 · Trial Tower
		"TrialTower",
		-- 3.13 · Treasure Maps
		"TreasureMaps",
		-- 3.13 · Stray Monsters
		"Strays",
		-- C1 · World geometry (Studio-tested)
		"World",
	},
}

for _, part in Parts.All(script.Parent, "ManifestParts") do
	Parts.Append(Manifest.Systems, part.value)
end

return Manifest
