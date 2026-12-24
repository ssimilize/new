--!strict
--[[
	The tailor of Toon Meadows and his shop (client/Shop). Front +z.

		toon/snip  _head  _arm  _foot     a bird whose face is a pair of scissors: the rings are his spectacles, the blades his beak
		toon/snip_shop       the floor, a button as large as a house, with the curtain behind; one walks in from the front
		toon/snip_roof       a striped umbrella on two needles, on top a pincushion one sees from the other end of the street
		toon/snip_spool      a reel of thread; on it stands a doll that looks like whoever comes in
]]
type Any = any

local TEAL, CREAM, PLUM, GOLD, STEEL, RED, NIGHT, ORANGE, WHITE =
	0x2FC1B4, 0xFFF3D6, 0x6A3FA8, 0xFFC93C, 0xDCE8F4, 0xF2466E, 0x33204A, 0xFF9F2E, 0xFFFFFF

local cos, sin, pi = math.cos, math.sin, math.pi

-- Line, shade, face and hand as all the folk have them (systems/folk, shared/Dress; not required: that game may be without folk).
local Dress = {}
function Dress.dress(make: Any, shape: Any, unit: number, line: number): Any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.22 })
end
function Dress.face(make: Any, head: Any, unit: number, line: number, options: Any): Any
	local bare = head:Clone()
	local pieces = Dress.dress(make, head, unit, line)
	local shape = pieces[1].shape
	shape.Front = function(_: Any, x: number, y: number): any
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, options)
	shape.Front = nil
	return pieces
end
function Dress.glove(Shape: Any, k: number, colour: number): Any
	return Shape.puff({
		{ 0, 0, 0, 0.42 * k },
		{ 0.28 * k, -0.26 * k, 0.1, 0.21 * k },
		{ 0, -0.38 * k, 0.13, 0.22 * k },
		{ -0.27 * k, -0.27 * k, 0.1, 0.21 * k },
		{ 0.34 * k, 0.1 * k, 0.24, 0.19 * k },
	}, { detail = 1 }):Paint(colour)
end

local function ring(radius: number, points: number): { { number } }
	local out = {}
	for i = 1, points do
		local a = i / points * pi * 2
		out[i] = { cos(a) * radius, sin(a) * radius, 0 }
	end
	return out
end

return {
	-- ─── Snip ────────────────────────────────────────────────────────────────────────────
	["toon/snip"] = function(make: Any): Any
		local Shape = make.Shape
		-- An egg on legs, in a waistcoat that is a little too tight.
		local body = Shape.lathe({
			{ 0, 3.0 },
			{ 0.62, 2.8 },
			{ 1.15, 2.05 },
			{ 1.62, 1.0 },
			{ 1.6, 0.1 },
			{ 0.95, -0.6 },
			{ 0, -0.75 },
		}, { sides = 16, smooth = 1, colour = TEAL })
		body:Split(function(_: number, y: number, z: number)
			return math.min(y - 0.35, 2.35 - y - math.max(0, z) * 0.1)
		end, PLUM)
		body:Split(function(x: number, y: number, z: number)
			return if z > 0 then 0.2 + 0.3 * math.max(0, y - 0.35) - math.abs(x) else -1
		end, CREAM)
		for i = 0, 2 do
			body:Add(
				Shape.ball(Vector3.new(0.34, 0.34, 0.2), 2):Paint(GOLD),
				0,
				0.75 + i * 0.52,
				1.68 - i * 0.2
			)
		end
		-- The tape measure around his neck, both ends hanging down.
		body:Add(
			Shape.tube(ring(0.86, 12), 0.2, { sides = 6, closed = true, colour = GOLD }):Turn(90, 0, 0),
			0,
			2.5,
			0
		)
		for _, side in { -1, 1 } do
			local tape = Shape.box(Vector3.new(0.42, 1.7, 0.12), { round = 0.05, steps = 1, colour = GOLD })
			for i = 0, 3 do
				tape:Add(
					Shape.box(Vector3.new(0.24, 0.07, 0.06), { colour = NIGHT }),
					0.06 * side,
					0.55 - i * 0.36,
					0.07
				)
			end
			body:Add(tape:Turn(24, 0, side * 7), side * 0.72, 1.62, 1.25)
		end
		-- Three tail feathers.
		for i, turn in { -24, 0, 24 } do
			body:Add(
				Shape.ball(Vector3.new(0.6, 1.9, 0.4), 2)
					:Paint(if i == 2 then RED else TEAL)
					:Turn(-58, 0, turn),
				(i - 2) * -0.42,
				0.6,
				-1.95
			)
		end
		return Dress.dress(make, body, 3, 0.09)
	end,

	["toon/snip_head"] = function(make: Any): Any
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.5, 2.3, 2.2), 4):Paint(TEAL)
		head:Move(0, 1.35, 0.1)
		-- A crest like a needle threaded in red.
		for i, turn in { -22, 4, 30 } do
			head:Add(
				Shape.ball(Vector3.new(0.34, 1.25 - math.abs(i - 2) * 0.3, 0.34), 2)
					:Paint(if i == 2 then RED else TEAL)
					:Turn(-14, 0, turn),
				(i - 2) * -0.34,
				2.75,
				-0.2
			)
		end
		local pieces = Dress.face(make, head, 2.4, 0.08, {
			y = 1.62,
			size = 0.62,
			apart = 0.62,
			sides = 10,
			iris = PLUM,
			angle = 0,
			lid = 0.1,
			brow = -10,
			hair = NIGHT,
			thick = 0.14,
			mouth = false,
			cheeks = 0x8FE6D8,
			skin = TEAL,
		})
		-- The scissors: rings before the eyes, a screw on the nose, the blades a little open.
		local scissors = Shape.new()
		for _, side in { -1, 1 } do
			scissors:Add(
				Shape.tube(ring(0.6, 14), 0.13, { sides = 6, closed = true, colour = RED }),
				side * 0.64,
				1.62,
				1.2
			)
			local blade = Shape.slab({
				{ -0.3, 0 },
				{ 0.3, 0 },
				{ 0.26, 1.1 },
				{ 0.02, 1.95 },
				{ -0.2, 1.1 },
			}, 0.16, { colour = STEEL })
			if side < 0 then
				blade:Mirror("x")
			end
			-- They point forward and a little down, one over the other.
			scissors:Add(blade:Turn(98, side * 11, 0), side * 0.13, 1.18 + side * 0.09, 1.1)
		end
		scissors:Add(Shape.ball(Vector3.new(0.4, 0.4, 0.3), 2):Paint(GOLD), 0, 1.36, 1.5)
		for _, piece in make.Craft.toon(scissors, { unit = 2, line = 0.06, strokes = 0, shade = 0.2 }) do
			table.insert(pieces, piece)
		end
		return pieces
	end,

	["toon/snip_arm"] = function(make: Any): Any
		local Shape = make.Shape
		local arm = Shape.tube(
			{ { 0, 0.1, 0 }, { 0.12, -0.75, 0.05 }, { 0, -1.5, 0.2 } },
			function(share: number)
				return 0.34 - 0.1 * share
			end,
			{ sides = 8, smooth = 2, colour = TEAL }
		)
		arm:Add(Dress.glove(Shape, 0.95, WHITE), 0, -1.6, 0.2)
		-- A cuff with a pin in it.
		arm:Add(
			Shape.lathe({ { 0, 0.16 }, { 0.38, 0.14 }, { 0.4, -0.14 }, { 0, -0.16 } }, {
				sides = 10,
				smooth = 0,
				colour = RED,
			}),
			0.02,
			-1.28,
			0.16
		)
		return Dress.dress(make, arm, 2, 0.07)
	end,

	["toon/snip_foot"] = function(make: Any): Any
		local Shape = make.Shape
		local foot = Shape.tube(
			{ { 0, 0.9, -0.1 }, { 0, 0.1, 0 } },
			0.15,
			{ sides = 6, smooth = 1, colour = ORANGE }
		)
		for i = -1, 1 do
			foot:Add(
				Shape.ball(Vector3.new(0.36, 0.26, 1.05), 2):Paint(ORANGE):Turn(0, i * 26, 0),
				i * 0.22,
				0,
				0.4
			)
		end
		return Dress.dress(make, foot, 1.6, 0.06)
	end,

	-- ─── His shop ────────────────────────────────────────────────────────────────────────
	["toon/snip_shop"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local floor = Shape.lathe({
				{ 0, 0.3, true },
				{ 8.3, 0.3, true },
				{ 8.8, 0.62 },
				{ 10.2, 0.62 },
				{ 10.8, 0.2 },
				{ 10.8, -1.6 },
				{ 0, -1.6 },
			}, { sides = 40, smooth = 1, colour = RED })
			-- It is a button: the thread goes through four holes.
			floor:Split(function(x: number, y: number, z: number)
				return if y > 0.2 then 8.3 - math.sqrt(x * x + z * z) else -1
			end, CREAM)
			for _, x in { -1, 1 } do
				for _, z in { -1, 1 } do
					floor:Add(
						Shape.lathe({ { 0, 0.06 }, { 0.62, 0.05 }, { 0.7, 0 }, { 0, 0 } }, {
							sides = 14,
							smooth = 0,
							colour = NIGHT,
						}),
						x * 1.5,
						0.3,
						z * 1.5 + 4.6
					)
				end
			end
			-- The curtain goes around the back half in folds.
			local curtain = Shape.sheet(1, 1, {
				cells = { 60, 3 },
				thick = 0.3,
				at = function(u: number, v: number)
					local a = pi * (1.04 + u * 0.92)
					local wave = 0.42 * sin(u * pi * 26) * (0.55 + 0.45 * v)
					local r = 9.3 + wave
					return cos(a) * r, 11.4 - v * 11, sin(a) * r
				end,
			})
			curtain:Paint(function(x: number, y: number, z: number)
				local share = (math.atan2(-z, x) / pi) * 13
				return if y < 1.5 then GOLD elseif share % 2 < 1 then PLUM else 0x8A5CCB
			end)
			floor:Add(curtain)
			floor:Add(Shape.tube(
				(function()
					local rail = {}
					for i = 0, 16 do
						local a = pi * (1 + i / 16)
						rail[i + 1] = { cos(a) * 9.3, 11.5, sin(a) * 9.3 }
					end
					return rail
				end)(),
				0.2,
				{ sides = 8, colour = GOLD }
			))
			return make.Craft.toon(floor, { seed = 12, unit = 9, strokes = 0 })
		end,
	},

	["toon/snip_roof"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local sides = 32
			local roof = Shape.lathe({
				{ 0, 16.6 },
				{ 2.4, 15.9 },
				{ 7, 14.1 },
				{ 11.4, 12.2 },
				{ 11.7, 11.2, true },
				{ 11.3, 11.2, true },
				{ 11, 11.9 },
				{ 6.8, 13.6 },
				{ 0, 15.6 },
			}, { sides = sides, smooth = 0, colour = CREAM })
			roof:Split(function(x: number, _: number, z: number)
				return 0.5 - math.abs((math.atan2(z, x) / pi * 8) % 2 - 1)
			end, RED)
			-- Scallops along the edge.
			for i = 1, 16 do
				local a = (i + 0.5) / 16 * pi * 2
				roof:Add(
					Shape.ball(Vector3.new(4.1, 2.1, 0.5), 2)
						:Paint(if i % 2 == 0 then RED else CREAM)
						:Turn(0, 90 - math.deg(a), 0),
					cos(a) * 11.45,
					11.2,
					sin(a) * 11.45
				)
			end
			-- Two needles hold it, the thread still in the eye.
			for _, side in { -1, 1 } do
				roof:Add(Shape.tube({ { side * 9.6, 0, 3.2 }, { side * 9.6, 12.6, 3.2 } }, 0.36, {
					sides = 10,
					colour = STEEL,
				}))
				roof:Add(Shape.ball(Vector3.new(1.2, 1.2, 1.2), 2):Paint(GOLD), side * 9.6, 0.6, 3.2)
			end
			-- On top the pincushion: a tomato full of pins.
			roof:Add(Shape.ball(Vector3.new(5.2, 3.9, 5.2), 4):Paint(0xFF5A4F), 0, 18, 0)
			for i = 1, 7 do
				local a, up = i / 7 * pi * 2, 0.75 + (i % 3) * 0.22
				local x, y, z = cos(a) * cos(up), sin(up), sin(a) * cos(up)
				roof:Add(
					Shape.tube({ { x * 2, 18 + y * 1.5, z * 2 }, { x * 4.1, 18 + y * 3.9, z * 4.1 } }, 0.1, {
						sides = 5,
						colour = STEEL,
					})
				)
				roof:Add(
					Shape.ball(Vector3.new(0.9, 0.9, 0.9), 2)
						:Paint(({ GOLD, 0x5CC8E8, 0x8BD450, WHITE })[i % 4 + 1]),
					x * 4.2,
					18 + y * 4,
					z * 4.2
				)
			end
			return make.Craft.toon(roof, { seed = 13, unit = 9, strokes = 0 })
		end,
	},

	["toon/snip_spool"] = function(make: Any): Any
		local Shape = make.Shape
		local reel = Shape.lathe({
			{ 0, 1.7, true },
			{ 1.75, 1.7 },
			{ 1.9, 1.55 },
			{ 1.75, 1.32 },
			{ 1.25, 1.2, true },
			{ 1.42, 0.8 },
			{ 1.25, 0.4, true },
			{ 1.75, 0.3 },
			{ 1.9, 0.1 },
			{ 1.75, 0, true },
			{ 0, 0 },
		}, { sides = 22, smooth = 0, colour = 0xF0C68A })
		reel:Split(function(x: number, y: number, z: number)
			return if math.sqrt(x * x + z * z) < 1.5 then 0.42 - math.abs(y - 0.8) else -1
		end, 0x5CC8E8)
		return make.Craft.toon(reel, { seed = 14, unit = 3, strokes = 0 })
	end,
} :: { [string]: Any }
