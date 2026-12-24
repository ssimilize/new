--!strict
--[[
	Powers: numbers of the world side (what each power is: content/Powers; the thoughts behind it: README).
]]
return {
	HANG = { 6, 10, 20, 45 }, -- seconds a cast stays in the air, by size
	MOST = { 1, 12, 24, 64 }, -- things one cast wakes at most, by size
	GRASP = 9, -- studs around the aim in which a kitten still finds her one thing
	STEPS = 6, -- how long a chain may get
	WAIT = 0.9, -- seconds until a thing that was hit gives its own power
	AIRS = 16, -- on the whole server; the oldest goes first
	SEEN = { 260, 320, 450, 1400 }, -- studs at which others are told, by size
	-- What the stuff of the monster does with every power
	STUFF = {
		ink = { again = 2 }, -- seconds later once more
		jelly = { bounce = 60 }, -- one more thing, so near to the last
		clay = { hang = 2 },
		plush = { awake = 2 },
		foil = { behind = true },
		paint = { colours = true },
		film = { backwards = true },
		fluff = { quiet = true },
		moon = { reach = 4 / 3, slow = true },
	} :: { [string]: { [string]: any } },
	-- power -> coat id: in this weather it reaches one body further
	WEATHER = { bolt = "thunder" } :: { [string]: string },
	-- What a hill does to the sky: false = clears it; true = her stuff rains, as long as the cast hangs
	SKY = { updraft = "clear", cloud = "rainbow", comet = "golden" } :: { [string]: string },
}
