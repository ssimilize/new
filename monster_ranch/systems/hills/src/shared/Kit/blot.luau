-- Blot asleep, the third Hill of Toon Meadows: an inkraken under his hat, eight arms spread over the meadow. All: front +z, the ground at 0,
-- 1 = 1 stud (Forms.luau puts the parts together).
local Form = require(script.Parent.Parent.Form)
local Forms = require(script.Parent.Parent.Forms)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local GRASS, FRESH, DEEP = 0x63C945, 0x8FE055, 0x45AE40
-- As his pet wears them (inklet, form 4).
local INK, ARM, PALE, MARK, DRAWN = 0x4C149C, 0xAE7CE0, 0xD3B2F4, 0x2FB9DC, 0x211833
local TIPS = { 0xF0468C, 0xF2B021, 0x2C7BDC, 0x16A37C }

local soft, toon = Skin.soft, Skin.toon

local EYES = { y = 32, size = 25, apart = 0.86, iris = 0x2FAE98, skin = INK }

-- His hat and what is under it are one: wide at the cheeks, then up to a point.
local function hat(Shape: Any): Any
	local one = Shape.lathe({
		{ 0, 122, true },
		{ 5, 112 },
		{ 14, 92 },
		{ 28, 72 },
		{ 44, 52 },
		{ 51, 34 },
		{ 45, 14 },
		{ 30, 0 },
		{ 0, -6 },
	}, { sides = 22, smooth = 2, colour = INK })
	one:Scale(1.06, 1, 0.96)
	return one
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, hat(make.Shape), with)
	end
end

-- A swirl on each arm. Asleep it is paint, awake it is light.
local function swirls(material: string)
	return function(make: Any)
		local Shape, form = make.Shape, Forms.blot :: Any
		local all = Shape.new()
		for n, arm in form.arms do
			local p, q = arm.points[2], arm.points[3]
			local dx, dz = q[1] - p[1], q[3] - p[3]
			local long = math.sqrt(dx * dx + dz * dz)
			dx, dz = dx / long, dz / long
			local points = {}
			for i = 0, 7 do
				local a, far = i * 0.9, 1.2 + i * 1.2
				local along, aside = 8 + math.cos(a) * far, math.sin(a) * far * (if n % 2 == 0 then 1 else -1)
				local share = along / long
				local r = p[4] + (q[4] - p[4]) * share
				local y = p[2] + (q[2] - p[2]) * share + math.sqrt(math.max(1, r * r - aside * aside))
				points[i + 1] = { p[1] + dx * along - dz * aside, y + 0.3, p[3] + dz * along + dx * aside }
			end
			all:Add(Shape.tube(points, function(t)
				return 0.7 + 0.9 * t
			end, { sides = 3, smooth = 1, colour = MARK }))
		end
		return { make.Craft.piece(all, material) }
	end
end

return {
	["toon/blot_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.blot :: Any
			-- The meadow has grown up to his cheeks.
			local body = Form.mesh(Shape, form, {
				x = 0,
				z = form.middle[2],
				rings = 8,
				sides = 28,
				colour = function(_, y)
					return if y > 26 then FRESH else GRASS
				end,
			})
			for n, arm in form.arms do
				local points = {}
				for i, p in arm.points do
					points[i] = { p[1], p[2], p[3] }
				end
				local many = #points
				local one = Shape.tube(points, function(t)
					local at = t * (many - 1) + 1
					local i = math.min(many - 1, math.floor(at))
					return arm.points[i][4] + (arm.points[i + 1][4] - arm.points[i][4]) * (at - i)
				end, { sides = 8, smooth = 2, colour = ARM })
				local tip = arm.points[many]
				-- Its tip is dipped in a colour of its own, with a torn edge.
				one:Split(function(x, y, z)
					return 25
						+ 3 * Skin.saw(math.atan2(z, x) * 14)
						- math.sqrt((x - tip[1]) ^ 2 + (z - tip[3]) ^ 2 + (y - tip[2]) ^ 2)
				end, TIPS[(n - 1) % 4 + 1])
				-- Grass lies over it where it comes out of the hill.
				one:Split(function(x, y, z)
					return math.min(
						62 + 9 * soft(x, z, 13, 4) - math.sqrt(x * x + z * z),
						y - 12 + 4 * soft(x, z, 9, 7)
					)
				end, DEEP)
				body:Add(one)
			end
			return toon(make, body, 120, 0.7)
		end,
	},
	["toon/blot_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = hat(Shape)
			local plain = head:Clone()
			-- Two leaves of light in his hat, as round things have in this land.
			for _, one in { { -17, 82, 5, 13, 22 }, { -9, 101, 2.6, 6, 14 } } do
				local z = plain:Front(one[1], one[2])
				if z then
					head:Add(
						Shape.ball(Vector3.new(one[3] * 2, one[4] * 2, 2), 1)
							:Paint(PALE)
							:Turn(-24, -30, -one[5]),
						one[1],
						one[2],
						z - 0.2
					)
				end
			end
			local marks = Skin.marks(Shape, plain, {
				mouth = { y = 15.5, wide = 17, drop = 3.6, thick = 0.8, smile = true },
				blush = { x = 30, y = 17, size = 8, colour = MARK },
			})
			-- The vine over his brow: from the middle down to both temples, with a leaf in the middle and curls at the ends.
			local function vine(points: { { number } }, thick: number)
				local on = {}
				for _, p in points do
					local z = plain:Front(p[1], p[2])
					if z then
						table.insert(on, { p[1], p[2], z + 0.1 })
					end
				end
				marks:Add(Shape.tube(on, thick, { sides = 4, smooth = 2, colour = MARK }))
			end
			for _, side in { -1, 1 } do
				vine({
					{ 0, 59 },
					{ side * 10, 57 },
					{ side * 22, 50 },
					{ side * 33, 48 },
					{ side * 41, 51 },
				}, 1.1)
				vine({ { side * 4, 58 }, { side * 8, 66 }, { side * 4, 73 }, { 0, 80 } }, 1)
				vine({ { side * 18, 53 }, { side * 23, 60 }, { side * 18, 65 }, { side * 14, 61 } }, 0.9)
			end
			vine({ { 0, 52 }, { 3.4, 57 }, { 0, 63 }, { -3.4, 57 }, { 0, 52 } }, 0.9)
			return toon(make, head, 90, 0.7, marks)
		end,
	},
	["toon/blot_eyes"] = eyes({ 1, 1 }),
	["toon/blot_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["toon/blot_eyes_awake"] = eyes({ 0.04, 0.04 }),
	["toon/blot_glow"] = swirls("SmoothPlastic"),
	["toon/blot_glow_awake"] = swirls("Neon"),
	-- The end of his hat: it curls over and drops of ink come out of it. Its root at the origin.
	["toon/blot_ear"] = function(make: Any)
		local Shape = make.Shape
		local curl = Shape.tube(
			{ { 0, -10, 0 }, { 0, 6, 0 }, { 3, 19, -2 }, { 13, 27, -4 }, { 24, 24, -4 }, { 28, 15, -3 } },
			function(t)
				return 7 - 5 * t
			end,
			{ sides = 7, smooth = 2, colour = INK }
		)
		for _, drop in { { 29, 9, -3, 12 }, { 33, -2, -3, 7 }, { 31, -10, -2, 4.4 } } do
			curl:Add(Shape.ball(drop[4], 2):Paint(INK), drop[1], drop[2], drop[3])
		end
		return toon(make, curl, 40, 0.6)
	end,
	-- The two small arms he holds before his mouth.
	["toon/blot_paw"] = function(make: Any)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0, -14 }, { 0, 3, 0 }, { 0, 11, 9 }, { 0, 20, 10 } }, function(t)
			return 4 + 3.4 * t
		end, { sides = 8, smooth = 2, colour = ARM })
		return toon(make, arm, 26, 0.6)
	end,
	-- What itches: small figures of ink dance on his arm, as tall as the body that can wipe them off. 10 high.
	["toon/blot_tuft"] = function(make: Any)
		local Shape = make.Shape
		local half = {
			{ 0, 0 },
			{ 1.5, 0 },
			{ 1.8, 0.9 },
			{ 1.6, 3 },
			{ 1.4, 4.4 },
			{ 2.6, 5.4 },
			{ 2.8, 7.2 },
			{ 2.5, 9.9 },
			{ 1.1, 8.6 },
			{ 0, 8.4 },
		}
		local line = {}
		for _, p in half do
			table.insert(line, p)
		end
		for i = #half - 1, 2, -1 do
			table.insert(line, { -half[i][1], half[i][2] })
		end
		local one = Shape.slab(line, 0.8, { colour = DRAWN })
		one:Add(
			Shape.tube(
				{ { 1.4, 1, 0 }, { 3, 1.2, 0 }, { 3.6, 2.8, 0 }, { 2.9, 4, 0 } },
				0.45,
				{ sides = 4, smooth = 1, colour = DRAWN }
			)
		)
		for _, side in { -1, 1 } do
			for _, face in { -1, 1 } do
				one:Add(Shape.ball(Vector3.new(1, 1.4, 0.4), 1):Paint(MARK), side * 1.15, 6.6, face * 0.4)
			end
		end
		return { make.Craft.piece(one, "SmoothPlastic") }
	end,
	-- Somebody else, drawn where he is: himself on paper, cut out, with a smile he would never dare. 10 high, thin as a card, front +z.
	["toon/blot_drawing"] = function(make: Any)
		local Shape = make.Shape
		local half = {
			{ 0, 10 },
			{ 0.6, 8.6 },
			{ 1.7, 7.3 },
			{ 2.7, 5.9 },
			{ 2.7, 4.6 },
			{ 1.9, 3.5 },
			{ 2.8, 2.6 },
			{ 4.3, 1.2 },
			{ 4.5, 0.2 },
			{ 3.5, 0.05 },
			{ 2.4, 1.3 },
			{ 1.8, 0.1 },
			{ 0.9, -0.06 },
			{ 0.5, 1.1 },
			{ 0, 1.2 },
		}
		local line = {}
		for _, p in half do
			table.insert(line, p)
		end
		for i = #half - 1, 2, -1 do
			table.insert(line, { -half[i][1], half[i][2] })
		end
		local card = Shape.slab(line, 0.24, { colour = 0xFFF8E6 })
		local pen = Shape.new()
		local function draw(points: { { number } }, thick: number?, closed: boolean?)
			for _, face in { -1, 1 } do
				local on = {}
				for i, p in points do
					on[i] = { p[1], p[2], face * 0.14 }
				end
				pen:Add(Shape.tube(on, thick or 0.13, {
					sides = 3,
					smooth = if closed then 0 else 1,
					colour = DRAWN,
					closed = closed,
					cap = "point",
				}))
			end
		end
		for _, side in { -1, 1 } do
			local ring = {}
			for i = 0, 5 do
				local a = i / 6 * 2 * math.pi
				ring[i + 1] = { side * 1.15 + math.cos(a) * 0.6, 5.35 + math.sin(a) * 0.8 }
			end
			draw(ring, 0.12, true)
			for _, face in { -1, 1 } do
				pen:Add(
					Shape.ball(Vector3.new(0.5, 0.7, 0.3), 1):Paint(DRAWN),
					side * 1.15,
					5.35,
					face * 0.14
				)
			end
			draw({ { side * 1.4, 3 }, { side * 2.4, 2 }, { side * 3.6, 0.8 } })
		end
		draw({ { -0.8, 4.4 }, { 0, 3.9 }, { 0.8, 4.4 } })
		draw({ { -1.5, 7 }, { 0, 6.6 }, { 1.5, 7 } })
		local pieces = toon(make, card, 8, 0.2, pen)
		return pieces
	end,
	-- They sat in his trees: little pens with wings.
	["toon/blot_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.lathe(
			{ { 0, 2.6, true }, { 0.5, 1.6 }, { 0.9, -0.06 }, { 0.7, -1.8 }, { 0, -2.2 } },
			{ sides = 6, smooth = 1, colour = INK }
		):Turn(90, 0, 0)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.4, 0.4, 2), 1)
					:Paint(TIPS[if side > 0 then 1 else 3])
					:Turn(0, side * 18, side * 16),
				side * 2.4,
				0.8,
				-0.2
			)
		end
		return toon(make, fly, 6, 0.16)
	end,
}
