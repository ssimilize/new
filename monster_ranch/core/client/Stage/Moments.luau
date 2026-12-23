--# selene: allow(mixed_table)
--[[
	Moments: what belongs together when something big happens: a sound, an effect, the lens, the held picture, the buzz.
	Stage.Moment(name, where, { colour, size, pitch, volume, normal, ground }) plays one as a show. Rows: seconds, then

	  sound, volume, pitch       fx, size                 shake 0..1, kick { fov, roll, push }
	  freeze seconds             slow { factor, seconds }        buzz light, medium, heavy
	  flash { seconds, strength }, edge { strength }, light { push, seconds in, seconds, seconds out }
	  hush { roll, chord } or true, bang, drop, resume: the band          duck { volume, seconds }
	  lines strength             confetti true

	Order inside a landing: everything hits in the same frame, then the picture stands still, then the lens swings.
]]

return {
	-- Landings by weight (Critters tells how heavy she is).
	["land.light"] = { { 0, sound = "land", fx = "land", buzz = "light" } },
	["land.heavy"] = {
		{
			0,
			sound = "thud",
			fx = "impact",
			size = 0.7,
			shake = 0.35,
			freeze = 0.05,
			kick = { fov = 4, push = -0.4 },
			buzz = "medium",
		},
	},
	["land.giant"] = {
		{
			0,
			sound = "thud",
			pitch = 0.8,
			fx = "impact",
			size = 1.6,
			freeze = 0.085,
			buzz = "heavy",
			duck = { 0.4, 0.5 },
		},
		{ 0.01, shake = 0.75, kick = { fov = 9, roll = 1.5, push = -1 } },
		{ 0.09, sound = "step.giant", volume = 0.7 },
	},
	hazard = {
		{
			0,
			sound = "bump",
			fx = "shatter",
			size = 0.9,
			freeze = 0.034,
			shake = 0.45,
			kick = { fov = -6, roll = 5 },
			buzz = "medium",
		},
	},

	-- The plank snaps up. The band starts its bar with it: call this one with nothing before it.
	bang = {
		{
			0,
			bang = true,
			sound = "bang",
			fx = "impact",
			size = 1.2,
			flash = { 0.18, 0.35 },
			kick = { fov = 26, push = -1.5 },
			shake = 0.6,
			lines = 1,
			buzz = "heavy",
		},
		{ 0.05, sound = "launch" },
		{ 1.1, lines = 0 },
	},
	fever = {
		{ 0, sound = "fever", fx = "fever", kick = { fov = 10 }, flash = { 0.25, 0.3 }, buzz = "medium" },
		{ 0, edge = 0.5 },
		{ 0.7, edge = 0 },
	},
	floor = {
		{
			0,
			sound = "floor",
			fx = "wave",
			size = 3,
			freeze = 0.034,
			flash = { 0.3, 0.5 },
			kick = { fov = 14, push = -1 },
			shake = 0.4,
			buzz = "medium",
		},
	},
	bullseye = {
		{
			0,
			sound = "bullseye",
			fx = "petals",
			size = 1.6,
			freeze = 0.05,
			kick = { fov = -7, push = 1 },
			buzz = "heavy",
		},
		{ 0, fx = "ring", size = 1.5, flash = { 0.2, 0.3 } },
	},

	-- Eggs.
	crack = { { 0, sound = "crack", fx = "crack", shake = 0.12, kick = { fov = -3 }, buzz = "light" } },
	hatch = {
		{
			0,
			sound = "hatch",
			fx = "hatch",
			freeze = 0.034,
			kick = { fov = 6 },
			shake = 0.2,
			buzz = "medium",
		},
	},
	-- The picture goes dark around it, the light is drawn in; then it breaks out.
	rare = {
		{
			0,
			sound = "breath",
			fx = "rare",
			light = { "dark", 0.35, 1.5, 0.8 },
			duck = { 0.2, 1.6 },
			buzz = "light",
		},
		{
			0.5,
			sound = "rare",
			flash = { 0.3, 0.45 },
			kick = { fov = 9 },
			shake = 0.3,
			freeze = 0.05,
			buzz = "medium",
		},
	},
	-- One second in which the whole screen holds its breath: no music, no colour, the light runs to one point.
	legendary = {
		{
			0,
			sound = "breath",
			fx = "legendary",
			light = { "dark", 0.7, 1.9, 1.4 },
			hush = true,
			kick = { fov = -8, push = 1 },
		},
		{ 0.45, buzz = "light" },
		{ 0.75, buzz = "light" },
		{
			1,
			sound = "legendary",
			flash = { 0.5, 0.85 },
			freeze = 0.085,
			shake = 0.8,
			kick = { fov = 22, push = -2 },
			edge = 0.5,
			buzz = "heavy",
		},
		{ 1.12, confetti = true },
		{ 1.6, resume = true },
		{ 2, edge = 0 },
	},
	evolve = {
		{
			0,
			sound = "charge",
			fx = "evolve",
			hush = true,
			light = { "dark", 0.5, 0.8, 0.8 },
			kick = { fov = -5 },
		},
		{
			0.6,
			sound = "evolve",
			flash = { 0.35, 0.6 },
			freeze = 0.085,
			shake = 0.65,
			kick = { fov = 14, push = -1.5 },
			buzz = "heavy",
			bang = true,
		},
	},
	birth = {
		{ 0, sound = "birth", fx = "birth", light = { "birth", 0.7, 2.6, 1.6 }, hush = { chord = true } },
		{ 0.9, flash = { 0.6, 0.5 }, shake = 0.35, kick = { fov = 10 }, buzz = "heavy" },
		{ 1.4, confetti = true },
		{ 2.4, resume = true },
	},
	record = {
		{ 0, sound = "record", fx = "confetti", confetti = true, kick = { fov = 5 }, buzz = "medium" },
	},
	fullbeat = {
		{ 0, sound = "fullbeat", fx = "fever", size = 2, flash = { 0.4, 0.5 }, edge = 0.7, buzz = "heavy" },
		{ 0.9, edge = 0 },
	},
}
