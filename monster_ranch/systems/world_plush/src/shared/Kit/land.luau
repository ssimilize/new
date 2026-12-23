-- The quilt that is the ground of Plush Hills, with its zip; islands that are hats and cushions; what stands on them.
local Plush = require(script.Parent.Parent.Plush)

local PINK, BUTTER, LILAC = Plush.PINK, Plush.BUTTER, Plush.LILAC
local CREAM, BERRY, SKY, CORAL = Plush.CREAM, Plush.BERRY, Plush.SKY, Plush.CORAL

-- The quilt has two colours, laid like a chessboard, pale enough that what stands on it is seen: rose and sky.
local WARM, COOL = 0xF9B9CC, 0xA6D2F2

local WAY = 242 -- studs from the tower to the middle of the outer patches

-- One stuffed patch between two angles (degrees) and two radii, both sides good. The tower is towards -z. straight = this edge
-- ("in" or "out") follows the zip, a line, and not the circle.
local function patch(
	Shape,
	a0: number,
	a1: number,
	r0: number,
	r1: number,
	middle: number,
	colour,
	thick: number,
	straight: string?
)
	-- Two skins of cloth, sewn together at the edge and stuffed: they meet their neighbours in a valley.
	local out = Shape.new()
	local GRID = 4
	local tone = Shape.Colour.of(colour)
	local deep = Shape.Colour.dark(tone, 0.24)
	local skins = {}
	for index, side in { 1, -1 } do
		local rows = {}
		for i = 0, GRID do
			rows[i] = {}
			for k = 0, GRID do
				-- Lines closer to the edge than to each other: there it is round.
				local x, z =
					math.sin((i / GRID * 2 - 1) * math.pi / 2), math.sin((k / GRID * 2 - 1) * math.pi / 2)
				local up = 0.16 + 0.84 * ((1 - x ^ 4) * (1 - z ^ 4)) ^ 0.5
				local a = math.rad((a0 + a1) / 2 + x * (a1 - a0) / 2)
				local t = (z + 1) / 2
				local r = r0 + t * (r1 - r0)
				if straight then
					local line = WAY / math.cos(a)
					r = if straight == "out" then r0 + t * (line - r0) else line + t * (r1 - line)
				end
				rows[i][k] = out:Vertex(math.sin(a) * r, side * up * thick, math.cos(a) * r - middle)
			end
		end
		skins[index] = rows
		for i = 0, GRID - 1 do
			for k = 0, GRID - 1 do
				local a, b, c, d = rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k + 1]
				local edge = i == 0 or k == 0 or i == GRID - 1 or k == GRID - 1
				local cloth = if edge then Shape.Colour.mix(tone, deep, 0.35) else tone
				if side == 1 then
					out:Quad(a, d, c, b, cloth, -1, 0)
				else
					out:Quad(a, b, c, d, cloth, -1, 0)
				end
			end
		end
	end
	-- The edge between both, narrow, seen only where the quilt ends.
	local top, low = skins[1], skins[2]
	for i = 0, GRID - 1 do
		out:Quad(top[i][0], top[i + 1][0], low[i + 1][0], low[i][0], deep, -1, 0)
		out:Quad(top[i + 1][GRID], top[i][GRID], low[i][GRID], low[i + 1][GRID], deep, -1, 0)
		out:Quad(top[0][i + 1], top[0][i], low[0][i], low[0][i + 1], deep, -1, 0)
		out:Quad(top[GRID][i], top[GRID][i + 1], low[GRID][i + 1], low[GRID][i], deep, -1, 0)
	end
	return out:Soft(180)
end

-- Big stitches along a line, both sides.
local function sew(Shape, into: any, from: { number }, to: { number }, count: number, colour, size: number)
	local dx, dz = to[1] - from[1], to[2] - from[2]
	local turn = math.deg(math.atan2(dx, dz)) + 90
	for i = 1, count do
		local t = (i - 0.5) / count
		into:Add(
			Shape.box(Vector3.new(size * 0.95, size * 1.5, size * 0.2), { colour = colour })
				:Turn(0, turn, 0)
				:Minor(),
			from[1] + dx * t,
			0,
			from[2] + dz * t
		)
	end
end

local function at(a: number, r: number, middle: number): { number }
	return { math.sin(math.rad(a)) * r, math.cos(math.rad(a)) * r - middle }
end

local function sector(make, half: number, r0: number, r1: number, middle: number, colours: any, badge: any)
	local Shape = make.Shape
	local out = Shape.new()
	local half2 = (r0 + r1) / 2
	local index = 0
	for row = 0, 1 do
		for col = -1, 1 do
			index += 1
			out:Add(
				patch(
					Shape,
					(col - 0.5) * half * 2 / 3,
					(col + 0.5) * half * 2 / 3,
					if row == 0 then r0 else half2,
					if row == 0 then half2 else r1,
					middle,
					colours[index],
					13
				)
			)
		end
	end
	local sewn = Shape.new()
	for _, a in { -half / 3, half / 3 } do
		sew(Shape, sewn, at(a, r0 + 6, middle), at(a, r1 - 6, middle), 6, CREAM, 11)
	end
	sew(Shape, sewn, at(-half + 1, half2, middle), at(half - 1, half2, middle), 6, CREAM, 11)
	badge(Shape, sewn, index)
	return Plush.plain(make, out, sewn)
end

-- Something sewn on below, where the climb sees it, and above.
local function badge(into: any, thing: any, x: number, z: number, y: number)
	into:Add(thing:Clone():Turn(90, 0, 0), x, -y, z)
	into:Add(thing:Turn(-90, 0, 0), x, y, z)
end

-- Half of the patch with the zip: "in" is the side of the tower.
local function half(make, side: string, colours: any)
	local Shape = make.Shape
	local out, sewn = Shape.new(), Shape.new()
	local inner = side == "in"
	for col = -1, 1 do
		out:Add(
			patch(
				Shape,
				(col - 0.5) * 10,
				(col + 0.5) * 10,
				if inner then 172 else WAY,
				if inner then WAY else 312,
				WAY,
				colours[col + 2],
				13,
				if inner then "out" else "in"
			)
		)
	end
	-- What it is stuffed with comes out when it opens, and there are stars in it. As long as it is shut nobody sees that.
	local s = if inner then -1 else 1
	for i = -2, 2 do
		sewn:Add(Plush.pompom(Shape, 15, Plush.WHITE, i + 5, 2), i * 24, 1.4 * math.sin(i * 3), s * 8)
		if i % 2 == 0 then
			sewn:Add(Plush.star(Shape, 6.4, BUTTER):Turn(90, i * 40, 0), i * 24 + 10, 0, s * 2)
		end
	end
	-- The tape and its teeth.
	sewn:Add(Shape.box(Vector3.new(122, 15, 5), { colour = Plush.NIGHT }), 0, 0, s * 4)
	for i = 0, 12 do
		sewn:Add(
			Shape.box(Vector3.new(4.8, 19, 7), { colour = BUTTER }):Minor(),
			(i - 6) * 9.4 + (if inner then 0 else 4.7) - 2,
			0,
			s * 1
		)
	end
	local shape = if inner then Shape.Outline.heart(24) else Shape.Outline.circle(13, 12)
	badge(
		sewn,
		Shape.slab(shape, 2, { puff = 2, rings = 1, colour = if inner then BERRY else BUTTER }),
		0,
		s * 38,
		12
	)
	return Plush.plain(make, out, sewn)
end

-- An island that is a knitted hat on its head: ground at 0, a pompom at the bottom.
local function hat(make, colours: any, deep: number)
	local Shape = make.Shape
	local cap = Shape.lathe({
		{ 0, 0 },
		{ 15.5, 0.6 },
		{ 18.6, -1.4 },
		{ 19, -6.5 },
		{ 16.6, -8.4 },
		{ 15.4, -deep * 0.5 },
		{ 8, -deep * 0.86 },
		{ 0, -deep },
	}, {
		sides = 18,
		smooth = 1,
		colour = colours[1],
		wave = function(a, t)
			return 1 + (if t > 0.55 then 0.03 else 0.012) * math.sin(a * 9)
		end,
	})
	cap:Split(function(_, y)
		return -8.6 - y
	end, colours[2])
	cap:Split(function(x, y, z)
		return 2.4 - math.abs(y + deep * 0.52 - 0.9 * math.sin(math.atan2(z, x) * 9))
	end, colours[3])
	cap:Add(Plush.pompom(Shape, 11, colours[3], 3, 3), 0, -deep - 3, 0)
	return cap
end

return {
	-- The quilt, outer ring, 30 degrees of it: from 172 to 312 studs; its middle at 242, outwards is +z.
	["plush/quilt"] = {
		landmark = true,
		make = function(make)
			return sector(
				make,
				15,
				172,
				312,
				WAY,
				{ WARM, COOL, WARM, COOL, WARM, COOL },
				function(Shape, into)
					badge(into, Plush.star(Shape, 17, BUTTER, 3), 0, -35, 15)
				end
			)
		end,
	},
	["plush/quilt_heart"] = {
		landmark = true,
		make = function(make)
			return sector(
				make,
				15,
				172,
				312,
				WAY,
				{ COOL, WARM, COOL, WARM, COOL, WARM },
				function(Shape, into)
					badge(
						into,
						Shape.slab(Shape.Outline.heart(34, 22), 3, { puff = 4, rings = 1, colour = 0xEF6A92 }),
						0,
						33,
						14
					)
				end
			)
		end,
	},
	-- The inner ring, 45 degrees: from 52 to 172, its middle at 114.
	["plush/quilt_in"] = {
		landmark = true,
		make = function(make)
			return sector(
				make,
				22.5,
				52,
				172,
				114,
				{ COOL, WARM, COOL, WARM, COOL, WARM },
				function(Shape, into)
					badge(into, Plush.button(Shape, 20, BUTTER, BERRY), 0, 28, 14)
				end
			)
		end,
	},
	["plush/zip_in"] = {
		landmark = true,
		make = function(make)
			return half(make, "in", { COOL, WARM, COOL })
		end,
	},
	["plush/zip_out"] = {
		landmark = true,
		make = function(make)
			return half(make, "out", { WARM, COOL, WARM })
		end,
	},
	-- What runs along the teeth, 24 wide, and who hangs on it and thinks she is pulling: a mouse. Runs along x.
	["plush/slider"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local metal = Shape.box(Vector3.new(26, 25, 20), { round = 5, steps = 2, colour = BUTTER })
			metal:Add(Shape.box(Vector3.new(10, 30, 8), { round = 2, colour = CORAL }))
			local ring = {}
			for i = 0, 9 do
				local a = i / 10 * 2 * math.pi
				ring[i + 1] = { math.cos(a) * 9, math.sin(a) * 12 - 26, 0 }
			end
			metal:Add(
				Shape.tube(ring, 2.2, { closed = true, smooth = 1, sides = 5, colour = BUTTER, soft = 180 })
			)
			local mouse = Plush.cushion(Shape, 19, 23, 17, LILAC, 2.2, 3):Move(0, -58, 0)
			mouse:Add(Plush.cushion(Shape, 18, 16, 16, LILAC, 2.2, 3), 0, -43, 1)
			for _, side in { -1, 1 } do
				mouse:Add(Plush.dome(Shape, 13, 13, 3, PINK, 10), side * 9, -35, 0)
				mouse:Add(Plush.dome(Shape, 15, 15, 3, LILAC, 10):Turn(0, 180, 0), side * 9, -35, 0)
				mouse:Add(
					Plush.limb(
						Shape,
						{ { side * 7, -51, 2 }, { side * 11, -44, 4 }, { side * 4, -36, 1 } },
						2.2,
						LILAC,
						5
					)
				)
				mouse:Add(
					Plush.limb(
						Shape,
						{ { side * 5, -68, 0 }, { side * 7, -75, 4 }, { side * 6, -80, 7 } },
						2.6,
						LILAC,
						5
					)
				)
			end
			mouse:Add(
				Plush.limb(
					Shape,
					{ { 0, -66, -7 }, { 6, -74, -14 }, { -3, -84, -16 }, { 5, -92, -12 } },
					1.1,
					PINK,
					4
				)
			)
			local face = Plush.face(
				Shape,
				mouse,
				0,
				-41,
				5,
				{ mouth = "laugh", nose = BERRY, drop = 0.75, wide = 0.9 }
			)
			metal:Add(mouse)
			return Plush.plain(make, metal, face)
		end,
	},
	-- The quilt from far away, in one piece: 640 across.
	["plush/quilt_far"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local tones = { WARM, COOL }
		for i = 0, 7 do
			out:Add(
				Plush.cushion(Shape, 200, 30, 190, tones[i % 2 + 1], 3, 2):Turn(0, -i * 45, 0),
				math.cos(i * math.pi / 4) * 215,
				0,
				math.sin(i * math.pi / 4) * 215
			)
		end
		return Plush.plain(make, out)
	end,

	-- Islands: two hats, 38 across, and a footstool with legs.
	["plush/isle_hat"] = {
		landmark = true,
		make = function(make)
			return Plush.plain(make, hat(make, { PINK, CREAM, BUTTER }, 27))
		end,
	},
	["plush/isle_cap"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local cap = hat(make, { BUTTER, SKY, CORAL }, 21)
			-- He lives in it and looks out below.
			local face = Plush.face(
				Shape,
				cap,
				0,
				-11,
				5,
				{ mouth = "smile", drop = 0.7, look = { 0, -0.6 }, wide = 0.8, lift = 0.1 }
			)
			for _, side in { -1, 1 } do
				cap:Add(
					Plush.limb(
						Shape,
						{ { side * 18, -5, 0 }, { side * 21, -14, 0 }, { side * 18.6, -23, 1 } },
						1.5,
						CORAL,
						5
					)
				)
				cap:Add(Plush.pompom(Shape, 5.4, SKY, side + 3, 2), side * 18.6, -25, 1)
			end
			return Plush.plain(make, cap, face)
		end,
	},
	-- A hill that is somebody's back, 118 across and 60 high: she has pulled the blanket up to her chin and sleeps. Far away.
	["plush/hill"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function back(): any
				return Plush.cushion(Shape, 110, 86, 88, PINK, 2.2, 4)
			end
			local hill = back()
			for _, side in { -1, 1 } do
				hill:Add(
					Shape.ball(Vector3.new(30, 32, 18), 3):Paint(PINK):Soft(180):Turn(0, 0, side * -16),
					side * 34,
					42,
					0
				)
				hill:Add(
					Shape.ball(Vector3.new(19, 21, 10), 2):Paint(0xFFD3DD):Soft(180):Turn(0, 0, side * -16),
					side * 34.5,
					42,
					6
				)
			end
			-- The blanket, its hem folded over.
			local cover = Plush.cushion(Shape, 122, 60, 100, 0x8CC3EE, 2.7, 3):Move(0, -30, 0)
			local hem = {}
			for i = 0, 23 do
				local a = i / 24 * 2 * math.pi
				local c, s = math.cos(a), math.sin(a)
				local k = 1 / (math.abs(c) ^ 2.6 + math.abs(s) ^ 2.6) ^ (1 / 2.6)
				hem[i + 1] = { c * k * 56, -9 + 2.4 * math.sin(a * 5), s * k * 46 }
			end
			cover:Add(
				Shape.tube(hem, 7, { closed = true, sides = 6, smooth = 0, colour = CREAM, soft = 180 })
			)
			hill:Add(cover)
			local pieces = Plush.craft(make, hill, {
				unit = 80,
				fine = 0.8,
				stitch = 0.12,
				seams = {
					function(x, y, z)
						return if y > 0 and math.abs(x) < 52 then z + 8 else 40
					end,
				},
			})
			Plush.asleep(
				Shape,
				back(),
				pieces[1].shape,
				{ y = 20, size = 24, nose = 0xB8436F, cheeks = 0xF26F95 }
			)
			return pieces
		end,
	},
	-- A night light, 46 high, hanging from a thread of 40. Somebody is afraid of the dark, and it is not you.
	["plush/lamp"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local arc = {}
			for i = 0, 10 do
				local a = math.rad(62 + i / 10 * 236)
				arc[i + 1] = { math.cos(a) * 15, math.sin(a) * 15, 0 }
			end
			local moon = Shape.tube(arc, function(t)
				return 0.6 + 7 * math.sin(t * math.pi)
			end, { sides = 8, smooth = 1, colour = 0xF2C95A, soft = 180 })
			local cap = Shape.lathe(
				{ { 0, 24 }, { 3, 22 }, { 9, 8 }, { 11, 0 }, { 0, 0 } },
				{ sides = 10, smooth = 1, colour = LILAC }
			)
				:Turn(0, 0, 26)
				:Move(4, 17, 0)
			cap:Add(Plush.pompom(Shape, 7, CREAM, 2, 2), -8, 38, 0)
			cap:Add(Plush.thread(Shape, { { 3, 20, 0 }, { 3, 78, 0 } }, 0.6, CREAM))
			for i, row in { { -6, -30, BUTTER }, { 10, -36, CORAL } } do
				cap:Add(Plush.thread(Shape, { { row[1], -14, 0 }, { row[1], row[2], 0 } }, 0.4, CREAM))
				cap:Add(Plush.star(Shape, 4.4, row[3]):Turn(0, 0, i * 20), row[1], row[2] - 3, 0)
			end
			return make.Craft.pieces(
				{ make.Craft.piece(moon, "Neon", { light = true }) },
				Plush.plain(make, cap)
			)
		end,
	},
	-- A tree of pompoms, 20 high.
	["plush/tree"] = function(make)
		local Shape = make.Shape
		local tree = Plush.limb(Shape, { { 0, -0.6, 0 }, { 1, 5, 0 }, { 0, 10, 0 } }, function(t)
			return 1.9 - 0.6 * t
		end, Plush.BROWN, 7)
		for i, row in { { 0, 14, 0, 11, BERRY }, { -4.6, 10, 2, 7, PINK }, { 4.8, 11, -1, 7.6, CORAL } } do
			tree:Add(Plush.pompom(Shape, row[4], row[5], i, if i == 1 then 3 else 2), row[1], row[2], row[3])
		end
		return Plush.plain(make, tree)
	end,
	-- Flowers that are buttons, on stalks of thread, 9 high.
	["plush/flowers"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, row in { { 0, 9, 0, BUTTER }, { 4, 6, 1, CREAM }, { -3.6, 7, -1, SKY } } do
			out:Add(
				Plush.thread(Shape, { { row[1] * 0.4, -0.4, 0 }, { row[1], row[2], row[3] } }, 0.36, 0x5F9E6C)
			)
			out:Add(
				Plush.button(Shape, 4.6, row[4], BERRY):Turn(-24, i * 20, 0),
				row[1],
				row[2],
				row[3] + 0.3
			)
		end
		out:Plain("rod")
		return Plush.plain(make, out)
	end,
	-- A spool as big as a house, 26 high, its red thread run out to one side.
	["plush/spool"] = function(make)
		local Shape = make.Shape
		local spool = Shape.lathe(
			{ { 0, 0 }, { 10, 0 }, { 10, 3.4 }, { 6, 5 }, { 6, 21 }, { 10, 22.6 }, { 10, 26 }, { 0, 26 } },
			{ sides = 14, colour = Plush.BROWN }
		)
		spool:Add(
			Shape.lathe(
				{ { 7.4, 5 }, { 8.6, 7 }, { 8.4, 13 }, { 8.8, 19 }, { 7.2, 21 } },
				{ sides = 14, colour = Plush.RED, open = true }
			)
		)
		for i = 0, 3 do
			spool:Add(
				Plush.thread(
					Shape,
					{ { -6.4, 7.5 + i * 4, 5.4 }, { 0, 7 + i * 4, 8.9 }, { 6.4, 6.4 + i * 4, 5.4 } },
					0.5,
					0xF4677A,
					2
				)
			)
		end
		spool:Add(
			Plush.thread(
				Shape,
				{ { 8, 8, 2 }, { 14, 2, 5 }, { 20, 0.6, 2 }, { 26, 0.6, 6 } },
				0.6,
				Plush.RED,
				3
			)
		)
		return Plush.plain(make, spool)
	end,
	-- Stuffing that got away, 30 across, a star in it.
	["plush/cloud"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.puff(
			{ { 0, 0, 0, 8 }, { 10, -1.4, 1, 6 }, { -9.6, -1, -1, 6.4 }, { 3, 5.4, 0, 6 }, { -4, -4, 2, 5 } },
			{ detail = 3, blend = 1 }
		):Paint(Plush.WHITE)
		cloud:Add(Plush.star(Shape, 3.4, BUTTER):Turn(10, 0, 14), -5, 1.4, 6.6)
		return Plush.plain(make, cloud)
	end,
}
