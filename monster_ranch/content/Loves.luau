--!strict
--[[
	Loves: how a family would love to be beaten in the ring (design/wild/NUMBERS.md 15.4): the size of the body that does it, 0 to 3.

	  0  tickled by a kitten      1  leapt over by a horse      2  bumped by the belly of a house      3  sat on by a hill

	It follows from what one sees them do (systems/wild, shared/Habits), so one can guess it. Each land has one of each. Which body is
	fair for which habit is measured with the ring: these numbers may move, the four of a land stay four different ones.
]]

local Loves: { [string]: number } = {
	-- Toon Meadows
	budling = 0, -- sits in the grass and holds its giggle until it pops out
	staticat = 1, -- runs in a line, and whoever is late jumps over the others
	inklet = 2, -- pulls a face; a belly makes a better one
	cometkit = 3, -- they press together until they shoot apart: the more weight the better
	-- Jelly Lagoon
	jellow = 0, -- turns slowly and shivers at a touch
	bubblin = 1, -- the wave that runs through their row is a leap
	gulperling = 2, -- all belly
	tempestray = 3, -- flat as a cushion
	-- Clay
	pebblet = 0, -- sits still and is a stone, until its nose tickles
	castlet = 1, -- a wall wants to be jumped
	scarabit = 2, -- whatever is round gets a push
	mudpuff = 3, -- deeper into the mud
	-- Plush Hills
	tinselkit = 0, -- its giggle is a song
	drizzlet = 1, -- over the puddle, and over it
	mochibun = 2, -- a dumpling against a belly
	pengling = 3, -- they always push in where it is tightest and warmest
	-- Foil
	brassling = 0, -- ticks faster when tickled
	lanternling = 1, -- over the light without blowing it out
	lodebug = 2, -- clack
	nullkit = 3, -- smaller and smaller, and then: plop
	-- Painted
	silklet = 0, -- as light as a thread
	mossbun = 1, -- all of them leap at once
	aurowl = 2, -- something must wake it
	prismite = 3, -- the last one always falls over
	-- Film
	boolet = 0, -- hides its face, and there it is ticklish
	wyrmlet = 1, -- a train wants a bridge
	batterfly = 2, -- a drum
	eclipsette = 3, -- something great before the sun
	-- Fluff
	frostfly = 0, -- cold feet
	cindlet = 1, -- over the fire
	yetikit = 2, -- belly against belly
	floelet = 3, -- a long pillow
	-- The Moon
	twinklet = 0, -- then it twinkles
	gravitoad = 1, -- leapfrog
	dawnling = 2, -- bows, and somebody must bow back
	orbiton = 3, -- the largest belongs in the middle
}

return Loves
