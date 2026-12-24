--[[
	The city: the tower whose storeys are pages of a comic, bangs that stand in the air, open books that fly (their covers are
	what one sees from below), houses on clouds of ink, and pages as high as houses.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ink = require(script.Parent.Parent.Ink)

type Any = any

local HALF, HIGH = 45, 60 -- half a side of a storey, and its height

-- The head of somebody who looks out of his panel, 34 wide.
local function head(Shape: Any, shape: Any, more: Any, fur: any, mask: any, ears: string, mouth: string)
	local ball = Shape.ball(Vector3.new(36, 30, 26), 4, 2.25):Paint(fur)
	more:Add(Ink.mask(Shape, ball, {
		size = 9.6,
		y = 1.6,
		wide = 1.5,
		colour = mask,
		mouth = mouth,
		low = 7,
		lift = 0.6,
		fine = 6,
		deep = 1.4,
	}))
	for side = -1, 1, 2 do
		local line = if ears == "bunny"
			then { { -3.6, -2 }, { 3.6, -2 }, { 4.4, 10 }, { 0, 19 }, { -4.4, 10 } }
			elseif ears == "bear" then Shape.Outline.circle(6, 12)
			else { { -6.5, -3 }, { 6.5, -3 }, { 1.2, 12 }, { -1.2, 12 } }
		local one = Shape.slab(Shape.Outline.smooth(line, 2), 2, { puff = 2, rings = 1, colour = fur })
		shape:Add(
			one:Turn(0, 0, -side * (if ears == "bunny" then 12 else 24)),
			side * (if ears == "bunny" then 8 else 12.5),
			12.5,
			-1
		)
	end
	shape:Add(ball)
end

local function panel(Shape: Any, one: any, two: any, x: number?, y: number?): Any
	local out = Ink.poly(Shape, Shape.Outline.rect(81, 49, 0), Ink.INK, 0)
	out:Add(Ink.rays(Shape, 38.6, 22.6, 22, one, two, x, y), 0, 0, 0.35)
	return out
end

-- Four sides, each a panel: { kind = "face", fur = fur, mask = mask, ears = ears, mouth = mouth,  } | { kind = "bang", word = word, colour = colour, rim = rim,  } | { kind = "star", colour = colour,  }.
local function storey(sides: { any }): any
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shape = Shape.box(
				Vector3.new(HALF * 2, HIGH - 4, HALF * 2),
				{ round = 1.6, steps = 1, colour = Ink.PAPER }
			):Move(0, HIGH / 2 - 1, 0)
			local more = Shape.box(Vector3.new(HALF * 2 - 7, 5, HALF * 2 - 7), { colour = Ink.INK })
				:Move(0, HIGH - 2, 0)
			-- What one sees of it on the way home: the stage of the comet.
			local top = Ink.poly(Shape, Shape.Outline.rect(HALF * 2 - 13, HALF * 2 - 13, 0), Ink.PINK, 0)
			top:Add(Ink.poly(Shape, Shape.Outline.star(12, 36, 21, 0), 0xFF9CC9, 0.4))
			top:Add(Ink.poly(Shape, Shape.Outline.star(5, 21, 10, 0), Ink.INK, 0.8))
			top:Add(Ink.poly(Shape, Shape.Outline.star(5, 17, 8, 0), Ink.YELLOW, 1.2))
			more:Add(top:Turn(-90, 0, 0):Move(0, HIGH + 0.8, 0))
			for k, side in sides do
				local turn = (k - 1) * 90
				local solid, flat = Shape.new(), panel(Shape, side.one, side.two, 0, -4)
				if side.kind == "face" then
					local line = Shape.new()
					head(Shape, solid, line, side.fur, side.mask, side.ears, side.mouth)
					solid:Turn(8, 0, side.tilt or 0):Move(0, -4, 3)
					flat:Add(line:Turn(8, 0, side.tilt or 0), 0, -4, 3)
				elseif side.kind == "bang" then
					flat:Add(Ink.bang(Shape, 21, side.word, side.colour, side.rim, k), 0, 0, 2.5)
				else
					solid:Add(
						Shape.slab(
							Shape.Outline.star(5, 19, 9.6, 0.35),
							5,
							{ round = 1.4, steps = 1, colour = side.colour }
						):Turn(0, 0, 10),
						6,
						-1,
						2
					)
					for i = -1, 1 do
						flat:Add(
							Ink.stroke(
								Shape,
								{ { -14, -6 + i * 7 }, { -34 + math.abs(i) * 6, -13 + i * 7 } },
								3.6,
								Ink.PAPER
							),
							0,
							0,
							0.8
						)
					end
				end
				shape:Add(solid:Move(0, HIGH / 2 - 1, HALF):Turn(0, turn, 0))
				more:Add(flat:Move(0, HIGH / 2 - 1, HALF + 0.3):Turn(0, turn, 0))
			end
			return Ink.make(make, shape, { line = 0.8, more = more })
		end,
	}
end

local function bang(word: string, one: any, two: any, seed: number): any
	return function(make: Any)
		return { make.Craft.piece(Ink.bang(make.Shape, 14, word, one, two, seed, 3), "SmoothPlastic") }
	end
end

-- A house of the city: ink around it, a window grid, something on the roof.
local function house(
	Shape: Any,
	shape: Any,
	more: Any,
	x: number,
	z: number,
	wide: number,
	high: number,
	colour: any,
	lit: any,
	roof: string
)
	shape:Add(Shape.box(Vector3.new(wide, high, wide), { colour = colour }), x, high / 2, z)
	shape:Add(Shape.box(Vector3.new(wide + 2.4, 2.6, wide + 2.4), { colour = colour }), x, high + 1, z)
	local rows, cells = math.floor(high / 13), 3
	for turn = -1, 1 do
		for r = 1, rows do
			for c = 1, cells do
				local on = (r * 3 + c * 5 + turn) % 4 ~= 0
				local cx = (c - (cells + 1) / 2) * wide / (cells + 0.4)
				local pane =
					Ink.poly(Shape, Shape.Outline.rect(wide / 5.2, 7, 0), if on then lit else Ink.INK, 0)
				more:Add(pane:Move(cx, high - r * 13 + 4, wide / 2 + 0.3):Turn(0, turn * 90, 0), x, 0, z)
			end
		end
	end
	if roof == "tank" then
		for i = 0, 3 do
			local a = i / 4 * 2 * math.pi + 0.78
			shape:Add(
				Shape.tube(
					{ { math.cos(a) * 4, 0, math.sin(a) * 4 }, { math.cos(a) * 3.4, 7, math.sin(a) * 3.4 } },
					0.7,
					{ sides = 4, cap = "flat", colour = Ink.INK }
				),
				x,
				high + 2,
				z
			)
		end
		shape:Add(
			Shape.lathe(
				{ { 0, 6 }, { 6, 6 }, { 6, 14 }, { 6.8, 14 }, { 0, 20 } },
				{ sides = 14, smooth = 0, colour = Ink.ORANGE }
			),
			x,
			high + 2,
			z
		)
	elseif roof == "mast" then
		shape:Add(
			Shape.tube({ { 0, 0, 0 }, { 0, 16, 0 } }, 0.9, { sides = 6, colour = Ink.RED }),
			x,
			high + 2,
			z
		)
		shape:Add(Shape.ball(4, 2):Paint(Ink.YELLOW), x, high + 19, z)
	else
		shape:Add(Shape.box(Vector3.new(wide * 0.6, 7, wide * 0.6), { colour = Ink.PAPER }), x, high + 5, z)
	end
end

-- A page as high as a house: 100 x 140, four panels.
local function page(kind: number): any
	return function(make: Any)
		local Shape = make.Shape
		local shape = Shape.slab(Shape.Outline.rect(100, 140, 3, 2), 3, { colour = Ink.PAPER })
		local more = Shape.new()
		local function field(x: number, y: number, w: number, h: number, one: any, two: any, count: number?)
			more:Add(Ink.poly(Shape, Shape.Outline.rect(w + 2.4, h + 2.4, 0), Ink.INK, 0), x, y, 1.8)
			more:Add(Ink.rays(Shape, w / 2, h / 2, count or 18, one, two, w * 0.1, -h * 0.1), x, y, 2.3)
		end
		if kind == 1 then
			field(0, 43, 88, 44, Ink.RED, Ink.ORANGE)
			more:Add(Ink.bang(Shape, 19, "BOOM!", Ink.CYAN, Ink.PAPER, 5, 1), 0, 43, 4)
			field(-23, -4, 42, 42, Ink.YELLOW, 0xFFE874)
			more:Add(Ink.comet(Shape, 28, Ink.PINK, Ink.BLUE), -23, -4, 3)
			field(23, -4, 42, 42, Ink.CYAN, 0x6CD4FF)
			more:Add(Ink.word(Shape, "?!", 26, Ink.YELLOW), 23, -4, 3)
			field(0, -47, 88, 36, Ink.VIOLET, 0x9C76FF)
		else
			field(-23, 32, 42, 66, Ink.CYAN, 0x6CD4FF)
			more:Add(Ink.comet(Shape, 30, Ink.YELLOW, Ink.PAPER):Turn(0, 0, 40), -23, 34, 3)
			field(23, 32, 42, 66, Ink.PINK, 0xFF7DBC)
			more:Add(Ink.word(Shape, "!!", 34, Ink.YELLOW), 23, 32, 3)
			field(0, -36, 88, 58, Ink.YELLOW, 0xFFE874)
			more:Add(Ink.bang(Shape, 23, "ZAP!", Ink.RED, Ink.PAPER, 9, 1), 0, -36, 4)
		end
		if kind == 1 then
			-- Two eyes in the dark: the panel in which nobody knows yet.
			for side = -1, 1, 2 do
				more:Add(Ink.disc(Shape, 13, 17, Ink.INK, 18), side * 9, -47, 3)
				more:Add(Ink.disc(Shape, 11, 15, 0xFFFFFF, 18), side * 9, -47, 3.4)
				more:Add(Ink.disc(Shape, 5, 7, Ink.INK, 12), side * 7.4, -46, 3.8)
			end
		end
		return Ink.make(make, shape, { line = 1.2, more = more })
	end
end

return Far.Recipes(
	{
		["comic/storey_one"] = storey({
			{
				kind = "face",
				fur = 0xFFB35C,
				mask = 0x3A2BA0,
				ears = "cat",
				mouth = "grin",
				one = Ink.CYAN,
				two = 0x6CD4FF,
				tilt = -6,
			},
			{
				kind = "bang",
				word = "POW!",
				colour = Ink.RED,
				rim = Ink.YELLOW,
				one = Ink.VIOLET,
				two = 0x9C76FF,
			},
			{
				kind = "face",
				fur = 0xC98A5A,
				mask = Ink.RED,
				ears = "bear",
				mouth = "smile",
				one = Ink.YELLOW,
				two = 0xFFE874,
				tilt = 6,
			},
			{ kind = "star", colour = Ink.YELLOW, one = Ink.PINK, two = 0xFF7DBC },
		}),
		["comic/storey_two"] = storey({
			{
				kind = "bang",
				word = "WOW!",
				colour = Ink.PINK,
				rim = Ink.YELLOW,
				one = Ink.CYAN,
				two = 0x6CD4FF,
			},
			{
				kind = "face",
				fur = 0xFFFFFF,
				mask = Ink.PINK,
				ears = "bunny",
				mouth = "oh",
				one = Ink.MINT,
				two = 0x8CF2D4,
				tilt = 5,
			},
			{ kind = "star", colour = Ink.RED, one = Ink.YELLOW, two = 0xFFE874 },
			{
				kind = "face",
				fur = 0x8FD0FF,
				mask = 0xE8462E,
				ears = "bear",
				mouth = "grin",
				one = Ink.ORANGE,
				two = 0xFFB566,
				tilt = -5,
			},
		}),

		["comic/bang_pow"] = bang("POW!", Ink.RED, Ink.YELLOW, 1),
		["comic/bang_zap"] = bang("ZAP!", Ink.CYAN, Ink.YELLOW, 7),
		["comic/bang_wow"] = bang("WOW!", Ink.PINK, Ink.PAPER, 13),

		-- An open book that flies: 46 x 30, one stands on it at 0. Its cover looks down.
		["comic/book"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local shape, more = Shape.new(), Shape.new()
				for side = -1, 1, 2 do
					local half = Shape.box(Vector3.new(23.4, 1, 32), { colour = Ink.RED })
						:Move(side * 11.9, -3.2, 0)
					half:Add(
						Shape.box(Vector3.new(22, 2.4, 29.6), { colour = Ink.PAPER }),
						side * 11,
						-1.4,
						0
					)
					shape:Add(half:Turn(0, 0, side * 5))
					-- What is printed on the cover, and on the pages.
					local art = Ink.poly(Shape, Shape.Outline.rect(20, 28, 1.5, 2), Ink.YELLOW, 0)
					if side > 0 then
						art:Add(Ink.poly(Shape, Shape.Outline.star(14, 12, 6.4, 0), Ink.CYAN, 0.12))
						art:Add(Ink.disc(Shape, 15, 13.5, Ink.INK, 24), 0, 0, 0.24)
						art:Add(Ink.disc(Shape, 14, 12.5, 0xFFB35C, 24), 0, 0, 0.36)
						art:Add(Ink.poly(Shape, Shape.Outline.rect(14, 5, 2.4, 3), 0x3A2BA0, 0.48), 0, 1, 0)
						for eye = -1, 1, 2 do
							art:Add(Ink.disc(Shape, 4, 4, 0xFFFFFF, 14), eye * 3.2, 1, 0.6)
							art:Add(Ink.disc(Shape, 2, 2.4, Ink.INK, 10), eye * 2.7, 1, 0.72)
						end
						art:Add(Ink.bowl(Shape, 4.4, 2.6, Ink.MOUTH, 12), 0, -2.4, 0.6)
					else
						art:Add(Ink.comet(Shape, 15, Ink.RED, Ink.INK), 0, 0, 0.2)
					end
					more:Add(art:Turn(90, 0, 0):Move(side * 12, -3.9, 0):Turn(0, 0, side * 5))
					for row = -1, 1, 2 do
						local cell = Ink.poly(Shape, Shape.Outline.rect(18, 11.6, 0), Ink.INK, 0)
						cell:Add(
							Ink.poly(
								Shape,
								Shape.Outline.rect(17, 10.6, 0),
								if row * side > 0 then 0x9FE3FF else 0xFFE874,
								0.06
							)
						)
						cell:Add(
							Ink.poly(
								Shape,
								if row * side > 0
									then Ink.burst(9, 5, 3, 4, 1.4)
									else Shape.Outline.star(5, 4.8, 2.2, 0),
								if row * side > 0 then Ink.RED else Ink.VIOLET,
								0.12
							)
						)
						more:Add(cell:Turn(-90, 0, 0):Move(side * 11.4, -0.1, row * 7):Turn(0, 0, side * 5))
					end
				end
				return Ink.make(make, shape, { line = 0.4, more = more })
			end,
		},

		-- Three houses on a cloud of ink, 90 wide, the cloud's top at 0.
		["comic/block"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local shape, more = Shape.new(), Shape.new()
				house(Shape, shape, more, -24, -4, 26, 74, Ink.BLUE, Ink.YELLOW, "tank")
				house(Shape, shape, more, 4, 0, 30, 112, Ink.RED, 0xFFE874, "mast")
				house(Shape, shape, more, 31, 4, 22, 52, 0x1FC79A, Ink.PAPER, "box")
				shape:Add(Shape.bunch({
					{ -36, -4, 0, 15 },
					{ -16, -8, 4, 20 },
					{ 8, -9, 6, 22 },
					{ 30, -6, 4, 17 },
					{ 44, -2, 0, 11 },
				}, { detail = 3, colour = 0xFFFFFF }))
				return Ink.make(make, shape, { line = 1, more = more })
			end,
		},

		["comic/page_one"] = page(1),
		["comic/page_two"] = page(2),
	},
	{ "comic/book", { "comic/block", 0.02 } },
	{ ["comic/storey_one"] = 0.006, ["comic/storey_two"] = 0.006, ["comic/block"] = 0.006 },
	{ ["comic/storey_one"] = 0.02, ["comic/storey_two"] = 0.02, ["comic/block"] = 0.02 }
)
