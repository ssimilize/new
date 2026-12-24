--!strict
--[[
	Nests, numbers. Seconds, studs, lights. What they mean: README.md.
]]

return {
	-- Laying: two friends at home who share so many memories; the pool a player needs (after the first Hill)
	SHARED = 3,
	LIGHTS = 4,
	REST = 4 * 3600, -- one nest, one egg
	MOST = 9, -- eggs that wait; more cannot be laid, but a gift always fits

	-- Where the nests stand, in studs from the middle of a ranch: a corner that the home keeps free
	PLACE = { x = -36, z = -36, room = 10 },
	NEAR = 26,

	-- Warmth: in one land, until it is ready there. Every land has a count of its own, so nothing is lost by crossing one
	WARM = 600,
	-- by the size of the warmest body whose fur reaches it: kitten, horse, house, hill
	HEAT = { 1, 1, 1.5, 2 },
	REACH = { 4, 12, 40, 110 },
	STILL = { seconds = 90, studs = 10 }, -- whoever has not moved for so long only holds it: it sleeps

	-- The land it hears: places it likes, one after the other
	LIKES = {
		kinds = { "bath", "hill", "print", "seesaw", "champion" },
		most = 5,
		reach = 34,
		warm = 60,
		hear = 420,
	},

	-- A bed of stuff at home
	BED = { stuff = 40, seconds = 2 * 3600 },

	-- The egg that hops after you (way `lostEgg`)
	LOST = {
		sits = 4, -- so many times it wants somebody on it
		first = 25, -- seconds until the first paw print shows
		every = 100, -- and between two
		again = 60, -- after one that nobody answered
		wait = 30, -- it shows the print for so long
		hold = 6, -- sit so long
		lines = { "budling", "pengling", "boolet", "twinklet" },
	},
	TICK = 1,
	TELL = 5, -- seconds between two reports of the warmth
}
