-- Burble asleep, the first Hill of Jelly Lagoon: she carries a little sea on her back and a wave for a mane, laughs in her sleep, and is sure
-- she never sleeps. All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Shared = script.Parent.Parent
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Skin = require(Shared.Skin)
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

-- As her pet wears them (bubblin, form 3).
local SEA, DEEP, PALE, FOAM = 0x4CCBE0, 0x1E9CC4, 0xA6EEF2, 0xFFFFFF
local CORAL, PEARL, GRASS, SAND = 0xFF7A3D, 0xFFE9DC, 0x86DC6A, 0xFFE3A8

local EYES = { y = 31, size = 19, apart = 1.24, iris = 0x6A3418, pupil = 0.72, ring = 0.43, skin = SEA }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 29, 0, 33 },
		{ -20, 24, 4, 27 },
		{ 20, 24, 4, 27 },
	}, { detail = 6, blend = 0.5, colour = SEA })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

-- A branch of coral: a stem, twigs left and right, a pearl on every end.
local function branch(Shape: Any, long: number): Any
	local out = Shape.tube({ { 0, 0, 0 }, { 0, long * 0.5, 0 }, { 0, long, 0 } }, function(t)
		return long * (0.105 - 0.04 * t)
	end, { sides = 6, smooth = 1, colour = CORAL, soft = 180 })
	out:Add(Shape.ball(long * 0.2, 2):Paint(PEARL), 0, long, 0)
	for i = 0, 3 do
		local side = if i % 2 == 0 then 1 else -1
		local y = long * (0.32 + i * 0.15)
		local x, up = side * long * (0.3 - i * 0.03), long * 0.2
		out:Add(Shape.tube({ { 0, y, 0 }, { x * 0.6, y + up * 0.3, 0 }, { x, y + up, 0 } }, function(t)
			return long * (0.06 - 0.015 * t)
		end, { sides = 5, smooth = 1, colour = CORAL, soft = 180 }))
		out:Add(Shape.ball(long * 0.15, 2):Paint(PEARL), x, y + up, 0)
	end
	return out
end

return {
	["jelly/burble_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.burble :: Any
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 13,
				sides = 40,
				colour = function(_, y)
					return Shape.Colour.mix(PALE, SEA, math.clamp((y - 4) / 34, 0, 1))
				end,
			})
			-- Meadow has grown over her; at its hem it is wet and darker.
			body:Split(function(x, y, z)
				return if z > 46 then -9 else y - 47 - 5 * Skin.soft(x, z, 22, 5)
			end, 0x5FC45C)
			body:Split(function(x, y, z)
				return if z > 44 then -9 else y - 51 - 5 * Skin.soft(x, z, 22, 5)
			end, GRASS)
			-- Her toes, and pearls of water down her sides.
			for _, foot in { { -62, 46, -40 }, { 62, 46, 40 }, { -62, -76, -80 }, { 62, -76, 80 } } do
				for i = -1, 1 do
					local a = math.rad(foot[3] + i * 24)
					body:Add(
						Shape.ball(Vector3.new(13, 11, 13), 3):Paint(CORAL):Soft(180),
						foot[1] + math.sin(a) * 21,
						4,
						foot[2] + math.cos(a) * 21
					)
				end
			end
			for i, p in Skin.contour(Form, form, 32, 0.2, 0.2 + 2 * math.pi, 17) do
				if i % 3 > 0 then
					body:Add(
						Shape.ball(Vector3.new(6, 6, 6) * (1 + i % 4 * 0.3), 2)
							:Paint(if i % 3 == 1 then PALE else DEEP)
							:Soft(180),
						p[1],
						p[2] + i % 5 * 2 - 6,
						p[3]
					)
				end
			end
			return Goo.glaze(make, body, nil, { unit = 60, glow = 0xC9F7EE, gloss = 5 })
		end,
	},
	["jelly/burble_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			head:Split(function(_, y, z)
				return if z < 0 then -9 else 13 - y
			end, PALE)
			local marks = Shape.new()
			-- She laughs in her sleep, with her mouth open.
			local z = plain:Front(0, 19) or 32
			marks:Add(Goo.mouth(Shape, 17, 9):Turn(9, 0, 0), 0, 21, z + 0.8)
			for _, side in { -1, 1 } do
				Goo.on(plain, Goo.disc(Shape, 13, 8, 0xFF9A5C, 14), side * 33, 19, marks, 0.7)
				Goo.on(plain, Goo.disc(Shape, 2.6, 2, DEEP, 8), side * 3.4, 26.4, marks, 0.5)
				for i = 0, 2 do -- freckles of light
					Goo.on(
						plain,
						Goo.disc(Shape, 3.4 - i * 0.7, 3.4 - i * 0.7, 0xE8FFFF, 8),
						side * (12 + i * 7),
						48 - i * 3,
						marks,
						0.5
					)
				end
			end
			return Goo.glaze(make, head, marks, { unit = 60, glow = 0xC9F7EE, gloss = 3 })
		end,
	},
	["jelly/burble_eyes"] = eyes({ 1, 1 }),
	["jelly/burble_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["jelly/burble_eyes_awake"] = eyes({ 0.02, 0.02 }),
	-- Her gills: three branches of coral out of one cheek, towards +x. The root at the origin.
	["jelly/burble_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.new()
		ear:Add(branch(Shape, 40):Turn(0, 0, -44))
		ear:Add(branch(Shape, 44):Turn(0, 0, -78), 1, -8, 1)
		ear:Add(branch(Shape, 34):Turn(0, 0, -108), 0, -17, 0)
		return Goo.glaze(make, ear, nil, { unit = 40, gloss = 0 })
	end,
	["jelly/burble_paw"] = function(make: Any)
		local Shape = make.Shape
		local paw = Shape.puff(
			{ { 0, 9, -8, 15 }, { 0, 7, 8, 13 } },
			{ detail = 5, blend = 0.5, colour = SEA }
		)
		for i = -1, 1 do
			paw:Add(Shape.ball(Vector3.new(11, 10, 12), 3):Paint(CORAL), i * 9, 5, 18 - math.abs(i) * 3)
		end
		return Goo.glaze(make, paw:Soft(180), nil, { unit = 30, gloss = 2 })
	end,
	-- The wave that is her mane: out of her back, up, and over her brow; the goldfish rides it on a board. The ground at 0.
	["jelly/burble_wave"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local wave = Shape.new()
			local tint = { DEEP, 0x35B6D6, SEA, 0x7FDDEA, SEA, 0x35B6D6, DEEP }
			for i, colour in tint do
				local u = (i - 4) / 3
				local x, low = u * 23, 14 * u * u
				wave:Add(Shape.tube({
					{ x * 1.25, 50, -16 },
					{ x * 1.2, 78 - low * 0.5, -12 },
					{ x * 1.1, 104 - low, 2 },
					{ x, 118 - low, 24 },
					{ x, 116 - low, 44 },
					{ x, 104 - low, 53 },
					{ x, 95 - low, 48 },
				}, function(t)
					return 13 - 7 * t
				end, { sides = 8, smooth = 2, colour = colour, soft = 180 }))
			end
			-- Foam where it breaks.
			for i = 0, 22 do
				local u = (i % 8 - 3.5) / 3.5
				local row = i // 8
				local at = ({ { 121, 25 }, { 116, 46 }, { 103, 57 } })[row + 1]
				wave:Add(
					Shape.ball(11 + (i * 5) % 4 * 1.7, 2)
						:Paint(if i % 5 == 0 then 0xDDF8FF else FOAM)
						:Soft(180),
					u * 27 + row * 1.5,
					at[1] - 14 * u * u + (i * 7) % 3,
					at[2] + (i * 3) % 4 - 1
				)
			end
			-- The goldfish. It has never fallen off.
			local fish = Shape.ball(Vector3.new(7, 8, 13), 3):Paint(0xFF8A2A):Soft(180)
			fish:Add(Shape.ball(Vector3.new(2, 9, 6), 2):Paint(0xFFB347):Soft(180), 0, 1.6, -8.4)
			fish:Add(Shape.ball(Vector3.new(1.6, 6, 6), 2):Paint(0xFFB347):Soft(180), 0, 5, -1)
			for _, side in { -1, 1 } do
				fish:Add(Shape.ball(2.4, 2):Paint(0xFFFFFF), side * 2.6, 1.4, 4)
				fish:Add(Shape.ball(1.5, 2):Paint(0x1B1B2F), side * 3.2, 1.4, 4.8)
			end
			local board = Shape.ball(Vector3.new(9, 1.8, 24), 3, 2.2):Paint(0xFF5FA2):Soft(180)
			board:Split(function(x)
				return 1 - math.abs(x)
			end, 0xFFF2C4)
			board:Add(fish, 0, 5, 0)
			wave:Add(board:Turn(34, 0, 9), 4, 124, 36)
			return Goo.glaze(make, wave, nil, { unit = 60, glow = 0xC9F7EE, gloss = 4 })
		end,
	},
	-- Her tail: a fan one can look through, with a frill of coral. Upright, along -z. The root at the origin.
	["jelly/burble_fan"] = function(make: Any)
		local Shape = make.Shape
		local fan = Shape.new()
		local hem = {}
		for i = 0, 8 do
			local a = math.rad(-22 + i * 15)
			local far = 40 + 8 * math.sin(i / 8 * math.pi)
			local y, z = math.sin(a) * far, -math.cos(a) * far
			hem[i + 1] = { if i % 2 == 0 then 3 else -3, y, z }
			fan:Add(Shape.tube({ { 0, 0, 4 }, { 0, y * 0.5, z * 0.5 }, { 0, y, z } }, function(t)
				return 4 + 3.4 * t
			end, { sides = 6, smooth = 1, colour = if i % 2 == 0 then SEA else PALE, soft = 180 }))
		end
		fan:Scale(0.7, 1, 1)
		fan:Add(Shape.tube(hem, 4.6, { sides = 6, smooth = 2, colour = CORAL, soft = 180 }))
		return Goo.glaze(make, fan, nil, { unit = 40, glow = 0xFFD2B8, gloss = 1 })
	end,
	-- The little sea on her back, 64 across: a beach, the water, an island. The skin of the hill at 0.
	["jelly/burble_sea"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local sea = Shape.lathe(
				{ { 0, 3 }, { 21, 3.4 }, { 25, 5 }, { 30, 4.6 }, { 33, 1 }, { 31, -7 }, { 0, -10 } },
				{ sides = 26, smooth = 1, colour = SAND, soft = 180 }
			)
			sea:Split(function(x, _, z)
				return 24 + 1.6 * Skin.soft(x, z, 7, 3) - math.sqrt(x * x + z * z)
			end, 0xE9FFFF)
			sea:Split(function(x, _, z)
				return 22.4 + 1.6 * Skin.soft(x, z, 7, 3) - math.sqrt(x * x + z * z)
			end, 0x2FC3E6)
			sea:Add(
				Shape.lathe(
					{ { 0, 6 }, { 5, 5.4 }, { 8.6, 3 }, { 9.4, 2 } },
					{ sides = 14, smooth = 1, colour = SAND, soft = 180 }
				),
				-8,
				0,
				-7
			)
			-- The palm, bent by a wind that blows only here.
			local palm = Shape.tube({ { 0, 4, 0 }, { 1.4, 13, 0 }, { 5, 22, 1 }, { 10, 29, 1 } }, function(t)
				return 1.7 - 0.6 * t
			end, { sides = 7, smooth = 2, colour = 0xC98A4B, soft = 180 })
			Goo.around(7, function(a, i)
				local c, s = math.cos(a), math.sin(a)
				palm:Add(
					Shape.tube(
						{ { 10, 29, 1 }, { 10 + c * 7, 32, 1 + s * 7 }, { 10 + c * 14, 26, 1 + s * 14 } },
						function(t)
							return 2.2 - 1.8 * t
						end,
						{
							sides = 4,
							smooth = 2,
							colour = if i % 2 == 0 then 0x3FBF5F else 0x66D66B,
							soft = 180,
						}
					)
				)
			end)
			for i = 0, 2 do
				palm:Add(
					Shape.ball(3, 2):Paint(0x8A5228),
					10 + math.cos(i * 2.1) * 1.8,
					27.4,
					1 + math.sin(i * 2.1) * 1.8
				)
			end
			sea:Add(palm, -8, 0, -7)
			-- Small waves run round and round.
			for i = 0, 2 do
				local points = {}
				for n = 0, 7 do
					local a = i * 2.1 + n * 0.16
					points[n + 1] = { math.cos(a) * 16.5, 3.6, math.sin(a) * 16.5 }
				end
				sea:Add(Shape.tube(points, function(t)
					return 0.3 + 1.1 * math.sin(t * math.pi)
				end, { sides = 4, colour = FOAM }))
			end
			return { make.Craft.piece(sea, "SmoothPlastic", { reflectance = 0.04 }) }
		end,
	},
	-- A chest with what she has found; it leans against her side, 30 wide, and its lid does not quite shut.
	["jelly/burble_chest"] = function(make: Any)
		local Shape = make.Shape
		local WOOD, IRON = 0xA8663A, 0xFFC94A
		local chest = Shape.box(Vector3.new(30, 15, 20)):Paint(WOOD):Move(0, 6, 0)
		local half = { { -10, 0 } }
		for i = 0, 6 do
			local a = math.pi - i / 6 * math.pi
			half[i + 2] = { math.cos(a) * 10.4, math.sin(a) * 8 }
		end
		half[9] = { 10, 0 }
		table.remove(half, 1)
		local lid = Shape.slab(half, 30.8, { colour = 0xBC7845 }):Turn(0, 90, 0)
		chest:Add(lid:Move(0, 0, 10):Turn(-14, 0, 0):Move(0, 14.4, -10))
		for i = 0, 8 do -- pearls and coins
			chest:Add(
				Shape.ball(4 + i % 3, 2):Paint(({ 0xFFFFFF, 0xFF8FC0, 0x8FE8FF })[i % 3 + 1]):Soft(180),
				-11 + i * 2.8,
				14 + (i * 5) % 3 * 0.6,
				5 + (i * 7) % 4
			)
		end
		for _, x in { -11, 11 } do
			chest:Add(Shape.box(Vector3.new(2.6, 15.6, 20.8)):Paint(IRON):Move(x, 6, 0))
		end
		chest:Add(Shape.box(Vector3.new(6, 7, 1.6)):Paint(IRON):Move(0, 9, 10.6))
		return { make.Craft.piece(chest, "SmoothPlastic", { reflectance = 0.04 }) }
	end,
	-- Where it itches bubbles come up, 10 high.
	["jelly/burble_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for i, b in
			{ { 0, 2, 0, 4.6 }, { 1.4, 5.4, 0.6, 3 }, { -1.2, 7.4, -0.4, 2.2 }, { 0.4, 9.4, 0.2, 1.4 } }
		do
			tuft:Add(
				Shape.ball(b[4], 2):Paint(if i % 2 == 0 then 0xFFFFFF else 0x9BEFFF):Soft(180),
				b[1],
				b[2],
				b[3]
			)
		end
		return Goo.glaze(make, tuft, nil, { unit = 8, gloss = 1 })
	end,
	-- They slept in her sea: small fish that have learned to fly.
	["jelly/burble_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(1.8, 2.4, 4), 2):Paint(0xFF8A2A):Soft(180)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.4, 0.5, 2.4), 2):Paint(0xFFD27A):Turn(0, side * 18, side * 14),
				side * 2.4,
				0.6,
				0
			)
		end
		fly:Add(Shape.ball(Vector3.new(0.6, 2.8, 1.8), 1):Paint(0xFFB347), 0, 0.2, -2.6)
		return { make.Craft.piece(fly, "SmoothPlastic") }
	end,
}
