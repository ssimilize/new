--# selene: allow(mixed_table)
--[[
	Rooms: what is in the Hollow of each Hill. The cave itself (walls, way out, five soft things that throw, two shy ones) is the same for all
	and stands in Hollow.luau; here is what one finds. Its frame: +z is the way out, the floor at 0, the wall at 54, the ceiling at 44.

	  room     the recipe of its ribs and what is on the wall   wall, path   the colours of walls and floor, and of the path
	  light    the colour of its lamps
	  soft     { recipe, scale, tints? }                     what lies on the five places that throw
	  picture  true: the wall that lights up when somebody lands hard
	  things   { { recipe, x, y, z, turn, scale, kind?, more? } }

	Kinds, all of them only a picture on each screen:
	  grow     comes out of the ground as long as somebody is near          hop      cannot sit still when somebody is near
	  lamp     goes on when somebody comes by and stays on; more = its lit recipe
	  walk     goes round along the wall, more = seconds for one round      swing    hangs and sways
	  pal      comes along with whoever has touched it, as far as the door; more = how high it floats
	  rain     something falls out of it, more = the name of the burst
]]

type Any = any

local TINTS = { 0xFF9CC2, 0x9ED6FF, 0xFFE07A, 0xB9F29A, 0xD6B4FF }

-- The same thing many times along the wall: fn(i, angle) -> thing without x and z; `from` and `till` in degrees, 90 = the way out.
local function round(many: number, from: number, till: number, far: number, fn: (number) -> Any): { Any }
	local out = {}
	for i = 1, many do
		local a = math.rad(from + (till - from) * (i - 1) / math.max(1, many - 1))
		local one = fn(i)
		local r = far + (one.far or 0)
		table.insert(out, {
			one[1],
			math.cos(a) * r,
			one[2] or 0,
			math.sin(a) * r,
			one.turn or (90 - math.deg(a) + 180),
			one.scale or 1,
			one.kind,
			one.more,
			tint = one.tint,
		})
	end
	return out
end

local function all(...: { Any }): { Any }
	local out = {}
	for _, list in { ... } do
		for _, one in list do
			table.insert(out, one)
		end
	end
	return out
end

local Rooms: { [string]: Any } = {
	-- Lost socks that crackle, and the wall a bolt lights up.
	g_toon_1 = {
		room = "hollow/room_roots",
		wall = 0xC07A48,
		path = 0xF2D29A,
		light = 0xFFD68C,
		soft = { "hollow/sock", 1.25, TINTS },
		picture = true,
		things = {
			{ "hollow/sock", 40, 0, 24, 60, 0.8, tint = 0xB9F29A },
			{ "hollow/sock", -44, 0, 6, 10, 0.7, tint = 0xD6B4FF },
			{ "toon/star", -30, 27, -28, 0, 1.6, "swing" },
			{ "toon/star", 27, 30, -20, 40, 1.3, "swing" },
			{ "toon/star", 6, 33, 18, 80, 1.5, "swing" },
			{ "toon/mole", 43, 0, -14, -70, 1, "hop" },
		},
	},
	-- A greenhouse: what she has sown comes up while one watches.
	g_toon_2 = {
		room = "hollow/room_green",
		wall = 0xBFEBB2,
		path = 0xF0CE94,
		light = 0xFFF3B8,
		soft = { "hollow/bloom", 1, TINTS },
		things = all(
			round(9, -210, 30, 42, function(i)
				return {
					if i % 3 == 0 then "toon/sunflower" else "toon/posy_tulip",
					scale = 0.9 - i % 2 * 0.2,
					kind = "grow",
				}
			end),
			{
				{ "toon/snail", 0, 0, 0, 0, 0.5, "walk", 90 },
				{ "toon/flowers", -33, 0, 30, 0, 0.45 },
				{ "toon/flowers", 36, 0, 33, 90, 0.45 },
			}
		),
	},
	-- A cave full of drawings that do not stay on the wall. One of them comes along.
	g_toon_3 = {
		room = "hollow/room_paper",
		wall = 0xF8F0DE,
		path = 0xCDB8F0,
		light = 0xD9C2FF,
		soft = { "hollow/blot", 1 },
		things = {
			{ "toon/blot_drawing", 0, 0, 0, 0, 1, "walk", 34 },
			{ "toon/blot_drawing", 0, 0, 0, 120, 0.7, "walk", 34 },
			{ "toon/blot_drawing", 0, 0, 0, 240, 0.85, "walk", 34 },
			{ "toon/blot_drawing", -4, 0, -30, 0, 0.4, "pal", 0 },
			{ "toon/star", -24, 26, -30, 0, 2, "swing" },
			{ "toon/star", 30, 29, -12, 40, 1.6, "swing" },
		},
	},
	-- The laundry room of rain: every kind has its own tub, and the clouds hang on the line to dry.
	g_plush_1 = {
		room = "hollow/room_wash",
		wall = 0xA9C8F4,
		path = 0xFFFBF4,
		light = 0xCFE4FF,
		soft = { "hollow/tub", 1, { 0x8FC6FF, 0xFFB3D1, 0xFFE07A, 0xB9F29A, 0xD6B4FF } },
		things = {
			{ "plush/cloud", -25, 25, 14, 20, 0.5, "rain", "splash" },
			{ "plush/cloud", 24, 27, 20, 80, 0.45, "rain", "petals" },
			{ "plush/cloud", -30, 24, -18, 200, 0.45, "rain", "sparkle" },
			{ "plush/cloud", 32, 25, -12, 300, 0.4, "rain", "feathers" },
			{ "plush/sock", -12, 22, -38, 0, 0.5, "swing" },
			{ "plush/sock", 0, 22, -41, 20, 0.6, "swing" },
			{ "plush/sock", 13, 22, -38, -10, 0.5, "swing" },
			{ "plush/mizzle_puddle", 6, 0, -22, 0, 1.2 },
			{ "plush/mizzle_puddle", -8, 0, 24, 70, 1 },
			{ "plush/duck", 8, 0.6, -20, 200, 0.5, "hop" },
		},
	},
	-- A chest of blankets. Under the last one lie some who were thought lost.
	g_plush_2 = {
		room = "hollow/room_chest",
		wall = 0xD9995F,
		path = 0xF3A3AE,
		light = 0xFFE1A6,
		soft = { "hollow/blankets", 1 },
		things = {
			{ "hollow/blankets", 42, 0, 26, 30, 0.9 },
			{ "hollow/blankets", -43, 0, 24, 80, 0.8 },
			{ "plush/bunny", 0, 0, -43, 0, 0.55, "hop" },
			{ "plush/owl", -10, 0, -43, 14, 0.6, "hop" },
			{ "plush/mouse", 10, 0, -43, -14, 0.6, "hop" },
			{ "plush/star", -22, 29, -20, 0, 2, "swing" },
			{ "plush/star", 24, 27, -26, 0, 1.7, "swing" },
			{ "plush/star", 0, 34, 14, 0, 2.2, "swing" },
		},
	},
	-- A warm hall of eggs that other people forgot. They hear who comes.
	g_plush_3 = {
		room = "hollow/room_wool",
		wall = 0xF4E6C8,
		path = 0x8DBBEA,
		light = 0xFFC98A,
		soft = { "plush/nest", 2.6 },
		things = all(
			round(15, -222, 42, 44, function(i)
				return {
					"plush/floe_egg",
					scale = 0.3 + i * 7 % 5 * 0.09,
					far = -(i % 3) * 3,
					turn = i * 50,
					kind = "hop",
					tint = TINTS[i % 5 + 1],
				}
			end),
			{ { "plush/floe_egg", 0, 0, -36, 0, 0.9, "hop" }, { "plush/lamp", 0, 39, -8, 0, 0.35, "swing" } }
		),
	},
	-- The inside of a sea chest: toys as large as ships, and somebody sleeps in every cup.
	g_jelly_1 = {
		room = "hollow/room_sea",
		wall = 0x45C0E2,
		path = 0xFFE7B0,
		light = 0x9BEFFF,
		soft = { "hollow/gum", 1, { 0x8BE36A, 0xFF9CC2, 0xFFE07A, 0xC9A0FF, 0xFF9E7A } },
		things = {
			{ "hollow/cup", -40, 0, 4, 60, 1, tint = 0xFFB3D1 },
			{ "hollow/cup", 41, 0, 8, -60, 1, tint = 0xB9F29A },
			{ "hollow/cup", -36, 0, -28, 120, 0.8, tint = 0xFFE07A },
			{ "jelly/duck", 36, 0, -28, -130, 0.5, "hop" },
			{ "jelly/duck", 0, 0, -44, 180, 0.35, "hop" },
			{ "jelly/medusa", -18, 24, -10, 0, 0.8, "swing" },
			{ "jelly/medusa", 20, 27, 2, 0, 0.7, "swing" },
			{ "jelly/star", 0, 30, -22, 0, 2, "swing" },
			{ "jelly/burble_bird", -4, 0, -20, 0, 1, "pal", 5 },
		},
	},
	-- A hangar of weather. The small sun and the small storm are glad about anybody who takes them as far as the door.
	g_jelly_2 = {
		room = "hollow/room_sky",
		wall = 0x7FC9FA,
		path = 0xFFE9BC,
		light = 0xFFE6B0,
		soft = { "hollow/cake", 1 },
		things = {
			{ "hollow/sun", -14, 0, -22, 0, 1, "pal", 7 },
			{ "hollow/storm", 15, 0, -20, 0, 1, "pal", 8 },
			{ "hollow/storm", -40, 22, 4, 0, 1.4, "rain", "splash" },
			{ "hollow/storm", 40, 24, 0, 0, 1.3, "rain", "sparkle" },
			{ "hollow/storm", 0, 30, -40, 0, 1.6, "rain", "feathers" },
			{ "jelly/bubble", -38, 6, -26, 0, 0.3, "hop" },
			{ "jelly/bubble", 40, 5, -26, 0, 0.26, "hop" },
		},
	},
	-- What he has collected against the dark. All of it is out until somebody walks by.
	g_jelly_3 = {
		room = "hollow/room_night",
		wall = 0x4A42A0,
		path = 0x7C72CE,
		light = 0x8F86D8,
		soft = { "hollow/gum", 1, { 0xC9B8FF, 0x9FE0FF, 0xFFE9A0 } },
		things = all(
			round(20, -232, 52, 47, function(i)
				local n = i % 3 + 1
				return {
					"hollow/light" .. n,
					kind = "lamp",
					more = "hollow/light" .. n .. "_on",
					far = -(i % 2) * 5,
					scale = 1 + i % 4 * 0.2,
				}
			end),
			round(14, -214, 34, 33, function(i)
				local n = (i + 1) % 3 + 1
				return {
					"hollow/light" .. n,
					kind = "lamp",
					more = "hollow/light" .. n .. "_on",
					far = -(i % 2) * 6,
					scale = 0.8,
				}
			end),
			{ { "jelly/lamplight_bird", 0, 0, -14, 0, 1, "pal", 5 } }
		),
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
	want("hollow/shell")
	want("hollow/path")
	want(room.room)
	want(room.soft[1])
	want(if room.picture then "hollow/picture" else nil)
	for _, one in room.things do
		want(one[1])
		want(if one[7] == "lamp" then one[8] else nil)
	end
	return out
end

return Rooms
