--[[
	What stands and floats: pillows, hills of fur, and animals that sleep. All of it is seen from below first, so every
	animal lies on nothing at all and shows its belly, its paws and their pads. Seats on top are at y = 0 where somebody
	can sit (islands), or the middle of the body is the origin (beasts).
]]
local Wool = require(script.Parent.Parent.Wool)

-- Two eyes shut, a paw that hangs down with its pads to the flyer.
local function hanging(make, into, size, colour, x, y, z, swing)
	local Shape = make.Shape
	into:Add(Wool.limb(Shape, {
		{ x, y, z },
		{ x + (swing or 0) * 0.4, y - size * 1.1, z },
		{ x + (swing or 0), y - size * 1.9, z },
	}, size * 0.42, colour, 1))
	into:Add(
		Wool.paw(make, size * 1.25, colour):Turn(58, 0, 0),
		x + (swing or 0),
		y - size * 2.2,
		z + size * 0.1
	)
end

return {
	-- 38 across: a pillow to live on. Underneath a button, a patch, and the washing label.
	["fluff/pillow"] = function(make)
		local Shape = make.Shape
		local body = Wool.pillow(Shape, 38, 13, 32, Wool.ROSE, Wool.CREAM, 4):Move(0, -5.5, 0)
		body:Split(function(_, y)
			return -5.6 - y
		end, Wool.PEACH)
		body:Split(function(x, y, z)
			return if y < -5.6 then 8 - math.sqrt(x * x + z * z) else -1
		end, Wool.CREAM)
		local extra = Shape.new()
		extra:Add(make.Craft.Details.button(5, Wool.LILAC, Wool.SNOW):Turn(180, 0, 0), 0, -12.2, 0)
		extra:Add(Shape.box(Vector3.new(3, 5, 0.3), { colour = Wool.SNOW }), 12, -8.4, 15.4)
		return Wool.done(make, body, {
			locks = 70,
			length = 0.1,
			comb = { 0, 0, 1 },
			where = function(_, _, _, _, ny)
				return ny > 0.4
			end,
		}, extra:Minor())
	end,

	-- 32 across: a hill of fur that floats, mint above, curls hanging down.
	["fluff/tuft"] = function(make)
		local Shape = make.Shape
		local body = Shape.puff({
			{ 0, -5, 0, 9 },
			{ 9, -4, 2, 6.4 },
			{ -9, -4, -1, 6.8 },
			{ 2, -4, 8, 6 },
			{ -2, -4, -8, 6.4 },
			{ 0, -11, 0, 6 },
		}, { detail = 5, colour = Wool.MINT })
		body:Split(function(x, y, z)
			return -6 - y + 1.6 * math.sin(math.atan2(z, x) * 6)
		end, Wool.LILAC)
		body:Warp(function(x, y, z)
			return x, if y > 0 then y * 0.25 else y, z
		end)
		return Wool.done(make, body, { puffs = 44, length = 0.24, seed = 4 })
	end,

	-- The ground itself: a pillow 60 across with a sleeping face stitched on the side that looks down.
	["fluff/floor_pillow"] = function(make)
		local Shape = make.Shape
		local body = Wool.pillow(Shape, 64, 17, 64, Wool.BLUE, Wool.LEMON, 4)
		body:Split(function(x, y, z)
			return if y < 0 then 25 - math.sqrt(x * x + z * z) else -1
		end, Wool.CREAM)
		local face = Wool.face(make, 11, { nap = true, mouth = "w", nose = 0.4, blush = Wool.PEACH })
		return Wool.done(make, body, {
			locks = 80,
			length = 0.09,
			comb = { 0, 0, 1 },
			where = function(_, _, _, _, ny)
				return ny > 0.4
			end,
		}, Shape.new():Add(face:Turn(90, 0, 0), 0, -9.7, 3):Minor())
	end,

	-- The same, after somebody went through it.
	["fluff/floor_torn"] = function(make)
		local Shape = make.Shape
		local ring = Shape.tube(
			Wool.ring(16, function(a)
				return 26 + 2.5 * math.sin(a * 4)
			end),
			6.4,
			{ closed = true, sides = 6, smooth = 1, soft = 180, colour = Wool.BLUE }
		):Turn(90, 0, 0)
		-- Its stuffing looks out on both sides.
		local down = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi
			for side = -1, 1, 2 do
				down:Add(
					make.Craft.Details.puff(9, Wool.CREAM, Wool.SNOW):Turn(if side == 1 then 0 else 180, 0, 0),
					math.cos(a + side * 0.2) * 20,
					side * 3.4,
					math.sin(a + side * 0.2) * 20
				)
			end
		end
		return Wool.done(make, ring, { unit = 40, locks = 80, length = 0.12 }, down:Minor())
	end,

	-- A cat on the ground of heaven, seen from the glass side: belly, four paws, a cheek pressed flat.
	["fluff/cat_nap"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(44, 26, 54), 4, 2.5):Paint(Wool.PEACH)
		body:Paint(function(x, _, z, _, _, _, colour)
			return if math.floor((z + 60) / 6) % 2 == 0 and math.abs(x) > 9 then 0xF08A66 else colour
		end)
		body:Split(function(x, y, z)
			return if y < 0 then 1 - (x / 14) ^ 2 - (z / 20) ^ 2 else -1
		end, Wool.CREAM)
		local bare = Shape.new()
		for side = -1, 1, 2 do
			for front = -1, 1, 2 do
				bare:Add(Wool.paw(make, 13, Wool.CREAM):Turn(90, 0, 0), side * 15, -13, front * 17 - 3)
			end
			bare:Add(
				Shape.lathe(
					{ { 5.4, 0 }, { 4.4, 5 }, { 0, 11 } },
					{ sides = 6, smooth = 1, colour = Wool.PEACH }
				)
					:Turn(0, 0, side * -22),
				side * 10,
				8,
				31
			)
		end
		local head = Shape.ball(Vector3.new(31, 25, 26), 3, 2.3):Paint(Wool.PEACH):Move(0, -1, 31)
		bare:Add(head)
		bare:Add(Wool.face(make, 6, { nap = true, nose = 0.6 }):Turn(66, 0, 0), 0, -12.6, 37)
		bare:Add(
			Wool.limb(
				Shape,
				{ { 8, 0, -25 }, { 24, -3, -34 }, { 36, -8, -22 }, { 32, -11, -6 } },
				4.6,
				Wool.PEACH
			)
		)
		return Wool.done(make, body, {
			locks = 90,
			length = 0.12,
			comb = { 0, 0, -1 },
			where = function(_, y)
				return y > -6
			end,
		}, bare:Minor())
	end,
	-- Awake: one of them has seen the flyer.
	["fluff/cat_awake"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(44, 26, 54), 4, 2.5):Paint(Wool.PEACH)
		body:Paint(function(x, _, z, _, _, _, colour)
			return if math.floor((z + 60) / 6) % 2 == 0 and math.abs(x) > 9 then 0xF08A66 else colour
		end)
		body:Split(function(x, y, z)
			return if y < 0 then 1 - (x / 14) ^ 2 - (z / 20) ^ 2 else -1
		end, Wool.CREAM)
		local bare = Shape.new()
		for side = -1, 1, 2 do
			for front = -1, 1, 2 do
				bare:Add(
					Wool.paw(make, 13, Wool.CREAM):Turn(90, side * front * 14, 0),
					side * (15 + front * 2),
					-14,
					front * 17 - 1
				)
			end
			bare:Add(
				Shape.lathe(
					{ { 5.4, 0 }, { 4.4, 5 }, { 0, 11 } },
					{ sides = 6, smooth = 1, colour = Wool.PEACH }
				)
					:Turn(0, 0, side * -10),
				side * 10,
				9,
				31
			)
		end
		bare:Add(Shape.ball(Vector3.new(31, 25, 26), 3, 2.3):Paint(Wool.PEACH):Move(0, -1, 31))
		bare:Add(Wool.face(make, 8, { mouth = "o", nose = 0.45 }):Turn(66, 0, 0), 0, -12.8, 36.6)
		bare:Add(
			Wool.limb(
				Shape,
				{ { 8, 0, -25 }, { 16, -8, -38 }, { 24, -20, -40 }, { 22, -29, -32 } },
				4.6,
				Wool.PEACH
			)
		)
		return Wool.done(make, body, {
			locks = 70,
			length = 0.12,
			comb = { 0, 0, -1 },
			where = function(_, y)
				return y > -6
			end,
		}, bare:Minor())
	end,

	-- Beasts of cloud, as large as towns (drawn 50 across, put out there three times as big). Origin in the middle.
	["fluff/bear"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 0, 0, -8, 15 }, { 0, -1, 4, 13 }, { 0, 3, 20, 11 } },
				{ detail = 5, colour = Wool.LILAC }
			)
			body:Split(function(x, y, z)
				return if y < 0 then 1 - (x / 9.5) ^ 2 - ((z + 7) / 14) ^ 2 else -1
			end, Wool.CREAM)
			local bare = Shape.new()
			for side = -1, 1, 2 do
				hanging(make, bare, 6.4, Wool.LILAC, side * 11, -4, 8, side * 3)
				hanging(make, bare, 6, Wool.LILAC, side * 10, -5, -16, side * 4)
				bare:Add(Shape.ball(Vector3.new(7, 7, 4), 2):Paint(Wool.LILAC), side * 8, 12, 18)
				bare:Add(Wool.disc(Shape, 4, 4, Wool.PAD, 9), side * 8, 12, 20.2)
			end
			local muzzle = Shape.ball(Vector3.new(10, 8, 7), 3):Paint(Wool.CREAM):Move(0, 0, 30)
			bare:Add(muzzle)
			Wool.wrap(
				body,
				Wool.face(make, 4, { nap = true, nose = false, mouth = "none", apart = 1.4, cheek = 1.35 }),
				0,
				6,
				bare,
				0.4
			)
			bare:Add(Shape.ball(Vector3.new(4, 2.8, 2.4), 2):Paint(Wool.INK), 0, 2, 33.2)
			return Wool.done(make, body, {
				puffs = 34,
				length = 0.15,
				seed = 3,
				where = Wool.bare({ 0, 5, 30, 9 }),
			}, bare:Minor())
		end,
	},
	["fluff/whale"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 0, 0, 10, 14 }, { 0, 0, -2, 13 }, { 0, 2, -16, 8 }, { 0, 5, -26, 4.6 } },
				{ detail = 5, colour = Wool.BLUE }
			)
			body:Split(function(_, y, z)
				return -3.5 - y - math.max(0, -6 - z) * 0.5
			end, Wool.CREAM)
			local bare = Shape.new()
			for side = -1, 1, 2 do
				bare:Add(
					Shape.ball(Vector3.new(15, 2.6, 8), 3):Paint(Wool.BLUE):Turn(0, side * 25, side * 24),
					side * 17,
					-5,
					6
				)
				bare:Add(
					Shape.ball(Vector3.new(12, 2.4, 7), 3):Paint(Wool.BLUE):Turn(0, side * 30, side * -20),
					side * 5.5,
					8.4,
					-32
				)
				bare:Add(
					Wool.line(Shape, { { -2.4, 0.6 }, { 0, -1 }, { 2.4, 0.6 } }, 0.55):Turn(0, side * 62, 0),
					side * 13.4,
					3,
					17
				)
				bare:Add(Wool.disc(Shape, 4, 2.6, Wool.PAD, 9):Turn(0, side * 58, 0), side * 14.7, -0.4, 18.6)
			end
			-- The folds of his throat.
			for k = -2, 2 do
				local fold = {}
				for i = 0, 5 do
					local a = math.rad(-20 - i * 24)
					fold[i + 1] = {
						k * 3.4 * (0.75 + 0.25 * math.sin(i / 5 * math.pi)),
						math.sin(a) * (14.2 - k * k * 0.45),
						6 + math.cos(a) * (15 - k * k * 0.6),
					}
				end
				bare:Add(Wool.line(Shape, fold, 0.6, Wool.ROSE))
			end
			-- He breathes out a little cloud on every bar.
			bare:Add(make.Craft.Details.puff(6, Wool.CREAM, Wool.SNOW), 0, 15.5, 6)
			bare:Add(make.Craft.Details.puff(4, Wool.CREAM, Wool.SNOW), 3, 20, 6)
			return Wool.done(make, body, {
				puffs = 34,
				length = 0.15,
				seed = 6,
				where = function(x, y, z)
					return y > 1 and not (math.abs(x) > 8 and z > 11 and y < 7)
				end,
			}, bare:Minor())
		end,
	},
	["fluff/rabbit"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 0, 0, -8, 13 }, { 0, 1, 4, 11 }, { 0, 4, 17, 9.4 } },
				{ detail = 5, colour = Wool.ROSE }
			)
			body:Split(function(x, y, z)
				return if y < 0 then 1 - (x / 8) ^ 2 - ((z + 5) / 13) ^ 2 else -1
			end, Wool.CREAM)
			local bare = Shape.new()
			for side = -1, 1, 2 do
				-- The ears hang over the edge: 25 studs of them.
				bare:Add(Wool.limb(Shape, {
					{ side * 5, 11, 15 },
					{ side * 13, 12, 17 },
					{ side * 17, 0, 18 },
					{ side * 16, -15, 17 },
				}, function(share)
					return 2.6 + 1.9 * math.sin(share * 2.6)
				end, Wool.ROSE))
				bare:Add(
					Wool.disc(Shape, 4, 17, Wool.PAD, 10):Turn(0, side * 12, side * 2),
					side * 16.9,
					-6,
					22.6
				)
				hanging(make, bare, 5, Wool.ROSE, side * 8, -5, 9, side)
				bare:Add(
					Wool.paw(make, 11, Wool.ROSE):Scale(0.8, 1.35, 0.8):Turn(75, side * 10, 0),
					side * 9,
					-12,
					-13
				)
			end
			bare:Add(make.Craft.Details.puff(9, Wool.CREAM, Wool.SNOW):Turn(-80, 0, 0), 0, 3, -20)
			Wool.on(body, Wool.face(make, 4, { nap = true, nose = 0.6 }), 0, 6, bare, 0.4)
			return Wool.done(make, body, {
				puffs = 36,
				length = 0.16,
				seed = 8,
				where = Wool.bare({ 0, 4, 27, 8 }),
			}, bare:Minor())
		end,
	},

	-- A mountain of down on its own cloud, 40 high, with a golden cap. Breathes.
	["fluff/peak"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, -14 },
			{ 11, -11 },
			{ 19, -4 },
			{ 17, 2 },
			{ 11, 13 },
			{ 7, 22 },
			{ 0, 29 },
		}, { sides = 14, smooth = 1, colour = Wool.LILAC }):Lumps(2, 10, 4)
		body:Paint(function(_, y, _, _, _, _, colour)
			return if y < -4 then Wool.PEACH else colour
		end)
		body:Split(function(x, y, z)
			return y - 15 - 2.5 * math.sin(math.atan2(z, x) * 5)
		end, Wool.LEMON)
		local bare = Shape.new()
		Wool.on(body, Wool.face(make, 5, { nap = true, nose = 0.4 }), 0, 6, bare, 0.4)
		return Wool.done(make, body, {
			puffs = 40,
			length = 0.2,
			seed = 5,
			where = Wool.bare({ 0, 4, 14, 9 }),
		}, bare:Minor())
	end,

	-- A bank of cloud, flat below, gold on the rim of its curls.
	["fluff/bank"] = function(make)
		local Shape = make.Shape
		local body = Shape.bunch({
			{ 0, 0, 0, 6 },
			{ 7.5, -0.6, 1, 4.6 },
			{ -7.4, -0.4, -1, 4.8 },
			{ 3, 3.2, -1, 4.4 },
			{ -12.6, -1.2, 0, 3 },
			{ 12.8, -1.4, 0, 2.8 },
		}, { detail = 3, colour = Wool.CREAM, flat = 0.8 })
		body:Split(function(_, y)
			return -1.2 - y
		end, Wool.LILAC)
		body:Split(function(_, y, _, _, ny)
			return if y > 0 then ny - 0.55 else -1
		end, Wool.LEMON)
		return Wool.done(make, body, { puffs = 12, length = 0.3, seed = 2 })
	end,
}
