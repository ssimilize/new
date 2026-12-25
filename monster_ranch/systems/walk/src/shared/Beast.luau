--!native
--[[
	Beast: the recipes of everything of him behind his ears. Under the meadow there is an animal now: shoulders and haunches that swell out below
	the hem, a belly that hangs, legs with an elbow and a knee. The meadow is a blanket of turf on top of it, and its upper side is still
	exactly the deck (y = 0; Walk.SIDE, FRONT, BEHIND). Frame as in the Kit: +z is the gate and his head.
]]
local Replicated = game:GetService("ReplicatedStorage")
local Skin = require(Replicated.Systems.Hills.Skin)
local Walk = require(script.Parent.Walk)
local Flesh = require(script.Parent.Flesh)
local Head = require(script.Parent.Head)
local Pose = require(script.Parent.Pose) :: any

type Any = any

local FUR, LIGHT, SHADE, CREAM = 0x35B8A6, 0x5CD0BD, 0x2A9C93, 0xFFF0CF
local GOLD, ROSE, WHITE, CORAL = 0xFFD45A, 0xFF8FA6, 0xFFFFFF, 0xFF6F61
local GRASS, FRESH, DEEP, EARTH = 0x63C945, 0x8FE055, 0x45AE40, 0x9A5F38

local soft, toon, blade = Skin.soft, Skin.toon, Head.blade
local cos, sin, abs, max, min, pi = math.cos, math.sin, math.abs, math.max, math.min, math.pi

local function edge(a: number): (number, number)
	local c, s = cos(a), sin(a)
	return c * Walk.SIDE, s * (if s > 0 then Walk.FRONT else Walk.BEHIND)
end

local function daisy(Shape: Any, size: number, petal: number): Any
	local one = Shape.lathe({ { 0, size * 0.1 }, { size * 0.5, size * 0.04 }, { 0, -size * 0.06 } }, {
		sides = 15,
		colour = petal,
		wave = function(a)
			return 0.8 + 0.2 * cos(a * 5)
		end,
	})
	one:Add(Shape.ball(Vector3.new(size * 0.36, size * 0.26, size * 0.36), 1):Paint(GOLD), 0, size * 0.08, 0)
	return one
end

-- The animal itself.
local field
do
	local LUMPS = { { 0, -17, 0, 47, 17, 60, 8 } } -- his barrel
	local function both(x: number, ...: number)
		table.insert(LUMPS, { x, ... })
		table.insert(LUMPS, { -x, ... })
	end
	both(41.5, -24.5, 39, 21.5, 19, 21, 6) -- shoulders
	both(42.5, -24, -36, 23, 20.5, 24.5, 6) -- haunches
	table.insert(LUMPS, { 0, -20, 52, 26, 19, 19, 8 }) -- chest
	table.insert(LUMPS, { 0, -16, -50, 23, 14, 15, 9 }) -- rump
	table.insert(LUMPS, { 0, -30, -3, 37, 14, 45, 12 }) -- the belly hangs
	local flesh = Flesh.field(LUMPS)
	field = function(x: number, y: number, z: number): number
		return max(flesh(x, y, z), y + 3) -- below the turf in any case
	end
end
-- From a place out along a direction until the skin.
local function onto(
	x: number,
	y: number,
	z: number,
	dx: number,
	dy: number,
	dz: number
): (number, number, number)
	for _ = 1, 40 do
		local d = field(x, y, z)
		if abs(d) < 0.03 then
			break
		end
		x, y, z = x - dx * d * 0.9, y - dy * d * 0.9, z - dz * d * 0.9
	end
	return x, y, z
end

-- A place on his flank below the meadow, and the way out of him there.
local function On(side: number, y: number, z: number): (Vector3, Vector3)
	local e = 0.5
	local x
	x, y, z = onto(side * 72, y, z, side, 0, 0)
	return Vector3.new(x, y, z),
		Vector3.new(
			field(x + e, y, z) - field(x - e, y, z),
			field(x, y + e, z) - field(x, y - e, z),
			field(x, y, z + e) - field(x, y, z - e)
		).Unit
end

local function animal(Shape: Any, detail: number): Any
	local whole = Flesh.skin(
		Shape,
		field,
		{ at = { 0, -18, 0 }, wide = Vector3.new(56, 22, 60), detail = detail, colour = FUR }
	)
	return Flesh.only(Shape, whole, function(t) -- not what lies under the turf
		local f, y = whole.f, whole.y
		return min(y[f[t * 3 - 2]], y[f[t * 3 - 1]], y[f[t * 3]]) < -4
	end)
end

-- The hem of the blanket at this angle: how low it hangs. Over the neck and the tail it is lifted.
local function hem(a: number): number
	local front, back = abs((a - pi / 2 + pi) % (2 * pi) - pi), abs((a - pi * 1.5 + pi) % (2 * pi) - pi)
	local tongues = abs(sin(a * 7.5 + 0.7 * sin(a * 3))) ^ 0.75
	local low = 7 + 8 * tongues + 1.6 * sin(a * 5 + 1)
	local free = math.clamp((front - 0.2) / 0.16, 0, 1) * math.clamp((back - 0.16) / 0.14, 0, 1)
	return 6.5 + (low - 6.5) * free
end
local function blanket(Shape: Any, sides: number, smooth: number): Any
	local turf = Shape.lathe({
		{ 0, 0 },
		{ 30, 0, true },
		{ 54, 0, true },
		{ 58, -2.2 },
		{ 60.4, -6 },
		{ 60.6, -10, true },
		{ 57.6, -10.4 },
		{ 50, -9 },
	}, { sides = sides, smooth = smooth, colour = GRASS, open = true })
	turf:Warp(function(x, y, z)
		if y < -2.4 then
			y *= hem(math.atan2(z, x)) / 10
		end
		return x, y, z * (if z > 0 then Walk.FRONT else Walk.BEHIND) / Walk.SIDE
	end)
	return turf
end

local function mushroom(Shape: Any, size: number): (Any, Any)
	local cap = Shape.lathe({
		{ 0, size * 0.36 },
		{ size * 0.5, size * 0.27 },
		{ size * 0.76, -size * 0.02 },
		{ size * 0.66, -size * 0.13 },
		{ 0, -size * 0.1 },
	}, { sides = 8, colour = CORAL })
	cap:Split(function(_, y)
		return -size * 0.05 - y
	end, CREAM)
	local dots = Shape.new()
	for p = 0, 3 do
		local b = p * 1.7
		dots:Add(
			Shape.ball(Vector3.new(size * 0.26, size * 0.1, size * 0.26), 1):Paint(WHITE),
			cos(b) * size * 0.4,
			size * 0.265,
			sin(b) * size * 0.4
		)
	end
	return cap, dots
end

-- A piece of tail along -z, thinner and thinner, with turf along its spine.
local function tail(Shape: Any, long: number, thick: number, thin: number, tufts: number): Any
	local one = Shape.tube({ { 0, 0, 5 }, { 0, 0, -long * 0.5 }, { 0, 0, -long } }, function(t)
		return thick + (thin - thick) * t
	end, { sides = 11, smooth = 2, colour = FUR, cap = "round" })
	one:Split(function(x, y, z)
		return y - thick * 0.36 + 1.6 * cos(z * 0.55) - 0.35 * abs(x) * 0
	end, GRASS)
	one:Split(function(_, y)
		return -thick * 0.42 - y
	end, CREAM)
	for i = 1, tufts do
		local t = (i - 0.6) / tufts
		one:Add(
			blade(Shape, thick * 0.75, thick * 0.17, if i % 2 == 0 then FRESH else GRASS):Turn(
				-48,
				0,
				(i % 3 - 1) * 16
			),
			0,
			(thick + (thin - thick) * t) * 0.9,
			-long * t
		)
	end
	return one
end

-- Fur that hangs in scallops: the lower edge of a limb of his.
local function limb(Shape: Any, profile: Any, sides: number): Any
	return Shape.lathe(profile, { sides = sides, smooth = 1, colour = FUR })
end

local function foot(Shape: Any, detail: number): (Any, Any)
	local one = Shape.ball(Vector3.new(35, 21, 37), detail, 2.35):Paint(FUR):Move(0, 9, 1)
	one:Split(function(x, y, z)
		return 3.6 + 1.7 * sin(math.atan2(z, x) * 9) - y
	end, CREAM)
	for i = -1, 1 do
		one:Add(Shape.ball(Vector3.new(13.4, 13.4, 15), 2):Paint(LIGHT), i * 11.2, 6.2, 18.4 - abs(i) * 3.6)
	end
	local pads = Shape.new()
	for i = -1, 1 do
		pads:Add(
			Shape.ball(Vector3.new(7, 6, 4), 1):Paint(ROSE):Soft(180):Turn(-8, 0, 0),
			i * 11.6,
			7,
			24.6 - abs(i) * 3.7
		)
	end
	return one, pads
end

local kit: { [string]: Any } = {
	["toon/umble_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local body = animal(Shape, 8)
			local ink = animal(Shape, 7)
			body:Split(function(x, y, z) -- cream: his belly, and up over his chest
				local low = if z > 0 then -28 + 0.0055 * z * z else -28
				return low + 1.4 * soft(x, z, 20, 4) - 1.1 * max(0, abs(x) - 19) - y
			end, CREAM)
			local turf = blanket(Shape, 46, 0)
			ink:Add(turf)
			turf:Split(function(x, _, z)
				return if abs(x) < 52 and abs(z) < 54 then soft(x, z, 30, 6) - 0.34 else -1
			end, FRESH)
			turf:Split(function(x, y, z) -- the earth it grows in shows below its edge
				return -y - hem(math.atan2(z, x)) + 1.6
			end, EARTH)
			body:Add(turf)
			local freckles = Shape.new()
			for _, at in
				{ -- golden freckles: a handful on each shoulder and haunch
					{ 52, -17, 5.6 },
					{ 45, -21, 4 },
					{ 50, -25, 3.2 },
					{ 57.5, -22, 3 },
					{ -24, -17.5, 4.4 },
					{ -31, -15.5, 6.2 },
					{ -39, -18.6, 5 },
					{ -33, -23, 3.6 },
					{ -45.5, -23.4, 3.2 },
					{ 8, -18.4, 3.4 },
				}
			do
				for _, side in { -1, 1 } do
					local size = at[3] / 2
					local place, n = On(side, at[2], at[1] + side)
					local spot = Shape.lathe(
						{ { 0, 0.75 }, { size * 0.6, 0.6 }, { size, -0.5 } },
						{ sides = 10, colour = GOLD, open = true }
					)
					freckles:Add(spot:Turn(90, 0, 0):Soft(180), CFrame.lookAt(place, place - n))
				end
			end
			for _, seam in { { 39, 15, -28 }, { -36, 17, -27 } } do -- a seam runs round each shoulder and haunch
				for _, side in { -1, 1 } do
					for k = 0, 6 do
						local a = math.rad(200 + k * 23)
						local place, n = On(side, seam[3] + sin(a) * 6.5, seam[1] + cos(a) * seam[2])
						local along = n:Cross(Vector3.new(0, cos(a) * 6.5, -sin(a) * seam[2]).Unit)
						local stitch = Shape.box(Vector3.new(0.9, 3.6, 0.9)):Paint(SHADE):Bare()
						freckles:Add(stitch, CFrame.lookAt(place + n * 0.15, place - n, along))
					end
				end
			end
			return toon(make, body, 110, 0.6, freckles)
		end,
	},

	-- What hangs over his sides: vines in flower, shelf mushrooms, loose tongues of moss, daisies.
	["toon/umble_moss"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local moss, flowers = Shape.new(), Shape.new()
			for i = 0, 27 do
				local a = i / 28 * 2 * pi + 0.05
				local front, back = abs(a - pi / 2), abs(a - pi * 1.5)
				if front < 0.34 or back < 0.28 then
					continue
				end
				local x, z = edge(a)
				local c, s = cos(a), sin(a)
				local out = 1.1

				local low = hem(a)
				if i % 4 == 1 then
					local vine = {}
					local long = 17 + i % 3 * 5
					for k = 0, 4 do
						local sway = 1.8 * sin(k * 1.7 + i)
						local far = if k == 0 then 1 else out
						vine[k + 1] = { x * far - s * sway, -3.4 - k * long / 4, z * far + c * sway }
					end
					moss:Add(Shape.tube(vine, function(t)
						return 1 - 0.5 * t
					end, { sides = 4, smooth = 0, colour = DEEP }))
					for k = 2, 5 do
						local size = 7.4 - k * 0.5
						if k % 2 == 1 then
							flowers:Add(
								daisy(Shape, size, ({ WHITE, 0xFFB3D1, 0xFFE27A })[(i + k) % 3 + 1]):Turn(
									78,
									90 - math.deg(a),
									0
								),
								vine[k][1] + c * 1.3,
								vine[k][2],
								vine[k][3] + s * 1.3
							)
						else
							flowers:Add(
								blade(Shape, 5, 1.6, FRESH):Turn(-70, 90 - math.deg(a), 0),
								vine[k][1],
								vine[k][2],
								vine[k][3]
							)
						end
					end
				elseif i % 4 == 3 and i % 8 ~= 3 then
					for k = 0, 2 do
						local size = 11.5 - k * 2.6
						local cap, dots = mushroom(Shape, size)
						local px, py, pz =
							x * (1.06 - 0.03 * k) - s * (k * 5 - 4),
							-7.5 - k * 5.6,
							z * (1.06 - 0.03 * k) + c * (k * 5 - 4)
						moss:Add(cap, px, py, pz)
						flowers:Add(dots, px, py, pz)
					end
				elseif i % 4 == 0 then -- grass that hangs over the hem
					for k = -1, 1 do
						local long = 12 - 2.5 * abs(k) + i % 3
						flowers:Add(
							blade(Shape, long, 2.3, if k == 0 then FRESH else DEEP)
								:Turn(172, 0, k * 17)
								:Turn(0, 90 - math.deg(a), 0),
							x * 1.075 - s * k * 3.4,
							-3.6,
							z * 1.075 + c * k * 3.4
						)
					end
				else
					flowers:Add(
						daisy(Shape, 8, WHITE):Turn(52, 90 - math.deg(a), 0),
						x * 1.07,
						-min(low, 5) + 1,
						z * 1.07
					)
				end
			end
			return toon(make, moss, 60, 0.45, flowers)
		end,
	},

	-- From his chest up and forward, heavy at the root. The end where the head sits: (0, 17, 35). A mane of turf along his spine.
	["toon/umble_neck"] = function(make: Any)
		local Shape = make.Shape
		local neck = Shape.tube({ { 0, -7, -16 }, { 0, -4, 2 }, { 0, 5, 19 }, { 0, 16, 34 } }, function(t)
			return 22 - 7 * t + 1.2 * sin(t * 9)
		end, { sides = 14, smooth = 2, colour = FUR })
		neck:Split(function(x, y, z)
			local spine = -5 + 0.6 * max(z, 0)
			return y - spine - 7.5 + 2.2 * cos(z * 0.42 + abs(x) * 0.1)
		end, GRASS)
		neck:Split(function(x, _, z, _, ny)
			return -ny - 0.42 + 0.1 * cos(z * 0.5) - 0.012 * abs(x)
		end, CREAM)
		for i = 0, 4 do
			local z = 2 + i * 6.4
			neck:Add(
				blade(Shape, 11 - i, 3, if i % 2 == 0 then FRESH else GRASS):Turn(-52, 0, (i % 3 - 1) * 22),
				(i % 3 - 1) * 4,
				13.4 + 0.62 * z,
				z
			)
		end
		return toon(make, neck, 44, 0.5)
	end,

	-- From hip or shoulder at the origin 21 down to elbow or knee.
	["toon/umble_leg"] = function(make: Any)
		local Shape = make.Shape
		local leg = limb(Shape, {
			{ 0, 12 },
			{ 14, 7.5 },
			{ 18.2, -3 },
			{ 15.4, -14 },
			{ 11, -23.6 },
			{ 0, -29 },
		}, 14)
		return toon(make, leg, 34, 0.5)
	end,
	-- From elbow or knee at the origin 21 down to the ankle, with a cuff of fur over the paw.
	["toon/umble_shin"] = function(make: Any)
		local Shape = make.Shape
		local shin = limb(Shape, {
			{ 0, 11 },
			{ 9.4, 7 },
			{ 12.4, -1 },
			{ 12, -9 },
			{ 13.4, -15 },
			{ 14.6, -19 },
			{ 10, -24 },
			{ 0, -25 },
		}, 14)
		for ring = 0, 1 do
			shin:Split(function(x, y, z)
				return 1.1 - abs(y + 6 + ring * 5 + 0.8 * sin(math.atan2(z, x) * 6))
			end, SHADE)
		end
		return toon(make, shin, 34, 0.5)
	end,
	-- Its sole at the origin, front +z.
	["toon/umble_foot"] = function(make: Any)
		local Shape = make.Shape
		local one, pads = foot(Shape, 3)
		pads:Add(daisy(Shape, 7, WHITE):Turn(16, 0, -14), 8, 18.2, 10)
		return toon(make, one, 36, 0.5, pads)
	end,

	["toon/umble_tail_1"] = function(make: Any)
		return toon(make, tail(make.Shape, 36, 17, 12, 4), 34, 0.5)
	end,
	["toon/umble_tail_2"] = function(make: Any)
		return toon(make, tail(make.Shape, 34, 12, 8.4, 4), 30, 0.5)
	end,
	["toon/umble_tail_3"] = function(make: Any)
		local Shape = make.Shape
		local one = tail(Shape, 30, 8.4, 4.6, 2)
		for i = 0, 6 do -- a tuft like that of a lion, of grass
			local a = i / 7 * 2 * pi
			one:Add(
				blade(Shape, 19, 4.4, if i % 2 == 0 then GRASS else FRESH):Turn(
					-90 + 26 * sin(a),
					26 * cos(a),
					0
				),
				cos(a) * 2.4,
				sin(a) * 2.4,
				-28
			)
		end
		one:Add(daisy(Shape, 13, 0xFFB3D1):Turn(-90, 0, 0), 0, 0, -47)
		return toon(make, one, 26, 0.45)
	end,
}

-- One haunch or shoulder of the one who sleeps, beside the ranch: out is +z, its ground y = 0. The meadow lies over it.
local MOUND = Flesh.field({ { 0, 4, 0, 21, 16, 17, 6 }, { 7, 1, 9, 13, 11, 12, 7 } })
kit["toon/umble_mound"] = function(make: Any)
	local Shape = make.Shape
	local function one(detail: number): Any
		local whole = Flesh.skin(Shape, MOUND, { at = { 1, 0, 2 }, detail = detail, colour = FUR })
		return Flesh.only(Shape, whole, function(t)
			local f, y = whole.f, whole.y
			return max(y[f[t * 3 - 2]], y[f[t * 3 - 1]], y[f[t * 3]]) > -5
		end)
	end
	local mound = one(5)
	mound:Split(function(x, y, z)
		return y - 13 + 0.42 * z + 2.6 * abs(cos(x * 0.24))
	end, GRASS)
	local spots = Shape.new()
	for _, at in { { 9, 2, 5.4 }, { 15, 4.6, 3.8 }, { 3, 5, 3.6 }, { 12.6, -2, 3 }, { -8, 1.6, 4 } } do
		local z, nx, ny, nz = mound:Front(at[1], at[2])
		if z then
			local place = Vector3.new(at[1], at[2], z)
			local spot = Shape.lathe(
				{ { 0, 0.7 }, { at[3] * 0.3, 0.55 }, { at[3] / 2, -0.5 } },
				{ sides = 9, colour = GOLD, open = true }
			)
			spots:Add(spot:Turn(90, 0, 0):Soft(180), CFrame.lookAt(place, place - Vector3.new(nx, ny, nz)))
		end
	end
	for _, at in { { -9, 17, -2, 8 }, { 4, 19, -1, 6.4 } } do
		spots:Add(
			daisy(Shape, at[4], if at[4] > 7 then WHITE else 0xFFB3D1):Turn(14, 0, 0),
			at[1],
			at[2] + 0.6,
			at[3]
		)
	end
	return Skin.toon(make, mound, 36, 0.5, spots)
end

-- From far away: body, meadow, neck and tail in one, and a leg with its paw.
kit["toon/umble_far_body"] = {
	landmark = true,
	make = function(make: Any)
		local Shape = make.Shape
		local body = animal(Shape, 5)
		body:Split(function(x, y, z)
			return (if z > 0 then -28 + 0.0055 * z * z else -28) - 1.1 * max(0, abs(x) - 19) - y
		end, CREAM)
		local turf = Shape.lathe(
			{ { 0, 0 }, { 54, 0, true }, { 60.4, -5 }, { 58, -13 } },
			{ sides = 24, colour = GRASS, open = true }
		)
		turf:Warp(function(x, y, z)
			return x, y, z * (if z > 0 then Walk.FRONT else Walk.BEHIND) / Walk.SIDE
		end)
		body:Add(turf)
		body:Add(Shape.tube({ { 0, -22, 41 }, { 0, -19, 59 }, { 0, 1, 91 } }, function(t)
			return 22 - 7 * t
		end, { sides = 8, smooth = 1, colour = FUR }):Split(function(_, y, z)
			return y + 20 - 0.6 * max(z - 57, 0) - 7
		end, GRASS))
		body:Add(
			Shape.tube({ { 0, -16, -50 }, { 3, -30, -88 }, { 8, -52, -112 }, { 14, -60, -140 } }, function(t)
				return 16 - 11 * t
			end, { sides = 7, smooth = 1, colour = FUR }):Split(function(_, y, z)
				return y + 12 + 0.55 * max(-z - 55, 0)
			end, GRASS)
		)
		return toon(make, body, 110, 0.9)
	end,
}
kit["toon/umble_far_curl"] =
	{ -- all of the sleeper but his head, round a ranch with its rim at 40; its size goes with the rim
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local all = Shape.new()
			local at = Pose.rest(40, 0, function(x, z)
				local t = math.clamp((math.sqrt(x * x + z * z) - 50) / 22, 0, 1)
				return -11 * t * t * (3 - 2 * t)
			end) :: any
			for i = 1, 3 do
				local mound = Shape.ball(Vector3.new(44, 34, 36), 3):Paint(FUR):Move(0, 3, 1)
				mound:Split(function(_, y, z)
					return y - 11 + 0.42 * z
				end, GRASS)
				all:Add(mound, at["mound" .. i])
			end
			local neck = Shape.tube({ { 0, -7, -14 }, { 0, 0, 12 }, { 0, 16, 34 } }, function(t)
				return 22 - 7 * t
			end, { sides = 8, smooth = 1, colour = FUR })
			neck:Split(function(_, y, z)
				return y - 0.6 * max(z, 0) - 2
			end, GRASS)
			all:Add(neck, at.neck)
			for i, one in { { 36, 17, 12 }, { 34, 12, 8.4 }, { 34, 8.4, 3 } } do
				local piece = Shape.tube({ { 0, 0, 5 }, { 0, 0, -one[1] } }, function(t)
					return one[2] + (one[3] - one[2]) * t
				end, { sides = 7, smooth = 0, colour = FUR, cap = "round" })
				piece:Split(function(_, y)
					return y - 2
				end, GRASS)
				all:Add(piece, at["tail" .. i])
			end
			for _, name in { "paw1", "paw2" } do
				all:Add(Shape.ball(Vector3.new(36, 21, 40), 2, 2.35):Paint(FUR):Move(0, 9, 3), at[name])
			end
			return toon(make, all, 110, 0.9)
		end,
	}
kit["toon/umble_far_leg"] = function(make: Any) -- from the hip at the origin 45 down to the sole
	local Shape = make.Shape
	local leg = Shape.lathe(
		{ { 0, 12 }, { 16, 2 }, { 12.4, -20 }, { 14, -36 }, { 0, -40 } },
		{ sides = 8, smooth = 0, colour = FUR }
	)
	leg:Add(Shape.ball(Vector3.new(36, 21, 40), 2, 2.35):Paint(FUR), 0, -36, 3)
	return toon(make, leg, 34, 0.8)
end

return {
	kit = kit,
	On = On,
	daisy = daisy,
	field = field,
	animal = animal,
	blanket = blanket,
	foot = foot,
	tail = tail,
}
