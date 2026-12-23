-- What stands around in the Painted Forest. Islands and trees are painted pale: the season that uses them gives the colour.
local Brush = require(script.Parent.Parent.Brush)

local PALE = { 0xBFA6D4, 0xE2CFE6, 0xFFF0E4, 0xFFFFFF }

local function isle(Shape, sides: number, teeth: number)
	return Shape.isle(
		22,
		22,
		{ top = 0xFFFFFF, side = 0xE6CFE0, seed = 5, dome = 2, lip = 6, teeth = teeth, sides = sides }
	)
end
-- A tree 34 high, leaning a little; the crown leaves its trunk brown whatever the season.
local function tree(Shape, detail: number)
	local wood = Shape.tube({ { 0, -1, 0 }, { -1.6, 7, 0 }, { 1, 14, 0.6 }, { 0.4, 21, 0 } }, function(t)
		return 2.3 - 1.1 * t + math.max(0, 0.16 - t) * 7
	end, { sides = 7, smooth = 2, colour = 0x6B4A5A })
	wood:Add(Shape.tube({ { 0, 11, 0 }, { 5, 15, 1 }, { 8, 20, 2 } }, function(t)
		return 1.1 - 0.5 * t
	end, { sides = 5, smooth = 1, colour = 0x6B4A5A }))
	local crown = Shape.puff({
		{ 0, 24, 0, 8 },
		{ 7.4, 23, 1.6, 6.2 },
		{ -7.2, 21.6, 1, 6 },
		{ 2.4, 30, -1, 6 },
		{ -1.4, 23, 5, 6 },
	}, { detail = detail, blend = 0.3, colour = 0xF6F2F6 })
	return wood, crown
end

-- A gold frame standing up, w by h inside, its back closed.
local function frame(Shape, w, h, thick)
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.box(Vector3.new(thick, h + thick * 2, thick * 1.2), { colour = 0xF2BE4A }),
			side * (w + thick) / 2,
			0,
			0
		)
		out:Add(
			Shape.box(Vector3.new(w + thick, thick, thick * 1.2), { colour = 0xF2BE4A }),
			0,
			side * (h + thick) / 2,
			0
		)
		for _, up in { -1, 1 } do
			out:Add(
				Shape.slab(Shape.Outline.star(6, thick * 1.5, thick, 0), thick * 1.5, { colour = 0xFFD76A }),
				side * (w + thick) / 2,
				up * (h + thick) / 2,
				0
			)
		end
	end
	return out
end

return {
	-- 44 across, its top at 0, pale: colour comes from the season.
	["painted/isle"] = {
		landmark = true,
		make = function(make)
			return Brush.paint(make, isle(make.Shape, 14, 3), {
				unit = 32,
				strokes = 44,
				size = 0.34,
				drips = 4,
				tones = PALE,
				mix = 0.5,
				accents = { 0xFFE9A8, 0xBFD0F5 },
			})
		end,
	},
	["painted/isle_sketch"] = {
		landmark = true,
		make = function(make)
			return Brush.sketch(make, isle(make.Shape, 9, 1), { unit = 32, hatch = 14 })
		end,
	},
	["painted/tree"] = function(make)
		local wood, crown = tree(make.Shape, 4)
		wood:Add(crown)
		return Brush.paint(make, wood, {
			unit = 20,
			strokes = 52,
			size = 0.3,
			drips = 3,
			tones = PALE,
			mix = 0.5,
			accents = { 0xFFE9A8, 0xFFC9C9 },
			where = function(_, y)
				return y > 15
			end,
		})
	end,
	["painted/tree_sketch"] = function(make)
		local wood, crown = tree(make.Shape, 3)
		wood:Add(crown)
		return Brush.sketch(make, wood, { unit = 20, hatch = 10, line = 0.016 })
	end,

	-- Spring: a round bridge over lilies.
	["painted/bridge"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.6 }, { 12, 0.6 }, { 13, 0 }, { 0, -0.6 } },
			{ sides = 16, colour = 0x5FA8D8 }
		)
			:Scale(1, 1, 0.62)
		local green = 0x3E9F7F
		for _, z in { -2.6, 2.6 } do
			for _, up in { 0, 4 } do
				local points = {}
				for i = 0, 5 do
					local t = i / 5 * 2 - 1
					points[i + 1] = { t * 14, 5.4 * (1 - t * t) + 1 + up, z }
				end
				out:Add(Shape.tube(points, if up == 0 then 0.9 else 0.6, { sides = 4, colour = green }))
			end
			for i = 1, 5 do
				local t = i / 3 - 1
				local y = 5.4 * (1 - t * t) + 1
				out:Add(Shape.box(Vector3.new(0.9, 4.2, 0.9), { colour = green }), t * 14, y + 2, z)
			end
		end
		out:Add(Shape.sheet(27, 5, {
			cells = { 5, 1 },
			thick = 0.5,
			colour = 0x6FBF9A,
			height = function(u)
				local t = u * 2 - 1
				return 5.4 * (1 - t * t) + 1.2
			end,
		}))
		for i = 0, 5 do
			local a = i * 1.05 + 0.3
			local x, z = math.cos(a) * 9, math.sin(a) * 5.4
			out:Add(
				Shape.lathe({ { 0, 0.4 }, { 1.7, 0.3 }, { 0, 0 } }, { sides = 5, colour = 0x7FC86A }),
				x,
				0.7,
				z
			)
			if i % 2 == 0 then
				out:Add(Shape.ball(1.6, 1):Paint(0xFF9CC0), x, 1.6, z)
			end
		end
		return Brush.paint(
			make,
			out,
			{ unit = 16, strokes = 18, size = 0.26, accents = { 0xFFF3C8, 0xB388E0 } }
		)
	end,
	-- Summer: five sunflowers, their heads turn to whoever flies by. 26 high.
	["painted/sunflowers"] = function(make)
		local Shape = make.Shape
		local out, face = Shape.new(), Shape.new()
		local moods = { "laugh", "smile", "o" }
		for i, row in { { 0, 22, 5, 5.4 }, { -9, 15, 7, 4.4 }, { 9.4, 16.5, 5, 4.6 } } do
			local x, y, z, r = row[1], row[2], row[3], row[4]
			out:Add(Shape.tube({ { x * 0.4, -1, 0 }, { x * 0.8, y * 0.5, -1 }, { x, y, z - 2 } }, 0.75, {
				sides = 5,
				smooth = 2,
				colour = 0x3E8F4A,
			}))
			for _, side in { -1, 1 } do
				out:Add(
					Shape.slab(Shape.Outline.leaf(6, 3, 5), 0.5, { colour = 0x5FB04E }):Turn(60, side * 60, 0),
					x * 0.75 + side * 1.6,
					y * 0.42,
					0
				)
			end
			local head = Shape.new()
			for k = 0, 8 do
				local a = k / 9 * 360
				head:Add(
					Shape.slab(
						Shape.Outline.leaf(r * 0.95, r * 0.7, 4),
						0.4,
						{ colour = if k % 2 == 0 then 0xFFDC4A else 0xFFB52E }
					):Turn(0, 0, a - 90),
					math.cos(math.rad(a)) * r * 0.92,
					math.sin(math.rad(a)) * r * 0.92,
					0.2 * (k % 2)
				)
			end
			local middle = Shape.ball(Vector3.new(r * 1.45, r * 1.45, r * 0.8), 2):Paint(0xA85E2E)
			local print = Brush.face(Shape, middle, {
				y = r * 0.16,
				apart = r * 0.27,
				size = r * 0.32,
				mood = "wide",
				mouth = moods[i],
				low = r * 0.36,
				lash = false,
				cheek = 0xE4704E,
			})
			local tilt = -6 + 8 * i
			out:Add(head:Turn(tilt, 0, 0), x, y, z - 0.6)
			out:Add(middle:Turn(tilt, 0, 0), x, y, z)
			face:Add(print:Turn(tilt, 0, 0), x, y, z)
		end
		out:Shade({ top = 0.1, bottom = 0.1, hollow = 0.4, contact = 0.35, fall = 0.05, under = 0.4 })
		Brush.lit(out)
		out:Add(face)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- Autumn: a haystack that would like to go on sleeping. 20 high.
	["painted/haystack"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 21 }, { 3.4, 17.6 }, { 10, 9.6 }, { 9, 8.4 }, { 9.6, 0 }, { 0, 0 } },
			{ sides = 12, smooth = 1, colour = 0xF0B04A }
		)
		local face = Brush.face(Shape, body, {
			y = 5.2,
			apart = 2.9,
			size = 2.7,
			mood = "shut",
			mouth = "o",
			low = 2.8,
			lift = 0.8,
			cheek = 0xE4704E,
		})
		return Brush.paint(make, body, {
			unit = 16,
			strokes = 60,
			size = 0.3,
			tones = { 0x9A4E5A, 0xD98A2E, 0xF6BE4E, 0xFFE9A0 },
			accents = { 0x7A5BA8, 0xF7A07A },
			keep = { { 0, 3.6, 9.6, 5.6 } },
			flow = function(x, _, z)
				return x * 0.05, -1, z * 0.05
			end,
		}, face)
	end,
	-- Winter: a hut under far too much snow, light in its window. 24 high.
	["painted/hut"] = function(make)
		local Shape = make.Shape
		local out = Shape.box(Vector3.new(16, 11, 13), { colour = 0x8A5A6B, cells = 2 }):Move(0, 5.5, 0)
		out:Add(Shape.lathe({ { 0, 24 }, { 3, 20.6 }, { 9, 15.4 }, { 13.6, 11 }, { 12.6, 9 }, { 0, 11 } }, {
			sides = 12,
			smooth = 2,
			colour = 0xF4F8FF,
		}))
		out:Add(Shape.box(Vector3.new(3, 9, 3), { colour = 0x8A5A6B }), 6.4, 18.6, -1)
		out:Add(
			Shape.box(Vector3.new(4.4, 2, 4.4), { round = 0.8, steps = 1, colour = 0xF4F8FF }),
			6.4,
			23.6,
			-1
		)
		local smoke = Shape.puff(
			{ { 6.4, 28, -1, 2.2 }, { 8.6, 31.4, -1, 2.8 }, { 12, 34, -1, 3.4 } },
			{ detail = 3, blend = 0.4, colour = 0xDDE6F8 }
		)
		out:Add(smoke)
		local light = Shape.new()
		light:Add(Shape.box(Vector3.new(4.4, 4.4, 0.6), { colour = 0xFFC95A }), -3.4, 6, 6.6)
		light:Add(Shape.box(Vector3.new(0.6, 4, 4), { colour = 0xFFC95A }), 8.1, 6, 0)
		out:Add(
			Shape.box(Vector3.new(4, 7.4, 0.8), { round = 0.6, steps = 1, colour = 0x3E6FB0 }),
			3.4,
			3.8,
			6.6
		)
		local pieces = Brush.paint(make, out, {
			unit = 18,
			seed = 3,
			strokes = 36,
			size = 0.27,
			accents = { 0xBFD8F5, 0xF7B7C8 },
			where = function(x, y, z)
				return y > 11 or z < 6 and x < 7.9
			end,
		})
		table.insert(pieces, make.Craft.piece(light, "Neon", { light = true }))
		return pieces
	end,

	-- A dark flame of a tree, as they grow in the south of the picture. 40 high.
	["painted/cypress"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({ { 0, 41 }, { 1.6, 34 }, { 4.6, 22 }, { 6.4, 10 }, { 4.4, 2 }, { 0, 0 } }, {
			sides = 12,
			smooth = 2,
			colour = 0x2E7F5E,
			wave = function(a, t)
				return 1 + 0.2 * math.sin(a * 3 + t * 7)
			end,
			shift = function(t)
				return 1.4 * math.sin(t * 6), 0
			end,
		})
		return Brush.paint(make, body, {
			unit = 22,
			strokes = 48,
			size = 0.42,
			tones = { 0x173E4E, 0x1F6B5A, 0x3E9F5E, 0xA8CF5A },
			accents = { 0x2E4FA5 },
			flow = function(x, y, z)
				return -z * 0.05 + 0.3 * math.sin(y * 0.3), 1, x * 0.05
			end,
		})
	end,

	-- Somebody had their portrait painted. The eyes follow one, naturally. 30 by 38, faces +z.
	["painted/portrait_cat"] = function(make)
		local Shape = make.Shape
		local out, late = Shape.new(), frame(Shape, 24, 31, 4)
		late:Add(Shape.box(Vector3.new(26, 33, 1.6), { colour = 0x6B8F6B, cells = 3 }), 0, 0, -0.6)
		late:Paint(function(_, y, _, _, _, nz, colour)
			if colour ~= 0x6B8F6B or nz < 0.5 then
				return colour
			end
			return if y > 2 then 0xC9DBA0 else 0x7FB0A8
		end)
		-- A lady with folded paws and a small smile.
		out:Add(
			Shape.lathe(
				{ { 0, 0 }, { 5, -2 }, { 9.6, -10 }, { 10, -15.5 }, { 0, -15.5 } },
				{ sides = 12, smooth = 1, colour = 0x5A2E4E }
			):Scale(1, 1, 0.35),
			0,
			0,
			0
		)
		local head = Shape.ball(Vector3.new(14, 12.6, 6), 3):Paint(0xF2C08A)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.lathe({ { 0, 4.4 }, { 2.3, 0 }, { 0, -1 } }, { sides = 5, colour = 0xF2C08A })
					:Scale(1, 1, 0.6)
					:Turn(0, 0, -side * 18),
				side * 4.4,
				5.6,
				0
			)
			out:Add(
				Shape.lathe(
					{ { 0, -5 }, { 2.4, -4 }, { 2.8, 6 }, { 0, 8 } },
					{ sides = 6, colour = 0x3A2030 }
				)
					:Scale(1, 1, 0.5),
				side * 7,
				3,
				0
			)
		end
		local face = Brush.face(
			Shape,
			head,
			{ y = 0.8, apart = 3, size = 2.5, mood = "wide", mouth = "cat", low = 2.8, cheek = 0xE8907A }
		)
		out:Add(head, 0, 5.4, 1.4)
		for _, side in { -1, 1 } do
			out:Add(
				Shape.ball(Vector3.new(7, 3, 3), 2):Paint(0xF2C08A):Turn(0, 0, side * 14),
				side * 2.4,
				-9.6,
				3.4
			)
		end
		local pieces = Brush.paint(make, out, {
			unit = 18,
			seed = 4,
			strokes = 16,
			size = 0.3,
			accents = { 0xF6E3A0 },
			keep = { { 0, 5.4, 4, 9 }, { 0, -9.6, 4, 6 } },
		}, face:Move(0, 5.4, 1.4), late)
		return pieces
	end,
	-- And this one is painted with everything on the wrong side. It is very proud.
	["painted/portrait_dog"] = function(make)
		local Shape = make.Shape
		local out, late = Shape.new(), frame(Shape, 24, 31, 4)
		late:Add(Shape.box(Vector3.new(26, 33, 1.6), { colour = 0xF2D06B, cells = 3 }), 0, 0, -0.6)
		local function flat(list, colour, z)
			out:Add(Shape.slab(list, 1.2, { colour = colour }), 0, 0, z)
		end
		flat({ { -9, -9 }, { 2, -13 }, { 3, 11 }, { -7, 10 } }, 0x3E86D8, 1)
		flat({ { 2, -13 }, { 10, -6 }, { 8.4, 9 }, { 3, 11 } }, 0xE4572E, 1.2)
		flat({ { -7, 10 }, { -12, 13 }, { -12, 0 }, { -8, 0 } }, 0x1F3E8A, 1.6)
		flat({ { 8.4, 9 }, { 12, 14 }, { 12, 2 }, { 9.2, 1 } }, 0x5FB873, 1.6)
		flat({ { 0, 3 }, { 8, -5 }, { 0, -6 } }, 0xFFF3D6, 2.2)
		local face = Shape.new()
		face:Add(Brush.eye(Shape, 3.4, -1, { mood = "wide" }), -3.6, 4.6, 2.2)
		face:Add(Brush.eye(Shape, 2.6, 1, { mood = "wide" }):Turn(0, 0, 40), 5, 6.4, 2.6)
		face:Add(Brush.disc(Shape, 3, 2.4, Brush.INK, 8), 7.4, -4.4, 3.2)
		face:Add(Brush.mouth(Shape, 7, 4), -1.6, -7, 2.4)
		return Brush.paint(
			make,
			out,
			{ unit = 18, strokes = 14, size = 0.28, accents = { 0xFFF3D6 }, keep = { { 0, 0, 2, 13 } } },
			face,
			late
		)
	end,

	-- A clock that has been hanging here for so long that it went soft. Asleep. 22 across.
	["painted/clock"] = function(make)
		local Shape = make.Shape
		local branch = Shape.tube(
			{ { -15, 1, -3 }, { -5, 2.4, -1 }, { 6, 1.4, 0 }, { 15, 4, -2 } },
			function(t)
				return 1.6 - 0.8 * t
			end,
			{ sides = 6, smooth = 2, colour = 0x8A6A52 }
		)
		-- Its upper half lies on the branch, the rest runs down in front.
		local function soft(r, thick, lift)
			local disc = Shape.lathe(
				{ { 0, thick }, { r * 0.5, thick }, { r, thick * 0.8 }, { r, 0 }, { 0, 0 } },
				{ sides = 16, colour = 0xFFFFFF, soft = 40 }
			)
			disc:Fine(5.6)
			return disc:Warp(function(x, y, z)
				local s = z + 5
				local h = 2.6 + y + lift
				if s < 0 then
					return x, h, s
				end
				local a = math.min(s / 4, math.pi / 2)
				local rest = math.max(0, s - 4 * math.pi / 2)
				local drop = rest * (1 + 0.24 * math.sin(x * 0.5))
				return x, math.cos(a) * (h + 1.4) - 1.4 - drop, math.sin(a) * (h + 1.4)
			end)
		end
		branch:Add(soft(10.6, 1, 0):Paint(0xF2BE4A))
		branch:Add(soft(9, 1, 0.5):Paint(0xBFE3F5))
		local face = Brush.face(
			Shape,
			branch,
			{ y = -3.4, apart = 3, size = 2.6, mood = "shut", mouth = "o", low = 3.2, lift = 0.3 }
		)
		return Brush.paint(make, branch, {
			unit = 16,
			strokes = 14,
			size = 0.24,
			drips = 3,
			accents = { 0xFFF3C8 },
			keep = { { 0, -4, 4, 7 } },
		}, face)
	end,

	-- The great wave, with a boat of brave ducks. 50 across.
	["painted/wave"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.lathe(
				{ { 0, 2 }, { 20, 1 }, { 23, -3 }, { 12, -11 }, { 3, -17 }, { 0, -18 } },
				{ sides = 18, smooth = 1, colour = 0x2E5FA8 }
			)
			-- It rises on the left and bends over.
			local crest = Shape.tube(
				{ { -14, -4, 0 }, { -19, 9, 0 }, { -14, 22, 0 }, { -2, 27, 0 }, { 6, 21, 0 }, { 5, 16, 0 } },
				function(t)
					return 9 * (1 - t) ^ 0.8 + 1.2
				end,
				{ sides = 8, smooth = 1, flat = 1.5, up = Vector3.zAxis, colour = 0x2E5FA8 }
			)
			crest:Paint(function(_, _, z, _, ny, _, colour)
				return if math.sin(z * 0.9) > 0.35 then 0x8FC4EA elseif ny < -0.2 then 0x1F3E8A else colour
			end)
			out:Add(crest)
			for i = 0, 12 do
				local a = i * 0.62
				local on = { -13 + i * 1.7, 24.5 - 0.17 * (i - 7) ^ 2, math.sin(i * 2.3) * 6 }
				out:Add(Shape.ball(3 + 1.4 * (i % 3), 1):Paint(0xFFFFFF), on[1], on[2], on[3])
				if i < 9 then
					out:Add(Shape.ball(3, 1):Paint(0xF2F8FF), 21 * math.cos(a), 1.6, 21 * math.sin(a))
				end
			end
			local boat = Shape.lathe(
				{ { 0, 3 }, { 6, 3 }, { 5, 0 }, { 0, -1 } },
				{ sides = 10, colour = 0xC98A4E }
			)
				:Scale(1.4, 1, 0.7)
			local face = Shape.new()
			for i = -1, 1 do
				local duck = Shape.ball(Vector3.new(4, 5, 4), 2):Paint(0xFFD24A)
				duck:Add(Shape.ball(Vector3.new(2, 1, 2), 1):Paint(0xF08A2E), 0, 0.2, 2)
				local print = Brush.face(
					Shape,
					duck,
					{ y = 1.2, apart = 0.9, size = 0.95, mood = "wide", lash = false, mouth = "o", low = 9 }
				)
				boat:Add(duck, i * 4.4, 5.4 + (i % 2), 0)
				face:Add(print, i * 4.4, 5.4 + (i % 2), 0)
			end
			boat:Turn(0, 0, 14)
			face:Turn(0, 0, 14)
			face:Add(boat)
			return Brush.paint(make, out, {
				unit = 32,
				strokes = 44,
				size = 0.34,
				drips = 4,
				tones = { 0x1F3E8A, 0x2E5FA8, 0x5F9FD8, 0xBFE3F5 },
				mix = 0.6,
				accents = { 0xF2F8FF, 0x3E8FA8 },
				keep = { { 8, 7, 11, 11 } },
			}, face:Move(8, 3, 9))
		end,
	},

	-- A cloud of six strokes, pale; it takes the colour it is given. 40 across.
	["painted/cloud"] = function(make)
		local Shape = make.Shape
		local out = Shape.puff({
			{ 0, 0.4, 0, 8 },
			{ 11, -1, 1, 6.4 },
			{ -11, -0.6, 1, 6.6 },
			{ 19, -2.4, 0, 3.8 },
			{ -4, 6, 0, 6 },
		}, { detail = 5, blend = 0.3, colour = 0xFFFFFF })
		return Brush.paint(make, out, {
			unit = 24,
			strokes = 44,
			size = 0.36,
			tones = { 0x8FA8D8, 0xC9D6F0, 0xF6F2EC, 0xFFFFFF },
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
			Shape.slab(Shape.Outline.leaf(7, 4.4, 12), 0.3, { puff = 0.5, rings = 2, colour = 0xFFFFFF })
		leaf:Paint(0xD8CFE0, function(x)
			return x > 0.1
		end)
		leaf:Add(
			Shape.tube(
				{ { 0, -4.6, 0 }, { 0, 0, 0.3 }, { 0, 3, 0.2 } },
				0.16,
				{ sides = 4, colour = 0xB59A9A }
			)
		)
		leaf:Warp(function(x, y, z)
			return x, y, z + 0.09 * x * x + 0.05 * y * y
		end)
		return { make.Craft.piece(leaf, "SmoothPlastic") }
	end,
}
