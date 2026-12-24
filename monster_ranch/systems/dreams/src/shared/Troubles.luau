--[[
	Troubles: the second sleeper's power gone wild (README). Ids are those of content/Powers.

	  every     seconds from one act to the next (server/Trouble does them)
	  likes     rooms in which it says most: they come more often
	  spoils    fn(way, room) -> true: with this trouble the way does not work, unless the room has a shelter
	  adds      fn(room) -> { way }: what one can do only because of it
	  shelter   what stands in a room to keep a way open; the place kit gives it its look
	A trouble never hurts: the worst is a body smaller for a moment, or back at the last hem.
]]

local function slow(way: any, from: number): boolean
	return (way.slow or 0) >= from
end

local function onlyIn(id: string, ways: { any }): (any) -> { any }
	return function(room)
		return if room.id == id then ways else {}
	end
end

local function none(): { any }
	return {}
end

local List: { any } = {
	{
		id = "bolt",
		name = "The jealous storm",
		every = 6,
		likes = { "gust", "river", "maze" },
		shelter = "rod",
		-- Hunts whoever is tallest, from a house upwards; somebody taller put down is as good as a rod.
		spoils = function(way)
			local tallest = 0
			for _, size in way.set or {} do
				tallest = math.max(tallest, size)
			end
			return way.by >= 2 and slow(way, 4) and tallest <= way.by
		end,
		adds = none,
	},
	{
		id = "updraft",
		name = "The hiccup",
		every = 10,
		likes = { "ledge", "gust", "crack" },
		shelter = "roof",
		spoils = function(way, room)
			return room.id == "gust" and way.by <= 1
		end,
		adds = function(room)
			if room.id == "ledge" then
				return { { by = 0 }, { by = 1 } }
			end
			return {}
		end,
	},
	{
		id = "copy",
		name = "The one who was me",
		every = 3,
		likes = { "plate", "scale", "march" },
		shelter = "mirror",
		spoils = function(way)
			return way.by <= 1 and slow(way, 9) -- it catches up with whoever dawdles
		end,
		-- The double stays on the plate as big as I was.
		adds = function(room)
			if room.weight then
				return { { by = room.weight } }
			end
			return {}
		end,
	},
	{
		id = "comet",
		name = "The hot potato",
		every = 1,
		likes = { "hush", "crack", "maze" },
		shelter = "tiles",
		spoils = function(way)
			return way.by >= 2 and slow(way, 4)
		end,
		adds = onlyIn("crack", { { by = 1, slow = 3 } }), -- whoever leans on the wall melts a hole into it
	},
	{
		id = "bubble",
		name = "The bath that ran over",
		every = 5,
		likes = { "ledge", "crack", "hush" },
		shelter = "roof",
		spoils = function(way)
			return way.by == 0 and slow(way, 6)
		end,
		adds = onlyIn("ledge", { { by = 0 } }),
	},
	{
		id = "float",
		name = "Gravity is asleep too",
		every = 0,
		likes = { "canyon", "gap", "gust" },
		shelter = "roof",
		spoils = function(way, room)
			-- Lighter than it looks; and the cushion throws nobody who comes down like a feather.
			return room.id == "gust" and way.by == 2 or room.id == "ledge" and way.by == 0 and way.grow ~= nil
		end,
		adds = function(room)
			if room.id == "ledge" then
				return { { by = 0 }, { by = 1 } }
			elseif room.id == "gap" or room.id == "canyon" then
				return { { by = 1 } }
			end
			return {}
		end,
	},
	{
		id = "blackhole",
		name = "The hungry button hole",
		every = 7,
		likes = { "march", "river", "hush" },
		shelter = "groove",
		spoils = function(way)
			return way.by == 0 and slow(way, 7)
		end,
		adds = onlyIn("march", { { by = 0 } }),
	},
	{
		id = "slam",
		name = "The ceiling that counts sheep",
		every = 6,
		likes = { "plate", "scale", "gust" },
		shelter = "pillar",
		spoils = function(way)
			return way.by >= 2 and slow(way, 4)
		end,
		adds = onlyIn("plate", { { by = 0 }, { by = 1 } }),
	},
	{
		id = "lasso",
		name = "The rope that wants to play",
		every = 5,
		likes = { "maze", "march", "crack" },
		shelter = "post",
		spoils = function(way)
			return way.by == 1 and slow(way, 5)
		end,
		adds = onlyIn("crack", { { by = 2 } }), -- hold on, and it pulls the wall down
	},
	{
		id = "cloud",
		name = "Monday morning",
		every = 0,
		likes = { "march", "river", "gust" },
		shelter = "coffee",
		spoils = function(way, room)
			-- Too sleepy to leap; a bridge, a stuff or a friend still does it.
			return (room.id == "gap" or room.id == "canyon")
					and not (way.set or way.grow or way.stuff or way.call)
				or room.id == "ledge" and way.by == 0 and way.grow ~= nil
		end,
		adds = onlyIn("march", { { by = 0 }, { by = 2 } }),
	},
	{
		id = "bloom",
		name = "The garden in a hurry",
		every = 4,
		likes = { "plate", "ledge", "gap" },
		shelter = "path",
		spoils = function(way, room)
			return room.id == "river" and way.by == 0 -- the boat grows, and it runs aground
		end,
		-- The toy does it by itself, if one dares to wait.
		adds = function(room)
			if room.toy and room.toy.needs <= 2 then
				return { { by = 0 }, { by = 1 } }
			end
			return {}
		end,
	},
	{
		id = "echo",
		name = "What you said",
		every = 5,
		likes = { "guard", "scale", "maze" },
		shelter = "wool",
		spoils = function(way)
			return (way.by == 1 or way.by == 2) and slow(way, 5)
		end,
		adds = none,
	},
}

local ById: { [string]: any } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById }
