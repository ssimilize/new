-- The tower: cushions as big as houses, held together by a scarf that is still being knitted at the top.
local Plush = require(script.Parent.Parent.Plush)

local STACK = {
	{ 43, 28, Plush.PINK, 3.2, 0 },
	{ 36, 24, Plush.MINT, 2.4, 1 },
	{ 45, 27, Plush.LILAC, 3.4, 2 },
	{ 38, 25, Plush.BUTTER, 2.4, 3 },
}

local function cushions(Shape: any, detail: number)
	local body, y = Shape.new(), 0
	for i, row in STACK do
		local cushion = Plush.cushion(
			Shape,
			row[1] * 2,
			row[2] * 1.18,
			row[1] * 2,
			row[3],
			row[4],
			if i % 2 == 1 then detail else 3
		):Turn(0, row[5] * 34, 0)
		body:Add(cushion, 1.4 * math.sin(i * 2), y + row[2] / 2, 1.4 * math.cos(i * 3))
		y += row[2] - 1.3
	end
	return body
end

-- A face for the third cushion, a thing of its own: the tower is the same for all of them.
local function face(options: any)
	return Plush.mask(function(Shape)
		return cushions(Shape, 4)
	end, 0, 67, 18, options)
end

return {
	-- 100 studs of it, a face goes on top at the same place.
	["plush/tower"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body, front = cushions(Shape, 4), Shape.new()
			for i, a in { 0.6, 2.6, 4.7 } do
				front:Add(
					Plush.button(Shape, 12, if i % 2 == 0 then Plush.BERRY else Plush.CREAM, Plush.INK)
						:Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 41,
					13,
					math.sin(a) * 41
				)
			end
			-- The scarf goes once around in 100 studs, so the next piece takes it up where this one lets go.
			local scarf = {}
			for i = 0, 12 do
				local a = i / 12 * 2 * math.pi + 0.6
				scarf[i + 1] = { math.cos(a) * 45, i / 12 * 100, math.sin(a) * 45 }
			end
			local knit = Shape.tube(
				scarf,
				7.5,
				{ sides = 6, smooth = 2, flat = 0.45, colour = Plush.BERRY, soft = 180, up = Vector3.yAxis }
			)
			knit:Paint(Plush.CREAM, function(_, h)
				return h % 25 < 9
			end)
			front:Add(knit)
			return Plush.done(make, body, front, {
				unit = 70,
				stitch = 0.14,
				fine = 0.9,
				-- At the sides: no thread over a face.
				seams = {
					function(_, _, z)
						return z + 6
					end,
				},
			})
		end,
	},
	["plush/tower_smile"] = face({ apart = 0.85, mouth = "cat", wide = 1.2, drop = 0.6, look = { 0, 0.2 } }),
	["plush/tower_wow"] = face({ apart = 0.85, mouth = "laugh", wide = 1.1, drop = 0.4, pupil = 0.7 }),
	["plush/tower_nap"] = face({ apart = 0.85, sleep = true, mouth = "o", wide = 0.8, drop = 0.7 }),
	-- One knitting needle, 130 long: its tip is the origin, it goes up. The other one is the same.
	["plush/needle"] = function(make)
		local Shape = make.Shape
		local needle = Shape.lathe(
			{ { 0, 0 }, { 2.4, 9 }, { 3, 20 }, { 3, 122 }, { 0, 122 } },
			{ sides = 9, colour = Plush.SKY }
		)
		needle:Add(Shape.ball(15, 3):Paint(Plush.BERRY), 0, 128, 0)
		needle:Add(
			Plush.face(Shape, Shape.ball(15, 3), 0, 1, 4, { sleep = true, mouth = false, cheeks = false }),
			0,
			128,
			0
		)
		return Plush.plain(make, needle)
	end,
	-- What they are knitting, 80 across, and the cat who found it. Its foot at 0.
	["plush/knitting"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wool = Shape.new()
			for i = 0, 2 do
				local ring = {}
				for k = 0, 13 do
					local a = k / 14 * 2 * math.pi
					local r = 38 - i * 3 + 1.5 * math.sin(a * 5 + i * 2)
					ring[k + 1] = { math.cos(a) * r, i * 9 + 5 + 1.6 * math.sin(a * 4), math.sin(a) * r }
				end
				wool:Add(Shape.tube(ring, 7.4, {
					closed = true,
					smooth = 1,
					sides = 6,
					colour = if i % 2 == 0 then Plush.BERRY else Plush.CREAM,
					soft = 180,
				}))
			end
			wool:Add(Plush.cushion(Shape, 66, 16, 66, Plush.BERRY, 2.6, 3), 0, 20, 0)
			-- The cat, a loaf with a tail around it.
			local cat = Plush.cushion(Shape, 54, 26, 44, Plush.CORAL, 2.3, 4):Move(0, 37, 0)
			local head = Plush.cushion(Shape, 30, 25, 25, Plush.CORAL, 2.3, 3):Move(8, 42, 22)
			for _, side in { -1, 1 } do
				head:Add(
					Shape.lathe(
						{ { 0, 12 }, { 2, 10 }, { 6.5, 0 }, { 0, 0 } },
						{ sides = 7, colour = Plush.CORAL }
					)
						:Scale(1, 1, 0.6)
						:Turn(0, 0, -side * 16),
					8 + side * 9,
					50,
					22
				)
			end
			cat:Add(head)
			cat:Add(
				Plush.limb(
					Shape,
					{ { -24, 32, 4 }, { -30, 29, 24 }, { -10, 29, 34 }, { 14, 29, 38 } },
					4.6,
					Plush.CORAL,
					7
				)
			)
			cat:Paint(Plush.CREAM, function(x, y)
				return x > 8 and y < 32 and y > 20
			end)
			local face = Plush.face(
				Shape,
				head,
				8,
				43,
				6.4,
				{ sleep = true, mouth = "cat", nose = Plush.BERRY, drop = 0.9, cheeks = Plush.PINK }
			)
			wool:Add(cat)
			return Plush.done(make, wool, face, { unit = 60, seams = false, fine = 0.8 })
		end,
	},
}
