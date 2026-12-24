-- The tower: three stuffed animals as big as town halls, each 100 high and each on a cushion of its own, like the princess on her
-- pea: a pig who is glad, a mother sheep who sleeps, a chick who has never seen so much. Their faces are carved into the cloth
-- (Craft.Faces.carve) before it is sewn; the seam runs from ear to ear with a dent beside it, because all of them were stuffed
-- too full. Origin in the middle of the foot, they look to +z. On top of them somebody still knits.
local Plush = require(script.Parent.Parent.Plush)

local ROSE, CREAM, BUTTER, BERRY, SKY = Plush.PINK, Plush.CREAM, Plush.BUTTER, Plush.BERRY, Plush.SKY
local BLUSH, FLEECE, HOOF = 0xF77F9E, 0xFFF6E6, 0xB4466F
local FACE = 0x9DB6F0 -- of the sheep: next to a pig of rose hers is blue, or from above nobody knows whose face is whose

-- A cushion lying down, 112 from corner to corner of its side: its sides pulled in, its corners pinched, a tassel on each.
local function pillow(Shape: any, body: any, colour: number, tassel: number, turn: number)
	local half, line = 50, {}
	for corner = 0, 3 do
		for k = 0, 4 do
			local t = k / 5 * 2 - 1
			local x, y = half * t, half * (1 - 0.13 * (1 - t * t)) -- the side hangs in a little
			local a = -corner * math.pi / 2
			table.insert(line, 1, { x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a) })
		end
	end
	local lying = Shape.slab(line, 5, { puff = 9, rings = 3, colour = colour }):Soft(180)
	for corner = 0, 3 do
		local a = math.rad(45 + corner * 90)
		lying:Add(
			Shape.lathe(
				{ { 0, -3 }, { 4.4, 0 }, { 5.6, 7 }, { 0, 9 } },
				{ sides = 7, smooth = 0, colour = tassel, soft = 180 }
			):Turn(0, 0, 45 + corner * 90 - 90),
			math.cos(a) * 68,
			math.sin(a) * 68,
			0
		)
	end
	body:Add(lying:Turn(90, turn, 0), 0, 11.5, 0)
end

-- One of the three: a body that is a stuffed ball, wide where it sits, on its cushion. `more` puts limbs and ears on it before
-- the craft, `last` what no seam may touch.
local function pal(o: any)
	return {
		landmark = true,
		make = function(make: any)
			local Shape = make.Shape
			local body = Plush.cushion(Shape, o.wide, 84, o.deep, o.colour, 2.35, o.detail or 5)
				:Move(0, 59, 0)
			body:Warp(function(x, y, z) -- its own weight
				local low = math.clamp((62 - y) / 45, 0, 1)
				return x * (1 + 0.07 * low), y, z * (1 + 0.07 * low)
			end)
			if o.belly then
				local b = o.belly
				body:Split(function(x, y, z)
					return if z > 0 then 1 - (x / b[1]) ^ 2 - ((y - b[2]) / b[3]) ^ 2 else -1
				end, b[4])
			end
			o.more(Shape, body)
			pillow(Shape, body, o.pillow[1], o.pillow[2], o.pillow[3])
			local pieces = make.Craft.plush(body, {
				unit = 80,
				stitch = 0.085,
				depth = 0.035,
				fine = 0.42,
				thread = o.thread,
				seams = if o.sewn == false
					then false
					else {
						function(x, y, z)
							return if y > 24
									and math.abs(x) < 47
									and y < 99
								then z + 5 + 2 * math.sin(y * 0.06 + x * 0.02)
								else 40 -- the body, no more
						end,
					},
				face = o.face,
			})
			if o.last then
				o.last(Shape, pieces[1].shape)
			end
			return pieces
		end,
	}
end

-- Two short feet that stick out to the front, each with a dark cap of felt that has a cleft: trotters.
local function trotters(Shape: any, body: any, x: number, y: number, z: number, colour: number)
	for _, side in { -1, 1 } do
		body:Add(Shape.ball(Vector3.new(29, 25, 34), 3):Paint(colour):Soft(180), side * x, y, z)
		for _, half in { -1, 1 } do
			body:Add(
				Shape.ball(Vector3.new(13, 19, 15), 2):Paint(HOOF):Soft(180):Turn(0, half * 14, 0),
				side * x + half * 5.6,
				y,
				z + 12.5
			)
		end
	end
end

-- The sheep's head: her closed eyes and her open ones are laid on the same one.
local function sheepBody(Shape: any): any
	return Plush.cushion(Shape, 62, 50, 30, FACE, 2.2, 4):Move(0, 58, 34)
end

return {
	["plush/pal_pig"] = pal({
		wide = 98,
		deep = 84,
		colour = ROSE,
		thread = 0xFFD9E4,
		belly = { 26, 32, 22, 0xFFD3DD },
		pillow = { SKY, CREAM, 0 },
		face = {
			cute = true,
			cell = 0.6,
			y = 66,
			size = 24,
			apart = 0.98,
			mouth = "laugh",
			wide = 0.62,
			drop = 1.12,
			muzzle = 0.12,
			jaw = 0.1,
			lashes = false,
			lid = 0,
			iris = 0x8A4FD0,
			cheeks = BLUSH,
			skin = ROSE,
			look = { 0, -0.12 },
		},
		more = function(Shape, body)
			for _, side in { -1, 1 } do
				-- Ears that fold over in front.
				local ear = Shape.slab(
					Shape.Outline.smooth({ { 13, 8 }, { 11, -8 }, { 0, -21 }, { -11, -8 }, { -13, 8 } }, 2),
					3,
					{ puff = 3, rings = 2, colour = ROSE }
				):Soft(180)
				body:Add(ear:Turn(-24, side * 14, side * 26), side * 34, 99, 17)
			end
			for _, side in { -1, 1 } do -- arms too short to clap
				body:Add(
					Shape.ball(Vector3.new(30, 20, 21), 3)
						:Paint(ROSE)
						:Soft(180)
						:Turn(0, side * -30, side * -20),
					side * 50,
					43,
					20
				)
			end
			trotters(Shape, body, 27, 30, 36, ROSE)
		end,
		last = function(Shape, body)
			local z = body:Front(0, 57) or 40
			local snout = Plush.cushion(Shape, 22, 15, 11, 0xF27FA6, 2.3, 3)
			for _, side in { -1, 1 } do
				snout:Add(Shape.ball(Vector3.new(3.8, 6, 2.4), 2):Paint(0xA83562), side * 4.4, 0.2, 5)
			end
			body:Add(snout:Turn(-8, 0, 0), 0, 57, z + 1.5)
		end,
	}),
	-- She counts nothing, she sleeps. What belongs to her closed eyes and to her open ones comes below.
	["plush/pal_sheep"] = pal({
		wide = 94,
		deep = 78,
		colour = FLEECE,
		thread = 0xE9C8A8,
		pillow = { BUTTER, BERRY, 45 },
		detail = 3, -- only the fleece is seen of it
		sewn = false,
		more = function(Shape, body)
			-- Fleece: one skin over many curls, larger towards the crown.
			local curls = { { 0, 0, 0, 34 } }
			for i = 0, 27 do
				local up = 1 - (i + 0.5) / 28 * 1.62
				local a = i * 2.399
				local r = math.sqrt(math.max(0, 1 - up * up))
				curls[i + 2] =
					{ math.cos(a) * r * 41, up * 36, math.sin(a) * r * 34, 11.5 + 2 * ((i * 0.618) % 1) }
			end
			body:Add(Shape.puff(curls, { detail = 7, blend = 0.08 }):Paint(FLEECE):Soft(180), 0, 60, -3)
			body:Add(sheepBody(Shape))
			for i = -1, 1 do -- her fringe
				body:Add(
					Shape.ball(20 - 2 * math.abs(i), 2):Paint(FLEECE):Soft(180),
					i * 13,
					84 - 3 * math.abs(i),
					38
				)
			end
			for _, side in { -1, 1 } do
				local ear = Shape.slab(
					Shape.Outline.smooth({ { 0, 6 }, { 14, 8 }, { 25, 0 }, { 14, -8 }, { 0, -6 } }, 2),
					3,
					{ puff = 2.4, rings = 2, colour = FACE }
				):Soft(180)
				body:Add(
					(if side == 1 then ear else ear:Mirror("x")):Turn(0, side * 16, side * -24),
					side * 25,
					72,
					34
				)
			end
			trotters(Shape, body, 24, 29, 38, FACE)
		end,
		-- Her face is sewn on, with eyes that are shut.
		last = function(Shape, body)
			Plush.asleep(
				Shape,
				sheepBody(Shape),
				body,
				{ y = 60, size = 18, nose = 0x5566B8, cheeks = BLUSH }
			)
		end,
	}),
	-- The chick sees everything for the first time.
	["plush/pal_chick"] = pal({
		wide = 96,
		deep = 84,
		colour = BUTTER,
		thread = 0xFFF0B8,
		belly = { 30, 34, 26, 0xFFEBB0 },
		pillow = { BERRY, BUTTER, 20 },
		face = {
			cute = true,
			cell = 0.6,
			y = 70,
			size = 26,
			apart = 0.86,
			mouth = false,
			lashes = false,
			lid = 0,
			iris = 0x2F8FD8,
			cheeks = 0xFF9A7A,
			skin = BUTTER,
			look = { 0, -0.1 },
		},
		more = function(Shape, body)
			-- Three feathers on the crown, wings that would like to.
			for i = -1, 1 do
				body:Add(
					Shape.tube(
						{ { i * 3, 96, -4 }, { i * 9, 107, -5 }, { i * 17, 111 - math.abs(i) * 5, -3 } },
						function(t)
							return 5.6 - 2.4 * t
						end,
						{ sides = 8, smooth = 2, cap = "round", colour = BUTTER, soft = 180 }
					)
				)
			end
			for _, side in { -1, 1 } do
				local wing = Shape.slab(
					Shape.Outline.smooth(
						{ { 0, 10 }, { 14, 12 }, { 29, 20 }, { 27, 6 }, { 22, -6 }, { 10, -14 }, { 0, -10 } },
						2
					),
					4,
					{ puff = 4, rings = 2, colour = 0xF7BE4A }
				):Soft(180)
				body:Add(
					(if side == 1 then wing else wing:Mirror("x")):Turn(0, side * -18, 0),
					side * 44,
					52,
					6
				)
				for toe = -1, 1 do
					body:Add(
						Shape.tube(
							{ { side * 22, 23, 34 }, { side * 22 + toe * 8, 22, 52 - math.abs(toe) * 3 } },
							4.8,
							{ sides = 7, smooth = 0, cap = "round", colour = Plush.CORAL, soft = 180 }
						)
					)
				end
			end
		end,
		last = function(Shape, body)
			-- An open beak of felt.
			local z = body:Front(0, 55) or 40
			local beak = Shape.ball(Vector3.new(14, 12, 7), 2):Paint(0x7A2348)
			beak:Add(Shape.ball(Vector3.new(8, 5, 5), 2):Paint(0xF2707C), 0, -2.6, 1.6)
			local upper = Plush.cushion(Shape, 18, 7.5, 15, Plush.CORAL, 2, 3):Turn(-16, 0, 0)
			beak:Add(upper, 0, 4.8, 3)
			beak:Add(Plush.cushion(Shape, 14, 5.4, 11, Plush.CORAL, 2, 3):Turn(18, 0, 0), 0, -6, 2)
			body:Add(beak, 0, 55, z)
		end,
	}),
	-- As long as she sleeps: three letters of felt ...
	["plush/sheep_nap"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, at in { { -44, 84, 34, 10 }, { -57, 98, 30, 14 }, { -72, 118, 24, 19 } } do
			local s = at[4] / 2
			out:Add(
				Plush.limb(
					Shape,
					{ { -s, s, 0 }, { s, s, 0 }, { -s, -s, 0 }, { s, -s, 0 } },
					at[4] * 0.14,
					if i == 2 then BERRY else CREAM,
					6
				):Turn(0, 0, 14 - i * 6),
				at[1],
				at[2],
				at[3]
			)
		end
		return Plush.plain(make, out)
	end,
	-- ... and when somebody flies by, two eyes as large as windows.
	["plush/sheep_wake"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local eyes = make.Craft.Faces
				.carve(sheepBody(Shape), {
					cute = true,
					y = 63,
					size = 25,
					apart = 0.56,
					sink = 0.1,
					lid = 0,
					ring = 0.34,
					lashes = false,
					pupil = 0.6,
					mouth = false,
					iris = 0x5A6FE0,
				})
				.finish(Shape.new())
			for _, side in { -1, 1 } do -- what is left of them in the plain version
				eyes:Add(Shape.ball(17, 1):Paint(Plush.INK), side * 14, 63, 36)
			end
			return { make.Craft.piece(eyes, "Snow") }
		end,
	},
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
