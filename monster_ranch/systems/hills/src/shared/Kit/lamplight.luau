-- Lamplight asleep, the third Hill of Jelly Lagoon: a furled umbrella of green glass, 150 high, whom everybody takes for the lighthouse. He is
-- afraid of the dark, so his fireflies stay on. All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Shared = script.Parent.Parent
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Skin = require(Shared.Skin)
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

-- As his pet wears them (jellow, form 3).
local GLASS, LIME, YOLK, CREAM, GOLD, MOSS = 0x7CC24A, 0xB9E34C, 0xFFE34A, 0xFFF6CF, 0xF2B92E, 0x5BA653

local EYES = { y = 25, size = 20, apart = 0.98, iris = 0x7A3F1C, pupil = 0.72, ring = 0.43, skin = LIME }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 27, 0, 32 },
		{ -18, 22, 0, 26 },
		{ 18, 22, 0, 26 },
	}, { detail = 6, blend = 0.5, colour = LIME })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

-- The fireflies that circle between his folds: bodies of light, wings of glass.
local function flies(size: number, material: string)
	return function(make: Any)
		local Shape = make.Shape
		local form = Forms.lamplight :: Any
		local light, wing = Shape.new(), Shape.new()
		for i = 0, 17 do
			local a = i * 2.4
			local high = 34 + i * 5.6
			local far = Form.edge(form, a, 0, form.middle[2])
			local c, s = math.cos(a), math.sin(a)
			while far > 2 and Form.top(form, c * far, form.middle[2] + s * far) < high do
				far -= 1
			end
			local x, z = c * (far + 3), form.middle[2] + s * (far + 3)
			light:Add(
				Shape.ball(size * (0.8 + i % 3 * 0.2), 2):Paint(if i % 2 == 0 then 0xFFF27A else 0xFFD84A),
				x,
				high,
				z
			)
			for _, side in { -1, 1 } do
				wing:Add(
					Shape.ball(Vector3.new(size * 0.9, size * 0.12, size * 0.5), 1)
						:Paint(0xFFFFFF)
						:Turn(0, i * 40, side * 24),
					x - s * side * size * 0.6,
					high + size * 0.4,
					z + c * side * size * 0.6
				)
			end
		end
		return { make.Craft.piece(light, material), make.Craft.piece(wing, "SmoothPlastic") }
	end
end

local function lantern(material: string)
	return function(make: Any)
		local Shape = make.Shape
		local lamp = Shape.tube(
			{ { 0, 0, 0 }, { 0, 9, 0 }, { 0.6, 14, 0 }, { 3, 16.4, 0 }, { 5, 14.6, 0 } },
			0.6,
			{ sides = 6, smooth = 2, colour = GOLD, soft = 180 }
		)
		lamp:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 2.4, 1 }, { 3, 0 }, { 0, -0.4 } },
				{ sides = 10, smooth = 1, colour = GOLD, soft = 180 }
			)
		)
		lamp:Add(
			Shape.lathe(
				{ { 0, 3 }, { 2.4, 2 }, { 3.6, -0.6 }, { 4.2, -1 }, { 3.4, -1 }, { 0, 1 } },
				{ sides = 10, smooth = 1, colour = GLASS, soft = 180 }
			),
			5,
			12,
			0
		)
		local light =
			Shape.ball(3.4, 2):Paint(if material == "Neon" then 0xFFF07A else 0x8E9A6A):Move(5, 10.6, 0)
		return {
			make.Craft.piece(lamp, "SmoothPlastic", { reflectance = 0.05 }),
			make.Craft.piece(light, material),
		}
	end
end

return {
	["jelly/lamplight_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.lamplight :: Any
			local cz = form.middle[2]
			local body = Form.mesh(Shape, form, {
				x = 0,
				z = cz,
				rings = 15,
				sides = 40,
				colour = function(_, y)
					return if y < 40
						then Shape.Colour.mix(YOLK, LIME, y / 40)
						else Shape.Colour.mix(LIME, GLASS, math.clamp((y - 40) / 70, 0, 1))
				end,
			})
			-- Furled: every second fold lies in the shade of the one before it.
			body:Split(function(x, y, z)
				return 0.33 - Skin.saw(math.atan2(z - cz, x) / math.pi * 10 + y * 0.012)
			end, 0x5FA63C)
			-- Moss in the folds, where nobody has opened him for a long time.
			body:Split(function(x, y, z)
				local fold = 0.51 - Skin.saw(math.atan2(z - cz, x) / math.pi * 10 + y * 0.012)
				return math.min(fold, 0.1 + 0.5 * Skin.soft(x + z, y, 24, 4), (y - 24) / 20)
			end, MOSS)
			-- His ribs, with a golden knob at the end of each.
			local ribs = Shape.new()
			for i = 0, 9 do
				local points = {}
				for n = 0, 7 do
					local high = 13 + n * 18.6
					local a = i / 10 * 2 * math.pi - high * 0.0188 + 0.314
					local c, s = math.cos(a), math.sin(a)
					local far = Form.edge(form, a, 0, cz)
					while far > 1 and Form.top(form, c * far, cz + s * far) < high do
						far -= 0.5
					end
					points[n + 1] = { c * far, high, cz + s * far }
				end
				ribs:Add(Shape.tube(points, function(t)
					return 2 - 0.8 * t
				end, { sides = 4, smooth = 1, colour = GOLD, soft = 180 }))
				local p = points[1]
				local a = math.atan2(p[3] - cz, p[1])
				ribs:Add(
					Shape.ball(9, 2):Paint(GOLD):Soft(180),
					p[1] + math.cos(a) * 3,
					9,
					p[3] + math.sin(a) * 3
				)
			end
			-- The strap that keeps him shut, and the knob on his tip.
			local strap = {}
			for i = 0, 17 do
				local a = i / 18 * 2 * math.pi
				local high = 84 + math.sin(a) * 3
				local far = 50
				while far > 2 and Form.top(form, math.cos(a) * far, cz + math.sin(a) * far) < high do
					far -= 0.5
				end
				strap[i + 1] = { math.cos(a) * (far + 1), high, cz + math.sin(a) * (far + 1) }
			end
			ribs:Add(
				Shape.tube(strap, 4, { closed = true, sides = 6, smooth = 1, colour = YOLK, soft = 180 })
			)
			ribs:Add(
				Shape.lathe(
					{ { 0, 20 }, { 2.6, 13 }, { 6, 8 }, { 4, 3 }, { 8, -1 }, { 7, -6 }, { 0, -8 } },
					{ sides = 12, smooth = 1, colour = GOLD, soft = 180 }
				),
				0,
				146,
				cz
			)
			return Goo.glaze(make, body, ribs, { unit = 60, glow = 0xFFF6A0, gloss = 6 })
		end,
	},
	["jelly/lamplight_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			head:Paint(function(_, y)
				return Shape.Colour.mix(YOLK, LIME, math.clamp((y - 4) / 40, 0, 1))
			end)
			local marks = Shape.new()
			local z = plain:Front(0, 14) or 30
			marks:Add(Goo.mouth(Shape, 12, 6.6):Turn(10, 0, 0), 0, 15.6, z + 0.9)
			for _, side in { -1, 1 } do
				Goo.on(plain, Goo.disc(Shape, 12, 7.4, 0xFF9E8A, 14), side * 28, 13.6, marks, 0.7)
			end
			-- The hem of his bell under his chin, and two frills more.
			for row = 0, 1 do
				local hem = {}
				for i = 0, 20 do
					local a = math.rad(-24 + i * 11.4)
					local far = 37 + row * 7 + (if i % 2 == 0 then 2.4 else -1.6)
					hem[i + 1] = {
						math.cos(a) * far,
						7 - row * 4 + (if i % 2 == 0 then -1.6 else 1.4),
						math.sin(a) * far * 0.86,
					}
				end
				marks:Add(
					Shape.tube(
						hem,
						4.6,
						{ sides = 6, smooth = 1, colour = if row == 0 then YOLK else CREAM, soft = 180 }
					)
				)
			end
			return Goo.glaze(make, head, marks, { unit = 60, glow = 0xFFF6A0, gloss = 3 })
		end,
	},
	["jelly/lamplight_eyes"] = eyes({ 1, 1 }),
	["jelly/lamplight_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["jelly/lamplight_eyes_awake"] = eyes({ 0.02, 0.02 }),
	["jelly/lamplight_glow"] = flies(4, "SmoothPlastic"),
	["jelly/lamplight_glow_awake"] = flies(6, "Neon"),
	-- A tendril with a knob of light that stands up when he hears something. The root at the origin.
	["jelly/lamplight_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.tube({ { 0, -4, 0 }, { 2, 9, 1 }, { 8, 19, 2 }, { 17, 22, 3 } }, function(t)
			return 3.4 - 1.4 * t
		end, { sides = 7, smooth = 2, colour = GLASS, soft = 180 })
		ear:Add(Shape.ball(9, 3):Paint(YOLK):Soft(180), 19, 22, 3)
		return Goo.glaze(make, ear, nil, { unit = 24, gloss = 1 })
	end,
	-- His tendrils lie before him in the sand, a knob at the end of each.
	["jelly/lamplight_paw"] = function(make: Any)
		local Shape = make.Shape
		local paw = Shape.new()
		for i = -2, 2 do
			local x = i * 9
			paw:Add(
				Shape.tube(
					{ { x * 0.4, 8, -16 }, { x * 0.8, 4, 0 }, { x * 1.1, 4, 14 - math.abs(i) * 3 } },
					function(t)
						return 3.6 - 0.8 * t
					end,
					{ sides = 6, smooth = 2, colour = if i % 2 == 0 then LIME else GLASS, soft = 180 }
				)
			)
			paw:Add(Shape.ball(9.6, 2):Paint(YOLK):Soft(180), x * 1.15, 4.4, 17 - math.abs(i) * 3)
		end
		return Goo.glaze(make, paw, nil, { unit = 30, gloss = 1 })
	end,
	-- His handle lies in the surf as a quay; boats have been tied to it. The ground at 0.
	["jelly/lamplight_handle"] = function(make: Any)
		local Shape = make.Shape
		local points = {}
		for i, p in Forms.lamplight.arms[1].ridge.points do
			points[i] = { p[1], p[2] - 9, p[3] }
		end
		local handle = Shape.tube(points, 10, { sides = 10, smooth = 2, colour = YOLK, soft = 180 })
		local last = points[#points]
		handle:Add(Shape.ball(22, 3):Paint(GOLD):Soft(180), last[1], last[2], last[3])
		for i = 0, 2 do -- moss on the wood, and a rope round it
			local p = points[2 + i * 2]
			handle:Add(Shape.ball(Vector3.new(17, 7, 14), 2):Paint(MOSS):Soft(180), p[1], p[2] + 7.6, p[3])
		end
		return Goo.glaze(make, handle, nil, { unit = 40, glow = 0xFFF0A0, gloss = 3 })
	end,
	-- Where it itches small lights go on, 10 high.
	["jelly/lamplight_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for i = -1, 1 do
			local long = 9 - math.abs(i) * 2.4
			tuft:Add(
				Shape.tube(
					{ { i * 0.6, 0, 0 }, { i * 1.4, long * 0.6, 0 }, { i * 3, long, 0 } },
					0.5,
					{ sides = 5, smooth = 1, colour = LIME }
				)
			)
			tuft:Add(Shape.ball(2.8, 2):Paint(if i == 0 then YOLK else 0xFFB0D8):Soft(180), i * 3, long, 0)
		end
		return { make.Craft.piece(tuft, "SmoothPlastic") }
	end,
	["jelly/lamplight_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(2.4, 2.4, 3.4), 2):Paint(0xFFE86A):Soft(180)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.4, 0.4, 2.2), 2):Paint(0xF4FFE0):Turn(0, side * 18, side * 16),
				side * 2.4,
				0.9,
				0.4
			)
		end
		return { make.Craft.piece(fly, "SmoothPlastic") }
	end,
	-- A lamp for the night, 16 high: out, and on. He is under the one that is on.
	["jelly/lamplight_lamp"] = lantern("SmoothPlastic"),
	["jelly/lamplight_lamp_on"] = lantern("Neon"),
}
