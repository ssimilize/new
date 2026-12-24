--[[
	What stands beside the way in the Painted Forest. Islands, trees and clouds are painted pale: the season that uses them gives
	the colour, and before that they are what they are here: linen. Those who live here have a brush at one end. Far out hang two portraits everybody knows, and both of them have
	come out of their frames to see who is flying there.
]]
local Beast = require(script.Parent.Parent.Beast)

local PALE = { 0xB59CD0, 0xDCC8E6, 0xFFF0E4, 0xFFFFFF }
local GOLD, SHINE, WHITE, NIGHT = 0xF2B63A, 0xFFE28A, 0xFFF8EE, 0x2C2140

local function isle(Shape, sides: number, teeth: number)
	return Shape.isle(
		22,
		20,
		{ top = 0xFFFFFF, side = 0xFFFFFF, seed = 5, dome = 2.4, lip = 6.5, teeth = teeth, sides = sides }
	)
end

-- A tree 36 high, leaning a little; the crown leaves its trunk brown whatever the season.
local function tree(Shape, detail: number)
	local wood = Shape.tube({ { 0, -1, 0 }, { -2, 7, 0 }, { 1.4, 14, 0.6 }, { 0.4, 21, 0 } }, function(t)
		return 2.8 - 1.3 * t + math.max(0, 0.16 - t) * 9
	end, { sides = 7, smooth = 2, colour = 0x7A4A5E, soft = 180 })
	wood:Add(Shape.tube({ { 0, 11, 0 }, { 5, 15, 1 }, { 8, 20, 2 } }, function(t)
		return 1.3 - 0.5 * t
	end, { sides = 5, smooth = 1, colour = 0x7A4A5E, soft = 180 }))
	local crown = Shape.puff({
		{ 0, 26, 0, 10 },
		{ 8.4, 23, 1.6, 7 },
		{ -8.4, 22, 1, 7 },
		{ 1, 33, -1, 7 },
		{ -1.4, 23, 7, 6.4 },
	}, { detail = detail, blend = 0.26, colour = 0xFFFFFF })
	return wood, crown
end

-- ─── Pictures ───────────────────────────────────────────────────────────────────────

-- One dab of paint on a flat picture that looks along +z: six corners, a ridge in the middle.
local function dab(
	out: any,
	x: number,
	y: number,
	z: number,
	turn: number,
	long: number,
	wide: number,
	colour: number
)
	local c, s = math.cos(turn), math.sin(turn)
	local function at(u: number, v: number, up: number): number
		return out:Vertex(
			x + c * u * long / 2 - s * v * wide / 2,
			y + s * u * long / 2 + c * v * wide / 2,
			z + up
		)
	end
	local middle = at(0.1, 0, 0.5)
	local ring = {
		at(-1, -0.2, 0.1),
		at(-0.5, -1, 0.1),
		at(0.7, -0.8, 0.1),
		at(1, 0.3, 0.1),
		at(0.5, 1, 0.1),
		at(-0.7, 0.9, 0.1),
	}
	for i = 1, 6 do
		out:Triangle(middle, ring[i], ring[i % 6 + 1], colour, -1, 0)
	end
end

-- A picture w by h in a gold frame, standing up, its front at +z. scene(u, v) -> colour, direction; u and v from 0 to 1.
local function picture(make: any, w: number, h: number, seed: number, scene: any): (any, any)
	local Shape = make.Shape
	local canvas = Shape.box(Vector3.new(w + 2, h + 2, 2), { colour = scene(0.5, 0.5) }):Move(0, 0, -1)
	local random = Shape.stream(seed)
	local across, up = 9, 11
	for n = 0, across * up - 1 do
		local u = (n % across + 0.15 + 0.7 * random()) / across
		local v = (n // across + 0.15 + 0.7 * random()) / up
		local colour, turn = scene(u, v)
		dab(
			canvas,
			(u - 0.5) * w * 0.94,
			(v - 0.5) * h * 0.95,
			0.1 + 0.12 * (n % 5),
			turn + (random() - 0.5) * 0.5,
			w * (0.15 + 0.07 * random()),
			h * 0.085,
			Shape.Colour.vary(colour, random() * 2 - 1, 0.12)
		)
	end
	local frame = Shape.new()
	for _, side in { -1, 1 } do
		for _, row in { { h + 16, side * (w / 2 + 3), 0, 0 }, { w + 16, 0, side * (h / 2 + 3), 90 } } do
			frame:Add(
				Shape.lathe({
					{ 0, -row[1] / 2 },
					{ 5.4, -row[1] / 2 },
					{ 5.4, row[1] / 2 },
					{ 0, row[1] / 2 },
				}, { sides = 6, colour = GOLD, soft = 60 }):Turn(0, 0, row[4]),
				row[2],
				row[3],
				0
			)
		end
		for _, top in { -1, 1 } do
			frame:Add(
				Shape.slab(Shape.Outline.star(6, 11, 8, 0), 8, { colour = SHINE }),
				side * (w / 2 + 3),
				top * (h / 2 + 3),
				1.4
			)
			frame:Add(Shape.ball(6, 1):Paint(0xE4572E), side * (w / 2 + 3), top * (h / 2 + 3), 5)
		end
	end
	frame:Paint(function(_, _, _, nx, ny, nz, colour)
		if colour ~= GOLD then
			return colour
		end
		return Shape.Colour.mix(colour, if ny + nz * 0.6 - nx * 0.4 > 0.2 then SHINE else 0xB5662A, 0.55)
	end)
	return canvas, frame
end

-- Far hills, a road that winds, a river: behind the lady.
local function valley(u: number, v: number): (number, number)
	local road = math.abs(u - 0.5 - 0.3 * math.sin(v * 13)) < 0.07
	if v > 0.74 then
		return if v > 0.88 then 0x6FB9C9 else 0xE9D98A, 0.1
	elseif v > 0.46 then
		return if road then 0xBFE6E0 else 0x5E9FA0, 0.5 * math.cos(u * 9)
	end
	return if road then 0xF0C98A else 0x7FA05A, 0.4 * math.sin(u * 7)
end

-- Night sky that turns around two stars: behind the one with the hat.
local function whirl(u: number, v: number): (number, number)
	local best, turn, near = 9, 0.2, 0
	for _, star in { { 0.2, 0.78, 1 }, { 0.84, 0.6, -1 }, { 0.42, 0.24, 1 } } do
		local dx, dy = u - star[1], (v - star[2]) * 1.3
		local far = math.sqrt(dx * dx + dy * dy)
		if far < best then
			best, turn, near = far, math.atan2(dy, dx) + math.pi / 2 * star[3], far
		end
	end
	if near < 0.09 then
		return 0xFFE27A, turn
	end
	return if math.sin(near * 46) > 0.1 then 0x5FB4E8 else 0x2A4FB8, turn
end

return {
	-- 44 across, its top at 0, pale: colour comes from the season. One thick dab, and what ran down from it.
	["painted/isle"] = {
		landmark = true,
		make = function(make)
			return make.Craft.painted(isle(make.Shape, 14, 3), {
				unit = 34,
				strokes = 48,
				size = 0.36,
				cells = { 2, 3 },
				drips = 6,
				under = 0.2,
				base = 0xFFFFFF,
				tones = PALE,
				accents = { 0xFFE9A8, 0xC5D4F7 },
			})
		end,
	},
	["painted/tree"] = function(make)
		local wood, crown = tree(make.Shape, 4)
		wood:Add(crown)
		return make.Craft.painted(wood, {
			unit = 22,
			strokes = 60,
			size = 0.34,
			thin = 0.9,
			cells = { 2, 3 },
			drips = 3,
			under = 0.2,
			base = 0xFFFFFF,
			tones = PALE,
			accents = { 0xFFE9A8, 0xFFC9D4 },
			where = function(_, y)
				return y > 15
			end,
		})
	end,
	-- A cub of the painter, sitting, 24 high. Her tail has been in the blue, his nose too.
	["painted/cub"] = function(make)
		local Shape = make.Shape
		local base = 0xF47A2C
		local out = Shape.puff({
			{ 0, 6, 0, 6.4 },
			{ 0, 15, 1.5, 7.6 },
			{ 4.6, 13, 3.4, 4 },
			{ -4.6, 13, 3.4, 4 },
			{ 0, 11.6, 8, 3 },
		}, { detail = 5, blend = 0.3, colour = base })
		out:Split(function(x, y, z)
			return if y > 9
				then 11.6 - y + 0.34 * math.abs(x) - 0.05 * z
				else 4.4 - math.abs(x) + (z - 5) * 0.8
		end, WHITE)
		for _, side in { -1, 1 } do
			local ear = Shape.lathe(
				{ { 2.6, -1 }, { 2.7, 3 }, { 1.4, 7 }, { 0, 9 } },
				{ sides = 8, smooth = 1, colour = base, soft = 180 }
			):Scale(1, 1, 0.45)
			ear:Paint(NIGHT, function(_, y)
				return y > 5.6
			end)
			out:Add(ear:Turn(-6, side * 14, side * -20), side * 5, 20.4, 0)
			out:Add(Shape.ball(Vector3.new(4.4, 3.4, 6), 2):Paint(NIGHT):Soft(180), side * 4, 1.4, 5)
		end
		-- Her tail stands behind her like a brush in a glass.
		out:Add(
			Shape.tube(
				{ { 0, 3, -4 }, { 5, 3, -10 }, { 10, 9, -10 }, { 10, 19, -8 }, { 7, 26, -7 } },
				function(t)
					return 1.6 + 3.4 * math.sin(math.min(1, t * 1.15) * math.pi) ^ 0.8
				end,
				{ sides = 9, smooth = 2, cap = "point", colour = base, soft = 180 }
			)
		)
		out:Split(function(x, y, z)
			return if z < -5 then y - 17.5 - 0.6 * math.sin(x * 2) else -1
		end, 0x2F7FE8)
		local pieces = make.Craft.painted(out, {
			unit = 22,
			strokes = 44,
			size = 0.26,
			thin = 0.8,
			cells = { 2, 3 },
			drips = 0,
			under = 0.2,
			base = base,
			tones = Beast.Kinds.fox.tones,
			accents = { 0xFFD98A },
			face = {
				cute = true,
				cell = 1,
				sides = 12,
				y = 15.6,
				size = 4.6,
				apart = 0.9,
				mouth = false,
				iris = 0x35A06A,
				cheeks = false,
				lid = 0,
			},
		})
		pieces[1].shape:Add(
			Shape.ball(Vector3.new(3, 2.2, 2), 2):Paint(0x2F7FE8):Soft(180),
			0,
			12.6,
			out:Front(0, 12.6) or 11
		)
		return pieces
	end,

	-- A hedgehog. Others have quills; this one has brushes, and each has been in another colour. 20 across.
	["painted/hedgehog"] = function(make)
		local Shape = make.Shape
		local base = 0xF2D2A8
		local out = Shape.puff({
			{ 0, 8, 0, 8 },
			{ 0, 6.6, 6, 6 },
			{ 0, 6, 11.4, 2.6 },
		}, { detail = 5, blend = 0.32, colour = base })
		out:Split(function(x, y, z)
			return y + 1.2 * math.abs(x) * 0.3 - 0.9 * z - 7
		end, 0x7A4A3A)
		for _, side in { -1, 1 } do
			out:Add(Shape.ball(Vector3.new(4, 4, 2), 2):Paint(base):Soft(180), side * 5.4, 12.4, 4.4)
			for _, z in { 5, -3 } do
				out:Add(Shape.ball(Vector3.new(4, 3, 5), 2):Paint(0xC98A6A):Soft(180), side * 4.4, 0.4, z)
			end
		end
		local pieces = make.Craft.painted(out, {
			unit = 18,
			strokes = 14,
			size = 0.28,
			cells = { 2, 3 },
			drips = 0,
			under = 0.2,
			base = base,
			tones = { 0xC98A6A, 0xE9BE92, 0xF6DCB8, 0xFFF3DC },
			face = {
				cute = true,
				cell = 1,
				sides = 12,
				y = 9,
				size = 4,
				apart = 0.86,
				mouth = false,
				iris = 0x8A5A2E,
				cheeks = 0xF28C8C,
				lid = 0,
			},
		})
		local shape = pieces[1].shape
		shape:Add(Shape.ball(Vector3.new(2.8, 2.4, 2.4), 2):Paint(NIGHT):Soft(180), 0, 7, 13.8)
		-- Its brushes: a stick, a collar of tin, hair that is wet.
		local wet = { 0xFF4A38, 0xFFD834, 0x3796F2, 0x4CC86A, 0x9A5CEB, 0xFF8AB8 }
		local count = 0
		for ring, row in { { 78, 1 }, { 50, 5 }, { 18, 5 } } do
			for i = 0, row[2] - 1 do
				count += 1
				local tilt = math.rad(row[1])
				local turn =
					math.rad(180 + (if row[2] == 1 then 0 else (i / (row[2] - 1) - 0.5) * (150 + 12 * ring)))
				local dx, dy, dz =
					math.sin(turn) * math.cos(tilt), math.sin(tilt), math.cos(turn) * math.cos(tilt)
				local one = Shape.lathe({
					{ 0.8, 0 },
					{ 0.8, 5.2 },
					{ 1.3, 6.8 },
					{ 1.4, 8.6 },
					{ 0, 11.6 },
				}, { sides = 4, colour = 0xE9A860, open = true, soft = 60 })
				local ink = wet[count % #wet + 1]
				one:Paint(function(_, y)
					return if y > 7 then ink elseif y > 5.1 then 0xE6E9F2 else 0xE9A860
				end)
				make.Craft.Details.stand(
					shape,
					one,
					{ dx * 6.8, 8 + dy * 6.8, dz * 6.8, dx, dy, dz },
					1,
					1,
					0,
					0,
					0
				)
			end
		end
		return pieces
	end,

	--[[
		A lady with a small smile, and everybody asks what she is smiling at: a cat. She leans out of her frame. 76 by 94,
		looks along +z.
	]]
	["painted/lady"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local canvas, frame = picture(make, 58, 74, 7, valley)
			local fur, hair = 0xF4C48C, 0x4A2430
			local bust = Shape.lathe(
				{ { 0, 0 }, { 8, -2 }, { 19, -13 }, { 23, -30 }, { 22, -38 }, { 0, -38 } },
				{ sides = 16, smooth = 2, colour = 0x4F3A66, soft = 180 }
			):Scale(1, 1, 0.52)
			-- Folded paws on the edge of the frame.
			for _, side in { -1, 1 } do
				bust:Add(
					Shape.ball(Vector3.new(21, 9, 9), 3):Paint(fur):Soft(180):Turn(0, side * 12, side * 9),
					side * 6,
					-30 + side,
					12 + side
				)
			end
			local head = Shape.puff({
				{ 0, 0, 0, 15 },
				{ 7, -5, 4, 8.4 },
				{ -7, -5, 4, 8.4 },
			}, { detail = 5, blend = 0.4, colour = fur })
			head:Split(function(x, y, z)
				return math.min(1 - (x / 8.4) ^ 2 - ((y + 7) / 5.4) ^ 2, (z - 6) / 4)
			end, WHITE)
			for _, side in { -1, 1 } do
				local ear = Shape.lathe(
					{ { 5.4, -2 }, { 5, 3 }, { 2.6, 8 }, { 0, 11 } },
					{ sides = 8, smooth = 1, colour = fur, soft = 180 }
				):Scale(1, 1, 0.5)
				ear:Add(
					Shape.lathe(
						{ { 3.4, 0 }, { 3, 3.4 }, { 0, 8 } },
						{ sides = 6, smooth = 1, colour = 0xF2A0A0, soft = 180 }
					):Scale(1, 1, 0.4),
					0,
					0,
					2
				)
				head:Add(ear:Turn(-6, side * 10, side * -22), side * 8.6, 11, 0)
				-- Long dark hair, parted.
				head:Add(Shape.tube({
					{ side * 1, 16, -3 },
					{ side * 13, 11, -3 },
					{ side * 17, -4, -3 },
					{ side * 15, -22, -2 },
				}, function(t)
					return 4 + 3.4 * math.sin(t * math.pi)
				end, { sides = 8, smooth = 2, cap = "round", colour = hair, soft = 180 }))
			end
			local pieces = make.Craft.painted(head, {
				unit = 34,
				seed = 4,
				strokes = 40,
				size = 0.26,
				thin = 0.8,
				cells = { 2, 3 },
				drips = 0,
				under = 0.2,
				base = fur,
				tones = { 0xC97A52, 0xE8A86A, 0xF8CE98, 0xFFEBC4 },
				accents = { 0xF7A07A },
				face = {
					cute = true,
					cell = 1,
					sides = 14,
					y = 2.4,
					size = 8.6,
					apart = 0.92,
					mouth = "smirk",
					wide = 0.9,
					iris = 0x8A5A2E,
					pupil = 0.6,
					nose = { colour = 0xD85A6A, wide = 0.3, tall = 0.2, y = 0.56 },
					cheeks = false,
					lid = 0.28,
					look = { 0, 0 },
				},
			})
			local out = pieces[1].shape
			out:Move(0, 14, 17)
			out:Add(bust, 0, 2, 6)
			out:Add(canvas)
			out:Add(frame)
			return pieces
		end,
	},
	-- And one with a straw hat, a blue coat and a night behind him that turns. A dog: his ears did not fit into the picture.
	["painted/hat"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local canvas, frame = picture(make, 58, 74, 11, whirl)
			local fur = 0xE98A3E
			local bust = Shape.lathe(
				{ { 0, 0 }, { 8, -2 }, { 20, -12 }, { 25, -30 }, { 24, -38 }, { 0, -38 } },
				{ sides = 16, smooth = 2, colour = 0x2F62C8, soft = 180 }
			):Scale(1, 1, 0.52)
			bust:Paint(0x4FA08A, function(x, y, z)
				return z > 4 and math.abs(x) < 0.34 * -y
			end)
			for i = 0, 2 do
				bust:Add(Shape.ball(4, 2):Paint(0xFFD24A), 0, -14 - i * 8, 10 + i * 0.8)
			end
			local head = Shape.puff({
				{ 0, 1, 0, 15 },
				{ 0, -6, 11, 9 },
			}, { detail = 5, blend = 0.4, colour = fur })
			head:Split(function(x, y, z)
				return math.min(1 - (x / 9.4) ^ 2 - ((y + 7) / 8) ^ 2, (z - 9) / 4)
			end, 0xFFE9C4)
			for _, side in { -1, 1 } do
				head:Add(Shape.tube({
					{ side * 10, 8, 0 },
					{ side * 19, 6, 1 },
					{ side * 24, -6, 3 },
					{ side * 23, -20, 6 },
				}, function(t)
					return 3 + 4 * math.sin(math.min(1, t * 1.1) * math.pi * 0.8)
				end, { sides = 8, smooth = 2, cap = "round", flat = 0.5, colour = 0xB5522A, soft = 180 }))
			end
			local pieces = make.Craft.painted(head, {
				unit = 34,
				seed = 6,
				strokes = 48,
				size = 0.28,
				thin = 0.8,
				cells = { 2, 3 },
				drips = 0,
				under = 0.2,
				base = fur,
				tones = { 0xB5482A, 0xE0702E, 0xF29A48, 0xFFC97A },
				accents = { 0x5FB4A0, 0xFFE08A },
				face = {
					cute = true,
					cell = 1,
					sides = 14,
					y = 4,
					size = 8.2,
					apart = 0.96,
					mouth = "smile",
					wide = 1.2,
					iris = 0x2F8FC8,
					pupil = 0.56,
					nose = { colour = NIGHT, wide = 0.72, tall = 0.46, y = 0.62 },
					muzzle = 0.4,
					cheeks = false,
					lid = 0.16,
					angle = -0.4,
				},
			})
			local out = pieces[1].shape
			-- The straw hat, its brim wavy with age.
			local hat = Shape.lathe({
				{ 0, 13 },
				{ 9, 12 },
				{ 12.4, 8 },
				{ 13.6, 1 },
				{ 26, -2 },
				{ 26, -3.6 },
				{ 13, -1 },
				{ 0, -1 },
			}, {
				sides = 18,
				smooth = 1,
				colour = 0xFFD45A,
				soft = 60,
				wave = function(a)
					return 1 + 0.03 * math.sin(a * 5)
				end,
			})
			hat:Paint(function(x, y, z)
				local r = math.sqrt(x * x + z * z)
				return if y > 1 and y < 5
					then 0x2F62C8
					elseif math.sin(r * 2.4 + y) > 0.2 then 0xE9A93A
					else 0xFFDC6E
			end)
			out:Add(hat:Turn(-12, 0, 6), 0, 14.6, -2)
			out:Move(0, 13, 17)
			out:Add(bust, 0, 2, 6)
			out:Add(canvas)
			out:Add(frame)
			return pieces
		end,
	},

	-- A cloud, pale; it takes the colour it is given. One whirl beside the other. 40 across.
	["painted/cloud"] = function(make)
		local Shape = make.Shape
		local out = Shape.puff({
			{ 0, 0.4, 0, 9 },
			{ 11, -1, 1, 7 },
			{ -11, -0.6, 1, 7 },
			{ 19, -2.4, 0, 4 },
			{ -4, 7, 0, 6.4 },
		}, { detail = 4, blend = 0.26, colour = 0xFFFFFF })
		return make.Craft.painted(out, {
			unit = 26,
			strokes = 40,
			size = 0.4,
			cells = { 2, 3 },
			drips = 0,
			under = 0.2,
			base = 0xFFFFFF,
			tones = { 0x9FB4E0, 0xCFDCF4, 0xF8F4EE, 0xFFFFFF },
			accents = { 0xF7C9B8, 0xFFE9A8 },
			-- Swirls, like wind.
			flow = function(x, y, z)
				local a = math.atan2(y, x) + 0.6
				return -math.sin(a), math.cos(a) * 0.7, 0.1 * z
			end,
		})
	end,

	-- A leaf as big as a door: every season has its own colour of it. Falls. 7 long.
	["painted/leaf"] = function(make)
		local Shape = make.Shape
		local leaf =
			Shape.slab(Shape.Outline.leaf(7, 4.4, 8), 0.3, { puff = 0.5, rings = 1, colour = 0xFFFFFF })
		leaf:Paint(0xD8CFE0, function(x)
			return x > 0.1
		end)
		leaf:Add(
			Shape.tube(
				{ { 0, -4.6, 0 }, { 0, 0, 0.3 }, { 0, 3, 0.2 } },
				0.16,
				{ sides = 3, colour = 0xB59A9A }
			)
		)
		leaf:Warp(function(x, y, z)
			return x, y, z + 0.09 * x * x + 0.05 * y * y
		end)
		return { make.Craft.piece(leaf, "SmoothPlastic") }
	end,
}
