--# selene: allow(mixed_table)
--[[
	Rooms: what is in the Hollow of each Hill. The cave itself (walls, way out, five soft things that throw, two shy ones) is the same for all
	and stands in Hollow.luau; here is what one finds. Its frame: +z is the way out, the floor at 0, the wall at 54, the ceiling at 44.

	  room     the recipe of its ribs and what is on the wall   wall, path   the colours of walls and floor, and of the path
	  light    the colour of its lamps
	  soft     { recipe, scale, tints? }                     what lies on the five places that throw
	  picture  true: the wall that lights up when somebody lands hard
	  den      true: this one has a floor, walls and a life of its own, the rows here are only what it shares
	  things   { { recipe, x, y, z, turn, scale, kind?, more? } }

	Kinds, all of them only a picture on each screen:
	  grow     comes out of the ground as long as somebody is near          hop      cannot sit still when somebody is near
	  lamp     goes on when somebody comes by and stays on; more = its lit recipe
	  walk     goes round along the wall, more = seconds for one round      swing    hangs and sways
	  pal      comes along with whoever has touched it, as far as the door; more = how high it floats
	  rain     something falls out of it, more = the name of the burst
]]

local Hollow = require(script.Parent.Hollow)

type Any = any

local Rooms: { [string]: Any } = {
	-- Finished: ribs that breathe, a hundred years of cushions, a shaft down to his heart (shared/Den, client/Bolster).
	g_toon_1 = {
		den = true,
		light = 0xFFD68C,
		soft = { "bolster/sock1", 0.95, other = "bolster/sock2" },
		picture = true,
		things = {},
	},
	-- Finished: a garden in a closed flower, a bee who wakes it, a vine up through her ear (shared/Bloom, client/Posy).
	g_toon_2 = {
		den = true,
		light = 0xFFE3C0,
		soft = { "bloom/toadstool1", 1, other = "bloom/toadstool2" },
		things = {},
	},
	-- Finished: a sketchbook from inside, what she draws gets up and gives the walls their colours (shared/Sketch, client/Blot).
	g_toon_3 = {
		den = true,
		light = 0xFFE2A8,
		soft = { "sketch/crumple", 1 },
		things = {},
	},
	-- Finished: where clouds are washed. Five grey lambs, a machine with a face, ropes, one sock (shared/Wash, client/Mizzle).
	g_plush_1 = {
		den = true,
		light = 0xCFE4FF,
		soft = { "hollow/tub", 1, { 0x8FC6FF, 0xFFB3D1, 0xFFE07A, 0xB9F29A, 0xD6B4FF } },
		things = {},
	},
	-- Finished: nine blankets from nine lands, and under the last one three who were thought lost (shared/Covers, client/Granny).
	g_plush_2 = {
		den = true,
		light = 0xFFE1A6,
		soft = { "hollow/buns", 1 },
		things = {},
	},
	-- Finished: six eggs that other people forgot, and nobody can know what is in them (shared/Eggs, client/Floe).
	g_plush_3 = {
		den = true,
		light = 0xFFC98A,
		soft = { "eggs/drift", 1 },
		things = {},
	},
	-- Finished: the sea from below, bubbles up to four sleepers, a window over a hundred studs of deep (shared/Deep, client/Burble).
	g_jelly_1 = {
		den = true,
		light = 0x9BEFFF,
		soft = { "hollow/gum", 0.9, { 0x8BE36A, 0xFF9CC2, 0xFFE07A, 0xC9A0FF } },
		things = {},
	},
	-- Finished: the hangar of her weather. Five of them, and five who are waiting for one (shared/Airs, client/Pancake).
	g_jelly_2 = {
		den = true,
		light = 0xFFE6B0,
		soft = { "airs/drift", 1 },
		things = {},
	},
	-- Finished: what he has collected against the dark, and who lives in it (shared/Lamps, client/Lamplight).
	g_jelly_3 = {
		den = true,
		light = 0x8F86D8,
		soft = { "lamps/drift", 1 },
		things = {},
	},
}

-- Every recipe a room needs.
function Rooms.names(key: string): { string }
	local room, seen, out = Rooms[key], {}, {}
	local function want(name: string?)
		if name and not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	want("hollow/door")
	if room.den then
		for _, name in Hollow.DENS[key].names() do
			want(name)
		end
	else
		want("hollow/shell")
		want("hollow/path")
		want(room.room)
	end
	want(room.soft[1])
	want(room.soft.other)
	want(if room.picture then "hollow/picture" else nil)
	for _, one in room.things do
		want(one[1])
		want(if one[7] == "lamp" then one[8] else nil)
	end
	return out
end

return Rooms
