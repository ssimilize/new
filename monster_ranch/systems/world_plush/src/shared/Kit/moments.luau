-- What one meets on the way through Plush Hills: the needle, the bear, the washing machine, and who sleeps under the quilt.
local Plush = require(script.Parent.Parent.Plush)

local PINK, MINT, BUTTER, LILAC = Plush.PINK, Plush.MINT, Plush.BUTTER, Plush.LILAC
local CREAM, BERRY, SKY, CORAL = Plush.CREAM, Plush.BERRY, Plush.SKY, Plush.CORAL
local FUR, BELLY = 0xC98B5C, 0xF6DDB4

local function bearHead(Shape: any)
	return Plush.cushion(Shape, 92, 80, 74, FUR, 2.3, 4)
		:Move(0, 66, -34)
		:Add(Plush.cushion(Shape, 42, 30, 24, BELLY, 2.2, 3), 0, 54, 4)
end

-- His face, a thing of its own at the same place as he.
local function bearFace(options: any)
	return Plush.mask(bearHead, 0, 74, 14, options)
end

-- She who sleeps under the quilt, without face and cap.
local function sleeperHead(Shape: any)
	return Plush.cushion(Shape, 104, 92, 78, LILAC, 2.3, 4)
		:Add(Plush.cushion(Shape, 40, 28, 24, CREAM, 2.2, 3), 0, -12, 34)
end

-- A box with a round hole of radius 47 through it, half of it: the front, 150 across. Outline as fields would tear, so it is laid
-- in strips from the hole to the edge.
local function frame(Shape, wide: number, high: number, hole: number, deep: number, colour): any
	local out = Shape.new()
	local ring = {}
	local steps = 24
	for i = 0, steps - 1 do
		local a = (i + 0.5) / steps * 2 * math.pi
		local c, s = math.cos(a), math.sin(a)
		-- The edge is a rounded square.
		local k = 1 / (math.abs(c) ^ 8 + math.abs(s) ^ 8) ^ (1 / 8)
		ring[i + 1] = { c, s, k }
	end
	local rows = {}
	for _, row in { { 0, 0 }, { 0.12, 4 }, { 0.86, 5 }, { 1, 0 }, { 1, -deep }, { 0, -deep }, { 0, 0 } } do
		local line = {}
		for i, r in ring do
			local x = r[1] * (hole + (r[3] * wide / 2 - hole) * row[1])
			local y = r[2] * (hole + (r[3] * high / 2 - hole) * row[1])
			line[i] = out:Vertex(x, y, row[2])
		end
		table.insert(rows, line)
	end
	local tone = Shape.Colour.of(colour)
	for j = 1, #rows - 1 do
		for i = 1, steps do
			local n = i % steps + 1
			local a, b, c, d = rows[j][i], rows[j][n], rows[j + 1][n], rows[j + 1][i]
			out:Triangle(a, d, c, tone, -1, 0)
			out:Triangle(a, c, b, tone, -1, 0)
		end
	end
	return out
end

return {
	-- The needle that sews the way ahead, 120 long, its point at the origin, it flies towards -z. In its eye the thread.
	["plush/big_needle"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local needle = Shape.lathe(
				{ { 0, 0 }, { 2.6, 16 }, { 4, 40 }, { 4, 96 } },
				{ sides = 9, colour = 0xDDE8F6, open = true }
			)
			local eye = {}
			for i = 0, 11 do
				local a = i / 12 * 2 * math.pi
				eye[i + 1] = { math.cos(a) * 6.4, 108 + math.sin(a) * 14, 0 }
			end
			needle:Add(
				Shape.tube(eye, 3.4, { closed = true, smooth = 1, sides = 6, colour = 0xDDE8F6, soft = 180 })
			)
			needle:Add(
				Plush.thread(
					Shape,
					{ { 0, 118, -4 }, { 0, 108, 6 }, { 3, 122, 12 }, { -2, 140, 6 } },
					2,
					Plush.RED,
					3
				)
			)
			-- It takes its work seriously.
			local face = Shape.new()
			for _, turn in { 0, 180 } do
				local one = Shape.new()
				for _, side in { -1, 1 } do
					one:Add(Plush.eye(Shape, 7, { look = { 0, -0.6 } }), side * 4, 88, 4)
					one:Add(
						Plush.limb(Shape, { { -3, 0, 0 }, { 3, 0, 0 } }, 0.8, Plush.INK, 4)
							:Turn(0, 0, side * 18),
						side * 4,
						94,
						4.4
					)
				end
				face:Add(one:Turn(0, turn, 0))
			end
			needle:Add(face)
			return { make.Craft.piece(needle:Turn(90, 0, 0):Shade(), "SmoothPlastic", { reflectance = 0.12 }) }
		end,
	},
	-- A sixth of one turn of the thread it leaves behind: radius 46 around z, goes 11 studs towards -z. It starts at angle 0.
	["plush/stitch"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 6 do
			local t = i / 6 * 1.16 - 0.08 -- a little longer than its share: no gap where the way bends
			local a = t * math.pi / 3
			points[i + 1] = { math.cos(a) * 46, math.sin(a) * 46, -t * 11 }
		end
		return Plush.plain(
			make,
			Shape.tube(points, 2.1, { sides = 6, smooth = 1, colour = Plush.RED, soft = 180 })
		)
	end,

	-- The bear, sitting, 190 high; the origin is in the middle of his chest, on its skin. He looks to +z. He has no eyes yet.
	["plush/bear"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Plush.cushion(Shape, 104, 116, 84, FUR, 2.3, 4):Move(0, -20, -42)
			body:Add(Plush.cushion(Shape, 66, 74, 24, BELLY, 2.3, 3), 0, -26, -10)
			local head = bearHead(Shape)
			for _, side in { -1, 1 } do
				head:Add(Plush.cushion(Shape, 32, 32, 16, FUR, 2.1, 3), side * 38, 102, -36)
				head:Add(Plush.dome(Shape, 20, 20, 4, PINK, 10), side * 38, 102, -28)
				body:Add(
					Plush.limb(
						Shape,
						{ { side * 30, -62, -34 }, { side * 46, -70, -4 }, { side * 50, -66, 22 } },
						19,
						FUR,
						8
					)
				)
				body:Add(Plush.dome(Shape, 26, 28, 5, BELLY, 10), side * 50, -66, 40)
			end
			body:Add(head)
			local front = Plush.dome(Shape, 16, 11, 7, Plush.INK, 9):Move(0, 63, 14)
			-- The patch where somebody hugged him through.
			front:Add(
				Shape.slab({ { 11, -10 }, { 10, 11 }, { -11, 10 }, { -10, -11 } }, 4, { colour = BERRY })
					:Turn(0, 30, 8),
				38,
				-14,
				-6
			)
			return Plush.done(make, body, front, { unit = 110, stitch = 0.075, fine = 0.6 })
		end,
	},
	["plush/bear_awake"] = bearFace({
		apart = 1.25,
		mouth = "cat",
		wide = 1.2,
		drop = 1.7,
		look = { 0, -0.5 },
		cheeks = PINK,
	}),
	["plush/bear_happy"] = bearFace({
		apart = 1.25,
		sleep = true,
		mouth = "laugh",
		wide = 1.2,
		drop = 1.7,
		cheeks = CORAL,
	}),
	-- His arm: from the shoulder at the origin forward (+z) and around to -x, where the two paws meet. The other one is turned over.
	["plush/bear_arm"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local arm = Plush.limb(
				Shape,
				{ { 0, 0, 0 }, { 14, -2, 36 }, { 6, 0, 78 }, { -26, 0, 102 }, { -48, 0, 104 } },
				function(t)
					return 17 - 2.5 * math.sin(t * math.pi)
				end,
				FUR,
				9
			)
			for i = -1, 1 do
				arm:Add(
					Plush.dome(Shape, 9, 9, 3, BELLY, 8):Turn(0, -90, 0),
					-65,
					i * 9,
					104 - math.abs(i) * 2
				)
			end
			return Plush.done(make, arm, nil, {
				unit = 90,
				stitch = 0.08,
				fine = 0.8,
				seams = {
					function(_, y)
						return y
					end,
				},
			})
		end,
	},

	-- The washing machine, 170 across, its hole 96: one flies in at the front (+z) and out at the back. Its eyes are its knobs.
	["plush/washer"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local box = frame(Shape, 150, 150, 50, 30, Plush.WHITE)
			box:Add(Shape.box(Vector3.new(146, 40, 46), { round = 9, steps = 2, colour = MINT }), 0, 92, -25)
			local front = Shape.new()
			for _, side in { -1, 1 } do
				front:Add(
					Plush.eye(Shape, 27, { look = { -side * 0.2, -0.8 }, sides = 14 }),
					side * 24,
					93,
					-1
				)
				front:Add(
					Plush.limb(Shape, { { -12, 0, 0 }, { 12, 0, 0 } }, 2.4, Plush.INK, 5)
						:Turn(0, 0, -side * 12),
					side * 25,
					113,
					-2
				)
				front:Add(
					Plush.button(Shape, 15, if side == 1 then BERRY else BUTTER, CREAM),
					side * 58,
					92,
					-2
				)
				-- Feet.
				box:Add(Plush.cushion(Shape, 34, 18, 50, MINT, 2.6, 2), side * 48, -80, -20)
			end
			-- The rubber lip of the door, the door itself open to the side.
			local lip, door = {}, {}
			for i = 0, 17 do
				local a = i / 18 * 2 * math.pi
				lip[i + 1] = { math.cos(a) * 52, math.sin(a) * 52, 4 }
				door[i + 1] = { math.cos(a) * 46, math.sin(a) * 46, 0 }
			end
			front:Add(
				Shape.tube(lip, 6, { closed = true, smooth = 1, sides = 6, colour = CORAL, soft = 180 })
			)
			front:Add(
				Shape.tube(door, 6, { closed = true, smooth = 1, sides = 6, colour = BUTTER, soft = 180 })
					:Turn(0, 70, 0),
				-72,
				0,
				50
			)
			return Plush.plain(make, box, front)
		end,
	},
	-- Its drum, radius 62, 74 long, middle at the origin: spins around z.
	["plush/drum"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local drum = Shape.new()
			local tones = { SKY, LILAC }
			-- Both skins: outside, then inside in the other direction.
			drum:Add(
				Shape.lathe(
					{ { 63, -37 }, { 63, 37 }, { 58, 37 }, { 58, -37 }, { 63, -37 } },
					{ sides = 24, colour = SKY, open = true }
				)
			)
			drum:Paint(tones[2], function(x, _, z)
				return math.floor((math.atan2(z, x) / math.pi + 1) * 6) % 2 == 0
			end)
			for i = 0, 2 do
				local a = i / 3 * 360
				drum:Add(Plush.cushion(Shape, 11, 70, 13, BUTTER, 3, 2):Move(56, 0, 0):Turn(0, a, 0))
			end
			return Plush.plain(make, drum:Turn(90, 0, 0))
		end,
	},
	-- What is being washed: a sock without its brother, 20 long.
	["plush/sock"] = function(make)
		local Shape = make.Shape
		local sock = Shape.tube({ { 0, 10, 0 }, { 0, 0, 0 }, { 1, -6, 0 }, { 8, -8, 0 } }, function(t)
			return 3.1 + 0.6 * math.sin(t * math.pi)
		end, { sides = 8, smooth = 2, colour = CORAL, soft = 180 })
		sock:Split(function(_, y)
			return y - 8.4
		end, BUTTER)
		sock:Split(function(x)
			return x - 7
		end, SKY)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Plush.eye(Shape, 2.8, {}), side * 1.6, 4, 3)
		end
		face:Add(
			Plush.thread(Shape, { { -1.4, 1.2, 3.3 }, { 0, 2, 3.5 }, { 1.4, 1.2, 3.3 } }, 0.24, Plush.INK, 2)
		)
		return Plush.plain(make, sock, face)
	end,

	-- Who sleeps under the quilt: she wears a nightcap and has never seen the sky, only felt it. A head of 104 on a
	-- pillow of 190, looks to +z; her faces are things of their own.
	["plush/sleeper"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = sleeperHead(Shape)
			for _, side in { -1, 1 } do
				head:Add(Plush.cushion(Shape, 34, 36, 18, LILAC, 2.1, 3), side * 44, 38, -4)
			end
			local cap = Shape.lathe(
				{ { 0, 84 }, { 5, 78 }, { 20, 44 }, { 42, 8 }, { 46, 0 }, { 44, -6 }, { 0, -4 } },
				{ sides = 14, smooth = 1, colour = BERRY }
			)
			cap:Split(function(_, y)
				return 10 - y
			end, CREAM)
			cap:Bend(70, 0)
			head:Add(cap, 0, 38, 0)
			local face = Plush.dome(Shape, 15, 10, 6, Plush.INK, 9):Move(0, -4, 45)
			local pillow = Plush.cushion(Shape, 190, 116, 44, CREAM, 3.6, 4):Move(0, -4, -46)
			for k = 0, 3 do
				local sx, sy = if k % 2 == 0 then 1 else -1, if k < 2 then 1 else -1
				pillow:Add(Plush.pompom(Shape, 20, BUTTER, k, 2), sx * 92, -4 + sy * 54, -46)
			end
			return Plush.plain(make, head:Add(pillow), face)
		end,
	},
	["plush/sleeper_nap"] = Plush.mask(
		sleeperHead,
		0,
		10,
		20,
		{ apart = 1.15, sleep = true, mouth = "o", wide = 0.7, drop = 1.6, cheeks = PINK }
	),
	["plush/sleeper_wake"] = Plush.mask(
		sleeperHead,
		0,
		10,
		22,
		{ apart = 1.05, mouth = "laugh", wide = 0.8, drop = 1.35, cheeks = CORAL, look = { 0, 0.3 } }
	),
	-- Her feet, which are too long for the blanket: one of them, 90 long, sole to +z, toes up. They wiggle.
	["plush/foot"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local foot = Plush.cushion(Shape, 46, 74, 30, LILAC, 2.4, 3):Move(0, 30, 0)
			foot:Add(Plush.limb(Shape, { { 0, 4, -8 }, { 0, 0, -44 }, { 0, -4, -80 } }, 19, LILAC, 8))
			local front = Plush.dome(Shape, 32, 38, 5, PINK, 11):Move(0, 20, 13)
			for i = -1, 1 do
				foot:Add(Shape.ball(18, 2):Paint(LILAC), i * 15, 66 - math.abs(i) * 4, 2)
				front:Add(Plush.dome(Shape, 11, 11, 3, PINK, 8), i * 15, 65 - math.abs(i) * 4, 10)
			end
			-- A hole in the sock would have been worse.
			front:Add(
				Shape.slab({ { 7, -6 }, { 6, 7 }, { -7, 6 }, { -6, -7 } }, 2.4, { colour = BUTTER }),
				9,
				44,
				15
			)
			return Plush.plain(make, foot, front)
		end,
	},
	-- One arm of the mobile with felt stars on threads; it hangs from the quilt and turns. 90 across, 60 high, top at 0.
	["plush/mobile"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Plush.thread(Shape, { { 0, 0, 0 }, { 0, -12, 0 } }, 0.6, CREAM)
			for i = 0, 1 do
				local c, s = math.cos(i * math.pi / 2), math.sin(i * math.pi / 2)
				out:Add(
					Plush.limb(
						Shape,
						{ { -44 * c, -14, -44 * s }, { 0, -11, 0 }, { 44 * c, -14, 44 * s } },
						1.5,
						Plush.BROWN,
						6
					)
				)
				for _, side in { -1, 1 } do
					local x, z, long = side * 43 * c, side * 43 * s, 22 + 9 * i + 5 * side
					out:Add(Plush.thread(Shape, { { x, -14, z }, { x, -14 - long, z } }, 0.5, CREAM))
					local tone = ({ BUTTER, PINK, SKY, MINT })[i * 2 + (side + 3) / 2]
					local star = Plush.star(Shape, 11, tone, 3)
					if side == 1 then
						star:Add(
							Plush.face(
								Shape,
								star,
								0,
								1,
								3.4,
								{ sleep = i == 1, mouth = "smile", drop = 0.7 }
							)
						)
					end
					out:Add(star, x, -24 - long, z)
				end
			end
			return Plush.plain(make, out)
		end,
	},
	-- What hangs in front of one's eyes after a hit: thread in loops, 10 across, both ends loose.
	["plush/tangle"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 26 do
			local a = i * 0.93
			local r = 2.2 + 1.7 * math.sin(i * 0.7 + 1)
			points[i + 1] = { math.cos(a) * r + (i - 13) * 0.17, math.sin(a) * r, 0.25 * math.sin(i * 2.1) }
		end
		points[28] = { 5, 6, 0 }
		points[29] = { 8, 7, 0 }
		return Plush.plain(
			make,
			Shape.tube(points, 0.24, { sides = 4, smooth = 2, colour = Plush.RED, soft = 180 })
		)
	end,
}
