--[[
	Painted Forest: a picture that is being painted while one flies through it. What a pack is: core/client/World/README.md.

	The rule of this world: **the flyer is the brush.** Nothing here has a colour until somebody comes near; then it is
	painted in the season of its height (spring at the foot, winter under the roof), and what was painted stays, so the dive goes
	through a finished picture. A blot (the hazard) washes the colour off everything around for some seconds.

	The tower is a tree that is a brush, and its crowns are the seasons: a rabbit in blossom, a bear of leaves, a lion with autumn
	for a mane, an owl of snow. At each height one island with a tree and somebody small, and far behind it a portrait that leans
	out of its frame. Never more than twelve large things in the picture. The ground is the palette of the fox who paints it all
	(Palette.luau).
]]

local Moments = require(script.Parent.Moments)
local Palette = require(script.Parent.Palette)
local Season = require(script.Parent.Season)

type Any = any

local TAU = 2 * math.pi
-- What a blot does to the light.
local INK = { colour = -1, contrast = 0.3, exposure = -0.15 }
local PIECE = 98 -- studs of one piece of the trunk
local HEAD = 1.3 -- how much larger than its recipe a season is

local BIRDS = { 0xFF7A5C, 0xFFD24A, 0x5FB4F0, 0xFFA0C4, 0x7FD89A }
local SEASONS = { "painted/rabbit", "painted/bear", "painted/lion", "painted/owl" }
local DRAWN = { "painted/rabbit_sketch", "painted/bear_sketch", "painted/lion_sketch", "painted/owl_sketch" }

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function tower(place: Any)
	place:Put("painted/glass", place:At(0, 0, 0, 6), { shadow = false })
	for index = 0, 4 do
		place:Put(
			"painted/trunk",
			place:At(0, 0, 0, index * PIECE) * CFrame.Angles(0, -index * TAU / 3, 0),
			{ scale = 1.02, shadow = false }
		)
	end
	place:Put("painted/tip", place:At(0, 0, 0, 5 * PIECE - 4), { shadow = false, scale = 1.05 })
	for index = 1, 4 do
		Season.Put(place, {
			sketch = DRAWN,
			real = SEASONS,
			share = (index - 0.5) / 4,
			cframe = place:At(0.03 + index * 0.18, index * 0.382 + 0.5, 0),
			scale = HEAD,
			reach = 300,
			live = { breathe = 0.02, sway = 1.4, period = 4, phase = index * 0.3, far = 900 },
			watch = { near = 460, turn = 3, hop = 6 },
		})
	end
end

-- One island for each hundred and fifty studs, on the side the one below it is not; who lives there looks at whoever comes.
local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	for index = 1, count do
		local size = rng:Float(1.15, 1.45)
		local share = 0.07 + (index - 0.5) / count * 0.84
		local cframe = place:At(share, index * 0.382 + 0.2, rng:Float(118, 178 - 20 * size))
		Season.Put(place, {
			sketch = "painted/isle",
			real = "painted/isle",
			tint = "ground",
			share = share,
			cframe = cframe,
			scale = size,
			reach = 285,
		})
		local side = index % 2 * 2 - 1
		Season.Put(place, {
			sketch = "painted/tree",
			real = "painted/tree",
			tint = "leaves",
			share = share,
			cframe = cframe * CFrame.new(-9 * side * size, 1 * size, -5 * size) * CFrame.Angles(0, index, 0),
			scale = size * (1.1 + 0.12 * (index % 3)),
			reach = 270,
			live = { sway = 2.4, period = 4, phase = index * 0.3, far = 700 },
		})
		local thing, life = place:Put(
			if index % 2 == 1 then "painted/cub" else "painted/hedgehog",
			cframe * CFrame.new(7 * side * size, 2 * size, 7 * size),
			{ scale = 1.1 * size, live = { hop = 1.2, period = 2 } }
		)
		place:Watch(thing, { life = life, near = 190, turn = 3, hop = 4, tilt = 0.3 })
	end
end

-- Large and far: the lady and the one with the hat by turns.
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	for index = 1, count do
		local size = rng:Float(1.7, 2.1)
		local thing, life = place:Put(
			if index % 2 == 1 then "painted/lady" else "painted/hat",
			place:At(
				0.06 + (index - 0.5) / count * 0.86,
				index * 0.382 + 0.05,
				330 + 30 * size + rng:Float(0, 40)
			),
			{ scale = size, shadow = false, live = { swing = 3, bob = 4, period = 8, far = 1000 } }
		)
		place:Watch(thing, { life = life, near = 460, turn = 2, tilt = 0.4 })
	end
	for index = 1, place:Few(math.floor(place.Height / 120)) do
		local share = 0.03 + index * 0.17
		Season.Put(place, {
			real = "painted/cloud",
			tint = "cloud",
			share = share,
			cframe = place:At(share, index * 0.618 + 0.3, 350 + rng:Float(0, 70)),
			scale = rng:Float(1.9, 2.8),
			live = { drift = 8, bob = 2, period = 16, far = 900 },
		})
	end
end

-- What flies about: leaves in the colour of their season (petals, leaves, snow) and three paper birds.
local function air(place: Any)
	local rng = place.Rng
	local leaves = place:Few(16)
	for index = 1, leaves do
		local share = 0.03 + (index - 0.5) / leaves * 0.92
		Season.Put(place, {
			real = "painted/leaf",
			tint = "leaves",
			share = share,
			cframe = place:At(share, index * 0.618 + 0.1, rng:Float(84, 170))
				* CFrame.Angles(rng:Float(-1, 1), rng:Float(0, 6), rng:Float(-1, 1)),
			scale = rng:Float(1.3, 2.3),
			live = { drift = 12, bob = 5, swing = 24, period = 5 + index % 3, phase = index * 0.3 },
		})
	end
	for index = 1, place:Few(3) do
		local size = 1.7
		local cframe = place:At(0.1 + index * 0.24, index * 0.382 + 0.4, 132)
			* CFrame.Angles(0, math.pi / 2 + rng:Float(-0.4, 0.4), 0)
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

	Floor = Palette.Build,
	Gate = Palette.Gate,
	Burst = Palette.Burst,
	FloorStep = Palette.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		air(place)
		place:Own(function()
			local data = place.Data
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

	-- From far away: the palette and its painter; the tree with two seasons, and a portrait.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("painted/palette", place:At(0, 0, 0), { scale = 2.6, shadow = false })
			return
		end
		for index = 0, 1 do
			place:Put("painted/trunk", place:At(0, 0, 0, index * 245), { scale = 2.5, shadow = false })
		end
		place:Put("painted/rabbit", place:At(0.21, 0.88, 0), { scale = 1.6, shadow = false })
		place:Put("painted/lion", place:At(0.57, 0.65, 0), { scale = 1.6, shadow = false })
		place:Put("painted/tip", place:At(0, 0, 0, 480), { scale = 1.3, shadow = false })
		place:Put("painted/hat", place:At(0.4, 0.3, 400), { scale = 2.2, shadow = false })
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
