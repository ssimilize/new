--[[
	Painted Forest: a picture that is being painted while one flies through it. What a pack is: core/client/World/README.md.

	The rule of this world: **the flyer is the brush.** Nothing here has a colour until somebody comes near; then it is
	painted, stroke by stroke, in the season of its height (spring at the foot, winter under the roof), and what was painted
	stays, so the dive goes through a finished picture. A blot (the hazard) washes the colour off everything around for some
	seconds. The tower is a tree that is a brush: its trunk fills with paint as fast as one climbs.
]]

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)
local Season = require(script.Parent.Season)

type Any = any

local TAU = 2 * math.pi
local PIECE = 98 -- studs of one piece of the trunk

local function tower(place: Any)
	place:Put("painted/glass", place:At(0, 0, 0, 6), { shadow = false })
	for index = 0, 4 do
		local cframe = place:At(0, 0, 0, index * PIECE) * CFrame.Angles(0, -index * TAU / 3, 0)
		Season.Put(place, {
			sketch = "painted/trunk_sketch",
			real = "painted/trunk",
			share = 0,
			-- Its season is always the first: wood is wood.

			cframe = cframe,
			scale = 1.02,
			reach = 60,
		})
	end
	place:Put("painted/tip", place:At(0, 0, 0, 5 * PIECE - 4), { shadow = false, scale = 1.05 })
	local crowns =
		{ "painted/crown_spring", "painted/crown_summer", "painted/crown_autumn", "painted/crown_winter" }
	for index = 1, 4 do
		local share = 0.02 + index * 0.17
		Season.Put(place, {
			sketch = "painted/crown_sketch",
			real = crowns,
			share = (index - 0.5) / 4,
			cframe = place:At(share, index * 0.2, 0),
			scale = 1.12 - 0.06 * index,
			reach = 330,
			live = { breathe = 0.025, sway = 1, period = 4, far = 900 },
			watch = { near = 460, turn = 3, hop = 4 },
		})
	end
end

-- Somebody who only looks.
local function guest(place: Any, name: string, cframe: CFrame, scale: number, live: Any?): Any
	local thing, life =
		place:Put(name, cframe, { scale = scale, live = live or { breathe = 0.04, period = 2 } })
	place:Watch(thing, { life = life, near = 180, hop = 3 * scale, tilt = 0.4 })
	return thing
end

-- What stands on an island, by the season it was planned for.
local HOUSES = { "painted/bridge", "painted/sunflowers", "painted/haystack", "painted/hut" }
local FOLK = { "painted/fox", "painted/frog", "painted/hedgehog", "painted/snail", "painted/caterpillar" }

local function island(place: Any, share: number, cframe: CFrame, size: number, index: number, far: boolean)
	Season.Put(place, {
		sketch = "painted/isle_sketch",
		real = "painted/isle",
		tint = "ground",
		share = share,
		cframe = cframe,
		scale = size,
		reach = if far then 360 else 175,
	})
	local side = index % 2 * 2 - 1
	Season.Put(place, {
		sketch = "painted/tree_sketch",
		real = "painted/tree",
		tint = "leaves",
		share = share,
		cframe = cframe * CFrame.new(-10 * side * size, 1 * size, -5 * size) * CFrame.Angles(0, index, 0),
		scale = size * (1 + 0.12 * (index % 3)),
		reach = if far then 350 else 165,
		live = { sway = 2.4, period = 4, phase = index * 0.3, far = 700 },
	})
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(8)
	for index = 1, count do
		local size = rng:Float(0.9, 1.2)
		local share, angle = 0.09 + (index - 0.5) / count * 0.84, index * 0.382 + 0.08
		local cframe = place:At(share, angle, rng:Float(108, 148))
		island(place, share, cframe, size, index, false)
		local side = index % 2 * 2 - 1
		local house = HOUSES[Season.at(place, share)]
		if index % 2 == 1 then
			guest(
				place,
				house,
				cframe * CFrame.new(5 * side * size, 1.4 * size, 5 * size),
				0.8 * size,
				{ breathe = 0.02, period = 4 }
			)
		else
			guest(
				place,
				FOLK[index // 2 % #FOLK + 1],
				cframe * CFrame.new(5 * side * size, 1.4 * size, 9 * size),
				1.15 * size,
				{ hop = 1.2, period = 2 }
			)
		end
	end
	-- Pictures that hang in the air, their eyes on whoever comes.
	for index = 1, place:Few(4) do
		local name = if index % 2 == 1 then "painted/portrait_cat" else "painted/portrait_dog"
		local cframe = place:At(0.12 + index * 0.19, index * 0.382 + 0.27, rng:Float(120, 150))
		local thing, life =
			place:Put(name, cframe, { scale = 1.25, live = { swing = 4, bob = 1.5, period = 6 } })
		place:Watch(thing, { life = life, near = 330, turn = 5, tilt = 0.8 })
	end
	guest(place, "painted/owl", place:At(0.56, 0.2, 68), 1.7, { bob = 3, period = 4 })
	for index = 1, place:Few(3) do
		local cframe = place:At(0.2 + index * 0.22, index * 0.618, 158)
		if index == 2 then
			place:Put(
				"painted/clock",
				cframe,
				{ scale = 1.5, live = { swing = 3, breathe = 0.04, period = 8 } }
			)
		else
			guest(place, "painted/mouse", cframe, 1.5, { drift = 14, bob = 5, swing = 6, period = 7 })
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(9)
	for index = 1, count do
		local share, angle = 0.05 + (index - 0.5) / count * 0.9, index * 0.382 + 0.27
		local size = rng:Float(1.7, 2.3)
		local cframe = place:At(share, angle, 326 + 22 * size + rng:Float(0, 40))
		local kind = index % 3
		if kind == 1 then
			place:Put(
				"painted/wave",
				cframe * CFrame.Angles(0, rng:Float(-0.5, 0.5), 0),
				{ scale = size, shadow = false, live = { swing = 4, bob = 4, period = 8, far = 900 } }
			)
		else
			island(place, share, cframe, size, index, true)
			if kind == 2 then
				for k = 0, 1 do
					place:Put(
						"painted/cypress",
						cframe * CFrame.new((7 + 8 * k) * size, size, (4 - 9 * k) * size),
						{
							scale = size * (1 - 0.25 * k),
							shadow = false,
							live = { sway = 3, period = 4, phase = k * 0.4, far = 900 },
						}
					)
				end
			else
				guest(
					place,
					HOUSES[Season.at(place, share)],
					cframe * CFrame.new(5 * size, 1.4 * size, 4 * size),
					size,
					{ breathe = 0.02, period = 4, far = 900 }
				)
			end
		end
	end
	for index = 1, place:Few(8) do
		local inside = index % 3 == 0
		local share = 0.04 + index * 0.115
		Season.Put(place, {
			real = "painted/cloud",
			tint = "cloud",
			share = share,
			cframe = place:At(
				share,
				index * 0.618,
				if inside then rng:Float(84, 140) else 336 + rng:Float(0, 70)
			),
			scale = if inside then rng:Float(0.7, 1) else rng:Float(1.6, 2.8),
			live = { drift = 8, bob = 2, period = 16, far = 900 },
		})
	end
end

local here: Any = nil -- the place somebody is in, for Bump

local Pack = {
	Id = "painted",

	Floor = Ceiling.Build,
	Ceiling = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		place:Own(function()
			if here == place then
				here = nil
			end
		end)
	end,

	Step = function(place: Any, _: number, dt: number)
		local over = place:Eye().Y - place.Floor
		if over > 0 and over < place.Height then
			here = place
		end
		Season.Step(place, dt)
	end,

	-- From far away: a pencil line with two crowns, and the brush at its end.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 1 do
				place:Put(
					"painted/canvas",
					place:At(0, index / 2 + 0.1, 190),
					{ scale = 2.6, shadow = false }
				)
			end
		else
			for index = 0, 1 do
				place:Put(
					"painted/trunk_sketch",
					place:At(0, 0, 0, index * 245),
					{ scale = 2.5, shadow = false }
				)
			end
			place:Put("painted/crown_spring", place:At(0.25, 0, 0), { scale = 1.6, shadow = false })
			place:Put("painted/crown_autumn", place:At(0.6, 0.5, 0), { scale = 1.6, shadow = false })
			place:Put("painted/tip", place:At(0, 0, 0, 480), { scale = 1.3, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "painted/star",
		ring = "painted/ring",
		glow = "painted/glow",
		hazard = "painted/blot",
		nest = "painted/nest",
		cell = "painted/cell",
	},
}

-- Somebody has flown into a blot: ink over everything near.
function Pack.Bump()
	if here then
		Season.Wash(here, here:Eye(), 300)
	end
end

return Pack
