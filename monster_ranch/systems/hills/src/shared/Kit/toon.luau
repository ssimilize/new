-- Bolster asleep, the first Hill of Toon Meadows. All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Form = require(script.Parent.Parent.Form)
local Forms = require(script.Parent.Parent.Forms)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local GRASS, FRESH, DEEP, TRAIL = 0x63C945, 0x8FE055, 0x45AE40, 0xE8D49A
-- As his pet wears them (staticat, form 4).
local FUR, CREAM, ROOT, PINK, STORM = 0xFFBE22, 0xF8E3D2, 0xE8971A, 0xE59AC8, 0x7C52E0
local LILAC, SWIRL, SPARK = 0xA98CF0, 0x4A2BB0, 0x7DF3FF

local soft, toon = Skin.soft, Skin.toon

-- How far a place is from the middle of the path on his tail, in studs.
local function path(points: { { number } }, x: number, z: number): number
	local best = math.huge
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dx, dz = b[1] - a[1], b[3] - a[3]
		local t = math.clamp(((x - a[1]) * dx + (z - a[3]) * dz) / (dx * dx + dz * dz), 0, 1)
		best = math.min(best, math.sqrt((x - a[1] - dx * t) ^ 2 + (z - a[3] - dz * t) ^ 2))
	end
	return best
end

local EYES = { y = 31, size = 22, apart = 0.8, iris = 0xF27A1A, skin = FUR }

-- A lock of his mane: gold, a pale tip.
local function lock(Shape: Any, long: number, wide: number, colour: number): Any
	local one = Shape.lathe(
		{ { 0, long, true }, { wide * 0.6, long * 0.42 }, { wide, -2 }, { 0, -long * 0.2 } },
		{ sides = 6, smooth = 1, colour = colour }
	)
	one:Scale(1, 1, 0.62)
	one:Split(function(x, y)
		return y - long * 0.66 + math.abs(x) * 0.7
	end, CREAM)
	return one
end

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 30, 0, 36 },
		{ -23, 22, 6, 28 },
		{ 23, 22, 6, 28 },
		{ 0, 15, 24, 17 },
	}, { detail = 6, blend = 0.5, colour = FUR })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

-- Three bolts that run through the grass like brooks. Asleep they are water, awake they are light.
local BOLTS = {
	{ { -20, 40 }, { -40, 32 }, { -34, 16 }, { -58, 6 }, { -50, -12 }, { -78, -26 }, { -86, -44 } },
	{ { 22, 42 }, { 44, 34 }, { 38, 18 }, { 62, 4 }, { 54, -14 }, { 76, -28 } },
	{ { -12, 12 }, { 8, 2 }, { -4, -14 }, { 14, -26 }, { 0, -42 }, { 12, -58 } },
}
local function bolts(material: string)
	return function(make: Any)
		local Shape, form = make.Shape, Forms.bolster :: Any
		local all = Shape.new()
		for _, line in BOLTS do
			local points = {}
			for i = 1, #line - 1 do
				for k = 0, 2 do
					local x = line[i][1] + (line[i + 1][1] - line[i][1]) * k / 3
					local z = line[i][2] + (line[i + 1][2] - line[i][2]) * k / 3
					table.insert(points, { x, Form.top(form, x, z) + 0.4, z })
				end
			end
			all:Add(Shape.tube(points, function(t)
				return 3.4 - 2.4 * t
			end, { sides = 3, smooth = 1, colour = if material == "Neon" then SPARK else 0x4CB9DE }))
		end
		return { make.Craft.piece(all, material) }
	end
end

return {
	["toon/bolster_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.bolster :: Any
			local Colour = Shape.Colour
			local tail = form.ridges[1]
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 14,
				sides = 44,
				colour = function(_, y)
					return if y > 34
						then Colour.mix(GRASS, FRESH, math.clamp((y - 50) / 70, 0, 0.6))
						else GRASS
				end,
			})
			body:Split(function(x, y, z)
				return math.min(soft(x + z * 0.4, z, 34, 2) - 0.36, y - 24)
			end, DEEP)
			-- Where the blanket of grass ends his fur looks out, with scallops like a cloth.
			body:Split(function(x, y, z)
				return 18 + 4 * soft(x, z, 24, 8) + 5 * Skin.scallop(x, z, 5) - y
			end, FUR)
			-- And the zigzag he wears round his chest runs round his foot.
			body:Split(function(x, y, z)
				local saw = math.abs((math.atan2(z, x) / math.pi * 11) % 2 - 1)
				return 3 + 7 * saw - y
			end, STORM)
			body:Split(function(x, y, z)
				return math.min(z - 46, x - 40, 40 - y) -- the tip of his tail has none
			end, CREAM)
			body:Split(function(x, _, z)
				return 4.6 + soft(x, z, 11, 5) - path(tail.points, x, z)
			end, TRAIL)
			return toon(make, body, 120, 0.7)
		end,
	},
	["toon/bolster_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			-- Pale up to the eyes, and between them up to the brow, with a torn edge.
			head:Split(function(x, y, z)
				if z < -4 then
					return -1
				end
				return 20 + 11 * math.exp(-(x / 8) ^ 2) + 3.4 * Skin.saw(x / 5.5) - y
			end, CREAM)
			-- Grass has grown over the back of his head.
			head:Split(function(x, y, z)
				return math.min(y - 30 + 5 * soft(x, z, 13, 3), 3 - z + 6 * soft(x, y, 13, 5))
			end, GRASS)
			-- The mark of the storm on his brow: three bolts, laid on the skin.
			for _, side in { -1, 0, 1 } do
				local points = {}
				for i, bend in { 0, 2.6, -1.6, 1.4 } do
					local y = (if side == 0 then 43 else 47) + i * 3.6
					local x = side * (7.5 + i * 1.6) + (if side == 0 then 1 else side) * bend
					local z = plain:Front(x, y)
					if z then
						table.insert(points, { x, y, z - 0.6 })
					end
				end
				if #points > 2 then
					head:Add(Shape.tube(points, function(t)
						return 1.2 + 1.8 * t
					end, { sides = 4, colour = LILAC }))
				end
			end
			-- His mane stands out at both sides, and between the ears; two blades of it are grass by now.
			for _, side in { -1, 1 } do
				for k = 0, 4 do
					local one = lock(Shape, 31 - math.abs(k - 1.5) * 3, 9, if k % 2 == 0 then FUR else ROOT)
					head:Add(
						one:Turn(-16, 0, -side * (58 + k * 18)),
						side * (31 + math.sin(k / 4 * math.pi) * 5),
						43 - k * 8.5,
						-1 + k * 1.5
					)
				end
			end
			for i, spike in
				{
					{ -17, 56, 4, 22, 28 },
					{ -7, 61, 10, 29, 11 },
					{ 4, 62, 9, 32, -6 },
					{ 15, 58, 5, 24, -24 },
					{ -12, 58, -10, 26, 18 },
					{ 9, 59, -12, 30, -16 },
				}
			do
				head:Add(
					(if i > 4
						then Shape.lathe(
							{ { 0, spike[4], true }, { 4.4, spike[4] * 0.4 }, { 7.6, -3 }, { 0, -7 } },
							{ sides = 6, smooth = 1, colour = FRESH }
						)
						else lock(Shape, spike[4], 7, if i % 2 == 0 then FUR else ROOT)):Turn(
						8,
						0,
						spike[5]
					),
					spike[1],
					spike[2],
					spike[3]
				)
			end
			-- The bib looks out under his chin, zigzag and all.
			head:Add(Shape.ball(Vector3.new(52, 9, 34), 3, 2.3):Paint(CREAM), 0, 1, 36)
			for i = -2, 2 do
				head:Add(
					Shape.lathe(
						{ { 0, 15, true }, { 5.4, 0 }, { 0, -3 } },
						{ sides = 4, colour = if i % 2 == 0 then STORM else LILAC }
					)
						:Scale(1, 1, 0.5)
						:Turn(86, 0, 0),
					i * 9.6,
					3.4,
					48 - math.abs(i) * 3
				)
			end
			return toon(
				make,
				head,
				70,
				0.7,
				Skin.marks(Shape, plain, {
					nose = { y = 23.4, wide = 6.4, tall = 4 },
					mouth = { y = 18, wide = 22, drop = 4.4, thick = 0.75 },
					blush = { x = 25, y = 15.5, size = 7.5, colour = 0xE8776A },
				})
			)
		end,
	},
	["toon/bolster_eyes"] = eyes({ 1, 1 }),
	["toon/bolster_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["toon/bolster_eyes_awake"] = eyes({ 0.06, 0.06 }),
	["toon/bolster_glow"] = bolts("SmoothPlastic"),
	["toon/bolster_glow_awake"] = bolts("Neon"),
	-- Its root at the origin, so that it can turn there.
	["toon/bolster_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.lathe(
			{ { 0, 44, true }, { 9, 28 }, { 18, 8 }, { 20, -5 }, { 0, -12 } },
			{ sides = 10, smooth = 2, colour = FUR }
		)
		ear:Scale(1.1, 1, 0.6)
		ear:Split(function(x, y, z)
			return math.min(3 + 4 * soft(x, z, 9, 2) - y, 2 - z)
		end, GRASS)
		local inner = Shape.lathe(
			{ { 0, 34, true }, { 6, 21 }, { 12, 4 }, { 0, -4 } },
			{ sides = 10, smooth = 1, colour = PINK }
		)
		ear:Add(inner:Scale(1.05, 1, 0.5), 0, 0, 6)
		return toon(make, ear, 40, 0.7)
	end,
	-- Pale to the wrist, and claws that glow blue also in his sleep.
	["toon/bolster_paw"] = function(make: Any)
		local Shape = make.Shape
		local paw = Shape.ball(Vector3.new(36, 24, 50), 4, 2.4):Paint(CREAM):Move(0, 11, 0)
		paw:Split(function(x, _, z)
			return -3 - z + 5 * Skin.saw(x / 5)
		end, FUR)
		local claws = Shape.new()
		for i = -1, 1 do
			paw:Add(Shape.ball(Vector3.new(13, 14, 15), 3):Paint(CREAM), i * 11, 8, 20 - math.abs(i) * 3)
			claws:Add(
				Shape.lathe(
					{ { 0, 9, true }, { 2.4, 4 }, { 3.2, -1 }, { 0, -3 } },
					{ sides = 6, smooth = 1, colour = SPARK }
				):Turn(112, 0, 0),
				i * 11,
				5.4,
				26 - math.abs(i) * 3
			)
		end
		local pieces = toon(make, paw, 40, 0.7)
		table.insert(pieces, make.Craft.piece(claws, "Neon"))
		return pieces
	end,
	-- The storm clouds at his shoulders: bushes on the hill. 40 wide, the foot at the origin, front +z.
	["toon/bolster_cloud"] = function(make: Any)
		local Shape = make.Shape
		local cloud = Shape.puff({
			{ 0, 17, 0, 17 },
			{ -13, 11, 1, 12 },
			{ 13, 12, 0, 12 },
			{ 5, 27, -1, 11 },
		}, { detail = 4, blend = 0.35, colour = STORM })
		cloud:Paint(function(_, y, _, _, _, _, colour)
			return Shape.Colour.mix(colour, LILAC, math.clamp((y - 18) / 22, 0, 0.7))
		end)
		local plain, points = cloud:Clone(), {}
		for i = 0, 14 do
			local a, far = i * 0.62, 1.4 + i * 0.68
			local x, y = math.cos(a) * far, 17 + math.sin(a) * far
			points[i + 1] = { x, y, (plain:Front(x, y) or 14) + 0.1 }
		end
		return toon(
			make,
			cloud,
			36,
			0.7,
			Shape.tube(points, function(t)
				return 0.5 + 0.7 * t
			end, { sides = 4, smooth = 1, colour = SWIRL })
		)
	end,
	-- What one takes for a ruin on the hill: the castle on his tail, its drums, and a fan of feathers half under the grass. Front +z.
	["toon/bolster_tail"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local tail, light = Shape.new(), Shape.new()
			for _, side in { -1, 1 } do
				for k = 0, 2 do
					local long = 64 - k * 7
					local feather = Shape.lathe(
						{ { 0, long, true }, { 9, long * 0.56 }, { 7, long * 0.2 }, { 4, 0 }, { 0, -4 } },
						{ sides = 8, smooth = 1, colour = if k % 2 == 0 then FUR else ROOT }
					)
					feather:Scale(1.15, 1, 0.3)
					feather:Split(function(x, y)
						return y - long * 0.62 + math.abs(x) * 0.9 - 4 * Skin.saw(x / 3)
					end, CREAM)
					local bolt = Shape.tube({
						{ 0, long * 0.24, 3 },
						{ 3.4, long * 0.38, 3.4 },
						{ -2.4, long * 0.44, 3.4 },
						{ 1.4, long * 0.66, 2.6 },
					}, function(t)
						return 1.8 - 1.2 * t
					end, { sides = 4, colour = SPARK })
					local at = CFrame.new(side * (9 + k * 5), 4 - k * 2, -4 - k * 3)
						* CFrame.Angles(0, 0, math.rad(-side * (24 + k * 23)))
						* CFrame.Angles(math.rad(-14), 0, 0)
					tail:Add(feather, at)
					light:Add(bolt, at)
				end
			end
			for _, one in { { 0, 38, 9, 0 }, { -13, 22, 6, 5 }, { 13, 26, 6, 4 } } do
				local x, high, wide, z = one[1], one[2], one[3], one[4]
				local tower = Shape.lathe({
					{ 0, high + wide * 2.3, true },
					{ wide * 1.25, high, true },
					{ wide * 0.9, high - 1, true },
					{ wide, -10 },
				}, { sides = 9, colour = STORM })
				tower:Split(function(_, y)
					return y - high
				end, SWIRL)
				tail:Add(tower, x, 0, z)
				tail:Add(Shape.ball(Vector3.new(2.6, 6, 2.6), 1):Paint(FUR), x, high + wide * 2.3 + 1, z)
				light:Add(
					Shape.ball(Vector3.new(wide * 0.62, wide * 1.1, 2), 2):Paint(0xFFD24A),
					x,
					high - wide,
					z + wide * 0.86
				)
			end
			local bow = {}
			for i = 0, 6 do
				local a = math.rad(200 - i * 36)
				bow[i + 1] = { math.cos(a) * 30, 46 + math.sin(a) * 26, 2 }
			end
			tail:Add(Shape.tube(bow, 1.5, { sides = 5, smooth = 1, colour = FUR }))
			for i, at in bow do
				local drum = Shape.lathe(
					{ { 0, 4.4, true }, { 7.4, 4.4, true }, { 8.4, 3 }, { 8.4, -3 }, { 0, -4.4 } },
					{ sides = 8, colour = STORM }
				)
				drum:Split(function(_, y)
					return y - 3.6
				end, CREAM)
				drum:Add(
					Shape.tube(
						{ { 1.6, 4.6, -4 }, { -1.4, 4.6, 0.4 }, { 1.6, 4.6, -0.2 }, { -1.4, 4.6, 4.2 } },
						0.8,
						{ sides = 3, colour = 0xF28A1E }
					)
				)
				tail:Add(drum:Turn(90, 0, (i - 4) * 6), at[1], at[2], at[3] + 1)
			end
			local pieces = toon(make, tail, 70, 0.7)
			table.insert(pieces, make.Craft.piece(light, "Neon"))
			return pieces
		end,
	},
	-- Fur that stands up where it itches, 10 high; as many as are left say how much there is to do.
	["toon/bolster_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for i, blade in { { 0, 10, 0 }, { -2.4, 7.4, 24 }, { 2.4, 7.8, -22 }, { 0.6, 6, 6 } } do
			local one = Shape.lathe(
				{ { 0, blade[2], true }, { 1.3, blade[2] * 0.45 }, { 1.7, -1 }, { 0, -1.4 } },
				{ sides = 5, smooth = 1, colour = FUR }
			)
			one:Split(function(_, y)
				return y - blade[2] * 0.62
			end, if i == 1 then STORM else CREAM)
			tuft:Add(one:Turn(if i == 4 then 24 else 0, 0, blade[3]), blade[1], 0, if i == 4 then 1.6 else 0)
		end
		return toon(make, tuft, 10, 0.4)
	end,
	-- What lived in his trees. 7 from tip to tip, front +z.
	["toon/bolster_bird"] = function(make: Any)
		local Shape = make.Shape
		local bird = Shape.ball(Vector3.new(1.7, 1.6, 2.8), 2):Paint(0xFFFFFF)
		for _, side in { -1, 1 } do
			local wing = Shape.slab(
				{ { 0, -0.9 }, { 3.4, -0.3 }, { 3.2, 0.5 }, { 0, 1 } },
				0.3,
				{ colour = 0x8FD8FF }
			)
			bird:Add(wing:Turn(-90, 0, 0):Scale(side, 1, 1):Turn(0, 0, side * 24), side * 0.5, 0.3, 0)
		end
		bird:Add(
			Shape.lathe({ { 0, 1, true }, { 0.35, 0 } }, { sides = 5, colour = 0xFFA63D }):Turn(90, 0, 0),
			0,
			0,
			1.3
		)
		return toon(make, bird, 6, 0.16)
	end,
	-- What is left where a Hill lay: earth, roots, and a rim of torn grass.
	["toon/hill_hole"] = function(make: Any)
		local Shape = make.Shape
		local hole = Shape.lathe(
			{ { 0, 0.5 }, { 40, 0.6 }, { 66, 1 }, { 78, 5 }, { 88, 3.4 }, { 96, -1 } },
			{ sides = 26, colour = 0xA8683A }
		)
		hole:Split(function(x, y, z)
			return y - 3.2 + soft(x, z, 13, 4) * 1.4
		end, GRASS)
		hole:Split(function(x, _, z)
			return soft(x, z, 17, 9) - 0.4 - math.max(0, math.sqrt(x * x + z * z) - 60)
		end, 0x8A5230)
		for i = 0, 4 do
			local a = i * 1.26 + 0.3
			local c, s = math.cos(a), math.sin(a)
			hole:Add(Shape.tube({
				{ c * 80, 3, s * 80 },
				{ c * 66, 5, s * 66 },
				{ c * 54, 1.5, s * 54 + 5 },
				{ c * 46, 0, s * 46 },
			}, function(t)
				return 2.6 - t * 2
			end, { sides = 4, smooth = 1, colour = 0xD9A066 }))
		end
		return toon(make, hole, 90, 0.6)
	end,
}
