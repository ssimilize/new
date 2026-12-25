-- What one meets on the way through Plush Hills: the needle, the bear, the washing machine, and who sleeps under the quilt.
local Plush = require(script.Parent.Parent.Plush)

local PINK, MINT, BUTTER, LILAC = Plush.PINK, Plush.MINT, Plush.BUTTER, Plush.LILAC
local CREAM, BERRY, SKY, CORAL = Plush.CREAM, Plush.BERRY, Plush.SKY, Plush.CORAL
local GINGER, TABBY = 0xF5A565, 0xDB7B3E
local FUR, BELLY = 0xCDA077, 0xFFEFD6

-- The bear's head without its ears: a ball stuffed too full, a muzzle of paler cloth.
local function bearHead(Shape: any)
	return Plush.cushion(Shape, 108, 92, 84, FUR, 2.2, 4)
		:Move(0, 72, -36)
		:Add(Plush.cushion(Shape, 46, 34, 30, BELLY, 2.1, 3), 0, 54, 2)
end

-- She who sleeps under the quilt, without face, ears and cap: a rabbit.
local function sleeperHead(Shape: any)
	return Plush.cushion(Shape, 108, 94, 80, CREAM, 2.2, 5)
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

	-- The bear, sitting, 200 high; the origin is in the middle of his chest, on its skin. He looks to +z and cannot believe that
	-- somebody comes.
	["plush/bear"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Plush.cushion(Shape, 108, 118, 88, FUR, 2.2, 3):Move(0, -20, -44)
			body:Add(Plush.cushion(Shape, 70, 78, 26, BELLY, 2.2, 3), 0, -24, -11)
			body:Add(bearHead(Shape))
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(38, 38, 20), 3):Paint(FUR):Soft(180), side * 42, 112, -38)
				body:Add(
					Shape.ball(Vector3.new(25, 25, 10), 2):Paint(0xF7B6A0):Soft(180),
					side * 42,
					112,
					-30
				)
				body:Add(
					Shape.tube(
						{ { side * 30, -62, -34 }, { side * 46, -68, -2 }, { side * 50, -64, 24 } },
						function(t)
							return 19 + 5 * t
						end,
						{ sides = 10, smooth = 0, cap = "round", colour = FUR, soft = 180 }
					)
				)
				body:Add(Shape.ball(Vector3.new(34, 36, 12), 2):Paint(BELLY):Soft(180), side * 51, -63, 43)
			end
			-- The patch where somebody hugged him through.
			local pieces = make.Craft.plush(body, {
				unit = 110,
				stitch = 0.085,
				depth = 0.03,
				fine = 0.6,
				thread = 0xFFE3BC,
				seams = {
					function(x, y, z)
						return if y > -70 and math.abs(x) < 53 then z + 42 + 3 * math.sin(y * 0.05) else 60
					end,
				},
				face = {
					cute = true,
					cell = 0.72,
					y = 77,
					size = 27,
					apart = 0.98,
					mouth = "smile",
					wide = 0.62,
					drop = 1.04,
					muzzle = 0,
					jaw = 0,
					lashes = false,
					iris = 0x6B3E1E,
					cheeks = 0xF58A78,
					skin = FUR,
					look = { 0, -0.2 },
				},
			})
			local out = pieces[1].shape
			local nose = Shape.ball(Vector3.new(17, 11.5, 9), 3):Paint(Plush.INK):Soft(180)
			nose:Add(Shape.ball(Vector3.new(5, 2.6, 2), 2):Paint(0xB9A6C9):Soft(180), -3, 3.2, 3.6)
			Plush.on(bearHead(Shape), nose, 0, 61, out, 1)
			local patch = Shape.slab(
				{ { 11, -10 }, { 10, 11 }, { -11, 10 }, { -10, -11 } },
				3,
				{ puff = 2, rings = 1, colour = BERRY }
			):Turn(0, 26, 8)
			out:Add(patch, 38, 4, -5)
			return pieces
		end,
	},
	-- When somebody is in his arms he shuts his eyes: two lids that lie over the open ones, at the place of the bear.
	["plush/bear_shut"] = function(make)
		local Shape = make.Shape
		local head, out = bearHead(Shape), Shape.new()
		for _, side in { -1, 1 } do
			local x = side * 26.5
			local z = head:Front(x, 77) or 0
			local lid = Shape.ball(Vector3.new(34, 34, 26), 4):Paint(FUR):Soft(180):Move(x, 77, z - 1)
			out:Add(lid)
			local arc = {}
			for i = 0, 6 do
				local u = i / 3 - 1
				local ax, ay = x + u * 11, 74 + 8 * (1 - u * u)
				arc[i + 1] = { ax, ay, (lid:Front(ax, ay) or z) + 0.7 }
			end
			out:Add(
				Shape.tube(arc, 1.7, { sides = 6, smooth = 1, cap = "round", colour = Plush.INK, soft = 180 })
			)
		end
		return Plush.plain(make, out)
	end,
	-- His arm: from the shoulder at the origin forward (+z) and around to -x, where the two paws meet. The other one is turned over.
	["plush/bear_arm"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local arm = Shape.tube(
				{ { 0, 0, 0 }, { 14, -2, 36 }, { 6, 0, 78 }, { -26, 0, 102 }, { -48, 0, 104 } },
				function(t)
					return 19 - 2 * math.sin(t * math.pi)
				end,
				{ sides = 14, smooth = 2, cap = "round", colour = FUR, soft = 180 }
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
				stitch = 0.045,
				fine = 0.8,
				thread = 0xFFE3BC,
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
				-- Its bare side: a patch where it once had a hole, sewn on all round, and the label with its three signs.
				local patch = Shape.new()
				patch:Add(
					Shape.box(
						Vector3.new(4, 52, 30),
						{ round = 1.6, steps = 1, colour = if side == 1 then CORAL else BERRY }
					)
				)
				for i = 0, 13 do
					local up, along
					if i < 8 then
						up, along = (i % 4 - 1.5) * 13, if i < 4 then -16 else 16
					else
						up, along = if i < 11 then -27 else 27, (i % 3 - 1) * 10
					end
					patch:Add(
						Shape.box(
							if i < 8 then Vector3.new(2.4, 2.2, 7) else Vector3.new(2.4, 7, 2.2),
							{ colour = CREAM }
						):Minor(),
						1.6 * side,
						up,
						along
					)
				end
				box:Add(patch:Turn(side * 11, 0, 0), side * 74.5, 18, -26)
				box:Add(Shape.box(Vector3.new(2.4, 20, 14), { colour = CREAM }), side * 75.5, -42, -34)
				for i = -1, 1 do
					box:Add(
						Shape.box(Vector3.new(1.4, 3, 8 - 2 * i), { colour = Plush.INK }):Minor(),
						side * 77,
						-42 + i * 6,
						-34
					)
				end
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

	-- Who sleeps under the quilt: a rabbit with a nightcap, she has never seen the sky, only felt it. A head of 108 on a
	-- pillow of 190, looks to +z; her closed eyes and her open ones are things of their own.
	["plush/sleeper"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = sleeperHead(Shape)
			for _, side in { -1, 1 } do
				-- Long ears that lie on the pillow, rose inside.
				local ear = Shape.slab(
					Shape.Outline.smooth(
						{ { -11, 0 }, { -17, 34 }, { -13, 62 }, { 0, 74 }, { 13, 62 }, { 17, 34 }, { 11, 0 } },
						2
					),
					6,
					{ puff = 6, rings = 2, colour = CREAM }
				):Soft(180)
				ear:Add(Shape.ball(Vector3.new(19, 52, 9), 3):Paint(PINK):Soft(180), 0, 38, 8.4)
				head:Add(ear:Turn(0, 0, -side * 52), side * 36, 24, -12)
			end
			local cap = Shape.tube(
				{ { 0, 34, -8 }, { 2, 56, -8 }, { 14, 78, -6 }, { 34, 86, 2 }, { 50, 76, 10 } },
				function(t)
					return 40 - 33 * t ^ 0.8
				end,
				{ sides = 14, smooth = 2, colour = 0xFFDC8C, soft = 180 }
			)
			head:Add(cap)
			local rim = {}
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				rim[i + 1] = { math.cos(a) * 41, 36, math.sin(a) * 34 - 6 }
			end
			head:Add(
				Shape.tube(rim, 7, { closed = true, sides = 7, smooth = 0, colour = Plush.WHITE, soft = 180 })
			)
			head:Add(Plush.pompom(Shape, 19, Plush.WHITE, 3, 3), 54, 68, 12)
			local pillow = Plush.cushion(Shape, 196, 122, 46, PINK, 3, 4):Move(0, 4, -48)
			local out = Plush.plain(make, head:Add(pillow))
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Plush.on(
					sleeperHead(Shape),
					Shape.ball(Vector3.new(19, 14, 6), 2):Paint(0xF9A3B8):Soft(180):Minor(),
					side * 32,
					-12,
					face
				)
			end

			out[1].shape:Add(face)
			return out
		end,
	},
	["plush/sleeper_nap"] = function(make)
		local Shape = make.Shape
		return Plush.plain(
			make,
			Plush.asleep(
				Shape,
				sleeperHead(Shape),
				Shape.new(),
				{ y = 4, size = 28, cheeks = false, nose = 0xE0568A }
			)
		)
	end,
	["plush/sleeper_wake"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = sleeperHead(Shape)
			local eyes = make.Craft.Faces
				.carve(head, {
					cute = true,
					y = 5,
					size = 28,
					apart = 0.68,
					sink = 0.42,
					lid = 0,
					ring = 0.3,
					lashes = false,
					pupil = 0.62,
					mouth = false,
					iris = 0x4E86E6,
				})
				.finish(Shape.new())
			local plain = sleeperHead(Shape)
			Plush.on(plain, Shape.ball(Vector3.new(13, 9, 8), 2):Paint(0xE0568A):Soft(180), 0, -9, eyes, 1)
			Plush.on(plain, Plush.mouth(Shape, 22, 15), 0, -18, eyes, 1.4)
			return { make.Craft.piece(eyes, "Snow") }
		end,
	},
	-- Her feet, which are too long for the blanket: one of them in its sock, 90 long, sole to +z, toes up. It wiggles.
	["plush/foot"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local sock = Shape.tube(
				{ { 0, 0, -84 }, { 0, 0, -56 }, { 0, 0, -28 }, { 0, 5, -4 }, { 0, 28, 5 }, { 0, 54, 2 } },
				function(t)
					return 18 + 5 * math.sin(math.clamp(t * 1.2 - 0.3, 0, 1) * math.pi)
				end,
				{ sides = 12, smooth = 3, cap = "round", colour = 0x7DB6EC, soft = 180 }
			)
			-- A cap for the toes.
			sock:Split(function(_, y)
				return y - 46
			end, CREAM)
			-- A hole in it would have been worse.
			sock:Add(
				Shape.slab(
					{ { 8, -7 }, { 7, 8 }, { -8, 7 }, { -7, -8 } },
					3,
					{ puff = 2, rings = 1, colour = BUTTER }
				)
					:Turn(0, 0, 12),
				3,
				26,
				25
			)
			return Plush.plain(make, sock)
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

	-- 34 studs of string towards +z.
	["plush/string"] = function(make)
		local Shape = make.Shape
		return Plush.plain(
			make,
			Shape.tube({ { 0, 0, 0 }, { 0, 0, 34 } }, 0.7, { sides = 4, colour = CREAM })
		)
	end,
	-- What stands there in the dark, 110 high, front +z. It is the bunny, but who knows that.
	["plush/shadow"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local thing = Plush.cushion(Shape, 78, 84, 40, Plush.NIGHT, 2.6, 3):Move(0, 40, 0)
			thing:Paint(0x2A2760, function(_, y)
				return y < 26
			end)
			for _, side in { -1, 1 } do
				thing:Add(
					Plush.limb(
						Shape,
						{ { side * 18, 72, 0 }, { side * 26, 96, 0 }, { side * 44, 112, 4 } },
						function(t)
							return 9 - 7 * t
						end,
						Plush.NIGHT,
						6
					)
				)
				thing:Add(
					Plush.limb(
						Shape,
						{ { side * 34, 50, 0 }, { side * 58, 62, 8 }, { side * 62, 88, 16 } },
						7,
						Plush.NIGHT,
						6
					)
				)
			end
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Plush.dome(Shape, 20, 15, 4, 0xFFE14A, 9):Turn(0, 0, side * 22), side * 17, 56, 18)
				face:Add(Plush.dome(Shape, 5, 13, 5, Plush.INK, 6), side * 15, 56, 21)
			end
			for i = -3, 3 do
				local tooth = Shape.slab({ { -4, 0 }, { 0, -9 }, { 4, 0 } }, 2, { colour = Plush.WHITE })
				face:Add(tooth, i * 7, 34 + 0.5 * i * i, 20)
			end
			return Plush.plain(make, thing, face:Minor())
		end,
	},
	-- The cat, awake: her head, 104 across, front +z. Everything about her is pupils.
	["plush/cat"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function skull(): any
				return Plush.cushion(Shape, 104, 84, 80, GINGER, 2.2, 5)
			end
			local head = skull()
			-- Stripes on the crown, as somebody sewed them on.
			for i = -1, 1 do
				local line = {}
				for k = 0, 3 do
					local x, y = i * (15 - k * 1.2), 27 + k * 4
					line[k + 1] = { x, y, (head:Front(x, y) or 20) + 0.4 }
				end
				head:Add(Shape.tube(line, function(t)
					return 1.2 + 2.6 * math.sin(math.clamp(t, 0.08, 0.92) * math.pi)
				end, { sides = 6, smooth = 1, cap = "round", colour = TABBY, soft = 180 }):Minor())
			end
			for _, side in { -1, 1 } do
				for _, row in { { 1, 0, GINGER }, { 0.6, 6, 0xF9A8B4 } } do
					local k = row[1]
					local ear = Shape.slab(
						Shape.Outline.smooth({
							{ -17 * k, -10 * k },
							{ -11 * k, 13 * k },
							{ 0, 28 * k },
							{ 11 * k, 13 * k },
							{ 17 * k, -10 * k },
						}, 2),
						5 * k,
						{ puff = 5 * k, rings = if k == 1 then 2 else 1, colour = row[3] }
					):Soft(180)
					head:Add(ear:Turn(-6, 0, side * -20), side * 34, 39, row[2] - 8)
				end
				head:Add(Plush.cushion(Shape, 26, 20, 18, CREAM, 2.1, 3), side * 10, -17, 33)
			end
			local out = Plush.plain(make, head)
			local body = out[1].shape
			make.Craft.Faces.put(body, {
				y = 6,
				size = 33,
				apart = 0.8,
				sides = 18,
				lid = 0,
				lashes = false,
				pupil = 0.8,
				mouth = false,
				iris = 0x3FB48A,
				cheeks = false,
				lash = TABBY,
			})
			local front = skull():Add(Plush.cushion(Shape, 40, 20, 18, CREAM, 2.1, 3), 0, -17, 33)
			Plush.on(front, Shape.ball(Vector3.new(12, 8, 7), 2):Paint(0xE0568A):Soft(180), 0, -8, body, 0.6)
			local line = {}
			for i = 0, 8 do
				local u = i / 4 - 1
				line[i + 1] = { u * 11, 1.4 - 4.6 * math.abs(math.sin(u * math.pi)), 0 }
			end
			Plush.on(
				front,
				Shape.tube(line, 1.3, { sides = 5, cap = "round", colour = Plush.INK, soft = 180 }):Minor(),
				0,
				-15,
				body,
				1
			)
			for _, side in { -1, 1 } do
				for k = 0, 1 do
					body:Add(
						Plush.thread(
							Shape,
							{ { side * 24, -14 - k * 6, 36 }, { side * 58, -9 - k * 12, 32 } },
							0.9,
							Plush.WHITE
						)
					)
				end
			end
			return out
		end,
	},
	-- Her paw with a bit of arm, 100 long: the paw at the origin, its pads to +z, the arm towards -y.
	["plush/paw"] = function(make)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, -96, -8 }, { 2, -46, -9 }, { 0, -6, -4 } }, function(t)
			return 21 - 5 * t
		end, { sides = 11, smooth = 5, cap = "round", colour = GINGER, soft = 180 })
		arm:Paint(TABBY, function(_, y)
			return y < -26 and math.floor(-y / 10) % 2 == 0
		end)
		local paw = Plush.cushion(Shape, 42, 36, 27, CREAM, 2.2, 3)
		local pads = Plush.dome(Shape, 18, 14, 4, 0xF9A8B4, 10):Move(0, -4, 12.4)
		for i = -1, 1 do
			paw:Add(Shape.ball(17, 2):Paint(CREAM):Soft(180), i * 12.5, 15 - math.abs(i) * 3, 3)
			pads:Add(Plush.dome(Shape, 8, 8, 3, 0xF9A8B4, 7), i * 11.5, 14 - math.abs(i) * 3, 10.6)
		end
		return Plush.plain(make, arm:Add(paw), pads)
	end,
}
