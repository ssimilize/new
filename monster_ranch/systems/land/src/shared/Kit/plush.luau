-- What the page of Plush Hills wants and world_plush does not have: rope, lace and thread to pull at (all from z 0 to 34, as plush/string is),
-- what hangs at their end, and the pond of buttons beside the tug of war.
local CREAM, BERRY, SKY, CORAL, BUTTER, LILAC = 0xFFF3E0, 0xE8476F, 0x8FD6F2, 0xFF8F7A, 0xFFD66B, 0xB79CF0
local MINT, INK = 0x8FE3B8, 0x5A3B52
local LONG = 34

-- Strands twisted around each other. Whole turns: two lengths one behind the other are one rope.
local function twisted(
	Shape,
	thick: number,
	strands: number,
	turns: number,
	colours: { number },
	steps: number
): any
	local out = Shape.new()
	for s = 0, strands - 1 do
		local points = {}
		for i = 0, steps do
			local a = (i / steps * turns + s / strands) * 2 * math.pi
			points[i + 1] = { math.cos(a) * thick * 0.5, math.sin(a) * thick * 0.5, LONG * i / steps }
		end
		out:Add(Shape.tube(points, thick * 0.58, {
			sides = 5,
			smooth = 1,
			colour = colours[s % #colours + 1],
			soft = 180,
		}))
	end
	return out
end

local function cloth(make, shape: any): any
	shape:Shade({
		top = 0.12,
		bottom = 0.06,
		hollow = 0.45,
		contact = 0.1,
		edge = 0.05,
		fall = 0.05,
		warm = 0.4,
	})
	return { make.Craft.piece(shape, "Snow") }
end

local function disc(Shape, size: number, colour: number): any
	local button = Shape.lathe(
		{ { 0, 0.09 }, { 0.36, 0.16 }, { 0.5, 0.07 }, { 0.47, 0 } },
		{ sides = 10, colour = colour, open = true }
	):Scale(size)
	for i = 0, 1 do -- two holes and a thread
		button:Add(
			Shape.lathe({ { 0, 0.03 }, { 0.07, 0 } }, { sides = 4, colour = INK, open = true }):Scale(size),
			(i - 0.5) * size * 0.3,
			size * 0.115,
			0
		)
	end
	return button
end

return {
	-- As thick as a tree when it is large: three strands, 3 across.
	["plush/rope"] = function(make)
		return cloth(make, twisted(make.Shape, 1.5, 3, 4, { BERRY, CREAM, CORAL }, 32))
	end,
	-- A shoelace: flat, with a woven stripe.
	["plush/cord_lace"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 12 do
			points[i + 1] = { 0.25 * math.sin(i * 1.05), 0, LONG * i / 12 }
		end
		local lace = Shape.tube(points, function()
			return 0.62
		end, { sides = 8, smooth = 1, colour = SKY, soft = 180 }):Scale(Vector3.new(1.5, 0.5, 1))
		lace:Paint(function(x, _, z)
			return if math.abs(x) < 0.45 and (z * 0.9) % 2 < 1
				then Shape.Colour.of(CREAM)
				else Shape.Colour.of(SKY)
		end)
		return cloth(make, lace)
	end,
	["plush/cord_thread"] = function(make)
		return cloth(make, twisted(make.Shape, 0.34, 2, 5, { BERRY, 0xC92F55 }, 30))
	end,
	-- The end of a rope: a knot, and the strands that came loose. Hangs down from 0.
	["plush/rope_end"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, turn in { 0, 60, 120 } do
			local ring = {}
			for k = 0, 9 do
				local a = k / 10 * 2 * math.pi
				ring[k + 1] = { math.cos(a) * 1.9, -1.6 + math.sin(a) * 1.5, 0.5 * math.sin(a * 2) }
			end
			out:Add(Shape.tube(ring, 1.25, {
				closed = true,
				sides = 6,
				smooth = 1,
				colour = ({ BERRY, CREAM, CORAL })[i],
				soft = 180,
			}):Turn(0, turn, 0))
		end
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			local c, s = math.cos(a), math.sin(a)
			out:Add(Shape.tube({
				{ c * 0.7, -2.6, s * 0.7 },
				{ c * 1.7, -5, s * 1.7 },
				{ c * 1.5, -8.2 - (i * 7 % 3) * 0.6, s * 1.5 },
			}, 0.62, { sides = 5, smooth = 1, colour = ({ BERRY, CREAM, CORAL })[i % 3 + 1], soft = 180 }))
		end
		return cloth(make, out)
	end,
	-- What a small one takes in its mouth: a ring of wood with a bow. Hangs down from 0.
	["plush/cord_ring"] = function(make)
		local Shape = make.Shape
		local ring = {}
		for k = 0, 15 do
			local a = k / 16 * 2 * math.pi
			ring[k + 1] = { math.cos(a) * 1.7, -2.4 + math.sin(a) * 1.7, 0 }
		end
		local out =
			Shape.tube(ring, 0.42, { closed = true, sides = 7, smooth = 1, colour = BUTTER, soft = 180 })
		for _, side in { -1, 1 } do
			out:Add(
				Shape.ball(Vector3.new(1.7, 1.05, 0.6), 2, 2.4):Paint(BERRY):Soft(180):Turn(0, 0, side * 22),
				side * 0.95,
				-0.35,
				0
			)
		end
		out:Add(Shape.ball(Vector3.new(0.7, 0.8, 0.8), 2, 2.4):Paint(0xC92F55):Soft(180), 0, -0.45, 0)
		return cloth(make, out)
	end,
	-- 48 across: a stuffed rim, and in it buttons over buttons. The way in is soft.
	["plush/button_pond"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local rim = {}
			for k = 0, 23 do
				local a = k / 24 * 2 * math.pi
				local r = 22 + 0.7 * math.sin(a * 5)
				rim[k + 1] = { math.cos(a) * r, 0.9, math.sin(a) * r }
			end
			local pond =
				Shape.tube(rim, 2.4, { closed = true, sides = 8, smooth = 1, colour = LILAC, soft = 180 })
			pond:Paint(function(x, y, z)
				local a = math.atan2(z, x) / (2 * math.pi) * 24
				return if y > 0.4 and a % 1 < 0.5 then Shape.Colour.of(CREAM) else Shape.Colour.of(LILAC)
			end)
			pond:Add(
				Shape.lathe(
					{ { 0, 2.5 }, { 10, 2.2 }, { 19, 0.8 }, { 21.5, -1 } },
					{ sides = 16, colour = 0xC76A92, open = true }
				)
			)
			local colours = { BERRY, BUTTER, SKY, CORAL, MINT, CREAM, LILAC, 0xFF6FA8 }
			-- a sunflower of buttons: no two in the same place, large ones in the middle
			for i = 1, 66 do
				local a, r = i * 2.39996, 2.58 * math.sqrt(i - 0.6)
				local wild = math.sin(i * 12.9898) * 43758.5453 % 1
				local size = 6.6 - r * 0.1 + 1.8 * wild
				local up = 2.6 - (r / 21) ^ 2 * 2 + (i % 3) * 0.35
				pond:Add(
					disc(Shape, size, colours[i * 5 % #colours + 1]):Turn(
						(wild - 0.5) * 44,
						wild * 360,
						(wild * 7 % 1 - 0.5) * 44
					),
					math.cos(a) * r,
					up,
					math.sin(a) * r
				)
			end
			return cloth(make, pond)
		end,
	},
	-- The screen of the crow at the south-east corner of Toon: a bed sheet on a line between two posts, 46 wide, 30 high. Front +z.
	["toon/bedsheet"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wood, rope = 0xB9703F, 0x8A5232
			local out = Shape.new()
			for _, side in { -1, 1 } do
				out:Add(
					Shape.tube(
						{ { side * 23, -2, 0 }, { side * 22.7, 14, 0 }, { side * 23.4, 31, 0 } },
						function(t)
							return 1.05 - 0.25 * t
						end,
						{ sides = 7, smooth = 1, colour = wood, cap = "round" }
					)
				)
				out:Add(
					Shape.box(Vector3.new(4.2, 0.9, 1.1), { round = 0.2, colour = rope }):Turn(0, 0, side * 8),
					side * 23.4,
					28.6,
					0.3
				)
			end
			local line = {}
			for i = 0, 8 do
				local x = (i / 8 - 0.5) * 46.6
				line[i + 1] = { x, 29.3 - 1.9 * (1 - (x / 23.3) ^ 2), 0 }
			end
			out:Add(Shape.tube(line, 0.28, { sides = 5, smooth = 1, colour = rope }))
			-- the sheet hangs from it in soft folds, both sides good
			local W, H = 18, 7
			local sheet = Shape.new()
			for side = 0, 1 do
				for i = 0, W do
					local x = (i / W - 0.5) * 38
					local top = 29.1 - 1.9 * (1 - (x / 23.3) ^ 2)
					for j = 0, H do
						local t = j / H
						local z = (0.35 + 0.8 * t) * math.sin(i * 1.05) + (if side == 0 then 0.16 else -0.16)
						local y = top - t * (22.6 + 0.7 * math.sin(i * 0.7 + 1))
						sheet:Vertex(x * (1 - 0.03 * math.sin(t * math.pi)), y, z)
					end
				end
			end
			local white = Shape.Colour.of(0xFFF9EC)
			for side = 0, 1 do
				local from = side * (W + 1) * (H + 1)
				for i = 0, W - 1 do
					for j = 1, H do
						local p, q = from + i * (H + 1) + j, from + (i + 1) * (H + 1) + j
						if side == 0 then
							sheet:Quad(p, p + 1, q + 1, q, white, Shape.SOFT, 1)
						else
							sheet:Quad(p, q, q + 1, p + 1, white, Shape.SOFT, 1)
						end
					end
				end
			end
			sheet:Part("box")
			sheet:Soft(180)
			sheet:Paint(0xBFE3FF, function(_, y)
				return y < 9.6 and y > 7.6
			end)
			out:Add(sheet)
			for _, x in { -18.4, -6, 6.4, 18.4 } do -- pegs
				out:Add(
					Shape.box(Vector3.new(0.7, 2.2, 1), { round = 0.15, colour = 0xFF5A5F }),
					x,
					28.9 - 1.9 * (1 - (x / 23.3) ^ 2),
					0
				)
			end
			return make.Craft.toon(out, { unit = 16, line = 0.3, strokes = 0, shine = false, shade = 0.22 })
		end,
	},
}
