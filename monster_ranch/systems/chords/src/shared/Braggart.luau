--!strict
--[[
	Braggart: a kitten with a sash that wants to win for once (way 10). You read the ring as always, and then you choose the body that IT
	beats. Three lost beats and it has won.

	It never becomes the same thing twice in a row, so whoever stays as she is does not lose for long: losing has to be read as well.

		Braggart.brain(most) -> name       its row in the ring's Brains, by the largest size she can be
		Braggart.ROWS = { [name] = bodies  the round it goes, beat by beat }
		Braggart.loses(body, most) -> body | nil      with which body she loses against this one

	A row of global.Chords.shows: [id] = { land, key, x, z, mood = "proud" | "ring" | "sulk" | "bored" | "won", user = in the ring or false, at }
]]
local Braggart = {
	WAY = "braggart",
	LINES = { "pebblet", "yetikit", "wyrmlet" },
	SIZE = 2, -- as large as it can make itself in its ring
	REACH = 14, -- studs to the prompt; the server takes a few more
	SULKS = 4, -- seconds, when you have won
	BORED = 3, -- when you did not even try: it yawns
	BOWS = 3, -- when it has won it takes a bow
	STAYS = 60, -- then so many seconds for whoever else would like to lose
	ROOM = 9, -- studs around it that have to be level
	ROWS = {
		swagger = { 1, 2 }, -- a kitten could not win over a horse, so for somebody with one light it is never one
		proud = { 1, 0, 2 },
	},
}

local LOSER = { [0] = { 2, 3 }, [1] = { 0 }, [2] = { 1 }, [3] = { 2 } }

function Braggart.brain(most: number): string
	return if most >= 2 then "proud" else "swagger"
end

function Braggart.loses(body: number, most: number): number?
	for _, one in LOSER[body] do
		if one <= most then
			return one
		end
	end
	return nil
end

return Braggart
