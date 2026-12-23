--!strict
-- Rides: every number, and what may happen to a runner on the way.
local Config = {}

Config.MIN_KG = 1000 -- from here on she carries somebody on her head: 7.4 studs tall
Config.WALK_EVERY = 0.25 -- seconds between two words of where she walks
Config.REACH = 420 -- studs from the tower: where the lawn ends
Config.IDLE = 2.5 -- seconds of standing until she looks up at her rider
Config.NAP = 24 -- and until she falls asleep

Config.RUNNERS = 5
Config.RUNNER_KG = 1000 -- small ones run, giants cheer
Config.READY = 3 -- seconds of counting down
Config.RUN = 8 -- seconds of the run without a stop
Config.LONGEST = 17 -- seconds until the last one is home, whatever happens on the way
Config.PARTY = 6 -- seconds of prizes
Config.CHEERS = 8 -- each player, each race
Config.CHEER_WORTH = 0.16 -- seconds of dawdling that one cheer takes away

-- What stops a runner: the act she does, how long, how she moves meanwhile (shares of the way a second), her prize.
Config.STOPS = {
	sniff = { act = "peek", from = 0.9, to = 1.7, move = 0 },
	nap = { act = "doze", from = 1.3, to = 2.4, move = 0 },
	roll = { act = "tumble", from = 0.7, to = 1, move = 0.1 },
	back = { act = nil, from = 0.8, to = 1.3, move = -0.07 },
	wave = { act = "wave", from = 0.8, to = 1.4, move = 0 },
	dance = { act = "dance", from = 1, to = 1.8, move = 0.02 },
} :: { [string]: { act: string?, from: number, to: number, move: number } }

Config.KINDS = { "sniff", "nap", "roll", "back", "wave", "dance" }

Config.PRIZES = {
	first = { "First!", "crown" },
	cheer = { "Loved by all!", "heart" },
	sniff = { "Found a daisy!", "leaf" },
	nap = { "Best nap!", "moon" },
	roll = { "Best somersault!", "star" },
	back = { "Longest way!", "paw" },
	wave = { "Nicest wave!", "hand" },
	dance = { "Best dancer!", "music" },
	brave = { "Never gave up!", "trophy" },
} :: { [string]: { string } }

return Config
