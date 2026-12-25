-- The dog of Toon Meadows as he lies on the ground (shared/Dog.luau): his body in three pieces and his tail. Head, ears, lids, paws
-- and the tag are those of world_toon. The origin of all pieces is his middle, (0, 20) of the world, at height 0.
local Dog = require(script.Parent.Parent.Dog)
local Lock = require(script.Parent.Parent.Lock)
local Express = require(script.Parent.Parent.Express)

local RED = 0xFF5A5F

local function toon(make, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

local function piece(from: number, till: number, collar: boolean?): any
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Dog.body(Shape, from, till, 42, 14)
			if collar then
				local ring = {}
				for i = 0, 14 do
					local x, y, z = Dog.skin(0.03, i / 14)
					local dx, dz = x - Dog.X, z - Dog.Z
					local out = 1 + (i / 14 - 0.5) * 0.02
					ring[i + 1] = { dx * out, y * 1.05, dz * out }
				end
				body:Add(Shape.tube(ring, 5, { sides = 8, smooth = 1, colour = RED, soft = 180 }))
			end
			return toon(make, body, 70, 1)
		end,
	}
end

-- The rails of the Express (shared/Express) along his spine, as wide apart as its wheels.
local function rails(make): any
	local Shape = make.Shape
	local out = Shape.new()
	local half = 5.3 * Express.SCALE
	local ties = math.floor(Express.LONG / 7.5)
	for i = 0, ties do
		local way = Express.LONG * i / ties
		local x, y, z = Express.rail(way)
		local angle = math.atan2(z - Dog.Z, x - Dog.X)
		out:Add(
			Shape.box(
				Vector3.new(2 * half + 2.6, 0.7, 1.9),
				{ colour = if i % 2 == 0 then 0xB5703F else 0xC9834C }
			)
				:Turn(0, -math.deg(angle), 0),
			x - Dog.X,
			y - 0.75,
			z - Dog.Z
		)
	end
	local steps = 84
	local owner = out:Part("plate")
	for _, side in { -1, 1 } do
		local rows = {}
		for i = 0, steps do
			local x, y, z = Express.rail(Express.LONG * i / steps)
			x, z = x - Dog.X, z - Dog.Z
			local far = math.sqrt(x * x + z * z)
			local row = {}
			for k, at in { { -0.42, -0.6 }, { -0.36, 0 }, { 0.36, 0 }, { 0.42, -0.6 } } do
				local r = (far + side * half + at[1]) / far
				row[k] = out:Vertex(x * r, y + at[2], z * r)
			end
			rows[i] = row
		end
		for i = 1, steps do
			local a, b = rows[i - 1], rows[i]
			for k = 1, 3 do
				out:Quad(
					a[k],
					a[k + 1],
					b[k + 1],
					b[k],
					Shape.Colour.of(if k == 2 then 0xE6E6F6 else 0x5B5B7C),
					-1,
					owner
				)
			end
		end
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- Little woods on his meadows, on both sides of the rails: from afar he is a hill with trees.
local function woods(make): any
	local Shape = make.Shape
	local out = Shape.new()
	for i, spot in Dog.spots() do
		for k = 1, 4 do
			local a = (i * 1.7 + k * 1.57) + 0.5 * math.sin(i * 5 + k * 3)
			local far = spot[4] * (0.34 + 0.3 * ((i * 7 + k * 5) % 4) / 3)
			local x, z = spot[1] - Dog.X + math.cos(a) * far, spot[3] - Dog.Z + math.sin(a) * far
			local r = math.sqrt(x * x + z * z)
			local aside = r - Dog.RADIUS
			if math.abs(aside) < 12 then -- not on the rails
				aside = if aside < 0 then -12 - k else 12 + k
			end
			aside = math.clamp(aside, -27, 27)
			x, z = x / r * (Dog.RADIUS + aside), z / r * (Dog.RADIUS + aside)
			local y = Dog.lying(x + Dog.X, z + Dog.Z)
			if y and y > 30 then
				local tall = 8 + (i * 3 + k * 5) % 6
				local pink = (i + k) % 5 == 0
				local tree = Shape.tube(
					{ { 0, -2, 0 }, { 0.3, tall * 0.45, 0 } },
					0.9,
					{ sides = 4, smooth = 0, colour = 0xB5703F }
				)
				local crown = Shape.lathe({ { 0, 0.5 }, { 0.42, 0.28 }, { 0.46, -0.16 }, { 0, -0.42 } }, {
					sides = 7,
					colour = if pink then 0xFF9FCB elseif k % 2 == 0 then 0x55C24A else 0x3FA64C,
				})
				tree:Add(
					crown:Scale(tall * 0.72, tall * 0.8, tall * 0.72):Turn(0, i * 40 + k * 70, 0),
					0.3,
					tall * 0.72,
					0
				)
				out:Add(tree, x, y, z)
			end
		end
	end
	return toon(make, out, 12, 0.34)
end

return {
	["toon/express_rails"] = { landmark = true, make = rails },
	["toon/hound_woods"] = { landmark = true, make = woods },
	["toon/hound_1"] = piece(0, 0.336, true),
	["toon/hound_2"] = piece(0.33, 0.668),
	["toon/hound_3"] = piece(0.662, 1),
	["toon/hound_tail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local points = {}
			for i, at in Dog.TAIL do
				points[i] = { at[1] - Dog.X, at[2], at[3] - Dog.Z }
			end
			local many = #Dog.TAIL
			local tail = Shape.tube(points, function(t)
				local k = t * (many - 1)
				local i = math.min(math.floor(k) + 1, many - 1)
				local a, b = Dog.TAIL[i][4], Dog.TAIL[i + 1][4]
				return a + (b - a) * (k - i + 1)
			end, { sides = 12, smooth = 2, colour = 0xFFDD94, soft = 180, flat = 0.8 })
			tail:Split(function(_, _, z)
				return z + Dog.Z - 262
			end, 0xC98444)
			-- a brush at its end that flicks up, and locks around where it begins
			local last, before = Dog.TAIL[many], Dog.TAIL[many - 1]
			local way = Vector3.new(last[1] - before[1], 0, last[3] - before[3]).Unit
			local across = Vector3.new(way.Z, 0, -way.X)
			local foot = Vector3.new(before[1] - Dog.X, 0, before[3] - Dog.Z)
			local bow = {}
			for n, at in { { -4, 5 }, { 10, 8 }, { 24, 13 }, { 35, 23 }, { 38, 36 }, { 33, 46 } } do
				local spot = foot + way * at[1]
				bow[n] = { spot.X, at[2], spot.Z }
			end
			local brush = Shape.tube(bow, function(t)
				return 9
					+ 5.5 * math.sin(math.clamp(t * 1.5, 0, 1) * math.pi * 0.72)
					- 9.6 * math.clamp(t * 2 - 1, 0, 1) ^ 1.7
			end, { sides = 10, smooth = 2, colour = 0xD8924E, soft = 180 })
			brush:Split(function(x, y, z) -- its tip is white, as many a dog has it
				return y - 25 + 1.6 * math.sin((x + z) * 0.7)
			end, Dog.CREAM)
			tail:Add(brush)
			local middle, radii = foot + way * 15 + Vector3.new(0, 9, 0), Vector3.new(14, 13, 20)
			local locks = Shape.new()
			for row, one in { { 88, 24, 6, 0.5 }, { 132, 26, 5, 0 } } do
				for i = 1, one[3] do
					local a = (i + one[4]) / one[3] * 2 * math.pi
					local off = math.rad(one[1])
					local from = way * math.cos(off)
						+ (across * math.cos(a) + Vector3.new(0, 1, 0) * math.sin(a)) * math.sin(off)
					if from.Y > -0.5 then
						Lock.curl(
							locks,
							Lock.ball(
								middle,
								radii,
								from,
								one[2],
								19,
								{ to = way + Vector3.new(0, 0.35, 0), fat = 0.55, lift = row, cut = { 6, 3 } }
							),
							{ 0xA9632F, 0xE6A562, 0x74401C, 0x86491F }
						)
					end
				end
			end
			tail:Add(locks:Soft(62):Calm(0.7))
			return toon(make, tail, 60, 1)
		end,
	},
}
