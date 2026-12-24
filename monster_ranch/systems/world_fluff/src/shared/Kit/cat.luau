--[[
	The ground of Fluff Peaks is a cat. She has curled up around the neck of the llamas and sleeps; her tail lies across the way
	and the tip of it on her nose. Drawn half as large as she is (Ceiling.luau puts her out twice as big): a ring of radius 103
	in the plane of the ground, the way goes through at +z, her head is at +x of it. Origin in the middle of the ring.
	Head, lids, paws and tail are things of their own: she opens an eye, she kneads, and the tail moves aside.
]]

local GINGER, STRIPE, MILK, PINK = 0xFFA763, 0xE97B40, 0xFFF1DE, 0xFF8FA6
local R = 103

-- How thick she is, from the rump (0) to the neck (1).
local function girth(t: number): number
	return 25 + 13 * math.exp(-((t - 0.1) / 0.17) ^ 2) + 9 * math.exp(-((t - 0.72) / 0.16) ^ 2)
end

-- A stripe of darker fur that lies on her: thick in the middle, a point at both ends.
local function stripe(Shape: any, points: { any }, wide: number): any
	return Shape.tube(points, function(t)
		return wide * (0.12 + 0.88 * math.sin(math.pi * math.clamp(t, 0.04, 0.96)))
	end, { sides = 6, smooth = 1, cap = "round", colour = STRIPE, soft = 180 })
end

return {
	["fluff/cat"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- From the rump beside the way all around the tower to the neck.
			local points, from, to = {}, math.rad(-50), math.rad(-292)
			for i = 0, 15 do
				local a = from + (to - from) * i / 15
				points[i + 1] = { math.sin(a) * R, 0, math.cos(a) * R }
			end
			local body = Shape.tube(
				points,
				girth,
				{ sides = 16, smooth = 1, cap = "round", colour = GINGER, soft = 180 }
			)
			-- A thigh as large as a hill, and the shoulder.
			for _, at in { { -72, 33, 31, 80 }, { -262, 30, 27, 86 } } do
				local a = math.rad(at[1])
				body:Add(
					Shape.ball(Vector3.new(at[2] * 1.7, 58, at[3] * 2), 3)
						:Paint(GINGER)
						:Soft(180)
						:Turn(0, at[1], 0),
					math.sin(a) * at[4],
					6,
					math.cos(a) * at[4]
				)
			end
			body:Scale(1, 0.66, 1)
			for i = 0, 10 do
				local t = 0.03 + 0.92 * i / 10
				-- Deep in her fur: a stripe is a colour, not a sausage.
				local a, r = from + (to - from) * t, girth(t) - 5
				local reach, arc = 74 - 22 * (i % 2), {}
				for k = -2, 2 do
					local turn = math.rad(reach * k / 2)
					local out = R + r * math.sin(turn)
					local lean = a + 0.05 * math.cos(turn)
					arc[k + 3] = { math.sin(lean) * out, 0.66 * r * math.cos(turn), math.cos(lean) * out }
				end
				body:Add(stripe(Shape, arc, 8.4 - 2 * (i % 2)))
			end
			body:Split(function(_, y)
				return -11 - y
			end, MILK)
			local fur = make.Craft.fluff(body, {
				unit = 80,
				seed = 5,
				tufts = {
					count = 120,
					length = 0.2,
					width = 0.95,
					pale = 0.24,
					-- Along her, from the neck to the tail.
					comb = { 0, -0.25, 0 },
					where = function(_, y)
						return y > -16 and y < 17
					end,
				},
			})
			return fur
		end,
	},

	-- Her head, 78 wide, its face at +z, asleep only as long as two lids lie on it.
	["fluff/cat_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.ball(Vector3.new(78, 60, 56), 5, 2.2):Paint(GINGER):Soft(180)
			head:Warp(function(x, y, z) -- cheeks
				local low = math.clamp((4 - y) / 26, 0, 1)
				return x * (1 + 0.12 * low), y, z
			end)
			-- An M on the forehead that runs over the crown, two stripes on each cheek.
			for i = -1, 1 do
				local x, over = i * 11.5, {}
				for k = 0, 4 do
					local up = math.rad(40 + (i == 0 and 22 or 17) * k)
					local at = x * (0.75 + 0.12 * k)
					local size = math.sqrt(1 - (at / 39) ^ 2) * 1.005
					over[k + 1] = { at, 30 * math.sin(up) * size, 28 * math.cos(up) * size }
				end
				head:Add(stripe(Shape, over, 3.6))
			end
			for _, side in { -1, 1 } do
				for i = 0, 1 do
					local over = {}
					for k = 0, 3 do
						local y = 0 - i * 9 + k * 1.2
						local size = math.sqrt(1 - (y / 30) ^ 2)
						local turn = math.rad(66 + 17 * k)
						over[k + 1] = { side * 40.5 * math.sin(turn) * size, y, 28 * math.cos(turn) * size }
					end
					head:Add(stripe(Shape, over, 2.9))
				end
			end
			for _, side in { -1, 1 } do
				local ear = Shape.lathe(
					{ { 14.5, -4 }, { 14, 4 }, { 9.4, 17 }, { 3.6, 27 }, { 0, 29 } },
					{ sides = 12, smooth = 1, colour = GINGER, soft = 180 }
				):Scale(1, 1, 0.5)
				ear:Add(
					Shape.lathe(
						{ { 9.6, 0 }, { 8.4, 9 }, { 4, 18 }, { 0, 22 } },
						{ sides = 10, smooth = 1, colour = PINK, soft = 180 }
					):Scale(1, 1, 0.36),
					0,
					0,
					5.4
				)
				head:Add(ear:Turn(-8, side * 12, side * -24), side * 25, 21, 0)
			end
			local function free(x: number, y: number, z: number): boolean
				return y < 24 and not (z > 5 and math.abs(x) < 34)
			end
			local pieces = make.Craft.fluff(head, {
				unit = 80,
				seed = 7,
				face = {
					cute = true,
					cell = 0.6,
					y = 3,
					size = 19,
					apart = 0.98,
					mouth = false,
					skin = GINGER,
					iris = 0x5DB86A,
					pupil = 0.7,
					lid = 0,
					look = { 0, 0.05 },
					cheeks = false,
				},
				tufts = {
					count = 64,
					length = 0.17,
					width = 1,
					pale = 0.24,
					comb = { 0, -0.7, -0.6 },
					where = free,
				},
				where = free,
			})
			local out, last = pieces[1].shape, Shape.new()
			-- Two pads of cream, a small nose, a mouth like a w, whiskers.
			for _, side in { -1, 1 } do
				out:Add(
					Shape.ball(Vector3.new(19, 14, 12), 3):Paint(MILK):Soft(180):Minor(),
					side * 8,
					-14,
					27
				)
				last:Add(Shape.tube({
					{ 0, -11, 34 },
					{ side * 1.4, -14.6, 33.4 },
					{ side * 7, -17, 33 },
					{ side * 13, -14, 31 },
				}, 0.85, { sides = 6, smooth = 2, cap = "round", colour = 0x7A3A34, soft = 180 }))
				for k = -1, 1 do
					last:Add(Shape.tube({
						{ side * 15, -13 - k * 2.6, 30 },
						{ side * 32, -11 - k * 5.6, 31 },
						{ side * 47, -14 - k * 9, 27 },
					}, function(t)
						return 0.75 - 0.4 * t
					end, { sides = 5, smooth = 1, cap = "round", colour = 0xFFFFFF, soft = 180 }))
				end
			end
			last:Add(Shape.ball(Vector3.new(8, 5.4, 5), 3):Paint(PINK):Soft(180), 0, -8.6, 33.6)
			out:Add(last:Bare())
			return pieces
		end,
	},
	-- A shut eye that lies over an open one: the lid and its lashes. The middle of the eye is the origin.
	["fluff/cat_lid"] = function(make)
		local Shape = make.Shape
		local lid = Shape.ball(Vector3.new(25, 23, 15), 3):Paint(GINGER):Soft(180)
		local lash = Shape.tube({
			{ -10.6, 0.6, 3.8 },
			{ -5.6, -3.6, 6.6 },
			{ 0, -5, 7.4 },
			{ 5.6, -3.6, 6.6 },
			{ 10.6, 0.6, 3.8 },
		}, 1.15, { sides = 6, smooth = 2, cap = "round", colour = 0x4A2430, soft = 180 })
		lid:Add(lash:Bare())
		return { make.Craft.piece(lid, "Snow", { tile = "fluff", unit = 80 }) }
	end,
	-- A front paw, 40 long, its pads look down (-y), toes to +z: it kneads.
	["fluff/cat_paw"] = function(make)
		local Shape = make.Shape
		local paw = Shape.tube({ { 0, 7, -34 }, { 0, 3, -14 }, { 0, 0, 6 } }, function(t)
			return 12.5 + 2.5 * t
		end, { sides = 12, smooth = 1, cap = "round", colour = GINGER, soft = 180 })
		for i = -1, 1 do
			paw:Add(
				Shape.ball(Vector3.new(12, 14, 15), 3):Paint(MILK):Soft(180),
				i * 9.4,
				-1,
				16 - 3 * math.abs(i)
			)
		end
		paw:Split(function(_, y, z)
			return z + 4 - y * 0.2
		end, MILK)
		local pads = Shape.new()
		pads:Add(Shape.ball(Vector3.new(15, 5, 12), 3):Paint(PINK):Soft(180), 0, -13.4, 3)
		for i = -1, 1 do
			pads:Add(
				Shape.ball(Vector3.new(6.6, 4, 7), 2):Paint(PINK):Soft(180),
				i * 9.2,
				-7.8,
				17 - 3 * math.abs(i)
			)
		end
		local pieces = make.Craft.fluff(paw, {
			unit = 60,
			seed = 3,
			tufts = {
				count = 12,
				length = 0.2,
				width = 1,
				comb = { 0, -0.6, 0.5 },
				where = function(_, y, z)
					return z < -10 and y > -6
				end,
			},
		})
		pieces[1].shape:Add(pads:Bare())
		return pieces
	end,

	-- A cat's tail without an end: one ring of it, 22 long along y, 9 thick; `tail_tip` closes it.
	["fluff/tail"] = function(make)
		local Shape = make.Shape
		local ring = Shape.lathe(
			{ { 0, -15 }, { 6.4, -14 }, { 8.6, -9 }, { 9, 0 }, { 8.6, 9 }, { 6.4, 14 }, { 0, 15 } },
			{ sides = 10, smooth = 1, colour = GINGER, soft = 180 } -- up to nineteen of them in one picture
		)
		ring:Split(function(_, y)
			return 3.6 - math.abs(y)
		end, STRIPE)
		return make.Craft.fluff(ring, {
			unit = 40,
			tufts = { count = 15, length = 0.24, width = 1.05, lean = 3.6, comb = { 0, 1, 0 }, pale = 0.24 },
		})
	end,
	["fluff/tail_tip"] = function(make)
		local Shape = make.Shape
		local tip = Shape.lathe(
			{ { 0, -15 }, { 6.4, -14 }, { 9, -8 }, { 10, 2 }, { 8, 12 }, { 3.6, 20 }, { 0, 22 } },
			{ sides = 12, smooth = 1, colour = MILK, soft = 180 }
		)
		tip:Split(function(_, y)
			return -4 - y
		end, GINGER)
		return make.Craft.fluff(tip, {
			unit = 40,
			tufts = { count = 26, length = 0.27, width = 1, lean = 3, comb = { 0, 1, 0 }, pale = 0.3 },
		})
	end,
}
