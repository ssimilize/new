-- Aunt Pancake asleep, the second Hill of Jelly Lagoon: a ray that thinks nobody has noticed that she is no island, with her own weather under
-- a dome. All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Shared = script.Parent.Parent
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Skin = require(Shared.Skin)
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

-- As her pet wears them (tempestray, form 3).
local BLUE, NIGHT, BELLY, ROSE, BOLT = 0x2F74EA, 0x1E4FC4, 0xF1ECF2, 0xF59AC8, 0xFFC928
local CURL, GRASS, SAND = 0x9FD0EE, 0x9BE07A, 0xFFE3A8

local EYES = { y = 21, size = 20, apart = 1.02, iris = 0xC2601E, pupil = 0.72, ring = 0.43, skin = BLUE }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 19, 0, 28 },
		{ -20, 19, -4, 24 },
		{ 20, 19, -4, 24 },
	}, { detail = 6, blend = 0.5, colour = BLUE })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

local ZACK = { { 2, 12 }, { -8, -1 }, { -1, -1 }, { -4, -13 }, { 8, 2 }, { 1, 2 }, { 7, 12 } }

return {
	["jelly/pancake_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.pancake :: Any
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 10,
				sides = 44,
				colour = function(x, y)
					local out = math.clamp((math.abs(x) - 50) / 60, 0, 1)
					return Shape.Colour.mix(
						Shape.Colour.mix(BELLY, BLUE, math.clamp((y - 3) / 9, 0, 1)),
						CURL,
						out * 0.8
					)
				end,
			})
			-- A beach, and behind it meadow: this is an island, anybody can see that.
			body:Split(function(x, y, z)
				return if z > 34 then -9 else y - 17 - 3 * Skin.soft(x, z, 20, 5) - math.abs(x) * 0.02
			end, SAND)
			body:Split(function(x, y, z)
				return if z > 30 then -9 else y - 20.4 - 3 * Skin.soft(x, z, 20, 5) - math.abs(x) * 0.02
			end, GRASS)
			-- The pale spots along her wings.
			for i = 0, 15 do
				local side = if i % 2 == 0 then 1 else -1
				local x, z = side * (44 + i * 3.7), 14 - (i * 5) % 9 - i * 1.1
				local y = Form.top(form, x, z)
				if y > 3 then
					body:Add(
						Shape.ball(Vector3.new(7, 2.6, 5) * (0.8 + i % 3 * 0.2), 2):Paint(0xDFF4FF):Soft(180),
						x,
						y,
						z
					)
				end
			end
			return Goo.glaze(make, body, nil, { unit = 60, glow = 0xF7DDF2, gloss = 5 })
		end,
	},
	["jelly/pancake_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			head:Split(function(x, y, z)
				return if z < -6 then -9 else 11 - math.abs(x) * 0.05 - y
			end, BELLY)
			local marks = Skin.marks(Shape, plain, {
				mouth = { y = 15, wide = 13, drop = 3.4, thick = 0.8, smile = true },
			})
			for _, side in { -1, 1 } do
				Goo.on(plain, Goo.disc(Shape, 14, 7.6, ROSE, 14), side * 30, 11, marks, 0.7)
				for i = 0, 2 do
					Goo.on(
						plain,
						Goo.disc(Shape, 4 - i, 3 - i * 0.7, 0xDFF4FF, 8),
						side * (6 + i * 6),
						40 - i * 2,
						marks,
						0.5
					)
				end
			end
			return Goo.glaze(make, head, marks, { unit = 60, glow = 0xF7DDF2, gloss = 3 })
		end,
	},
	["jelly/pancake_eyes"] = eyes({ 1, 1 }),
	["jelly/pancake_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["jelly/pancake_eyes_awake"] = eyes({ 0.04, 0.04 }),
	-- A small round ear, rose inside. The root at the origin.
	["jelly/pancake_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.ball(Vector3.new(21, 24, 11), 4):Paint(NIGHT):Move(0, 9, 0)
		ear:Add(Shape.ball(Vector3.new(14, 16, 6), 3):Paint(ROSE), 0, 9, 3.6)
		return Goo.glaze(make, ear:Soft(180), nil, { unit = 24, gloss = 1 })
	end,
	-- The end of a wing, rolled up like a fern. It lies on the water; the root at the origin, the roll towards +x.
	["jelly/pancake_paw"] = function(make: Any)
		local Shape = make.Shape
		local points = { { -18, 6, 0 }, { 0, 5, 0 } }
		for i = 0, 9 do
			local t = i / 9
			local a, far = -math.pi / 2 + t * 2.9 * math.pi, 18 * (1 - t * 0.78)
			table.insert(points, { 10 + math.cos(a) * far, 22 + math.sin(a) * far, t * 3 })
		end
		local wing = Shape.tube(points, function(t)
			return 9 - 5 * t
		end, { sides = 8, smooth = 1, colour = CURL, soft = 180 })
		wing:Scale(1, 1, 1.9)
		return Goo.glaze(make, wing, nil, { unit = 40, glow = 0xE7FBFF, gloss = 2 })
	end,
	-- The glass over her weather, 72 across, 40 high: a rainbow, a cloud, a ship that has been in the same storm for a hundred years.
	["jelly/pancake_dome"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local dome = Shape.lathe(
				{ { 0, 40 }, { 14, 38 }, { 26, 30 }, { 34, 17 }, { 36, 3 }, { 35, -4 } },
				{ sides = 24, smooth = 1, colour = 0xB9A5FF, soft = 180, open = true }
			)
			local solid = Shape.lathe(
				{ { 0, 3 }, { 20, 3.4 }, { 33, 2 }, { 34, -5 } },
				{ sides = 22, smooth = 1, colour = 0x3A5FE0, soft = 180, open = true }
			)
			solid:Split(function(x, _, z)
				return Skin.soft(x, z, 8, 2) - 0.45
			end, 0x7FA4FF)
			-- A cord of pearls where the glass begins.
			solid:Add(Shape.tube(
				(function()
					local ring = {}
					for i = 0, 17 do
						local a = i / 18 * 2 * math.pi
						ring[i + 1] = { math.cos(a) * 36.4, 1.6, math.sin(a) * 36.4 }
					end
					return ring
				end)(),
				2.4,
				{ closed = true, sides = 6, smooth = 1, colour = 0xFFD9F0, soft = 180 }
			))
			for n, colour in { 0xFF6B7D, 0xFFB04F, 0xFFE76B, 0x7FE08A, 0x7FB8FF } do
				local bow = {}
				for i = 0, 8 do
					local a = i / 8 * math.pi
					bow[i + 1] = { math.cos(a) * (28 - n * 2), 2 + math.sin(a) * (31 - n * 2), -10 }
				end
				solid:Add(Shape.tube(bow, 1.1, { sides = 5, smooth = 1, colour = colour, soft = 180 }))
			end
			for i, b in
				{ { 0, 0, 0, 11 }, { -7, -1, 1, 8 }, { 7, -1, 0, 9 }, { 13, -2, 1, 6 }, { -12, -2, 0, 5 } }
			do
				solid:Add(
					Shape.ball(b[4], 2):Paint(if i % 2 == 0 then 0xDDE6FF else 0xFFFFFF):Soft(180),
					4 + b[1],
					28 + b[2],
					b[3]
				)
			end
			solid:Add(Shape.slab(ZACK, 2, { colour = BOLT }):Scale(0.5), 6, 18, 2)
			-- The ship.
			local ship = Shape.ball(Vector3.new(20, 11, 9), 3, 2.3):Paint(0xB5703C):Soft(180)
			ship:Split(function(_, y)
				return y - 1.4
			end, 0xE39A56)
			ship:Add(Shape.tube({ { 0, 2, 0 }, { 0, 19, 0 } }, 0.6, { sides = 5, colour = 0x7A4726 }))
			ship:Add(
				Shape.slab(
					{ { 0.8, 4 }, { 9, 5 }, { 0.8, 17 } },
					0.8,
					{ puff = 1.2, rings = 1, colour = 0xFFF7EC }
				)
					:Soft(180)
			)
			ship:Add(
				Shape.slab(
					{ { -0.8, 5 }, { -0.8, 15 }, { -7, 6 } },
					0.8,
					{ puff = 1, rings = 1, colour = 0xFFB3CF }
				)
					:Soft(180)
			)
			solid:Add(ship:Turn(8, 24, 9), -8, 6, 11)
			return Goo.clear(make, dome, solid, { unit = 60, clear = 0.62, glow = 0xFFC9EE, gloss = 5 })
		end,
	},
	-- Her tail: a cord that lies in a bend behind her, at its end the bolt. The root at the origin, along -z.
	["jelly/pancake_tail"] = function(make: Any)
		local Shape = make.Shape
		local tail = Shape.tube(
			{ { 0, 6, 8 }, { 2, 6, -14 }, { 12, 5, -30 }, { 28, 5, -38 }, { 44, 7, -36 } },
			function(t)
				return 8 - 4 * t
			end,
			{ sides = 8, smooth = 2, colour = BLUE, soft = 180 }
		)
		tail:Add(
			Shape.slab(ZACK, 7, { colour = BOLT, puff = 1.4, rings = 1 }):Scale(1.6):Soft(60):Turn(-76, 0, 60),
			58,
			7,
			-34
		)
		return Goo.glaze(make, tail, nil, { unit = 40, glow = 0xFFF0B8, gloss = 1 })
	end,
	-- Where it itches the hair stands on end, with small sparks, 10 high.
	["jelly/pancake_tuft"] = function(make: Any)
		local Shape = make.Shape
		local tuft = Shape.new()
		for i = -1, 1 do
			tuft:Add(
				Shape.slab(ZACK, 2.6, { colour = if i == 0 then 0xFFE36B else BOLT })
					:Scale(0.4 - math.abs(i) * 0.09)
					:Turn(0, i * 50, -i * 18),
				i * 2.6,
				5.2 - math.abs(i),
				0
			)
		end
		return { make.Craft.piece(tuft, "SmoothPlastic") }
	end,
	["jelly/pancake_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(2.6, 1.6, 3), 2):Paint(BLUE):Soft(180)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.8, 0.5, 2.4), 2):Paint(CURL):Turn(0, side * 22, side * 12),
				side * 2.6,
				0.4,
				-0.4
			)
		end
		fly:Add(Shape.tube({ { 0, 0, -1 }, { 0, 0.4, -4 } }, 0.3, { sides = 3, colour = BOLT }))
		return { make.Craft.piece(fly, "SmoothPlastic") }
	end,
	-- A crumb of sugar cake on the beach, 9 across, syrup on it. One of them is an aunt.
	["jelly/pancake_crumb"] = function(make: Any)
		local Shape = make.Shape
		local cake = Shape.lathe(
			{ { 0, 4.6 }, { 5.2, 4.4 }, { 6.6, 2.6 }, { 5.6, 0.4 }, { 0, 0 } },
			{ sides = 14, smooth = 1, colour = 0xE9A85A, soft = 180 }
		)
		cake:Split(function(_, y)
			return y - 3.6
		end, 0xF9CC86)
		cake:Add(
			Shape.lathe(
				{ { 0, 6 }, { 5.8, 5.6 }, { 7, 4.2 }, { 5.4, 3.6 }, { 0, 3.6 } },
				{ sides = 14, smooth = 1, colour = 0xF2B66C, soft = 180 }
			),
			0.7,
			3.4,
			-0.4
		)
		cake:Add(
			Shape.lathe(
				{ { 0, 1.2 }, { 3.6, 0.9 }, { 4.6, -0.4 } },
				{ sides = 12, smooth = 1, colour = Goo.CARAMEL, soft = 180, open = true }
			),
			0.4,
			8.6,
			0
		)
		cake:Add(Shape.box(Vector3.new(2.6, 1.4, 2.6)):Paint(0xFFF1A8):Turn(4, 24, 0), 0.3, 10, 0.2)
		return Goo.glaze(make, cake, nil, { unit = 12, gloss = 2 })
	end,
}
