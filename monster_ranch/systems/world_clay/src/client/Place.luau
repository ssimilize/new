--[[
	Clay Canyon. What a pack is: core/client/World/README.md; how one is made: systems/world_toon/README.md.

	The tower is a totem of pots as big as town halls: a grumpy one, one who laughs at him, one who sleeps until somebody
	flies by. At each height one island with somebody on it and one large thing far behind it (a table hill with a face, an
	arch); clouds that are snails, and birds with ties on their way to a meeting. Never more than twelve things in the picture:
	the sky is a glazed bowl (Stage/Sky/Painters/clay), and it has to be seen. The ground is a potter's wheel (Wheel.luau).
]]

local Film = require(script.Parent.Film)
local Moments = require(script.Parent.Moments)
local Wheel = require(script.Parent.Wheel)

type Any = any

local TAU = 2 * math.pi
local POT = 134 -- studs of one pot; its recipe is 100 high
local POTS = { "clay/pot_grump", "clay/pot_grin", "clay/pot_nap" }
local SLEEPER = "clay/pot_nap"

local function totem(place: Any)
	local count = math.floor(place.Height / POT + 0.5)
	for index = 0, count - 1 do
		local name = POTS[index % 3 + 1]
		local home = place:At(index / count, index * 0.29 + 0.1, 0)
		-- What belongs to one pot moves as one: same phase, same turn.
		local function put(what: string, seen: ((boolean, Any) -> ())?)
			local thing, life = place:Put(what, home, {
				scale = place.Height / count / 100,
				shadow = false,
				live = {
					breathe = if name == SLEEPER then 0.022 else 0.01,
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
			-- He snores until somebody comes by; then his eyes pop out.
			put("clay/nap_snore", function(on, thing)
				place:Swap(thing, if on then "clay/nap_eyes" else "clay/nap_snore")
			end)
		end
		-- Somebody lives on the rim between two pots.
		if index % 2 == 0 and index > 0 then
			local a = index * 0.41
			place:Put("clay/lizard", place:At(index / count, a, 54, -40), {
				scale = 1.7,
				live = { bob = 1, period = 5, far = 500 },
			})
		end
	end
end

local function guest(place: Any, name: string, cframe: CFrame, scale: number)
	local thing, life = place:Put(name, cframe, { scale = scale, live = { breathe = 0.04, period = 2 } })
	place:Watch(thing, { life = life, near = 150, hop = 3 * scale, tilt = 0.25 })
end

local GUESTS =
	{ "clay/llama", "clay/owl", "clay/tortoise", "clay/worm", "clay/dillo", "clay/goat", "clay/beetle" }

-- One island for each hundred and fifty studs of height, on the side the one below it is not.
local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 156))
	for index = 1, count do
		local size = rng:Float(1.05, 1.35)
		local radius = rng:Float(118, 186 - 21 * size)
		local cframe = place:At(0.08 + (index - 0.5) / count * 0.84, index * 0.382 + 0.2, radius)
		local slab = index % 2 == 1
		place:Put(
			if slab then "clay/isle_slab" else "clay/isle_pot",
			cframe,
			{ scale = size, shadow = false }
		)
		place:Put(
			({ "clay/cactus", "clay/tree", "clay/hoodoo" })[index % 3 + 1],
			cframe * CFrame.new(-7 * size, 0, -4 * size),
			{ scale = size * rng:Float(0.95, 1.2) }
		)
		guest(place, GUESTS[index % #GUESTS + 1], cframe * CFrame.new(6 * size, 0, 4 * size), 1.15)
		-- And one whose house is the other way up.
		if index % 3 == 1 and slab then
			guest(
				place,
				GUESTS[(index + 3) % #GUESTS + 1],
				cframe * CFrame.new(-10 * size, -8.4 * size, 5 * size) * CFrame.Angles(math.pi, 0, 0),
				1
			)
		end
	end
end

-- Large and far: a table hill with a face, an arch with a llama on it, by turns.
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	for index = 1, count do
		local mesa = index % 2 == 1
		local size = rng:Float(1.5, 1.9)
		local cframe = place:At(
			0.06 + (index - 0.5) / count * 0.86,
			index * 0.382 + 0.45,
			326 + 32 * size + rng:Float(0, 50)
		)
		local thing, life = place:Put(
			if mesa then "clay/mesa" else "clay/isle_arch",
			cframe,
			{ scale = size, shadow = false, live = { bob = 2, period = 13, far = 1000 } }
		)
		if mesa then
			place:Watch(thing, { life = life, near = 330, turn = 3, hop = 7 })
		else
			place:Put("clay/llama", cframe * CFrame.new(4 * size, 0, 6 * size), { scale = size * 1.5 })
		end
	end
end

-- The clouds: large, slow and far out.
local function snails(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 134))
	for index = 1, count do
		local size = rng:Float(1.7, 2.9)
		place:Put(
			"clay/snail",
			place:At(0.05 + (index - 0.5) / count * 0.86, index * 0.618, 330 + 26 * size + rng:Float(0, 90))
				* CFrame.Angles(0, if index % 2 == 0 then 0 else math.pi, 0),
			{ scale = size, shadow = false, live = { drift = 7, bob = 2, period = 26, far = 1000 } }
		)
	end
end

-- Nine of them, always late, always in line. Wings up, wings down: two pictures are enough.
local function birds(place: Any)
	local flock = {}
	place.Data.birds = flock
	for index = 1, place:Few(9) do
		flock[index] = Film.new(place, { "clay/bird_up", "clay/bird_down" }, 1.7)
	end
end

local function fly(place: Any, beat: number)
	local clock = Film.Picture(beat / 2)
	if clock == place.Data.clock then
		return
	end
	place.Data.clock = clock
	for index, bird in place.Data.birds do
		local a = clock * 0.16 - index * 0.17
		local share = 0.5 + 0.34 * math.sin(clock * 0.05 + 1)
		local at = place:At(share, a / TAU, 172, 6 * math.sin(clock * 1.4 - index))
		bird:Show(math.floor(clock * 6 + index) % 2 + 1, at * CFrame.Angles(0, -math.pi / 2, 0.25))
	end
end

return {
	Id = "clay",

	Floor = Wheel.Build,
	Gate = Wheel.Gate,
	Burst = Wheel.Burst,
	FloorStep = Wheel.Step,

	Build = function(place: Any)
		totem(place)
		near(place)
		far(place)
		snails(place)
		birds(place)
	end,
	Step = function(place: Any, beat: number)
		if place.Data.birds then
			fly(place, beat)
		end
	end,

	-- From far away: the wheel in one piece, three pots, table hills. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("clay/wheel_far", place:At(0, 0, 0), { shadow = false })
			return
		end
		for index = 0, 2 do
			place:Put(
				POTS[index + 1],
				place:At(index / 3, index * 0.29 + 0.1, 0),
				{ scale = place.Height / 300, shadow = false }
			)
			place:Put(
				if index == 1 then "clay/isle_arch" else "clay/mesa",
				place:At(0.2 + index * 0.27, index * 0.382, 330),
				{ scale = 1.7, shadow = false }
			)
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "clay/star",
		ring = "clay/ring",
		glow = "clay/glow",
		hazard = "clay/lump",
		nest = "clay/nest",
		cell = "clay/cell",
	},
}
