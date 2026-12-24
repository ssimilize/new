--[[
	Plush Hills. What a pack is: core/client/World/README.md; how one is made: systems/world_toon/README.md.

	The bed of a child as large as a country: everything was sewn by hand, stuffed too full, and is fond of you. The tower is
	three stuffed animals on cushions, one on top of the other, and somebody still knits on top of them, as far as the cat
	allows it. At each height one hat that flies on its head with somebody on it, and one large thing far behind: a hill that
	is a back, a whale that was a sock. Between them the sheep one counts. Never more than twelve things in the picture: the
	sky is a quilt (Stage/Sky/Painters/plush), and it has to be seen. The ground is somebody's blanket (Quilt.luau).
]]

local Moments = require(script.Parent.Moments)
local Quilt = require(script.Parent.Quilt)

type Any = any

local PIECE = 134 -- studs of one animal with its cushion; its recipe is 100 high
local TOP = 150 -- studs left for the knitting and its needles
local PALS = { "plush/pal_pig", "plush/pal_sheep", "plush/pal_chick" }
local SLEEPER = "plush/pal_sheep"

local function tower(place: Any)
	local tall = place.Height - TOP
	local count = math.floor(tall / PIECE + 0.5)
	for index = 0, count - 1 do
		local name = PALS[index % 3 + 1]
		local home = place:At(index * tall / count / place.Height, index * 0.29 + 0.1, 0)
		-- What belongs to one of them moves as one: same phase, same turn.
		local function put(what: string, seen: ((boolean, Any) -> ())?)
			local thing, life = place:Put(what, home, {
				scale = tall / count / 100,
				shadow = false,
				live = {
					breathe = if name == SLEEPER then 0.022 else 0.012,
					period = 6,
					phase = index * 0.618 % 1,
					far = 800,
				},
			})
			place:Watch(thing, {
				life = life,
				near = 420,
				turn = 3,
				hop = 0,
				seen = if seen
					then function(on)
						seen(on, thing)
					end
					else nil,
			})
		end
		put(name)
		if name == SLEEPER then
			-- She sleeps until somebody comes by; then she wants to count him.
			put("plush/sheep_nap", function(on, thing)
				place:Swap(thing, if on then "plush/sheep_wake" else "plush/sheep_nap")
			end)
		end
	end
	local wool = place:At(1 - TOP / place.Height, 0.3, 0)
	place:Put("plush/knitting", wool, { shadow = false, live = { breathe = 0.02, period = 8, far = 800 } })
	for side = -1, 1, 2 do
		place:Put(
			"plush/needle",
			wool * CFrame.new(side * 20, 18, -22) * CFrame.Angles(0, 0, -side * 0.42),
			{ shadow = false, live = { sway = 5, period = 1, phase = side, far = 800 } }
		)
	end
end

local GUESTS = {
	"plush/bunny",
	"plush/owl",
	"plush/elephant",
	"plush/mouse",
	"plush/pincushion",
	"plush/duck",
	"plush/caterpillar",
}
local STANDS = { "plush/tree", "plush/spool", "plush/flowers" }

-- One hat for each hundred and fifty studs of height, on the side the one below it is not.
local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 156))
	for index = 1, count do
		local size = rng:Float(1.15, 1.45)
		local radius = rng:Float(118, 186 - 21 * size)
		local cframe = place:At(0.08 + (index - 0.5) / count * 0.84, index * 0.382 + 0.2, radius)
		place:Put(
			if index % 2 == 1 then "plush/isle_hat" else "plush/isle_cap",
			cframe,
			{ scale = size, shadow = false }
		)
		place:Put(
			STANDS[index % #STANDS + 1],
			cframe * CFrame.new(-7 * size, 0, -4 * size),
			{ scale = size * rng:Float(0.7, 0.9) }
		)
		local thing, life = place:Put(
			GUESTS[index % #GUESTS + 1],
			cframe * CFrame.new(6 * size, 0, 5 * size),
			{ scale = 1.15, live = { breathe = 0.05, period = 2 } }
		)
		place:Watch(thing, { life = life, near = 150, hop = 3.4, tilt = 0.25 })
	end
end

-- Large and far: a hill that is a back, a whale that was a sock, by turns.
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	for index = 1, count do
		local hill = index % 2 == 1
		local size = if hill then rng:Float(1.1, 1.4) else rng:Float(2.2, 2.7)
		local cframe = place:At(
			0.06 + (index - 0.5) / count * 0.86,
			index * 0.382 + 0.45,
			326 + (if hill then 60 else 26) * size + rng:Float(0, 50)
		)
		if not hill then
			cframe *= CFrame.Angles(0, 0.9, 0)
		end
		local thing, life = place:Put(if hill then "plush/hill" else "plush/whale", cframe, {
			scale = size,
			shadow = false,
			live = { bob = if hill then 2 else 6, period = 13, far = 1000 },
		})
		if hill then
			place:Watch(thing, { life = life, near = 330, turn = 3, hop = 7 })
		end
	end
end

-- The stuffing that got away: large, slow and far out.
local function clouds(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 134))
	for index = 1, count do
		local size = rng:Float(2, 3.2)
		place:Put(
			"plush/cloud",
			place:At(0.05 + (index - 0.5) / count * 0.86, index * 0.618, 330 + 22 * size + rng:Float(0, 90)),
			{ scale = size, shadow = false, live = { drift = 7, bob = 2, period = 26, far = 1000 } }
		)
	end
end

-- Five sheep, one after the other, hop on the beat, far enough apart to be counted.
local function sheep(place: Any)
	local flock = {}
	for index = 1, place:Few(5) do
		flock[index] = place:Put("plush/sheep", place:At(0.5, 0, 172), { scale = 1.15, shadow = false })
	end
	place.Data.sheep = flock
end

local function hop(place: Any, beat: number)
	if math.abs(place:Eye().Y - place.Floor - place.Height / 2) > place.Height then
		return
	end
	for index, one in place.Data.sheep do
		local jump = beat / 2 - index * 0.35
		local air = math.abs(math.sin(jump * math.pi))
		local a = beat * 0.02 - index * 0.075
		one:PivotTo(
			place:At(0.46 + 0.22 * math.sin(beat * 0.03), a, 172, 24 * air)
				* CFrame.Angles(0, math.pi / 2, 0)
				* CFrame.Angles(
					0.5 * math.cos(jump * math.pi) * (if math.sin(jump * math.pi) > 0 then -1 else 1),
					0,
					0
				)
		)
	end
end

return {
	Id = "plush",

	Floor = Quilt.Build,
	Gate = Quilt.Gate,
	Burst = Quilt.Burst,
	FloorStep = Quilt.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		clouds(place)
		sheep(place)
	end,
	Step = function(place: Any, beat: number)
		if place.Data.sheep then
			hop(place, beat)
		end
	end,

	-- From far away: the quilt in one piece, three animals, hills and a whale. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("plush/quilt_far", place:At(0, 0, 0), { shadow = false })
			return
		end
		for index = 0, 2 do
			place:Put(
				PALS[index + 1],
				place:At(index / 3, index * 0.29 + 0.1, 0),
				{ scale = place.Height / 300, shadow = false }
			)
			place:Put(
				if index == 1 then "plush/whale" else "plush/hill",
				place:At(0.2 + index * 0.27, index * 0.382, 340),
				{ scale = if index == 1 then 2.6 else 1.4, shadow = false }
			)
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "plush/star",
		ring = "plush/ring",
		glow = "plush/glow",
		hazard = "plush/yarn",
		nest = "plush/nest",
		cell = "plush/cell",
	},
}
