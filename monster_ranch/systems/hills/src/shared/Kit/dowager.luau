-- The Dowager asleep, the second Hill of Plush Hills: a moon hare in a coat of leaves, always cold. All: front +z, the ground at 0,
-- 1 = 1 stud (Forms.luau puts the parts together).
local Shared = script.Parent.Parent
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Skin = require(Shared.Skin)
local Plush = require(game:GetService("ReplicatedStorage").Systems.WorldPlush.Plush)

type Any = any

-- As her pet wears them (mochibun, form 3).
local FUR, ROSE, MOON, LEAF, MOSS, VEIN = 0xF9E4DC, 0xEE9DA6, 0xF2B640, 0x7B9433, 0x5C7426, 0xD9E39A

local EYES = { y = 33, size = 23, apart = 0.94, iris = 0x6FB53A, pupil = 0.72, ring = 0.43, skin = FUR }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 32, 0, 36 },
		{ -19, 21, 9, 26 },
		{ 19, 21, 9, 26 },
		{ 0, 17, 25, 15 },
	}, { detail = 6, blend = 0.5, colour = FUR })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

local function crescent(Shape: Any, r: number, thick: number): Any
	local line = {}
	for i = 0, 10 do
		local a = math.rad(40 + i * 28)
		table.insert(line, { math.cos(a) * r, math.sin(a) * r })
	end
	for i = 9, 1, -1 do
		local a = math.rad(40 + i * 28)
		table.insert(line, { math.cos(a) * r * 0.74 + r * 0.3, math.sin(a) * r * 0.74 + r * 0.08 })
	end
	return Shape.slab(line, thick, { colour = MOON })
end

return {
	["plush/dowager_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.dowager :: Any
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 13,
				sides = 40,
				colour = function()
					return MOSS
				end,
			})
			-- Below the coat her own fur, and round her foot the hem: a cord as thick as a tree.
			body:Split(function(x, y, z)
				return 15 + 3 * Skin.saw(math.atan2(z, x) * 9) - y
			end, FUR)
			body:Split(function(_, _, z)
				return z - 54
			end, FUR)
			return Plush.plain(make, body)
		end,
	},
	["plush/dowager_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			local marks = Skin.marks(Shape, plain, {
				nose = { y = 23.6, wide = 5.6, tall = 3.6, colour = 0xE88B96 },
				mouth = { y = 18.4, wide = 15, drop = 3.4, thick = 0.75 },
			})
			for _, side in { -1, 1 } do
				Plush.on(plain, Plush.dome(Shape, 15, 10, 1.4, 0xF7A3AE, 9), side * 30, 18, marks)
			end
			Plush.on(plain, crescent(Shape, 8.6, 3):Turn(0, 0, 20), 0, 52, marks, 0.8)
			-- A collar of leaves under her chin, one over the other.
			for i = 0, 8 do
				local a = math.rad(-12 + i * 25.5)
				local leaf = Shape.ball(Vector3.new(24, 5, 34), 2, 2.3)
					:Paint(if i % 2 == 0 then LEAF else MOSS)
				leaf:Add(
					Shape.tube(
						{ { 0, 2.4, -12 }, { 0, 2.9, 0 }, { 0, 1.6, 15 } },
						0.7,
						{ sides = 3, colour = VEIN }
					)
				)
				marks:Add(
					leaf:Move(0, 0, 14):Turn(26, 0, 0):Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 24,
					3,
					4 + math.sin(a) * 20
				)
			end
			return make.Craft.pieces(
				make.Craft.plush(head, {
					seams = {
						function(x: number)
							return x
						end,
					},
					where = function(_: number, y: number, z: number)
						return y > 58 or z < 8
					end,
					fine = 0.3,
					depth = 0.02,
					stitch = 0.05,
					thread = 0xE8A9A6,
				}),
				Plush.plain(make, marks)
			)
		end,
	},
	["plush/dowager_eyes"] = eyes({ 1, 1 }),
	["plush/dowager_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["plush/dowager_eyes_awake"] = eyes({ 0.04, 0.04 }),
	-- An ear as long as a street: up out of her crown, over, and down to the ground along +z, rose inside. The root at the origin.
	["plush/dowager_ear"] = function(make: Any)
		local Shape = make.Shape
		local points = {
			{ 0, -6, -6 },
			{ 0, 8, 2 },
			{ 0, 10, 16 },
			{ 0, -8, 34 },
			{ 0, -34, 48 },
			{ 0, -54, 66 },
			{ 0, -58, 88 },
		}
		local ear = Shape.tube(points, function(t)
			return 7 + 9 * math.sin(math.clamp(t * 1.12, 0, 1) * math.pi) ^ 0.7 + 3 * t
		end, { sides = 12, smooth = 2, colour = FUR, soft = 180 })
		ear:Scale(1.25, 1, 1)
		ear:Split(function(x, _, _, _, ny, nz)
			return -ny * 0.8 - nz * 0.5 - 0.34 - math.abs(x) * 0.012
		end, ROSE)
		return Plush.plain(make, ear)
	end,
	["plush/dowager_paw"] = function(make: Any)
		local Shape = make.Shape
		local paw = Shape.ball(Vector3.new(30, 20, 48), 4, 2.4):Paint(FUR):Move(0, 9, 0)
		for i = -1, 1 do
			paw:Add(Shape.ball(Vector3.new(11, 12, 14), 3):Paint(FUR), i * 9, 7, 19 - math.abs(i) * 3)
			paw:Add(
				Plush.thread(Shape, { { i * 9 - 5, 14, 14 }, { i * 9 - 5, 8, 27 } }, 0.6, 0xE8A9A6),
				0,
				0,
				-math.abs(i) * 3
			)
		end
		return Plush.plain(make, paw:Soft(180))
	end,
	-- One leaf of her coat, 46 long: it lies on the slope and points down. Front +z, the skin of the hill at the origin.
	["plush/dowager_leaf"] = function(make: Any)
		local Shape = make.Shape
		local line = Shape.Outline.smooth({
			{ 0, -30 },
			{ 9, -20 },
			{ 15, -7 },
			{ 16, 5 },
			{ 9, 15 },
			{ 0, 17 },
			{ -9, 15 },
			{ -16, 5 },
			{ -15, -7 },
			{ -9, -20 },
		}, 1)
		local leaf = Shape.slab(line, 3, { puff = 2, rings = 1, colour = LEAF }):Soft(180)
		leaf:Split(function(x, y)
			return Skin.soft(x, y, 13, 6) - 0.3
		end, 0x8FA83E)
		-- Embroidered veins.
		leaf:Add(
			Shape.tube({ { 0, 14, 3.4 }, { 0, -8, 4 }, { 0, -26, 2 } }, 0.8, { sides = 4, colour = VEIN })
		)
		for i = 0, 2 do
			for _, side in { -1, 1 } do
				leaf:Add(
					Shape.tube(
						{ { 0, 8 - i * 9, 3.6 }, { side * (10 - i * 1.6), 13 - i * 10, 2.6 } },
						0.6,
						{ sides = 3, colour = VEIN }
					)
				)
			end
		end
		return Plush.plain(make, leaf:Turn(-42, 0, 0):Move(0, 2, 3))
	end,
	-- The moon she lies under: a golden cushion as a pond, 44 across, a cloud of felt on its rim. The skin of the hill at 0.
	["plush/dowager_moon"] = function(make: Any)
		local Shape = make.Shape
		local moon = Shape.lathe(
			{ { 0, 4.6 }, { 15, 4.8 }, { 18, 8 }, { 22, 6.6 }, { 22.4, 2 }, { 19, -4 }, { 0, -6 } },
			{ sides = 22, smooth = 1, colour = MOON, soft = 180 }
		)
		moon:Split(function(x, _, z)
			return 16 - math.sqrt(x * x + z * z)
		end, 0xFFE08A)
		moon:Add(crescent(Shape, 9, 1.6):Turn(-90, 0, 0), -3, 5.2, 0)
		for i, b in { { 13, 15, 11 }, { 20, 12, 13 }, { 26, 8, 9 }, { 10, 20, 8 } } do
			moon:Add(
				Shape.ball(b[3], 2):Paint(if i == 1 then 0xFFEFEA else 0xFFFFFF):Soft(180),
				b[1],
				8,
				b[2]
			)
		end
		return Plush.plain(make, moon)
	end,
	-- Where it itches a leaf stands on end, 10 high.
	["plush/dowager_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for i = -1, 1 do
			local leaf = Shape.lathe(
				{ { 0, 10, true }, { 1.4, 6 }, { 1.7, 3 }, { 0.6, 0 }, { 0, -1 } },
				{ sides = 6, smooth = 1, colour = if i == 0 then 0x9DB848 else LEAF, soft = 180 }
			):Scale(1, 1 - math.abs(i) * 0.24, 0.4)
			tuft:Add(leaf:Turn(0, 0, -i * 30), i * 1.2, 0, 0)
		end
		return Plush.plain(make, tuft)
	end,
	["plush/dowager_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(1.6, 1.6, 4), 2):Paint(MOON):Soft(180)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.8, 0.5, 3), 2):Paint(ROSE):Turn(0, side * 20, side * 14),
				side * 2.4,
				0.7,
				0
			)
		end
		return Plush.plain(make, fly)
	end,
	-- The smallest blanket of the land: somebody's sock, 9 high, something under it.
	["plush/dowager_sock"] = function(make: Any)
		local Shape = make.Shape
		local sock = Shape.tube({ { 0, 9, -1 }, { 0, 4, -1 }, { 0, 2.4, 1 }, { 0, 2.2, 6 } }, function(t)
			return 2.5 + 0.5 * math.sin(t * math.pi)
		end, { sides = 9, smooth = 2, colour = Plush.CORAL, soft = 180 })
		sock:Split(function(_, y)
			return Skin.saw(y / 1.5) - 0.5
		end, Plush.CREAM)
		sock:Split(function(_, y)
			return y - 7.6
		end, Plush.SKY)
		return Plush.plain(make, sock)
	end,
}
