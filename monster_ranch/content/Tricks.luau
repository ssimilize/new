--[[
	Tricks: the twelve things a crew pet can do on a climb. Each belongs to three lines, never twice in one world.

	  by       what it touches: "time" (seconds it lasts), or a count of rings or hazards
	  values   how much at strength 1 to 4 (baby to mega)
	  text     what the card says; %s is the value
	A trick is empty for COOLDOWN[strength] seconds after its use. Two tricks within DUET seconds are a duet:
	both last half as long again.
]]

export type Trick = { id: string, name: string, by: string, values: { number }, text: string }

local List: { Trick } = {
	{
		id = "bolt",
		name = "Bolt",
		by = "time",
		values = { 1.2, 1.6, 2, 2.4 },
		text = "Pulls you along the ring line for %s seconds. Everything on it is yours.",
	},
	{
		id = "updraft",
		name = "Updraft",
		by = "rings",
		values = { 2, 3, 4, 5 },
		text = "A gust from below: counts as %s rings at once.",
	},
	{
		id = "copy",
		name = "Copycat",
		by = "time",
		values = { 1.5, 2, 2.5, 3 },
		text = "Does the last trick again. Alone she makes a twin of you for %s seconds.",
	},
	{
		id = "comet",
		name = "Comet",
		by = "time",
		values = { 2, 2.5, 3, 3.5 },
		text = "Sets you on fire: %s seconds of Fever.",
	},
	{
		id = "bubble",
		name = "Bubble",
		by = "hazards",
		values = { 1, 2, 3, 4 },
		text = "Swallows the next %s things in your way and turns each into stars.",
	},
	{
		id = "float",
		name = "Big rings",
		by = "time",
		values = { 4, 4.7, 5.4, 6 },
		text = "Rings grow for %s seconds.",
	},
	{
		id = "blackhole",
		name = "Black hole",
		by = "time",
		values = { 2, 2.6, 3.2, 3.8 },
		text = "Pulls in every star in sight for %s seconds.",
	},
	{
		id = "slam",
		name = "Slam",
		by = "time",
		values = { 2, 2.6, 3.2, 3.8 },
		text = "Smashes everything in your way for %s seconds into stars.",
	},
	{
		id = "lasso",
		name = "Lasso",
		by = "rings",
		values = { 2, 3, 4, 5 },
		text = "Throws a rope around the next %s rings.",
	},
	{
		id = "cloud",
		name = "Slow cloud",
		by = "time",
		values = { 2, 3, 4, 5 }, -- whole seconds: the course comes back on the beat
		text = "Time runs at half speed for %s seconds.",
	},
	{
		id = "bloom",
		name = "Bloom",
		by = "time",
		values = { 2, 2.6, 3.2, 3.8 },
		text = "Stars of the next %s seconds are worth double.",
	},
	{
		id = "echo",
		name = "Echo",
		by = "time",
		values = { 3, 3.7, 4.4, 5.1 },
		text = "A mirrored twin catches on the other side for %s seconds.",
	},
}

local ById: { [string]: Trick } = {}
for _, row in List do
	ById[row.id] = row
end

return {
	List = List,
	ById = ById,
	COOLDOWN = { 10, 9, 8, 7 },
	DUET = 2,
	DUET_LONGER = 1.5,
	FLOAT_SCALE = { 1.6, 1.8, 2, 2.2 }, -- how wide rings get under Big rings
	BUBBLE_SECONDS = 8, -- a bubble nobody pops is gone after this
	BUBBLE_STARS = 3, -- stars a swallowed hazard leaves
	SLAM_STARS = 2, -- stars a smashed hazard leaves
}
