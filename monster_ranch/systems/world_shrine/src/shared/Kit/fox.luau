-- The fox as long as a train, in pieces that follow one line: head, neck with rope and bell, barrels that lie in each other so
-- that they read as one body, legs, tails that end in cold fire. All look along +z.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Feast = require(script.Parent.Parent.Feast)
local Fox = require(script.Parent.Parent.Fox)
local Skin = require(script.Parent.Parent.Skin)

local cos, sin, pi = math.cos, math.sin, math.pi
local LOOK = { unit = 16, line = 0.34, strokes = 0, shine = false, shade = 0.12, level = -3, ink = Feast.INK }

-- One barrel, 11.4 from its middle to the next: round ends that lie in the neighbours, so she bends without a seam.
local BARREL = Skin.field({ { 0, 0, 5.2, 9.8, 0, 0, -5.2, 9.8 } }, 0.5)

local function barrel(Shape: any): any
	local rows = {}
	for i = 0, 2 do
		local a = i / 2.5 * pi / 2
		rows[i + 1] = { sin(a) * 9.8, 5.2 + cos(a) * 9.8 }
	end
	table.insert(rows, { 9.8, 5.2 })
	table.insert(rows, { 9.8, 0 })
	table.insert(rows, { 9.8, -5.2 })
	for i = 2, 0, -1 do
		local a = i / 2.5 * pi / 2
		table.insert(rows, { sin(a) * 9.8, -5.2 - cos(a) * 9.8 })
	end
	return Shape.lathe(rows, { sides = 20, colour = Feast.SNOW, soft = 180 }):Turn(90, 0, 0)
end

-- What looks down is lilac, with an edge that waves on from barrel to barrel (a wave is as long as a barrel).
local WAVE = 2 * pi / 11.4
local function belly(body: any)
	body:Split(function(x, y, z)
		return -y - 2.6 - 1.1 * sin(z * WAVE) - 0.1 * math.abs(x)
	end, Fox.LILAC)
	body:Split(function(_, y, z)
		return -y - 6.6 - 0.8 * sin(z * WAVE + 1.4)
	end, Fox.VIOLET)
end

-- The mane on her back: two tongues of a flame that lie back in the wind, one barrel long.
local function mane(Shape: any): any
	local fin = Shape.slab(
		Shape.Outline.smooth({
			{ 8, 7.6 },
			{ -8, 7.6 },
			{ -12, 9.8 },
			{ -19, 12.4 },
			{ -10.5, 12.8 },
			{ -4.6, 10.9 },
			{ -8, 13.4 },
			{ -14, 16.4 },
			{ -4, 15.4 },
			{ 3.4, 11.8 },
		}, 2),
		2,
		{ puff = 1.3, rings = 1, colour = Feast.LACQUER, soft = 100 }
	)
	fin:Split(function(x, y)
		return 10.7 - y - 0.07 * x + 0.4 * sin(x * 1.1)
	end, 0xB3203E)
	fin:Split(function(x, y)
		return y - 12.5 + 0.05 * x
	end, 0xFF6A48)
	return fin:Turn(0, -90, 0)
end

-- Paint on her flank: a list of { z, y } in studs, pressed onto the barrel. side -1 left, 1 right.
local function brush(Shape: any, into: any, side: number, points: { { number } }, thick: (number) -> number)
	local list = {}
	for i, p in points do
		local far = math.abs(p[1]) - 5.2
		local r = if far > 0 then math.sqrt(math.max(1, 9.9 ^ 2 - far * far)) else 9.9
		list[i] = { side * math.sqrt(math.max(0.5, r * r - p[2] * p[2])), p[2], p[1] }
	end
	into:Add(
		Shape.tube(list, thick, { sides = 4, smooth = 1, cap = "point", colour = Feast.LACQUER, soft = 180 })
			:Calm(0.92)
			:Minor()
	)
end

-- What she wears on her flank, one barrel after the other: a blossom as on a festival coat, a petal the wind has taken from
-- it, and a wave as the hem.
local function crest(Shape: any, into: any, side: number)
	local function pressed(thing: any, z: number, y: number)
		-- From the plane onto the barrel: x runs along her, y up her flank.
		thing:Warp(function(px, py, pz)
			local along, up = z + px * side * -1, y + py
			local far = math.max(0, math.abs(along) - 5.2)
			local r = math.sqrt(math.max(1, 9.95 ^ 2 - far * far)) + pz
			local a = up / 9.95
			return side * cos(a) * r, sin(a) * r, along
		end)
		into:Add(thing:Calm(0.92):Minor())
	end
	pressed(Feast.bloom(Shape, 11.4, Feast.LACQUER, Feast.SNOW), 0.4, 1.9)
	local loose = Feast.leaf(
		Shape,
		Shape.Outline.smooth(
			{ { -1.9, 0.2 }, { 0, -1.05 }, { 1.7, -0.2 }, { 1.2, 0.35 }, { 1.5, 0.95 }, { 0, 1 } },
			1
		),
		0xFF5A48
	)
	pressed(loose:Turn(0, 0, 24), -6.3, 6.6)
	brush(
		Shape,
		into,
		side,
		{ { 5.7, -4.1 }, { 2.8, -5.6 }, { 0, -4.1 }, { -2.8, -5.6 }, { -5.7, -4.1 } },
		function()
			return 0.62
		end
	)
end

local function finish(make: any, body: any, field: any, near: number?): any
	local pieces = make.Craft.toon(body, LOOK)
	Skin.smooth(pieces[1].shape, field, near or 0.3)
	return pieces
end

return Far.Recipes(
	Skin.matte({
		-- Its origin is where the neck joins.
		["shrine/fox_head"] = {
			landmark = true,
			make = function(make)
				local head, marks, field = Fox.head(make.Shape, 1, { look = { 0.25, -0.15 } })
				local pieces = finish(make, head, field)
				pieces[1].shape:Add(marks)
				pieces[1].shape:Move(0, 0, 9)
				return pieces
			end,
		},
		-- Laid on the head: she shuts her eyes and smiles.
		["shrine/fox_lids"] = function(make)
			return { make.Craft.piece(Fox.lids(make.Shape, 1):Move(0, 0, 9), "SmoothPlastic") }
		end,
		-- Neck and chest: a ruff of fur, a rope as for a holy tree, strips of paper, a bell as large as a hut.
		["shrine/fox_neck"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local neck = barrel(Shape)
				belly(neck)
				neck:Add(mane(Shape))
				-- A ruff in two layers, long below: tongues of fur, blown back.
				for layer = 0, 1 do
					for i = 1, 5 do
						local a = (i - 0.5 + layer * 0.5) / 5 * 2 * pi
						local low = 0.5 - 0.5 * sin(a) -- 1 below
						local long = 9 + 6.5 * low - layer * 1.5
						local fur = Fox
							.fur(Shape, 4.4, {
								{ long * 0.8, 3.6, 1.6 },
								{ long, -2.4, 2 },
							}, {
								thick = 1.7,
								fine = 1,
								colour = if layer == 0 then Fox.LILAC else Feast.SNOW,
							})
							:Turn(0, 0, 90) -- its tongues up
							:Turn(-58 - layer * 8, 0, 0) -- and back
							:Turn(0, 0, math.deg(a) - 90)
						neck:Add(fur, cos(a) * 8.6, sin(a) * 8.6 - 0.4, 0.5 + layer * 3.4)
					end
				end
				local points = {}
				for i = 1, 9 do
					local a = i / 9 * 2 * pi
					points[i] = { cos(a) * 10.3, sin(a) * 10.3 - 0.6, 4.6 - 1.6 * sin(a) }
				end
				local rope =
					Shape.tube(points, 1.35, { closed = true, sides = 5, smooth = 1, colour = Feast.STRAW })
				rope:Split(function(x, y, z)
					return sin(math.atan2(y, x) * 12 + z * 0.9) - 0.3
				end, 0xD9A552)
				neck:Add(rope)
				local bell = Shape.lathe(
					{ { 0, 2.6 }, { 1.6, 2.2 }, { 2.7, 0.6 }, { 2.7, -0.8 }, { 1.6, -2.3 }, { 0, -2.6 } },
					{
						sides = 12,
						smooth = 1,
						colour = Feast.GOLD,
					}
				)
				bell:Split(function(_, y, z)
					return if z > 0 then 0.35 - math.abs(y + 0.9) else -1
				end, Feast.INK)
				neck:Add(bell:Scale(1.3), 0, -12.6, 7.6)
				local pieces = finish(make, neck, BARREL)
				for side = -1, 1, 2 do
					pieces[1].shape:Add(
						Feast.bolt(Shape, 5.6):Turn(0, side * 30, 0):Minor(),
						side * 6,
						-9.4,
						8
					)
				end
				return pieces
			end,
		},
		["shrine/fox_body"] = function(make)
			local Shape = make.Shape
			local body = barrel(Shape)
			belly(body)
			body:Add(mane(Shape))
			local pieces = finish(make, body, BARREL)
			for side = -1, 1, 2 do
				crest(Shape, pieces[1].shape, side)
			end
			return pieces
		end,
		-- A leg, held at the shoulder: a strong upper part, a tuft at the elbow, a paw with a red sock, stretched as in a leap. 20 long.
		["shrine/fox_leg"] = function(make)
			local Shape = make.Shape
			local leg = Shape.tube(
				{ { 0, 3, 0.5 }, { 0, -3, -1.6 }, { 0, -9, -1.2 }, { 0, -14, 1.6 }, { 0, -17, 3.4 } },
				function(share)
					return 5.6 - 3.5 * share ^ 0.62
				end,
				{ sides = 9, smooth = 2, colour = Feast.SNOW, soft = 180 }
			)
			leg:Split(function(x, _, z)
				return -z - 1.6 + 0.3 * x
			end, Fox.LILAC)
			leg:Split(function(x, y, z)
				return -y - 11 - 1.1 * sin(math.atan2(z, x) * 3)
			end, Feast.LACQUER)
			leg:Add(
				Fox.fur(Shape, 2.6, { { 6.4, 2.6, 1.2 }, { 5.4, -1.6, 1.2 } }, { thick = 1.1 }):Turn(0, 90, 0),
				0,
				-6.6,
				-3
			)
			local foot = Shape.bunch({
				{ 0, 0, 0, 3.3 },
				{ -2.1, -0.7, 2.9, 1.75 },
				{ 0, -0.7, 3.5, 1.85 },
				{ 2.1, -0.7, 2.9, 1.75 },
			}, { detail = 2, colour = Feast.LACQUER })
			leg:Add(foot, 0, -18, 4.2)
			local pieces = make.Craft.toon(leg, LOOK)
			-- The sole: seen from below, where everybody is.
			pieces[1].shape:Add(Feast.paw(Shape, 5, Feast.PALE):Turn(90, 0, 0), 0, -21.3, 5)
			return pieces
		end,
		-- A tail, held at its root, 64 long to -z: a plume, thin, then fat, and at its end cold fire with three tongues.
		["shrine/fox_tail"] = function(make)
			local Shape = make.Shape
			local points = {}
			for i = 0, 10 do
				local u = i / 10
				points[i + 1] = { 0, 13 * sin(u * 3.6) + 9 * u, -62 * u }
			end
			local tail = Shape.tube(points, function(share)
				return 1.7 + 8.2 * sin(math.min(share * 1.12, 1) ^ 1.5 * pi) ^ 0.8
			end, { sides = 10, smooth = 1, cap = "point", colour = Feast.SNOW, soft = 180 })
			tail:Split(function(_, _, _, _, ny)
				return -ny - 0.25
			end, Fox.LILAC)
			local function tongues(x: number, y: number, seed: number): number
				return 4.4 * math.abs(sin(math.atan2(x, y - 12) * 2.5 + seed)) ^ 1.4
			end
			tail:Split(function(x, y, z)
				return -z - 33 - tongues(x, y, 0)
			end, 0xA6F0FF)
			tail:Split(function(x, y, z)
				return -z - 41 - tongues(x, y, 0.5)
			end, 0x4FB6FF)
			tail:Split(function(x, y, z)
				return -z - 50 - tongues(x, y, 1)
			end, 0x3A62EE)
			tail:Split(function(x, y, z)
				return z + 12 + tongues(x, y, 2) * 0.7
			end, Feast.LACQUER)
			return make.Craft.toon(tail, LOOK)
		end,
		-- A round paper lantern on a rope, held where the rope begins; it swings. 17 long.
		["shrine/lantern"] = function(make)
			local Shape = make.Shape
			local lamp, cap = Feast.lantern(Shape, 7, { round = true, ribs = 2, sides = 10 })
			local dark = Shape.new()
			dark:Add(cap, 0, -9, 0)
			dark:Add(Shape.box(Vector3.new(0.4, 6, 0.4), { colour = Feast.STRAW }), 0, -3, 0)
			return {
				make.Craft.piece(dark:Calm(0.8), "SmoothPlastic"),
				make.Craft.piece(lamp:Move(0, -9, 0), "Neon", { light = true }),
			}
		end,
	}, { ["shrine/fox_head"] = true, ["shrine/fox_lids"] = true }),
	{},
	{
		["shrine/fox_body"] = 0.005,
		["shrine/fox_head"] = 0.006,
		["shrine/fox_leg"] = 0.006,
		["shrine/fox_neck"] = 0.006,
		["shrine/fox_tail"] = 0.005,
	},
	{
		["shrine/fox_body"] = 0.032,
		["shrine/fox_tail"] = 0.01,
		["shrine/fox_neck"] = 0.014,
		["shrine/fox_leg"] = 0.02,
	}
)
