-- Mizzle asleep, the first Hill of Plush Hills: a cloud of wool that has come down to sleep, a curl on her brow, a rainbow for a handle.
-- All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Shared = script.Parent.Parent
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Skin = require(Shared.Skin)
local Plush = require(game:GetService("ReplicatedStorage").Systems.WorldPlush.Plush)

type Any = any

-- As her pet wears them (drizzlet, form 3).
local WOOL, MIST, RAIN, DEEP, SKIN, GOLD = 0xFBF7F2, 0xB9CDEE, 0x5D83DC, 0x3A56B8, 0xF6EFEA, 0xF2A83A
local BOW = { 0xE9546B, 0xF79A4B, 0xFBD65C, 0x7CC56B, 0x5FA8E8, 0x9A78DC }

local EYES = { y = 33, size = 24, apart = 0.92, iris = 0x3E6FD0, pupil = 0.72, ring = 0.43, skin = SKIN }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 32, 0, 35 },
		{ -17, 24, 7, 28 },
		{ 17, 24, 7, 28 },
	}, { detail = 6, blend = 0.5, colour = SKIN })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

return {
	["plush/mizzle_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local Colour = Shape.Colour
			local form = Forms.mizzle :: Any
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 11,
				sides = 36,
				colour = function(_, y)
					return if y > 44
						then WOOL
						elseif y > 26 then Colour.mix(MIST, WOOL, (y - 26) / 18)
						else Colour.mix(RAIN, MIST, math.clamp((y - 10) / 16, 0, 1))
				end,
			})
			body:Split(function(x, y, z)
				return 9 + 3 * Skin.soft(x, z, 15, 3) - y
			end, DEEP)
			-- Curls: rows of soft balls, the higher the whiter. Between them it is dark, as in real wool.
			for row, one in { { 20, 17, 17 }, { 42, 20, 14 }, { 62, 23, 10 } } do
				local many = one[3]
				for i, p in Skin.contour(Form, form, one[1], row * 0.4, row * 0.4 + 2 * math.pi, many) do
					if i <= many then
						local size = one[2] * (0.9 + 0.28 * ((i * 5 + row) % 4) / 3)
						local tint = if row == 1 then RAIN elseif row == 2 then MIST else WOOL
						body:Add(
							Shape.ball(size, 2):Paint(if row < 3 and i % 3 == 0 then WOOL else tint):Soft(180),
							p[1],
							p[2],
							p[3]
						)
					end
				end
			end
			-- Rain that has not fallen yet hangs on threads from her hem, and now and then a bolt of felt.
			local hung = Shape.new()
			for i, p in Skin.contour(Form, form, 16, 0.25, 0.25 + 2 * math.pi, 14) do
				if i <= 14 then
					local a = math.atan2(p[3] - form.middle[2], p[1] - form.middle[1])
					local x, z = p[1] + math.cos(a) * 9, p[3] + math.sin(a) * 9
					hung:Add(
						Plush.thread(Shape, { { p[1], 26, p[3] }, { x, 20, z }, { x, 13, z } }, 0.7, 0xFFFFFF)
					)
					local thing
					if i % 3 == 0 then
						thing = Shape.slab({
							{ 1.5, 8 },
							{ -5, -1 },
							{ -0.6, -1 },
							{ -2.4, -9 },
							{ 5, 1.4 },
							{ 0.8, 1.4 },
							{ 4.4, 8 },
						}, 2.4, { colour = GOLD })
					else
						thing = Shape.lathe(
							{ { 0, 8, true }, { 2.4, 2 }, { 4.6, -3 }, { 3.2, -6.4 }, { 0, -7.6 } },
							{
								sides = 8,
								smooth = 1,
								colour = if i % 3 == 1 then DEEP else 0x7FB4F2,
								soft = 180,
							}
						)
					end
					hung:Add(thing:Turn(0, 90 - math.deg(a), 0), x, 6, z)
				end
			end
			return Plush.plain(make, body, hung)
		end,
	},
	["plush/mizzle_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			local marks = Skin.marks(Shape, plain, {
				mouth = { y = 19, wide = 12, drop = 3.4, thick = 0.8, smile = true },
			})
			for _, side in { -1, 1 } do
				Plush.on(plain, Plush.dome(Shape, 13, 9, 1.6, 0xF7A8BC, 9), side * 27, 19, marks)
				-- Brows of somebody who is about to cry for joy.
				local brow = {}
				for i, p in { { 14, 51 }, { 20, 53 }, { 26, 50.5 } } do
					brow[i] = { side * p[1], p[2], (plain:Front(side * p[1], p[2]) or 0) + 0.4 }
				end
				marks:Add(Shape.tube(brow, 1, { sides = 5, smooth = 2, colour = Plush.INK }))
			end
			-- One tear, sewn on. It never dries.
			Plush.on(
				plain,
				Shape.lathe(
					{ { 0, 6, true }, { 1.8, 1.4 }, { 3.2, -2 }, { 2, -4.4 }, { 0, -5 } },
					{ sides = 8, smooth = 1, colour = 0x6FB2F5, soft = 180 }
				):Scale(1, 1, 0.6),
				33,
				27,
				marks,
				0.8
			)
			local pieces = make.Craft.plush(head, {
				seams = {
					function(x: number)
						return x
					end,
				},
				where = function(_: number, y: number, z: number)
					return y > 30 or z < 10
				end,
				fine = 0.3,
				depth = 0.02,
				stitch = 0.05,
				thread = 0x9FB4DC,
			})
			-- The curl on her forehead, whipped like cream.
			local curl = {}
			for i = 0, 26 do
				local t = i / 26
				local a, far = t * 6.4 * math.pi, 17 * (1 - t) ^ 0.8
				curl[i + 1] = { math.cos(a) * far, 59 + t * 37, 5 + math.sin(a) * far + t * 5 }
			end
			local extra = Shape.tube(curl, function(t)
				return 9 * (1 - t) + 1.4
			end, { sides = 8, smooth = 1, colour = WOOL, soft = 180 })
			-- Wool frames her face.
			for i = 0, 10 do
				local a = math.rad(-22 + i * 22.4)
				extra:Add(
					Shape.ball(15 + i % 3 * 2.5, 2):Paint(if i % 4 == 1 then MIST else WOOL):Soft(180),
					math.cos(a) * 36,
					31 + math.sin(a) * 34,
					-6
				)
			end
			table.insert(pieces, Plush.plain(make, extra, marks)[1])
			return make.Craft.pieces(pieces)
		end,
	},
	["plush/mizzle_eyes"] = eyes({ 1, 1 }),
	["plush/mizzle_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["plush/mizzle_eyes_awake"] = eyes({ 0.02, 0.02 }),
	-- Two tufts of wool that stand up beside the curl when she hears something. The root at the origin.
	["plush/mizzle_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.new()
		for i, b in { { 0, 0, 17 }, { -3, 10, 15 }, { -8, 18, 11 }, { -14, 22, 7 } } do
			ear:Add(Shape.ball(b[3], 2):Paint(if i == 2 then MIST else WOOL):Soft(180), b[1], b[2], 0)
		end
		return Plush.plain(make, ear)
	end,
	-- What she holds under her chin: two small clouds.
	["plush/mizzle_paw"] = function(make: Any)
		local Shape = make.Shape
		local paw = Shape.puff(
			{ { 0, 9, 0, 11 }, { -9, 7, 3, 9 }, { 9, 7, 3, 9 }, { 0, 8, 10, 9 } },
			{ detail = 4, blend = 0.4, colour = WOOL }
		):Soft(180)
		return Plush.plain(make, paw)
	end,
	-- The rainbow, her handle: six cords side by side, from her crown over to her tail. The ground at 0.
	["plush/mizzle_rainbow"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local bow = Shape.new()
			for n, colour in BOW do
				local points = {}
				local wide, high = 71 - n * 6, 82 - n * 6
				for i = 0, 11 do
					local a = i / 11 * math.pi
					points[i + 1] = { 0, 62 + math.sin(a) * high, -18 + math.cos(a) * wide }
				end
				bow:Add(
					Shape.tube(points, 5, { sides = 7, smooth = 1, colour = colour, soft = 180 }),
					0,
					0,
					0
				)
				-- A row of stitches on each, seen from both sides.
				for _, side in { -1, 1 } do
					for i = 1, 9 do
						local a, b = (i - 0.2) / 10 * math.pi, (i + 0.2) / 10 * math.pi
						bow:Add(Shape.tube({
							{ side * 4.9, 62 + math.sin(a) * high, -18 + math.cos(a) * wide },
							{ side * 4.9, 62 + math.sin(b) * high, -18 + math.cos(b) * wide },
						}, 0.6, { sides = 3, colour = 0xFFFFFF }):Minor())
					end
				end
			end
			return Plush.plain(make, bow)
		end,
	},
	-- Where it itches a curl stands up, 10 high.
	["plush/mizzle_tuft"] = function(make: Any)
		local Shape = make.Shape
		local points = {}
		for i = 0, 12 do
			local t = i / 12
			local a, far = t * 3.6 * math.pi, 2.4 * (1 - t) ^ 0.7
			points[i + 1] = { math.cos(a) * far, t * 10, math.sin(a) * far }
		end
		return Plush.plain(
			make,
			Shape.tube(points, function(t)
				return 1.7 * (1 - t) + 0.4
			end, { sides = 6, smooth = 1, colour = MIST, soft = 180 })
		)
	end,
	-- They slept in her wool: buttons with wings of felt.
	["plush/mizzle_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(2, 1.8, 3), 2):Paint(Plush.CORAL):Soft(180)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.6, 0.5, 2.4), 2):Paint(Plush.BUTTER):Turn(0, side * 16, side * 14),
				side * 2.5,
				0.8,
				-0.2
			)
		end
		return Plush.plain(make, fly)
	end,
	-- A puddle, round and shining, 14 across, with a rim of white wool. In one of them there is one tear more.
	["plush/mizzle_puddle"] = function(make: Any)
		local Shape = make.Shape
		local puddle = Shape.lathe(
			{ { 0, 0.7 }, { 5.6, 0.8 }, { 6.4, 0.2 }, { 0, -0.6 } },
			{ sides = 14, smooth = 1, colour = 0x7DB9F5 }
		)
		puddle:Add(
			Shape.lathe({ { 0, 0.95 }, { 2.6, 0.9 }, { 2.7, 0.7 } }, { sides = 10, colour = 0xD6ECFF }),
			-1.6,
			0,
			1.4
		)
		for i = 0, 10 do
			local a = i / 11 * 2 * math.pi
			puddle:Add(
				Shape.ball(2.4 + i % 3 * 0.5, 1):Paint(WOOL):Soft(180),
				math.cos(a) * 6.8,
				0.4,
				math.sin(a) * 6.8
			)
		end
		return Plush.plain(make, puddle)
	end,
}
