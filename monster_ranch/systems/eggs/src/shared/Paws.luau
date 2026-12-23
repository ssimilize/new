--[[
	Paws: the prints that twins leave. On the nest at home there is a band of cloth with eight hollows; each print lies in one
	of them, made in the craft of its world. Print 1 is on the left of whoever looks at the nest from the pad.

		Paws.FULL                    how many there are
		Paws.slot(index) -> CFrame   of a hollow, from the pivot of the cradle; the print looks to +z
		Paws.SCALE                   how large a print lies in it
		Paws.shape(Shape, colour, thick) -> Shape      one paw, one stud wide, looks to +z
		Paws.recipe(world) -> recipe                           <world>/egg_paw, for the kit
		Paws.band(Shape) -> Shape                              the cloth with its hollows
		Paws.colour(world) -> Color3                           what a print of this world is coloured with
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Config = require(script.Parent.Config)

type Any = any

local Paws = { FULL = Config.PRINTS, SCALE = 0.7 }

local FRONT = math.atan2(-10.6, 6.6) -- where the camera of the hatch stands
local STEP = 0.3 -- radians from print to print
local LOW, HIGH = { 2.84, 0.14 }, { 2.5, 1.14 } -- radius and height of the edges of the band
local CLOTH, HOLLOW, SEAM = 0xFFF4DC, 0xE3C692, 0xFF6B70

-- White paws on white cloth would be none.
local TONES = { fluff = "accent", moon = "accent", plush = "accent" }

function Paws.colour(world: string): Color3
	local colours: Any = Worlds.ById[world].colours
	return colours[TONES[world] or "base"]
end

function Paws.slot(index: number): CFrame
	local a = FRONT - (index - (Paws.FULL + 1) / 2) * STEP
	local x, z = math.cos(a), math.sin(a)
	local dr, dy = HIGH[1] - LOW[1], HIGH[2] - LOW[2]
	local long = math.sqrt(dr * dr + dy * dy)
	local out = Vector3.new(x * dy / long, -dr / long, z * dy / long)
	local up = Vector3.new(x * dr / long, dy / long, z * dr / long)
	local radius = (LOW[1] + HIGH[1]) / 2 + 0.03
	return CFrame.fromMatrix(
		Vector3.new(x * radius, (LOW[2] + HIGH[2]) / 2, z * radius),
		up:Cross(out),
		up,
		out
	)
end

local TOES = { { -0.37, 0.05, 0.24 }, { -0.145, 0.31, 0.28 }, { 0.145, 0.31, 0.28 }, { 0.37, 0.05, 0.24 } }

-- A round cushion that looks to +z: round from the front with few triangles, and nothing behind it that nobody sees.
local function dome(Shape: Any, wide: number, tall: number, thick: number, sides: number, wave: Any?): Any
	return Shape.lathe({ { 0.5, 0 }, { 0.46, 0.55 }, { 0.26, 0.92 }, { 0, 1 } }, {
		sides = sides,
		smooth = 1,
		wave = wave,
	})
		:Turn(90, 0, 0)
		:Scale(wide, tall, thick)
end

function Paws.shape(Shape: Any, colour: Any, thick: number): Any
	-- The pad: three lobes below, one on top.
	local paw = dome(Shape, 0.68, 0.56, thick, 18, function(angle)
		return 1 + 0.07 * math.cos(3 * (angle - math.pi / 2))
	end):Move(0, -0.2, -thick / 2)
	for index, toe in TOES do
		paw:Add(
			dome(Shape, toe[3], toe[3] * 1.24, thick * 0.9, 10):Turn(0, 0, (2.5 - index) * 13),
			toe[1],
			toe[2],
			-thick / 2
		)
	end
	return paw:Paint(colour):Soft(70)
end

local STYLES: { [string]: Any } = {
	toon = { line = 0.045, strokes = 0, shine = false },
	jelly = { clear = 0.12, core = false, gloss = 2, bubbles = 0 },
	clay = { lumps = 0.008, dents = 1, fine = 0.34, streaks = 0 },
	plush = { stitch = 0.06, fine = 0.4, seams = false },
	foil = { wrinkles = 0, gloss = 1, fine = 0.5 },
	painted = { strokes = 5, size = 0.24, drips = 1 },
	film = { rim = 0.04 },
	fluff = { puffs = 14, length = 0.2 },
	moon = { craters = 2, crater = 0.1, crystals = 0, veins = false, fine = 0.4 },
}

function Paws.recipe(world: string): Any
	return function(make: Any): Any
		local Shape = make.Shape
		local paw = Paws.shape(Shape, make.colours[TONES[world] or "base"], 0.3)
		local options = table.clone(STYLES[world] or {})
		options.unit = 1.1
		return make.Craft[world](paw, options)
	end
end

function Paws.band(Shape: Any): Any
	local band = Shape.lathe({
		{ LOW[1] - 0.3, LOW[2] },
		{ LOW[1], LOW[2] },
		{ HIGH[1], HIGH[2] },
		{ HIGH[1] - 0.3, HIGH[2] },
		{ LOW[1] - 0.3, LOW[2] },
	}, { sides = 24, smooth = 1, colour = CLOTH })
	for _, edge in { { LOW[1], LOW[2] + 0.04 }, { HIGH[1], HIGH[2] - 0.02 } } do
		local points = {}
		for index = 1, 24 do
			local a = index / 24 * 2 * math.pi
			points[index] = { math.cos(a) * edge[1], edge[2], math.sin(a) * edge[1] }
		end
		band:Add(Shape.tube(points, 0.07, { closed = true, sides = 4, smooth = 1, colour = SEAM }))
	end
	return band
end

-- The hollows: flat and dark, and a little larger than what comes into them.
function Paws.hollows(Shape: Any): Any
	local function flat(count: number, wide: number, tall: number): Any
		local outline = {}
		for index = 1, count do
			local a = (index - 0.5) / count * 2 * math.pi
			outline[index] = { math.cos(a) * wide / 2, math.sin(a) * tall / 2 }
		end
		return Shape.slab(outline, 0.05, { colour = HOLLOW })
	end
	local one = flat(8, 0.66, 0.56):Move(0, -0.22, 0)
	for _, toe in TOES do
		one:Add(flat(6, toe[3] * 1.1, toe[3] * 1.32), toe[1], toe[2], 0)
	end
	one:Scale(Paws.SCALE * 1.04)
	local all = Shape.new()
	for index = 1, Paws.FULL do
		all:Add(one:Clone(), Paws.slot(index) * CFrame.new(0, 0, -0.02))
	end
	return all:Minor()
end

-- Only the nine worlds with nests have prints; others may still make eggs with Shell.
function Paws.has(world: string): boolean
	return STYLES[world] ~= nil
end

return Paws
