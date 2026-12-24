-- Posy asleep: a hare on her back in her own flower beds, two soles towards you. Front +z, the ground at 0, 1 = 1 stud.
local Form = require(script.Parent.Parent.Form)
local Forms = require(script.Parent.Parent.Forms)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local soft, toon = Skin.soft, Skin.toon
local GRASS, FRESH, DEEP = 0x63C945, 0x8FE055, 0x45AE40
local PETAL, PALE, ROSE, LEAF, CREAM = 0xF78FBE, 0xFFD2E4, 0xE0609C, 0xA4D63C, 0xF8E6D2 -- as her pet wears them (budling, form 4)
local GOLD = 0xFFC83C

local EYES = { y = 29, size = 20, apart = 0.84, iris = 0x4DB548, skin = LEAF }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 32, 0, 34 },
		{ -20, 21, 13, 25 },
		{ 20, 21, 13, 25 },
		{ 0, 15, 26, 16 },
	}, { detail = 6, blend = 0.5, colour = PETAL })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

return {
	["toon/posy_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.posy :: Any
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 13,
				sides = 40,
				colour = function(_, y, z)
					local green = Shape.Colour.mix(GRASS, FRESH, math.clamp((y - 40) / 80, 0, 0.6))
					-- Her belly is warm from below, as if the meadow shone back: one sees it from afar.
					local warm = math.clamp(1 - y / 62, 0, 1) * math.clamp((z + 10) / 50, 0, 1)
					return Shape.Colour.mix(green, 0xF4E27A, 0.55 * warm)
				end,
			})
			-- Round her foot cushions of moss, and between them tufts of her own fur.
			for i = 0, 21 do
				local a = i / 22 * 2 * math.pi
				local far = Form.edge(form, a, form.middle[1], form.middle[2])
				local x, z = form.middle[1] + math.cos(a) * far, form.middle[2] + math.sin(a) * far
				if i % 4 == 3 then
					for k = -1, 1 do
						local lock = Shape.lathe(
							{ { 0, 15 - math.abs(k) * 4, true }, { 3.4, 5 }, { 4.4, -3 }, { 0, -5 } },
							{ sides = 6, smooth = 1, colour = PETAL }
						)
						body:Add(
							lock:Turn(-16, 0, k * -30):Turn(0, 90 - math.deg(a), 0),
							x - math.sin(a) * k * 6,
							2,
							z + math.cos(a) * k * 6
						)
					end
				else
					local wide = 25 + (i * 7 % 3) * 5
					local cushion = Shape.ball(Vector3.new(wide, 15 + (i % 3) * 3, 19), 2)
						:Paint(if i % 3 == 0 then FRESH elseif i % 3 == 1 then GRASS else DEEP)
					body:Add(cushion:Turn(0, 90 - math.deg(a), 0), x, 1, z)
				end
			end
			return toon(make, body, 120, 0.7)
		end,
	},
	["toon/posy_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			-- A hood of petals: the face looks out of it, leaf green, the muzzle and the cheeks pale.
			head:Split(function(x, y, z)
				return if z < 2 then -1 else 1 - math.sqrt((x / 34) ^ 2 + ((y - 25) / 29) ^ 2)
			end, LEAF)
			head:Split(function(x, y, z)
				return if z < 4 then -1 else 17 + 9 * math.exp(-(x / 7) ^ 2) - y
			end, CREAM)
			head:Split(function(x, y, z)
				return math.min(-z + 4, y - 26 + 6 * soft(x, z, 13, 3)) -- moss on the back of her head
			end, GRASS)
			-- The petals of the hood stand up before her ears, and in the middle sits the golden heart of the flower she is.
			for i = -2, 2 do
				local petal = Shape.ball(Vector3.new(19, 30, 8), 2, 2.2)
					:Paint(if i % 2 == 0 then PETAL else ROSE)
				petal:Split(function(_, y)
					return y - 5
				end, PALE)
				petal:Move(0, 12, 0):Turn(-14, 0, i * -24)
				head:Add(petal, i * 9, 59 - math.abs(i) * 4, 16 - math.abs(i) * 4)
			end
			local heart = Shape.ball(Vector3.new(19, 17, 12), 3):Paint(GOLD)
			heart:Split(function(x, y)
				return Skin.saw((x + y) / 2.2) * Skin.saw((x - y) / 2.2) - 0.5
			end, 0xE88A1C)
			head:Add(heart, 0, 61, 22)
			-- Her collar: two rows of petals under the chin, over the beds.
			for row = 0, 1 do
				for i = 0, 6 do
					local a = math.rad(-6 + i * 30 + row * 12)
					local petal = Shape.ball(Vector3.new(28, 8, 28), 1, 2.2)
						:Paint(if (i + row) % 2 == 0 then PETAL else ROSE)
					petal:Split(function(_, _, z)
						return z - 5
					end, PALE)
					petal:Move(0, 0, 12):Turn(24 + row * 16, 0, 0):Turn(0, 90 - math.deg(a), 0)
					head:Add(
						petal,
						math.cos(a) * (27 + row * 5),
						4 - row * 6,
						6 + math.sin(a) * (22 + row * 6)
					)
				end
			end
			return toon(
				make,
				head,
				70,
				0.7,
				Skin.marks(Shape, plain, {
					nose = { y = 21.6, wide = 6, tall = 4, colour = 0xE86A9A },
					mouth = { y = 16.4, wide = 20, drop = 4.2, thick = 0.75 },
					blush = { x = 24, y = 14.5, size = 7, colour = 0xEE7F9C },
				})
			)
		end,
	},
	["toon/posy_eyes"] = eyes({ 1, 1 }),
	["toon/posy_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["toon/posy_eyes_awake"] = eyes({ 0.06, 0.06 }),
	-- As tall as a poplar and as slim, pale, the tip dipped in pink; its root at the origin.
	["toon/posy_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.lathe(
			{ { 0, 92, true }, { 9, 78 }, { 17, 52 }, { 14, 20 }, { 8, 0 }, { 0, -12 } },
			{ sides = 10, smooth = 2, colour = CREAM }
		)
		ear:Scale(1.15, 1, 0.55)
		ear:Split(function(x, y)
			return y - 52 + math.abs(x) * 0.8 - 8 * Skin.saw(x / 5)
		end, PETAL)
		ear:Split(function(x, y)
			return y - 72 + math.abs(x) * 0.8
		end, ROSE)
		return toon(make, ear, 50, 0.7)
	end,
	-- Her tail: a dandelion clock, 46 across, on the meadow behind her. Its middle at the origin.
	["toon/posy_clock"] = function(make: Any)
		local Shape = make.Shape
		local clock = Shape.ball(20, 2):Paint(0xE9DFC4)
		for i = 0, 43 do
			local up = 1 - (i + 0.5) / 44 * 1.7
			local far, a = math.sqrt(math.max(0, 1 - up * up)), i * 2.4
			local way = Vector3.new(math.cos(a) * far, up, math.sin(a) * far)
			local star = Shape.lathe(
				{ { 0, 2.4, true }, { 5.4, 3.4 }, { 1, 0 }, { 0.6, -14 } },
				{ sides = 6, colour = 0xFFFDF6 }
			)
			clock:Add(
				star,
				CFrame.lookAt(Vector3.zero, way) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, 21, 0)
			)
		end
		return {
			make.Craft.piece(
				clock:Shade({ top = 0.1, bottom = 0.1, hollow = 0.4, contact = 0, edge = 0 }),
				"SmoothPlastic"
			),
		}
	end,
	-- A sole as high as a house, heel down, toes up.
	["toon/posy_paw"] = function(make: Any)
		local Shape = make.Shape
		local sole = Shape.ball(Vector3.new(44, 66, 30), 4, 2.3):Paint(CREAM):Move(0, 31, 0)
		for i = -1, 1 do
			sole:Add(Shape.ball(Vector3.new(16, 18, 22), 2):Paint(CREAM), i * 14, 60 - math.abs(i) * 5, 2)
			sole:Add(
				Shape.ball(Vector3.new(9.5, 10.5, 7), 2):Paint(0xFF9EBB),
				i * 14,
				60 - math.abs(i) * 5,
				12.5
			)
		end
		sole:Add(Shape.ball(Vector3.new(25, 27, 8), 3, 2.3):Paint(0xFF9EBB), 0, 26, 13.5)
		return toon(make, sole, 50, 0.7)
	end,
	-- Where it itches daisies shoot up, on stalks that tickle. 10 high.
	["toon/posy_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for _, one in { { 0, 8.4, 0 }, { -2, 6, 22 }, { 2.2, 5.4, -24 } } do
			local stalk = Shape.lathe(
				{ { 0.35, one[2], true }, { 0.6, 0 }, { 0, -1 } },
				{ sides = 4, colour = DEEP }
			)
			local bloom = Shape.lathe(
				{ { 0, 0.5, true }, { 2.4, 0.9 }, { 2.7, 0.2 }, { 0, -0.5 } },
				{ sides = 7, colour = PETAL }
			)
			bloom:Add(Shape.ball(Vector3.new(2, 1.5, 2), 1):Paint(GOLD), 0, 0.8, 0)
			stalk:Add(bloom:Turn(24, 0, 0), 0, one[2], 0)
			tuft:Add(stalk:Turn(0, 0, one[3]), one[1], 0, 0)
		end
		return toon(make, tuft, 10, 0.35)
	end,
	-- Butterflies, not birds. Front +z.
	["toon/posy_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(0.7, 0.7, 2.8), 2):Paint(0x5A3A7A)
		for _, side in { -1, 1 } do
			for _, wing in { { 2.1, 0.7, PETAL }, { 1.5, -1, GOLD } } do
				fly:Add(
					Shape.ball(Vector3.new(wing[1] * 1.5, 0.3, wing[1] * 1.3), 1)
						:Paint(wing[3])
						:Turn(0, 0, side * 26),
					side * 1.5,
					0.5,
					wing[2]
				)
			end
		end
		return toon(make, fly, 6, 0.16)
	end,
	-- One of twelve, and in one of them somebody sneezes. 9 high: six petals that keep it shut.
	["toon/posy_tulip"] = function(make: Any)
		local Shape = make.Shape
		local tulip = Shape.ball(Vector3.new(4.6, 5, 4.6), 2):Paint(ROSE):Move(0, 5, 0)
		for i = 0, 5 do
			local outer = i % 2 == 0
			local petal = Shape.lathe(
				{ { 0, 3.9, true }, { 1.3, 2.4 }, { 2.1, 0 }, { 1.5, -2.2 }, { 0, -3 } },
				{ sides = 8, smooth = 1, colour = if outer then PETAL else ROSE }
			)
			petal:Scale(1, 1, 0.36)
			petal:Split(function(x, y)
				return y - 1.7 + math.abs(x) * 0.7
			end, PALE)
			local a = i * 60
			local far = if outer then 2.1 else 1.8
			petal:Turn(-9, 0, 0):Turn(0, a, 0)
			tulip:Add(petal, math.sin(math.rad(a)) * far, 5.1, math.cos(math.rad(a)) * far)
		end
		tulip:Add(
			Shape.tube({ { 0, 0, 0 }, { 0.3, 1.2, 0 }, { 0, 2.6, 0 } }, 0.5, { sides = 5, colour = DEEP })
		)
		for _, side in { -1, 1 } do
			local leaf = Shape.ball(Vector3.new(1.8, 6.5, 0.6), 2):Paint(FRESH)
			tulip:Add(leaf:Turn(0, 0, side * -34), side * 2.4, 2.4, 0.6)
		end
		return toon(make, tulip, 9, 0.3)
	end,
	-- A step of her garden, 40 long: a round lip of turf that grows out of her and sinks in again at the back, earth under it, blossoms that
	-- hang over the edge. Front +z; the skin of the hill goes through the origin. Forms.luau lays them round her.
	["toon/posy_bed"] = function(make: Any)
		local Shape = make.Shape
		local bed = Shape.ball(Vector3.new(42, 17, 34), 3, 2.4):Paint(GRASS):Move(0, -5, -6)
		bed:Split(function(x, y, z)
			return -5.5 + 1.6 * soft(x, z, 9, 5) - y
		end, 0x9A5F38)
		local colours = { ROSE, 0xFFFDF5, 0xA98BFF, PETAL, GOLD, 0xFFFDF5, ROSE, 0xA98BFF, PETAL }
		for i, colour in colours do
			local u = (i - 5) / 4
			local hang = i % 2 == 0 -- every other one looks down over the edge
			local size = 6.6 + (i * 5 % 3)
			local bloom = Shape.lathe(
				{ { 0, 1.2, true }, { size * 0.42, 2.4 }, { size * 0.6, 0.8 }, { 0, -2 } },
				{
					sides = 10,
					colour = colour,
					wave = function(b: number)
						return 1 + 0.16 * math.cos(b * 5)
					end,
				}
			)
			bloom:Add(Shape.ball(size * 0.34, 1):Paint(if colour == GOLD then ROSE else GOLD), 0, 1.7, 0)
			local round = 1 - u * u * 0.45
			bed:Add(
				bloom:Turn(if hang then 74 else 22, u * 26, 0),
				u * 17,
				if hang then -1.5 else 3.2,
				if hang then 10.6 * round else 4.5 * round
			)
		end
		return toon(make, bed, 34, 0.5)
	end,
}
