-- Umble, the one underneath: sea green fur, a cream belly, golden freckles, and a meadow on his back that hangs down over his sides like a
-- blanket. All homes have the same one; his patches and what stands on him make him one's own. Pieces are moved by client/Giant.
-- The frame is that of the ranch: its ground is y = 0, his head is where the gate is (+z). 1 = 1 stud.
local Replicated = game:GetService("ReplicatedStorage")
local Skin = require(Replicated.Systems.Hills.Skin)
local Walk = require(script.Parent.Walk)

type Any = any

local FUR, SHADE, CREAM, GOLD, ROSE = 0x35B8A6, 0x2A9C93, 0xFFF0CF, 0xFFD45A, 0xFF8FA6
local GRASS, FRESH, DEEP, EARTH, BARK = 0x63C945, 0x8FE055, 0x45AE40, 0x9A5F38, 0x8A5A3C
local WHITE, CORAL, INK = 0xFFFFFF, 0xFF6F61, 0x1B1B2F

local soft, toon = Skin.soft, Skin.toon

-- How far his skin is from the middle, in this direction.
local function edge(a: number): (number, number)
	local c, s = math.cos(a), math.sin(a)
	return c * Walk.SIDE, s * (if s > 0 then Walk.FRONT else Walk.BEHIND)
end

local function daisy(Shape: Any, size: number, petal: number): Any
	local one = Shape.lathe({ { 0, size * 0.1 }, { size * 0.5, size * 0.04 }, { 0, -size * 0.06 } }, {
		sides = 15,
		colour = petal,
		wave = function(a)
			return 0.8 + 0.2 * math.cos(a * 5)
		end,
	})
	one:Add(Shape.ball(Vector3.new(size * 0.36, size * 0.26, size * 0.36), 1):Paint(GOLD), 0, size * 0.08, 0)
	return one
end

local function blade(Shape: Any, tall: number, wide: number, colour: number): Any
	return Shape.lathe(
		{ { 0, tall, true }, { wide * 0.6, tall * 0.45 }, { wide, -tall * 0.08 }, { 0, -tall * 0.2 } },
		{ sides = 5, smooth = 1, colour = colour }
	)
end

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 9, 17, 23 },
		{ -13, 2, 21, 16 },
		{ 13, 2, 21, 16 },
		{ 0, -4, 31, 13 },
	}, { detail = 6, blend = 0.5, colour = FUR })
end

local function eyes(lid: number, look: { number }?)
	return function(make: Any)
		return Skin.eyes(make, skull(make.Shape), {
			y = 13,
			size = 15,
			apart = 0.95,
			iris = 0xE2832B,
			pupil = 0.66,
			ring = 0.42,
			skin = FUR,
			lid = lid,
			look = look,
		})
	end
end

-- A leaf of an ear, hanging. The root at the origin, out to `side`.
local function ear(side: number)
	return function(make: Any)
		local Shape = make.Shape
		local one = Shape.tube(
			{ { -3 * side, 1, 0 }, { 7 * side, 3, -1 }, { 15 * side, -3, -2 }, { 19 * side, -14, -1 } },
			function(t)
				return 1.6 + 6 * math.sin(math.clamp(0.12 + t * 0.9, 0, 1) * math.pi) ^ 0.8
			end,
			{ sides = 10, smooth = 3, flat = 0.34, colour = FUR }
		)
		one:Split(function(_, _, _, _, _, nz)
			return nz - 0.72
		end, ROSE)
		return toon(make, one, 20, 0.42)
	end
end

-- A piece of tail along -z, thinner and thinner.
local function tail(Shape: Any, long: number, thick: number, thin: number): Any
	local one = Shape.tube({ { 0, 0, 5 }, { 0, 0, -long * 0.5 }, { 0, 0, -long } }, function(t)
		return thick + (thin - thick) * t
	end, { sides = 14, smooth = 3, colour = FUR, cap = "round" })
	one:Split(function(x, y, z)
		return y - thick * 0.25 + 2 * soft(x, z, 9, 3)
	end, GRASS)
	one:Split(function(_, y)
		return -thick * 0.42 - y
	end, CREAM)
	return one
end

return {
	["toon/umble_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, 0 },
				{ 28, 0, true },
				{ 54, 0, true },
				{ 58, -3 },
				{ 60.5, -11 },
				{ 57, -21 },
				{ 45, -29 },
				{ 26, -33 },
				{ 0, -34 },
			}, { sides = 36, smooth = 2, colour = FUR })
			body:Warp(function(x, y, z)
				return x, y, z * (if z > 0 then Walk.FRONT else Walk.BEHIND) / Walk.SIDE
			end)
			body:Split(function(x, y, z)
				return -21.5 + 2.5 * soft(x, z, 20, 4) - y
			end, CREAM)
			for i = 0, 15 do -- freckles
				local a = (i + 0.4 * math.sin(i * 5)) / 16 * 2 * math.pi
				local ex, ez = edge(a)
				local r, h = 2.2 + 1.5 * math.abs(math.sin(i * 2.3)), -15.5 - 3 * math.sin(i * 3.1)
				body:Split(function(x, y, z)
					return r - math.sqrt((x - ex) ^ 2 + (y - h) ^ 2 + (z - ez) ^ 2) + 3
				end, GOLD)
			end
			-- The meadow lies on him, scalloped at its hem.
			body:Split(function(x, y, z)
				return y + 7 + 3.4 * Skin.scallop(x, z, 13) + 1.5 * soft(x, z, 17, 9)
			end, GRASS)
			body:Split(function(x, y, z)
				return math.min(soft(x, z, 30, 6) - 0.34, y + 2)
			end, FRESH)
			return toon(make, body, 110, 0.6)
		end,
	},

	-- What hangs over his sides: tongues of turf, vines with flowers, shelf mushrooms.
	["toon/umble_moss"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local moss, flowers = Shape.new(), Shape.new()
			for i = 0, 29 do
				local a = i / 30 * 2 * math.pi
				local x, z = edge(a)
				local out = 1.04
				local long = 11 + (i * 7 % 5) * 2.6
				if math.abs(a - math.pi / 2) < 0.24 or math.abs(a - math.pi * 1.5) < 0.2 then
					continue -- neck and tail
				end
				local tongue = Shape.ball(Vector3.new(12, long, 4), 1)
					:Paint(if i % 2 == 0 then GRASS else DEEP)
				tongue:Split(function(_, y)
					return -long * 0.3 - y
				end, EARTH)
				moss:Add(tongue:Turn(0, 90 - math.deg(a), 0), x * out, -5 - long * 0.3, z * out)
				if i % 5 == 1 then
					local c, s = math.cos(a), math.sin(a)
					local vine = {}
					for k = 0, 4 do
						local sway = 1.6 * math.sin(k * 1.7 + i)
						vine[k + 1] = {
							x * 1.07 - s * sway,
							-6 - k * 6.4,
							z * 1.07 + c * sway,
						}
					end
					moss:Add(Shape.tube(vine, function(t)
						return 0.9 - 0.5 * t
					end, { sides = 3, smooth = 1, colour = DEEP }))
					for k = 3, 4 do
						flowers:Add(
							daisy(Shape, 6.4 - k * 0.5, ({ WHITE, 0xFFB3D1, 0xFFE27A })[(i + k) % 3 + 1]):Turn(
								80,
								90 - math.deg(a),
								0
							),
							vine[k][1] + c * 1.2,
							vine[k][2],
							vine[k][3] + s * 1.2
						)
					end
				elseif i % 5 == 3 then
					for k = 0, 2 do
						local size = 9 - k * 2.4
						local cap = Shape.lathe({
							{ 0, size * 0.34 },
							{ size * 0.62, size * 0.2 },
							{ size * 0.74, -size * 0.06 },
							{ size * 0.3, -size * 0.12 },
							{ 0, -size * 0.12 },
						}, { sides = 7, colour = CORAL })
						cap:Split(function(_, y)
							return -size * 0.03 - y
						end, CREAM)
						for p = 0, 2 do
							local b = p * 1.9 + k
							flowers:Add(
								Shape.ball(Vector3.new(size * 0.24, size * 0.1, size * 0.24), 1):Paint(WHITE),
								x * 1.03 + math.cos(b) * size * 0.36,
								-10 - k * 5.4 + size * 0.26,
								z * 1.03 + math.sin(b) * size * 0.36
							)
						end
						moss:Add(cap, x * 1.03, -10 - k * 5.4, z * 1.03)
					end
				end
			end
			return toon(make, moss, 60, 0.45, flowers)
		end,
	},

	-- From his chest up and forward. The end where the head sits: (0, 17, 35).
	["toon/umble_neck"] = function(make: Any)
		local Shape = make.Shape
		local neck = Shape.tube({ { 0, -5, -14 }, { 0, -1, 4 }, { 0, 7, 20 }, { 0, 17, 35 } }, function(t)
			return 18 - 5.5 * t
		end, { sides = 18, smooth = 3, colour = FUR })
		neck:Split(function(x, _, z, _, ny)
			return ny - 0.42 + 0.5 * soft(x, z, 10, 2)
		end, GRASS)
		neck:Split(function(x, y, z, _, ny)
			return -ny - 0.5 + 0.1 * soft(x, y + z, 8, 7)
		end, CREAM)
		return toon(make, neck, 44, 0.5)
	end,

	-- The neck ends at the origin. A small tree grows on his crown, and nobody has told him.
	["toon/umble_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			head:Split(function(x, y, z)
				return math.min(5.5 - 3 * math.exp(-(x / 7) ^ 2) - y, z - 8)
			end, CREAM)
			head:Split(function(x, y, z)
				return y - 24 + 0.16 * (z - 12) + 3 * soft(x, z, 9, 5)
			end, GRASS)
			local marks = Skin.marks(Shape, plain, {
				mouth = { y = -6, wide = 15, drop = 3.6, thick = 0.75, smile = true },
				blush = { x = 21, y = 1, size = 6, colour = ROSE },
			})
			for _, side in { -1, 1 } do
				local x = side * 4.6
				marks:Add(
					Shape.ball(Vector3.new(2.6, 1.7, 1.2), 1):Paint(INK):Turn(0, 0, side * 24),
					x,
					1.8,
					(plain:Front(x, 1.8) or 40) + 0.1
				)
				for k = 0, 2 do
					local fx, fy = side * (15 + k * 3.4), 7.6 - (k % 2) * 3.2
					local z = plain:Front(fx, fy)
					if z then
						marks:Add(Shape.ball(Vector3.new(2.2, 2.2, 0.8), 1):Paint(GOLD), fx, fy, z)
					end
				end
			end
			-- the tree
			head:Add(Shape.tube({ { 1, 29, 10 }, { 2.4, 37, 10 }, { 0.6, 44, 9 } }, function(t)
				return 2 - 0.9 * t
			end, { sides = 7, smooth = 2, colour = BARK }))
			head:Add(Shape.puff({
				{ 0, 49, 9, 7.5 },
				{ -6, 46, 10, 5.4 },
				{ 6.6, 47, 8, 5.8 },
				{ 1, 54, 8, 5 },
			}, { detail = 3, blend = 0.3, colour = 0xFFB7D5 }))
			for i, at in { { -9, 28, 14, 18 }, { 9, 28, 13, -20 }, { -4, 31, 18, 8 }, { 13, 25, 8, -34 } } do
				head:Add(
					blade(Shape, 8 + i % 2 * 3, 2, if i % 2 == 0 then FRESH else GRASS):Turn(0, 0, at[4]),
					at[1],
					at[2],
					at[3]
				)
			end
			head:Add(daisy(Shape, 8, WHITE):Turn(38, -20, 14), -13, 26.5, 21)
			return toon(make, head, 46, 0.5, marks)
		end,
	},
	["toon/umble_eyes"] = eyes(0.34),
	["toon/umble_eyes_shut"] = eyes(1),
	["toon/umble_eyes_wide"] = eyes(0.04),

	["toon/umble_ear_l"] = ear(1),
	["toon/umble_ear_r"] = ear(-1),

	-- The hip at the origin, 44 down to the ankle.
	["toon/umble_leg"] = function(make: Any)
		local Shape = make.Shape
		local leg = Shape.lathe({
			{ 0, 8 },
			{ 13, 4 },
			{ 16.5, -8 },
			{ 14, -24 },
			{ 13.4, -36 },
			{ 15, -42 },
			{ 0, -43 },
		}, { sides = 18, smooth = 2, colour = FUR })
		leg:Split(function(x, y, z)
			return y + 15 + 4 * Skin.scallop(x, z, 3.5)
		end, GRASS)
		for ring = 0, 1 do
			leg:Split(function(x, y, z)
				return 1.1 - math.abs(y + 28 + ring * 6 + 0.8 * math.sin(math.atan2(z, x) * 6))
			end, SHADE)
		end
		return toon(make, leg, 34, 0.5)
	end,
	-- Its sole at the origin, front +z.
	["toon/umble_foot"] = function(make: Any)
		local Shape = make.Shape
		local foot = Shape.ball(Vector3.new(37, 22, 40), 3, 2.4):Paint(FUR):Move(0, 9, 2)
		foot:Split(function(x, y, z)
			return 3.4 + 1.6 * math.sin(math.atan2(z, x) * 9) - y
		end, CREAM)
		for i = -1, 1 do
			foot:Add(Shape.ball(Vector3.new(12.5, 12, 14), 2):Paint(FUR), i * 11.5, 6, 20 - math.abs(i) * 3.5)
			foot:Add(Shape.ball(Vector3.new(8, 6.4, 5), 2):Paint(ROSE), i * 11.8, 7.6, 26 - math.abs(i) * 3.6)
		end
		foot:Add(daisy(Shape, 7, WHITE):Turn(8, 0, -14), 9, 19.6, -5)
		return toon(make, foot, 36, 0.5)
	end,

	["toon/umble_tail_1"] = function(make: Any)
		return toon(make, tail(make.Shape, 36, 15, 11), 34, 0.5)
	end,
	["toon/umble_tail_2"] = function(make: Any)
		return toon(make, tail(make.Shape, 34, 11, 7.4), 30, 0.5)
	end,
	["toon/umble_tail_3"] = function(make: Any)
		local Shape = make.Shape
		local one = tail(Shape, 30, 7.4, 4)
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi
			one:Add(
				blade(Shape, 17, 4, if i % 2 == 0 then GRASS else FRESH):Turn(
					-90 + 24 * math.sin(a),
					24 * math.cos(a),
					0
				),
				math.cos(a) * 2.4,
				math.sin(a) * 2.4,
				-29
			)
		end
		one:Add(daisy(Shape, 13, 0xFFB3D1):Turn(-90, 0, 0), 0, 0, -46)
		return toon(make, one, 26, 0.45)
	end,

	-- One for each land he has slept in, tinted: sewn on with big stitches. Front +z, 13 wide.
	["toon/umble_patch"] = function(make: Any)
		local Shape = make.Shape
		local patch = Shape.box(Vector3.new(13, 13, 1.6), { round = 0.6, steps = 1, cells = 2, bulge = 0.5 })
			:Paint(WHITE)
		local thread = Shape.new()
		for side = 0, 3 do
			for k = -2, 2 do
				local stitch = Shape.box(Vector3.new(0.7, 3, 0.7)):Paint(0xFFF6E0)
				stitch:Move(k * 2.5, 6.1, 1)
				thread:Add(stitch:Turn(0, 0, side * 90))
			end
		end
		return toon(make, patch, 13, 0.32, thread)
	end,
	-- What one hops on so that he knows where to go: a cushion, tinted. The ground at the origin, 9 wide.
	["toon/umble_pad"] = function(make: Any)
		local Shape = make.Shape
		local pad = Shape.ball(Vector3.new(9, 2.6, 9), 4, 3.4):Paint(WHITE):Move(0, 1, 0)
		pad:Split(function(x, y, z)
			return 0.32 - math.abs(math.max(math.abs(x), math.abs(z)) - 3.3) + math.min(y - 1.2, 0)
		end, 0xFFF6E0)
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				pad:Add(Shape.ball(1.5, 1):Paint(GOLD), x * 4.1, 1.2, z * 4.1)
			end
		end
		return toon(make, pad, 9, 0.22)
	end,
}
