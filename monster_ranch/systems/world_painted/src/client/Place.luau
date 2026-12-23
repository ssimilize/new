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
-- The shadows of the look are deep green; one flies towards undersides here, so they get the colour of paper in the evening.
-- (Laid over the look, like in Film City and Fluff Peaks; asked for in design/lanes/requests/worlds-c.md.)
local AIR = { shade = Color3.fromRGB(196, 176, 188), exposure = 0.04 }
-- What a blot does to the light.
local INK = { colour = -1, contrast = 0.3, exposure = -0.15 }
local PIECE = 98 -- studs of one piece of the trunk

local BIRDS = { 0xFF7A5C, 0xFFD24A, 0x5FB4F0, 0xFFA0C4, 0x7FD89A }

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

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
			reach = 130,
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
		reach = if far then 440 else 285,
	})
	local side = index % 2 * 2 - 1
	Season.Put(place, {
		sketch = "painted/tree_sketch",
		real = "painted/tree",
		tint = "leaves",
		share = share,
		cframe = cframe * CFrame.new(-10 * side * size, 1 * size, -5 * size) * CFrame.Angles(0, index, 0),
		scale = size * (1 + 0.12 * (index % 3)),
		reach = if far then 430 else 270,
		live = { sway = 2.4, period = 4, phase = index * 0.3, far = 700 },
	})
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(12)
	for index = 1, count do
		local size = rng:Float(0.8, 1.2)
		local share, angle = 0.09 + (index - 0.5) / count * 0.84, index * 0.382 + 0.08
		local cframe = place:At(share, angle, rng:Float(100, 150))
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
	for index = 1, place:Few(6) do
		local name = if index % 2 == 1 then "painted/portrait_cat" else "painted/portrait_dog"
		local cframe = place:At(0.08 + index * 0.14, index * 0.382 + 0.27, rng:Float(120, 150))
		local thing, life =
			place:Put(name, cframe, { scale = 1.25, live = { swing = 4, bob = 1.5, period = 6 } })
		place:Watch(thing, { life = life, near = 330, turn = 5, tilt = 0.8 })
	end
	guest(place, "painted/owl", place:At(0.56, 0.2, 68), 1.7, { bob = 3, period = 4 })
	for index = 1, place:Few(6) do
		local cframe = place:At(0.08 + index * 0.14, index * 0.618, 158)
		if index % 3 == 2 then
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
	local count = place:Few(14)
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
	for index = 1, place:Few(15) do
		local inside = index % 3 == 0
		local share = 0.03 + index * 0.062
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

-- What flies about: leaves in the colour of their season (petals, leaves, snow) and paper birds.
local function air(place: Any)
	local rng = place.Rng
	local leaves = place:Few(34)
	for index = 1, leaves do
		local share = 0.03 + (index - 0.5) / leaves * 0.92
		local inside = index % 5 < 3
		Season.Put(place, {
			real = "painted/leaf",
			tint = "leaves",
			share = share,
			cframe = place:At(
				share,
				index * 0.618 + 0.1,
				if inside then rng:Float(74, 160) else rng:Float(312, 350)
			) * CFrame.Angles(rng:Float(-1, 1), rng:Float(0, 6), rng:Float(-1, 1)),
			scale = if inside then rng:Float(1.2, 2.2) else rng:Float(2.2, 3.4),
			live = { drift = 12, bob = 5, swing = 24, period = 5 + index % 3, phase = index * 0.3 },
		})
	end
	for index = 1, place:Few(8) do
		local inside = index % 2 == 0
		local cframe = place:At(0.04 + index * 0.11, index * 0.382 + 0.4, if inside then 120 else 318)
			* CFrame.Angles(0, math.pi / 2 + rng:Float(-0.4, 0.4), 0)
		local size = if inside then 1.1 else 2.4
		local tone = colour(BIRDS[index % #BIRDS + 1])
		-- All three float together; the wings beat around the joint at their root.
		local live = { bob = 1.6 * size, period = 2, phase = index * 0.3, far = 700 }
		place:Put("painted/crane", cframe, { scale = size, shadow = false, colour = tone, live = live })
		for side = 0, 1 do
			local wing = table.clone(live) :: Any
			wing.flap = 30
			place:Put(
				"painted/crane_wing",
				cframe
					* CFrame.new(0, 0.8 * size, 0)
					* CFrame.Angles(0, side * math.pi, 0)
					* CFrame.Angles(0, 0, 0.3),
				{ scale = size, shadow = false, colour = tone, live = wing }
			)
		end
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
		air(place)
		place:Own(function()
			local data = place.Data
			if data.air then
				data.air:Release(0.3)
				data.air = nil
			end
			if data.ink then
				data.ink:Release(0.3)
				data.ink = nil
			end
			if here == place then
				here = nil
			end
		end)
	end,

	Step = function(place: Any, _: number, dt: number)
		local over = place:Eye().Y - place.Floor
		local data = place.Data
		local on = over > -4 and over < place.Height
		if on then
			here = place
			data.air = data.air or place.Stage.Light:Push("painted.air", AIR, 0.3)
		elseif data.air then
			data.air:Release(0.3)
			data.air = nil
		end
		if data.ink then
			data.dry -= dt
			if data.dry <= 0 or not on then
				data.ink:Release(2.4)
				data.ink = nil
			end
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
		-- For a moment there is no colour anywhere; Step lets it seep back.
		local stage = here.Stage
		here.Data.ink = stage.Light:Push("painted.ink", INK, 0.05)
		here.Data.dry = 0.35
		stage.Sound:Play("splat", { pitch = 0.6, volume = 0.9 })
	end
end

return Pack
