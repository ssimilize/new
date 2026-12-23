--[[
	Client manifest: controllers (always-running client systems) and screens (menus opened
	by the Router) plugged into the client kernel. Same rule as the server: build it, test
	it, then add one line here to plug it in.

	A work lane lists its new controllers and screens in a file of its own:
	ManifestParts/<Lane>.luau returning { Controllers = { … }, Screens = { … } }
	(see Shared.Kernel.Parts).
]]

local Parts = require(game:GetService("ReplicatedStorage").Shared.Kernel.Parts)

local Manifest = {
	Controllers = {
		-- 3.2 · first, so every text any other controller builds is shown translated
		"Localize",
		-- Glow-up P · the quality level every visual reads (before the controllers that read it)
		"Quality",
		-- C2 · HUD & core
		"Hud",
		"Notifications",
		"Hatchery",
		-- C1 · World
		"World",
		"Weather",
		"Seasons", -- 3.11 · Ranch Seasons: the season's ground tint and ambient particles
		"Interaction",
		-- C3 · Adventure & social
		"Tutorial",
		"Broadcasts",
		"TradeRequests",
		"Leaderboards",
		"Nameplates",
		"ChatTags",
		-- 1.4 · Spring Bloom
		"EggHunt",
		-- 1.5 · Showtime
		"Showtime",
		-- 2.0 · Light & Void
		"SkyIslands",
		"Riding",
		-- Glow-up T · companions at your side, animated mounts
		"Companions",
		"Mounts",
		-- Glow-up LR: live races on the track (lobby, countdown, riding, podium), racing gear on mounts
		"LiveRace",
		-- Glow-up DR · the Deep Reef you dive into, swimming and swimming mounts
		"DeepReef",
		-- 3.2 · Frostbite Glacier
		"Gamepad",
		-- Particle effects (Visuals/Vfx): landmark ambience
		"Landmarks",
		-- Audio (client/Audio): music, ambience beds, monster chatter; Sound Check in Studio
		"Soundscape",
		-- Glow-up: celebrations that travel, the moment queue, the Stampede call
		"Celebrate",
		"Stampede",
		-- Glow-up U: the Stampede live in the world (arena, giant, squads, cheer bolts, storm)
		"StampedeArena",
		-- Glow-up TT: scheduled titan invasions (bigger banner, the shared HP bar, the giant)
		"TitanInvasion",
		-- Photo mode: free camera, filters, frames, stickers, CaptureService
		"PhotoMode",
		-- Glow-up N: camera shots (hatch in the world, evolution, star-up / level-up looks)
		"CameraDirector",
		"Cinematics",
		-- Glow-up · daily streak auto-open + reminder opt-in
		"DailyLogin",
		-- Glow-up L: emote wheel, Friends button, VIP balcony pads
		"Community",
		-- Glow-up Q: care menu on own-monster taps, bond nameplates, best friends at the ranch gate
		"Care",
		-- Glow-up W: "#37/500" tags on numbered limited-edition monsters in pens
		"EditionPlates",
		-- Ambience (Config/Ambience): sky and clouds, dusk lights, scenery that moves, ambient life
		"Sky",
		"Lamplight",
		"SceneryMotion",
		"Critters",
		-- Glow-up R: pens that grow and the Feed Garden (Config/Pens, Visuals/PenDress)
		"Pens",
		-- Glow-up O: the walk-in Codex Museum and the Hall of Fame plaza
		"CodexMuseum",
		"FamePlaza",
		-- Glow-up X: a postcard from every finished expedition (the card, the send picker)
		"Postcards",
		"Visits", -- glow-up Y: the crown, the Visiting Showcase, Ranch of the Week
		-- Glow-up Z: every plot's placed decor, night lights, placement mode's world side
		"Decor",
		-- 3.10: Ranch Tourists walking onto plots, the Guestbook stand
		"Tourists",
		-- 3.11: the Travelling Merchant's caravan in the Market Square
		"Merchant",
		-- 3.12: the Curator wing of Museum Exhibits beside the Codex Museum
		"CuratorWing",
		-- 3.12: the beehives on the own plot's north strip and their "Tend" prompt
		"Apiary",
		-- 3.13: the stray wandering on the own plot and its "Befriend" prompt
		"Strays",
		-- 3.13: the Hot Springs on the own plot's west strip and their "Soak" prompt
		"Spa",
		-- 3.13: the Bug Catching Meadow west of the Market Square and its "Catch bugs" signpost
		"BugMeadow",
		-- R2-CLOCKWORK: Clockwork Canyon's gear landmark and walk-in area (appended, see RULES)
		"ClockworkCanyon",
		-- R2-ABYSS: the Sunken Abyss's descent and walk-in area (appended, see RULES)
		"Abyss",
	},
	Screens = {
		-- C2 · Ranch & monsters
		"EggShop",
		"Incubators",
		"Monsters",
		"MonsterDetail",
		"Ranch",
		"WelcomeBack",
		"Codex",
		-- C3 · Adventure & social
		"Expeditions",
		"Breeding",
		"Jobs", -- 3.7 · Ranch Jobs
		"Guestbook", -- 3.10 · Ranch Tourists
		"Kitchen", -- 3.10 · Kitchen & Pantry
		"GeneLab", -- 3.10 · Gene Lab (from Monster Detail and the Breeding Barn)
		"Fishing", -- 3.10 · Fishing Pond (opened from the pond's prompt)
		"DigSite", -- 3.11 · Dig Site (opened from the sand pit's prompt)
		"Observatory", -- 3.12 · Observatory & Star Charts (opened from the telescope's prompt)
		"Merchant", -- 3.11 · Travelling Merchant (the caravan's prompt, the Events screen)
		"Exhibits", -- 3.12 · Museum Exhibits (the Curator desk's prompt, the Codex screen)
		"Apiary", -- 3.12 · Apiary & Honey (the beehives' "Tend" prompt, the Kitchen header)
		"Spa", -- 3.13 · Hot Springs & Spa (the pools' "Soak" prompt)
		"Bugs", -- 3.13 · Bug Catching Meadow (the meadow signpost's prompt)
		"Dojo", -- 3.11 · Dojo (from Monster Detail)
		"TrialTower", -- 3.12 · Trial Tower (the tower's prompt, the Expeditions header)
		"TreasureMaps", -- 3.13 · Treasure Maps (the Expeditions header)
		"Strays", -- 3.13 · Stray Monsters (the stray's "Befriend" prompt)
		"Events", -- 3.8 · Events calendar
		"Trade",
		"Boss",
		"HallOfFame",
		"Quests",
		"Store",
		"Settings",
		"Leaderboards",
		"Clubs",
		-- M3 · Market Day (1.3)
		"Market",
		-- 1.4 · Rebirth + Spring Bloom
		"Rebirth",
		-- 1.5 · Showtime
		"Wardrobe",
		"Contests",
		-- 2.0 · Summer Splash
		"Surf",
		"Racing",
		"TradingHub",
		"Workshop",
		-- 2.1 · Arena & Raids
		"Arena",
		"Raids",
		-- Photo mode (non-modal; opened by the HUD camera button, P or D-pad up)
		"PhotoMode",
		-- Glow-up · daily login streak
		"LoginStreak",
		-- 3.3 · Endgame
		"Mastery",
		-- Glow-up L · emotes and tricks, gifts, invites, community rewards
		"EmoteWheel",
		"Friends",
		-- Glow-up Q · care gestures and bond hearts (non-modal)
		"Care",
		-- Glow-up X · postcards from expeditions
		"Album",
		-- Glow-up Z · build your ranch: placement mode's toolbar and tray (non-modal)
		"Decorate",
	},
}

for _, part in Parts.All(script.Parent, "ManifestParts") do
	Parts.Append(Manifest.Controllers, part.value.Controllers)
	Parts.Append(Manifest.Screens, part.value.Screens)
end

return Manifest
