--!strict
--[[
	The things of the dressing room (the tailor and his shop: tailor.luau): Gulp, a wardrobe that eats what one takes off and spits out what one wants. Its tongue is
	the red carpet she stands on. The front is +z. Everything that moves by itself is a thing of its own, its origin where it turns.

		toon/gulp_body    the cupboard with its open mouth: bun feet and no roof
		toon/gulp_top     its upper jaw: roof, teeth, horns that are coat hooks, the cups of its eyes. Turns about its back edge
		toon/gulp_eaten   the rail in its throat with what it has eaten
		toon/gulp_door    one half of its cheeks, hinge at the origin, opening toward +x (Mirror for the other: gulp_door2)
		toon/gulp_eye     an eyeball that turns; its middle at the origin        toon/gulp_lid   its lid, over the same middle
		toon/gulp_tongue  the carpet, from the back of the mouth to the front of the stage
		toon/studio_parcel a gift, its middle at the origin
		toon/studio_stage the round floor: a little island with a rim of lamps
		toon/show_round, show_lamp, show_heart   the stage on the plaza, its lamp, and what is thrown to it
]]

type Any = any

local WOOD, DARK, CREAM, THROAT, DEEP, TONGUE, GOLD =
	0x4FC4B8, 0x2C7F8C, 0xFFF0D2, 0xD9486E, 0x8E2350, 0xFF6F7D, 0xFFC93C

-- Half as wide as high, fatter in the middle, a little crooked.
local WIDE, TALL, DEEPNESS = 9.4, 9.6, 4.6

local function tooth(Shape: Any, size: number): Any
	return Shape.ball(Vector3.new(0.75 * size, 1.05 * size, 0.6 * size), 2):Paint(0xFFFDF4)
end

local function block(Shape: Any, x: number, y: number, z: number, colour: number, round: number?): Any
	return Shape.box(Vector3.new(x, y, z), { round = round or 0.45, steps = 1, bulge = 0.1, colour = colour })
end

local function door(make: Any, side: number): Any
	local Shape = make.Shape
	local wide = 3.6
	local out = Shape.box(
		Vector3.new(wide, 6.9, 0.7),
		{ round = 0.34, steps = 1, cells = 2, bulge = 0.12, colour = WOOD }
	)
	-- Outside: a cream panel with a heart cut into it. Inside, which is what one sees when it stands open: the pink of a cheek.
	local panel = Shape.box(Vector3.new(wide - 1.2, 5.2, 0.34), { round = 0.1, steps = 1, colour = CREAM })
	out:Add(panel, 0, 0, 0.36)
	out:Add(
		Shape.box(Vector3.new(wide - 0.7, 6.1, 0.36), { round = 0.1, steps = 1, colour = THROAT }),
		0,
		0,
		-0.34
	)
	local heart = Shape.slab(Shape.Outline.heart(0.8), 0.24, { colour = GOLD })
	out:Add(heart, 0, 0.4, 0.52)
	for i = 0, 3 do
		out:Add(tooth(Shape, 0.95 - 0.08 * (i % 2)), wide / 2 - 0.12, 2.35 - i * 1.55, -0.1)
	end
	out:Move(wide / 2, 0, 0)
	if side < 0 then
		out:Mirror("x")
	end
	return make.Craft.toon(out, { seed = 5, unit = 5, strokes = 0 })
end

return {
	-- What hangs in the sky: a round gift that flaps its ribbon like wings.
	["toon/studio_parcel"] = function(make: Any): Any
		local Shape = make.Shape
		local out = Shape.new()
		out:Add(block(Shape, 2.1, 1.75, 2.1, 0xFFF3DA, 0.42), 0, 0, 0)
		out:Add(block(Shape, 2.3, 0.62, 2.3, 0xFF5F8D, 0.28), 0, 0.92, 0)
		out:Add(
			Shape.box(Vector3.new(0.5, 2.0, 2.24), { round = 0.1, steps = 1, colour = GOLD }),
			0,
			-0.06,
			0
		)
		out:Add(
			Shape.box(Vector3.new(2.24, 2.0, 0.5), { round = 0.1, steps = 1, colour = GOLD }),
			0,
			-0.06,
			0
		)
		for _, side in { -1, 1 } do
			local bow = Shape.ball(Vector3.new(1.35, 0.85, 0.5), 2):Paint(GOLD)
			out:Add(bow:Turn(0, 0, side * 24), side * 0.72, 1.62, 0)
		end
		out:Add(Shape.ball(Vector3.new(0.6, 0.6, 0.6), 1):Paint(0xFFE58A), 0, 1.45, 0)
		return make.Craft.toon(out, { seed = 9, unit = 3, strokes = 0 })
	end,

	["toon/gulp_body"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local out = Shape.new()
			-- Back, sides, floor, roof: the mouth stays open.
			out:Add(block(Shape, WIDE - 0.6, TALL - 1.4, 0.7, THROAT, 0.2), 0, 5.4, -DEEPNESS / 2 + 0.4)
			for _, side in { -1, 1 } do
				out:Add(block(Shape, 1.15, TALL - 0.6, DEEPNESS, WOOD), side * (WIDE / 2 - 0.45), 5.5, 0)
				-- cheeks
				out:Add(
					Shape.ball(Vector3.new(0.9, 3.4, 3.4), 2):Paint(DARK),
					side * (WIDE / 2 + 0.05),
					3.4,
					-0.2
				)
			end
			out:Add(block(Shape, WIDE + 0.3, 1.5, DEEPNESS + 0.5, WOOD), 0, 1.35, 0)
			out:Add(block(Shape, WIDE - 1.4, 0.5, DEEPNESS + 0.1, DEEP, 0.2), 0, 2.1, 0.3)
			-- Feet like buns, and two hooks for hats that it is proud of.
			for _, side in { -1, 1 } do
				out:Add(Shape.ball(Vector3.new(2, 1.2, 2), 2):Paint(GOLD), side * 3.4, 0.4, 1.3)
				out:Add(Shape.ball(Vector3.new(2, 1.2, 2), 2):Paint(GOLD), side * 3.4, 0.4, -1.4)
			end
			return make.Craft.toon(out, { seed = 3, unit = 6, strokes = 0, fine = 0.5 })
		end,
	},

	["toon/gulp_top"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local out = Shape.new()
			out:Add(block(Shape, WIDE + 0.7, 1.7, DEEPNESS + 0.8, WOOD, 0.7), 0, 9.7, 0)
			out:Add(block(Shape, WIDE + 1.1, 0.55, DEEPNESS + 1.2, CREAM, 0.26), 0, 8.95, 0)
			-- Upper teeth, big and round.
			for i = -2, 2 do
				out:Add(tooth(Shape, if i % 2 == 0 then 1.5 else 1.25), i * 1.45, 8.45, DEEPNESS / 2 - 0.1)
			end
			for _, side in { -1, 1 } do
				local horn = Shape.tube({
					Vector3.new(side * 4.4, 10.2, 0),
					Vector3.new(side * 5.7, 10.7, 0),
					Vector3.new(side * 6.1, 12, 0),
					Vector3.new(side * 5.4, 12.8, 0),
				}, function(share: number): number
					return 0.5 - 0.22 * share
				end, { sides = 8, smooth = 2, colour = GOLD })
				out:Add(horn)
				-- the cups its eyes sit in
				out:Add(Shape.ball(Vector3.new(3.5, 2.4, 3), 3):Paint(DARK), side * 1.75, 10.7, 0.5)
			end
			return make.Craft.toon(out:Move(0, -9, 2.2), { seed = 6, unit = 6, strokes = 0 })
		end,
	},

	["toon/gulp_eaten"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local out = Shape.new()
			-- The rail in its throat, and what it has eaten.
			out:Add(
				Shape.tube(
					{ Vector3.new(-4, 7.5, -0.5), Vector3.new(4, 7.5, -0.5) },
					0.14,
					{ sides = 8, colour = GOLD }
				)
			)
			local eaten = { 0x5B46B8, 0xFFD257, 0x6CC5FF, 0xFFF8EE, 0x7BE05A, 0xFF8AE0, 0xF2673A, 0x3D3F96 }
			for i, colour in eaten do
				local high = 3 + (i * 37 % 5) * 0.32
				local coat = Shape.box(
					Vector3.new(0.72, high, 2.2),
					{ round = 0.3, steps = 1, bulge = 0.1, colour = colour }
				)
				coat:Taper(1.25, 0.7)
				out:Add(coat, -3.6 + (i - 1) * 1.03, 7.2 - high / 2, -0.7)
			end
			return make.Craft.toon(out, { seed = 4, unit = 5, strokes = 0 })
		end,
	},

	["toon/gulp_door"] = {
		landmark = true,
		make = function(make: Any): Any
			return door(make, 1)
		end,
	},
	["toon/gulp_door2"] = {
		landmark = true,
		make = function(make: Any): Any
			return door(make, -1)
		end,
	},

	["toon/gulp_eye"] = function(make: Any): Any
		local Shape = make.Shape
		local ball = Shape.ball(Vector3.new(2.9, 2.9, 2.9), 5):Paint(0xFFFDF6)
		ball:Split(function(x: number, y: number, z: number)
			return if z > 0 then 0.98 - math.sqrt(x * x + y * y) else -1
		end, 0x5B2C83)
		ball:Split(function(x: number, y: number, z: number)
			return if z > 0 then 0.62 - math.sqrt(x * x + y * y) else -1
		end, 0x1C1730)
		ball:Split(function(x: number, y: number, z: number)
			return if z > 0 then 0.27 - math.sqrt((x + 0.38) ^ 2 + (y - 0.42) ^ 2) else -1
		end, 0xFFFFFF)
		return make.Craft.toon(ball, { unit = 4, strokes = 0 })
	end,

	["toon/gulp_lid"] = function(make: Any): Any
		local Shape = make.Shape
		-- Half a shell; at rest it lies back over the ball.
		local shell = Shape.lathe(
			{ { 0, 1.72, true }, { 0.9, 1.45 }, { 1.45, 0.88 }, { 1.68, 0.05 }, { 1.5, -0.05 } },
			{
				sides = 18,
				smooth = 1,
				colour = WOOD,
			}
		)
		return make.Craft.toon(shell, { unit = 4 })
	end,

	["toon/gulp_tongue"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			-- u: from side to side, v: from the throat to the tip.
			local function middle(v: number): (number, number)
				local z = -1.2 + v * 12.4
				local y = if z < 2 then 2.55 else 0.42 + 2.13 * math.exp(-((z - 2) ^ 2) * 0.55)
				return y, z
			end
			local tongue = Shape.sheet(1, 1, {
				cells = { 6, 22 },
				thick = 0.34,
				at = function(u: number, v: number)
					local y, z = middle(v)
					local tip = math.clamp((v - 0.72) / 0.28, 0, 1)
					local half = 2.55 * math.sqrt(math.max(0.02, 1 - tip * tip)) + 0.12 * math.sin(v * 17)
					local x = (u - 0.5) * 2 * half
					return x, y + 0.22 * math.abs(u - 0.5) * 2 - 0.16 * math.exp(-(x * x) * 6), z
				end,
			})
			tongue:Paint(function(x: number, _: number, z: number)
				return if math.abs(x) < 0.14 and z < 9.4 then 0xE24F66 else TONGUE
			end)
			return make.Craft.toon(tongue, { unit = 6, seed = 8, strokes = 0 })
		end,
	},

	["toon/studio_stage"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local floor = Shape.lathe({
				{ 0, 0, true },
				{ 13.4, 0, true },
				{ 14, -0.25 },
				{ 14, -1.1 },
				{ 13.1, -1.5 },
				{ 12.2, -2.6 },
				{ 8, -5.4 },
				{ 3, -7.4 },
				{ 0, -8 },
			}, { sides = 40, smooth = 1, colour = 0x6B4FC0 })
			floor:Split(function(x: number, y: number, z: number)
				return if y > -0.1 then math.sqrt(x * x + z * z) - 12 else -1
			end, GOLD)
			floor:Split(function(x: number, y: number, z: number)
				local angle = math.atan2(z, x) / math.pi * 12
				return if y > -0.1 and math.sqrt(x * x + z * z) < 12
					then 0.5 - math.abs(angle % 2 - 1)
					else -1
			end, 0x7F63D6)
			floor:Paint(
				function(_: number, y: number, _z: number, _nx: number, _ny: number, _nz: number, colour: any)
					return if y < -1.6 then 0xFFC9D6 else colour
				end
			)
			local lamps = Shape.new()
			for i = 1, 20 do
				local a = i / 20 * math.pi * 2
				lamps:Add(
					Shape.ball(Vector3.new(0.75, 0.75, 0.75), 2):Paint(0xFFE9A8),
					math.cos(a) * 13.9,
					-0.65,
					math.sin(a) * 13.9
				)
			end
			return make.Craft.pieces(make.Craft.toon(floor, { unit = 9, strokes = 0 }), {
				make.Craft.piece(lamps, "Neon", { light = true }),
			})
		end,
	},
	["toon/show_round"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local floor = Shape.lathe({
				{ 0, 0, true },
				{ 4.7, 0, true },
				{ 5, -0.12 },
				{ 5, -0.42, true },
				{ 6.1, -0.42, true },
				{ 6.4, -0.56 },
				{ 6.4, -1.3 },
				{ 0, -1.3 },
			}, { sides = 40, smooth = 1, colour = 0x6B4FC0 })
			floor:Split(function(x: number, y: number, z: number)
				return if y > -0.05 then math.sqrt(x * x + z * z) - 4.2 else -1
			end, GOLD)
			floor:Split(function(x: number, y: number, z: number)
				local angle = math.atan2(z, x) / math.pi * 8
				return if y > -0.05 and math.sqrt(x * x + z * z) < 4.2
					then 0.5 - math.abs(angle % 2 - 1)
					else -1
			end, 0x8D70E8)
			local lamps = Shape.new()
			for i = 1, 14 do
				local a = i / 14 * math.pi * 2
				lamps:Add(
					Shape.ball(Vector3.new(0.6, 0.6, 0.6), 2):Paint(0xFFE9A8),
					math.cos(a) * 5.6,
					-0.3,
					math.sin(a) * 5.6
				)
			end
			return make.Craft.pieces(make.Craft.toon(floor, { unit = 6, strokes = 0 }), {
				make.Craft.piece(lamps, "Neon", { light = true }),
			})
		end,
	},
	["toon/show_lamp"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local bell = Shape.lathe({
				{ 0, 1.7 },
				{ 0.7, 1.55 },
				{ 0.95, 0.9 },
				{ 1.5, -0.2 },
				{ 1.7, -0.7, true },
				{ 1.35, -0.7, true },
				{ 0, -0.2 },
			}, { sides = 20, smooth = 1, colour = WOOD })
			bell:Add(
				Shape.lathe({
					{ 1.55, -0.45 },
					{ 1.85, -0.5 },
					{ 1.85, -0.8 },
					{ 1.5, -0.85 },
				}, { sides = 20, smooth = 1, colour = GOLD }),
				0,
				0,
				0
			)
			local bulb = Shape.ball(Vector3.new(2, 1.2, 2), 2):Paint(0xFFF3C4)
			bulb:Move(0, -0.55, 0)
			return make.Craft.pieces(make.Craft.toon(bell, { unit = 3, strokes = 0 }), {
				make.Craft.piece(bulb, "Neon", { light = true }),
			})
		end,
	},
	-- What somebody gives flies to the stage.
	["toon/show_heart"] = function(make: Any): Any
		local Shape = make.Shape
		local rim = Shape.slab(Shape.Outline.heart(0.8), 0.3, { colour = 0x4A1030 })
		local heart = Shape.slab(Shape.Outline.heart(0.64), 0.5, { colour = 0xFF4F86 })
		return make.Craft.pieces(make.Craft.toon(rim, { unit = 1.5, strokes = 0, outline = 0 }), {
			make.Craft.piece(heart, "Neon", { light = true }),
		})
	end,
} :: { [string]: Any }
