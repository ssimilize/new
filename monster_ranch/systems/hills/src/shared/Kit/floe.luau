-- Uncle Floe asleep on his feet, the third Hill of Plush Hills: a penguin as large as a mountain, in a knitted robe, an egg between his toes.
-- All: front +z, the ground at 0, 1 = 1 stud (Forms.luau puts the parts together).
local Shared = script.Parent.Parent
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Skin = require(Shared.Skin)
local Plush = require(game:GetService("ReplicatedStorage").Systems.WorldPlush.Plush)

type Any = any

-- As his pet wears them (pengling, form 3).
local NAVY, SKY, FACE, HONEY, BEAK, KNIT, WARM =
	0x2B4A8F, 0x86B4E4, 0xFFF6EA, 0xF0B04A, 0xF08A2E, 0xF1E6CF, 0xD9C7A2

local EYES = { y = 30, size = 20, apart = 0.86, iris = 0x4B86D8, pupil = 0.72, ring = 0.43, skin = FACE }

local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 30, 0, 33 },
		{ -14, 22, 6, 25 },
		{ 14, 22, 6, 25 },
	}, { detail = 6, blend = 0.5, colour = NAVY })
end

local function eyes(lids: { number }, look: { number }?)
	return function(make: Any)
		local with: Any = table.clone(EYES)
		with.lid, with.one, with.look = lids[1], { lid = lids[2] }, look
		return Skin.eyes(make, skull(make.Shape), with)
	end
end

local function flake(Shape: Any, r: number, colour: number): Any
	local out = Shape.new()
	for i = 0, 2 do
		local a = i / 3 * math.pi
		local x, y = math.cos(a) * r, math.sin(a) * r
		out:Add(Shape.tube({ { -x, -y, 0 }, { x, y, 0 } }, r * 0.13, { sides = 4, colour = colour }))
	end
	return out
end

return {
	["plush/floe_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local form = Forms.floe :: Any
			local body = Form.mesh(Shape, form, {
				x = form.middle[1],
				z = form.middle[2],
				rings = 14,
				sides = 36,
				colour = function()
					return KNIT
				end,
			})
			-- The robe is open in front: his blue shirt. A blue trim at the hem and along the opening.
			local function open(x: number, y: number, z: number): number
				return if z < 10 then -40 else 22 - y * 0.05 - math.abs(x)
			end
			body:Split(function(x, y, z)
				return math.max(open(x, y, z) + 6, 9 + 1.6 * Skin.saw(math.atan2(z, x) * 8) - y)
			end, SKY)
			body:Split(open, NAVY)
			-- Cables of wool run down the robe, twisted.
			local knit = Shape.new()
			for i = 0, 8 do
				local a = math.rad(128 + i * 35.5)
				local points = {}
				for n = 0, 8 do
					local high = 12 + n * 10.6
					local far = Form.edge(form, a, form.middle[1], form.middle[2])
					local c, s = math.cos(a), math.sin(a)
					while
						far > 2
						and Form.top(form, form.middle[1] + c * far, form.middle[2] + s * far) < high
					do
						far -= 1
					end
					local swing = (if n % 2 == 0 then 1 else -1) * 3
					points[n + 1] = {
						form.middle[1] + c * far - s * swing,
						high,
						form.middle[2] + s * far + c * swing,
					}
				end
				knit:Add(
					Shape.tube(
						points,
						3.6,
						{ sides = 5, smooth = 2, colour = if i % 2 == 0 then WARM else KNIT, soft = 180 }
					)
				)
			end
			body:Add(knit)
			-- His belly: a ball of patches that others have sewn on for ninety years.
			local belly = Shape.ball(Vector3.new(74, 70, 60), 5):Paint(KNIT):Move(0, 50, 34)
			local plain = belly:Clone()
			local marks = Shape.new()
			for i, p in
				{
					{ -15, 63, SKY },
					{ 14, 66, 0xBFD9F2 },
					{ -20, 41, 0xBFD9F2 },
					{ 3, 44, SKY },
					{ 21, 45, WARM },
					{ -3, 27, SKY },
				}
			do
				local patch = Shape.slab(
					if i % 2 == 0
						then Shape.Outline.circle(8.6, 10)
						else { { -7.6, -7 }, { 7, -7.8 }, { 7.8, 7 }, { -7, 7.6 } },
					1.4,
					{ colour = p[3] }
				)
				if i % 3 ~= 2 then
					patch:Add(flake(Shape, 5, 0xFFFFFF), 0, 0, 0.9)
				end
				Plush.on(plain, patch, p[1], p[2], marks, 0.4)
			end
			body:Add(belly:Soft(180))
			-- The arms are inside the robe; one sees that he has folded them. And the scarf, wound twice.
			for _, side in { -1, 1 } do
				body:Add(Shape.tube({
					{ side * 46, 88, 0 },
					{ side * 60, 66, 18 },
					{ side * 52, 46, 40 },
					{ side * 30, 40, 58 },
				}, function(t)
					return 15 - 3 * t
				end, { sides = 9, smooth = 2, colour = KNIT, soft = 180 }))
				body:Add(
					Shape.tube(
						{ { side * 33, 41, 55 }, { side * 28, 39.5, 60 } },
						13.4,
						{ sides = 9, colour = SKY, soft = 180 }
					)
				)
			end
			for row = 0, 1 do
				local points = {}
				for i = 0, 15 do
					local a = i / 16 * 2 * math.pi
					points[i + 1] = {
						math.cos(a) * (43 - row * 3),
						92 + row * 11 + math.sin(a) * -4,
						math.sin(a) * (38 - row * 3),
					}
				end
				local scarf = Shape.tube(
					points,
					8.6,
					{ closed = true, sides = 7, smooth = 1, colour = 0xFBF3E2, soft = 180 }
				)
				scarf:Split(function(x, _, z)
					return Skin.saw(math.atan2(z, x) / math.pi * 9 + row) - 0.5
				end, SKY)
				body:Add(scarf)
			end
			return Plush.plain(make, body, marks)
		end,
	},
	["plush/floe_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			-- The face: two round fields that meet under the beak; honey where they end.
			local function field(x: number, y: number, z: number, more: number): number
				if z < 2 then
					return -1
				end
				local one = 1
					- math.sqrt(((math.abs(x) - 14) / (17 + more)) ^ 2 + ((y - 27) / (17 + more)) ^ 2)
				local two = 1 - math.sqrt((x / (18 + more)) ^ 2 + ((y - 15) / (13 + more)) ^ 2)
				return math.max(one, two)
			end
			head:Split(function(x, y, z)
				return math.min(field(x, y, z, 5), 20 - y)
			end, HONEY)
			head:Split(function(x, y, z)
				return field(x, y, z, 0)
			end, FACE)
			local marks = Shape.new()
			local z = plain:Front(0, 21) or 33
			marks:Add(Shape.ball(Vector3.new(15, 7, 17), 3, 2.2):Paint(BEAK):Turn(8, 0, 0), 0, 21.6, z + 3)
			marks:Add(Shape.ball(Vector3.new(11, 4, 11), 2, 2.2):Paint(0xD96F22), 0, 18, z + 1.6)
			for _, side in { -1, 1 } do
				Plush.on(plain, Plush.dome(Shape, 11, 7.6, 1.4, 0xF9A48F, 9), side * 25, 17, marks)
			end
			-- A ribbon round his brow, its two ends at the side.
			local ribbon = {}
			for i = 0, 17 do
				local a = i / 18 * 2 * math.pi
				ribbon[i + 1] =
					{ math.cos(a) * 31.6, 46 + math.sin(a) * -2 + math.cos(a) * 3, math.sin(a) * 30.4 }
			end
			marks:Add(
				Shape.tube(ribbon, 3.4, { closed = true, sides = 6, smooth = 1, colour = SKY, soft = 180 })
			)
			for i = 0, 1 do
				marks:Add(
					Shape.ball(Vector3.new(24, 7, 3.4), 2, 2.4):Paint(SKY):Turn(0, 28, -24 - i * 34),
					39,
					40 - i * 6,
					-9
				)
			end
			return make.Craft.pieces(
				make.Craft.plush(head, {
					seams = {
						function(_: number, _: number, pz: number)
							return pz + 4
						end,
					},
					fine = 0.3,
					depth = 0.02,
					stitch = 0.05,
					thread = 0x9FC0EC,
				}),
				Plush.plain(make, marks)
			)
		end,
	},
	["plush/floe_eyes"] = eyes({ 1, 1 }),
	["plush/floe_eyes_peek"] = eyes({ 0.1, 1 }, { 0.3, -0.2 }),
	["plush/floe_eyes_awake"] = eyes({ 0.08, 0.08 }),
	-- The three feathers on his crown. The root at the origin.
	["plush/floe_ear"] = function(make: Any)
		local Shape = make.Shape
		local ear = Shape.new()
		for i = -1, 1 do
			ear:Add(
				Shape.tube(
					{ { 0, -4, 0 }, { i * 5, 10, -3 }, { i * 13, 21 - math.abs(i) * 4, -9 } },
					function(t)
						return 5 - 2.4 * t
					end,
					{ sides = 8, smooth = 2, colour = if i == 0 then SKY else NAVY, soft = 180 }
				)
			)
		end
		return Plush.plain(make, ear)
	end,
	["plush/floe_paw"] = function(make: Any)
		local Shape = make.Shape
		local foot = Shape.puff(
			{ { 0, 7, -8, 12 }, { -11, 6, 8, 8 }, { 0, 6, 12, 8.6 }, { 11, 6, 8, 8 } },
			{ detail = 4, blend = 0.45, colour = BEAK }
		):Soft(180)
		return Plush.plain(make, foot)
	end,
	-- The egg he has been holding for ninety years, 26 high; it is warm. The same one is what he hides behind.
	["plush/floe_egg"] = function(make: Any)
		local Shape = make.Shape
		local egg = Shape.lathe(
			{ { 0, 26 }, { 5.6, 23.6 }, { 9.6, 16 }, { 10.6, 9 }, { 7.6, 2 }, { 0, 0 } },
			{ sides = 18, smooth = 2, colour = 0xFFF3E4, soft = 180 }
		)
		local plain, marks = egg:Clone(), Shape.new()
		for i, p in { { -4, 18, 4.4 }, { 5, 13, 5.4 }, { -5, 8, 5 }, { 3, 5, 3.4 }, { 2.6, 21, 3 } } do
			Plush.on(
				plain,
				Plush.dome(Shape, p[3], p[3], 0.5, if i % 2 == 0 then 0xF6B7A8 else 0xB9D3F0, 8),
				p[1],
				p[2],
				marks
			)
		end
		marks:Add(flake(Shape, 3, SKY), 0, 13.6, -10.6)
		return Plush.plain(make, egg, marks)
	end,
	-- Where it itches the ice has got into the wool: 10 high.
	["plush/floe_tuft"] = function(make: Any)
		local Shape = make.Shape
		local ice = Shape.new()
		for i = 0, 3 do
			local a = i * 2.1
			ice:Add(
				Shape.lathe(
					{ { 0, 10 - i * 1.7, true }, { 1.5, 7.4 - i * 1.7, true }, { 1.3, 0 }, { 0, -0.6 } },
					{ sides = 5, colour = if i % 2 == 0 then 0xBFE4FA else 0xE9F7FF }
				):Turn(math.cos(a) * i * 7, 0, math.sin(a) * i * 7),
				math.cos(a) * i * 0.7,
				0,
				math.sin(a) * i * 0.7
			)
		end
		return Plush.plain(make, ice)
	end,
	["plush/floe_bird"] = function(make: Any)
		local Shape = make.Shape
		local fly = Shape.ball(Vector3.new(2.4, 2, 3), 2):Paint(FACE):Soft(180)
		for _, side in { -1, 1 } do
			fly:Add(
				Shape.ball(Vector3.new(4.4, 0.5, 2), 2):Paint(SKY):Turn(0, side * 14, side * 14),
				side * 2.5,
				0.7,
				0
			)
		end
		return Plush.plain(make, fly)
	end,
}
