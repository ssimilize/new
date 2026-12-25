-- The quilt that is the ground of Plush Hills, with its zip; islands that are hats and cushions; what stands on them.
local Plush = require(script.Parent.Parent.Plush)

local PINK, BUTTER, LILAC = Plush.PINK, Plush.BUTTER, Plush.LILAC
local CREAM, BERRY, SKY, CORAL = Plush.CREAM, Plush.BERRY, Plush.SKY, Plush.CORAL

-- The quilt is a flower: twelve petals, rose and cream by turns, each with a paler middle, around a tufted heart of butter. Seen
-- from above, on the way home, no other floor of the sky looks like it.
local ROSE, BLUSH, MILK, PETAL = 0xF58FB0, 0xFFC9D9, 0xFFE9D8, 0xFFF8EE
local GOLD, HONEY = 0xFBD46D, 0xF3BC4C

local WAY = 242 -- studs from the tower to the middle of the petals
local ROOT, SHOULDER, TIP = 150, 262, 326 -- where a petal begins, ends at its sides, ends in its middle

local function at(a: number, r: number, middle: number): { number }
	return { math.sin(math.rad(a)) * r, math.cos(math.rad(a)) * r - middle }
end

-- A stuffed pad between two angles (degrees), both sides good: two skins that meet at the edge. The tower is towards -z.
-- from, to = radii as functions of x, -1 to 1 across the pad. Lines lie closer at the edge than in the middle: there it is round.
local function pad(Shape, o: any)
	local out = Shape.new()
	local ALONG, ACROSS = o.along or 6, o.across or 10
	local tone, pale = Shape.Colour.of(o.colour), Shape.Colour.of(o.pale or o.colour)
	local deep = Shape.Colour.dark(tone, 0.2)
	local function skin(x: number, z: number, side: number): (number, number, number)
		local up = 0.14 + 0.86 * (math.max(0, 1 - math.abs(x) ^ 2.6) * math.max(0, 1 - math.abs(z) ^ 3)) ^ 0.5
		local a = math.rad((o.a0 + o.a1) / 2 + x * (o.a1 - o.a0) / 2)
		local r0, r1 = o.from(x, a), o.to(x, a)
		local r = r0 + (z + 1) / 2 * (r1 - r0)
		return math.sin(a) * r, side * up * o.thick, math.cos(a) * r - o.middle
	end
	local function line(i: number, n: number): number
		return math.sin((i / n * 2 - 1) * math.pi / 2)
	end
	local skins = {}
	for index, side in { 1, -1 } do
		local rows = {}
		for i = 0, ACROSS do
			rows[i] = {}
			for k = 0, ALONG do
				rows[i][k] = out:Vertex(skin(line(i, ACROSS), line(k, ALONG), side))
			end
		end
		skins[index] = rows
		for i = 0, ACROSS - 1 do
			for k = 0, ALONG - 1 do
				local a, b, c, d = rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k + 1]
				local inside = i > 1 and i < ACROSS - 2 and k > 0 and k < ALONG - 1
				local edge = i == 0 or k == 0 or i == ACROSS - 1 or k == ALONG - 1
				local cloth = if inside then pale elseif edge then Shape.Colour.mix(tone, deep, 0.3) else tone
				if side == 1 then
					out:Quad(a, d, c, b, cloth, -1, 0)
				else
					out:Quad(a, b, c, d, cloth, -1, 0)
				end
			end
		end
	end
	-- The edge between both, narrow, seen only where the flower ends.
	local top, low = skins[1], skins[2]
	for i = 0, ACROSS - 1 do
		out:Quad(top[i][0], top[i + 1][0], low[i + 1][0], low[i][0], deep, -1, 0)
		out:Quad(top[i + 1][ALONG], top[i][ALONG], low[i][ALONG], low[i + 1][ALONG], deep, -1, 0)
	end
	for i = 0, ALONG - 1 do
		out:Quad(top[0][i + 1], top[0][i], low[0][i], low[0][i + 1], deep, -1, 0)
		out:Quad(top[ACROSS][i], top[ACROSS][i + 1], low[ACROSS][i + 1], low[ACROSS][i], deep, -1, 0)
	end
	return out:Soft(180):Plain("box"), skin
end

-- Big stitches where the paler middle is sewn on: points in x and z of the pad, a stitch between each two of them, both sides.
local function sew(Shape, into: any, skin: any, points: any, colour, size: number)
	for _, side in { 1, -1 } do
		for i = 1, #points - 1 do
			local p, q = points[i], points[i + 1]
			local ax, ay, az = skin(p[1], p[2], side)
			local bx, by, bz = skin(q[1], q[2], side)
			local long = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2 + (bz - az) ^ 2)
			into:Add(
				Shape.box(Vector3.new(size * 0.3, size * 0.24, long * 0.62), { colour = colour })
					:Turn(
						-math.deg(math.asin(math.clamp((by - ay) / long, -1, 1))),
						math.deg(math.atan2(bx - ax, bz - az)),
						0
					)
					:Minor(),
				(ax + bx) / 2,
				(ay + by) / 2 + side * size * 0.04,
				(az + bz) / 2
			)
		end
	end
end

local SEAM = math.sin(math.rad(54)) -- where the paler middle ends, across
local function hem(from: number, to: number): any
	local points = {}
	for i = 0, 3 do
		points[i + 1] = { -SEAM, from + (to - from) * i / 3 }
	end
	for i = 1, 4 do
		points[4 + i] = { -SEAM + 2 * SEAM * i / 4, to }
	end
	for i = 1, 3 do
		points[8 + i] = { SEAM, to + (from - to) * i / 3 }
	end
	return points
end

local function root(): number
	return ROOT
end
-- Its round end, with the notch that a blossom has.
local function tip(x: number): number
	return SHOULDER + (TIP - SHOULDER) * math.sqrt(math.max(0, 1 - x * x)) - 30 * math.exp(-(x / 0.24) ^ 2)
end
local function straight(_, a: number): number
	return WAY / math.cos(a)
end

-- One petal, 30 degrees, its middle at WAY.
local function petal(make, colour, pale, thread, badge: any)
	local Shape = make.Shape
	local body, skin = pad(Shape, {
		a0 = -15,
		a1 = 15,
		from = root,
		to = tip,
		middle = WAY,
		colour = colour,
		pale = pale,
		thick = 22,
	})
	local sewn = Shape.new()
	sew(Shape, sewn, skin, hem(-0.5, 0.87), thread, 11)
	badge(Shape, sewn)
	return Plush.plain(make, body, sewn)
end

-- Something sewn on below, where the climb sees it, and above.
local function badge(into: any, thing: any, x: number, z: number, y: number)
	into:Add(thing:Clone():Turn(90, 0, 0), x, -y, z)
	into:Add(thing:Turn(-90, 0, 0), x, y, z)
end

-- Half of the petal with the zip: "in" is the side of the tower.
local function half(make, side: string)
	local Shape = make.Shape
	local inner = side == "in"
	local out = pad(Shape, {
		a0 = -15,
		a1 = 15,
		from = if inner then root else straight,
		to = if inner then straight else tip,
		middle = WAY,
		colour = MILK,
		pale = PETAL,
		thick = 19,
		along = 4,
	})
	local sewn = Shape.new()
	-- What it is stuffed with comes out when it opens, and there are stars in it. As long as it is shut nobody sees that.
	local s = if inner then -1 else 1
	for i = -2, 2 do
		sewn:Add(Plush.pompom(Shape, 15, Plush.WHITE, i + 5, 2), i * 24, 1.4 * math.sin(i * 3), s * 8)
		if i % 2 == 0 then
			sewn:Add(Plush.star(Shape, 6.4, BUTTER):Turn(90, i * 40, 0), i * 24 + 10, 0, s * 2)
		end
	end
	-- The tape and its teeth.
	sewn:Add(Shape.box(Vector3.new(124, 16, 5), { colour = Plush.NIGHT }), 0, 0, s * 4)
	for i = 0, 12 do
		sewn:Add(
			Shape.box(Vector3.new(4.8, 20, 7), { colour = BUTTER }):Minor(),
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
		s * 40,
		18.4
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
	-- A petal, 30 degrees of the outer ring: from 150 to 326 studs; its middle at 242, outwards is +z.
	["plush/quilt"] = {
		landmark = true,
		make = function(make)
			return petal(make, ROSE, BLUSH, CREAM, function(Shape, into)
				badge(into, Plush.star(Shape, 17, BUTTER, 3), 0, 14, 22.4)
			end)
		end,
	},
	["plush/quilt_heart"] = {
		landmark = true,
		make = function(make)
			return petal(make, MILK, PETAL, 0xF58FB0, function(Shape, into)
				badge(
					into,
					Shape.slab(Shape.Outline.heart(34, 22), 3, { puff = 4, rings = 1, colour = 0xEF6A92 }),
					0,
					14,
					22.4
				)
			end)
		end,
	},
	-- The heart of the flower, 45 degrees of it: three lobes from 52 to 172, its middle at 114, pinched by a button each.
	["plush/quilt_in"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out, sewn = Shape.new(), Shape.new()
			for lobe = -1, 1 do
				out:Add((pad(Shape, {
					a0 = lobe * 15 - 7.5,
					a1 = lobe * 15 + 7.5,
					from = function()
						return 52
					end,
					to = function(x)
						return 156 + 18 * math.sqrt(math.max(0, 1 - x * x))
					end,
					middle = 114,
					colour = if lobe == 0 then HONEY else GOLD,
					thick = 21,
					across = 6,
					along = 5,
				})))
			end
			for _, a in { -7.5, 7.5 } do
				local p = at(a, 104, 114)
				badge(sewn, Plush.dome(Shape, 15, 15, 5, ROSE, 12), p[1], p[2], 9)
			end
			return Plush.plain(make, out, sewn)
		end,
	},
	["plush/zip_in"] = {
		landmark = true,
		make = function(make)
			return half(make, "in")
		end,
	},
	["plush/zip_out"] = {
		landmark = true,
		make = function(make)
			return half(make, "out")
		end,
	},
	-- What runs along the teeth, 24 wide, with a tab as long as a door, and who rides on it and thinks she is pulling: a mouse.
	-- Runs along x.
	["plush/slider"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local metal = Shape.box(Vector3.new(30, 25, 24), { round = 5, steps = 2, colour = BUTTER })
			-- The tab below: whoever comes from there sees at once what this is.
			local tab = Shape.slab(
				Shape.Outline.smooth(
					{ { -7, 0 }, { -13, -26 }, { -14, -44 }, { 0, -54 }, { 14, -44 }, { 13, -26 }, { 7, 0 } },
					2
				),
				4,
				{ puff = 1.4, rings = 1, colour = CORAL }
			)
			tab:Add(Plush.star(Shape, 9, CREAM, 6), 0, -36, 0)
			metal:Add(tab, 0, -17, 0)
			local ring = {}
			for i = 0, 9 do
				local a = i / 10 * 2 * math.pi
				ring[i + 1] = { 0, math.sin(a) * 8 - 16, math.cos(a) * 8 }
			end
			metal:Add(
				Shape.tube(ring, 2.2, { closed = true, smooth = 1, sides = 6, colour = BUTTER, soft = 180 })
			)
			-- She sits on it, holds on with both hands and looks up.
			local mouse = Plush.cushion(Shape, 24, 22, 22, LILAC, 2.2, 3):Move(0, 21, -2)
			mouse:Add(Plush.cushion(Shape, 25, 22, 22, LILAC, 2.2, 3), 0, 39, 0)
			for _, side in { -1, 1 } do
				mouse:Add(Plush.dome(Shape, 17, 17, 3, PINK, 10), side * 13, 51, -1)
				mouse:Add(Plush.dome(Shape, 19, 19, 3, LILAC, 10):Turn(0, 180, 0), side * 13, 51, -1)
				mouse:Add(
					Plush.limb(
						Shape,
						{ { side * 9, 26, 6 }, { side * 14, 20, 11 }, { side * 11, 13, 12 } },
						2.8,
						LILAC,
						6
					)
				)
			end
			mouse:Add(
				Plush.limb(
					Shape,
					{ { 0, 14, -11 }, { 4, 18, -21 }, { -3, 27, -26 }, { 3, 36, -23 } },
					1.3,
					PINK,
					5
				)
			)
			local face =
				Plush.face(Shape, mouse, 0, 41, 7, { mouth = "laugh", nose = BERRY, drop = 0.75, wide = 0.9 })
			metal:Add(mouse)
			return Plush.plain(make, metal, face)
		end,
	},
	-- The flower from far away, in one piece: 640 across.
	["plush/quilt_far"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			out:Add(
				Plush.cushion(Shape, 180, 28, 128, if i % 2 == 0 then ROSE else MILK, 2.2, 2)
					:Turn(0, -i * 30, 0),
				math.cos(a) * 236,
				0,
				math.sin(a) * 236
			)
		end
		out:Add(Plush.cushion(Shape, 340, 40, 340, GOLD, 2.2, 2))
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
	-- A night light, 46 high, hanging from a thread of 40: a stuffed moon, asleep on both sides, sewn of panels like the shade of a lamp. In
	-- his arms hangs the bulb, under a dark cap. Somebody is afraid of the dark, and it is not you.
	["plush/lamp"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function body(): any
				local arc = {}
				for i = 0, 12 do
					local a = math.rad(58 + i / 12 * 244)
					arc[i + 1] = { math.cos(a) * 13, math.sin(a) * 15, 0 }
				end
				return Shape.tube(arc, function(t)
					return 0.8 + 7.6 * math.sin(t * math.pi) ^ 0.8
				end, { sides = 12, smooth = 1, colour = 0xFFD979, soft = 180 })
			end
			local moon = body()
			-- Panels, amber and honey by turns: one tells its round back by them, by day as in the light of its bulb.
			moon:Paint(function(x, y)
				local panel = math.floor((math.deg(math.atan2(y / 15, x / 13)) % 360 - 58) / 27.1)
				return if panel % 2 == 0 then 0xFFDC82 else 0xF5B24A
			end)
			local pieces = Plush.craft(make, moon, {
				unit = 30,
				thread = 0xC9661F,
				seams = {
					function(_, _, z)
						return z
					end,
				},
			})
			local face = Plush.asleep(
				Shape,
				body(),
				Shape.new(),
				{ x = -11, y = 1, size = 6, apart = 4.2, nose = CORAL }
			)
			local other = Plush.asleep(
				Shape,
				body():Turn(0, 180, 0),
				Shape.new(),
				{ x = 11, y = 1, size = 6, apart = 4.2, nose = CORAL }
			)
			pieces[1].shape:Add(face:Add(other:Turn(0, 180, 0)))
			local NIGHT, HEM = 0x4B3E9E, 0xFFF3E0
			local cap = Shape.lathe(
				{ { 0, 24 }, { 3, 22 }, { 9, 8 }, { 11.4, 1 }, { 0, 1 } },
				{ sides = 12, smooth = 1, colour = NIGHT }
			)
			cap:Add(
				Shape.lathe(
					{ { 9, 4.4 }, { 12, 3.6 }, { 12.6, 0.6 }, { 11, -1.4 }, { 8, -0.6 } },
					{ sides = 12, smooth = 1, colour = HEM, soft = 180 }
				)
			)
			cap:Turn(0, 0, 26):Move(4, 17, 0)
			cap:Add(Plush.pompom(Shape, 7, CREAM, 2, 2), -8, 38, 0)
			cap:Add(Plush.thread(Shape, { { 3, 20, 0 }, { 3, 78, 0 } }, 0.6, CREAM))
			-- What the bulb hangs in: a thread, and the dark cap of a real lamp.
			cap:Add(Plush.thread(Shape, { { 6.4, 14, 0 }, { 6.4, 5, 0 } }, 0.7, CREAM))
			cap:Add(
				Shape.lathe(
					{ { 0, 7 }, { 1.8, 6.6 }, { 2.4, 4.4 }, { 4.4, 2.6 }, { 4.6, 0.6 }, { 0, 0.6 } },
					{ sides = 10, colour = 0x3A3178 }
				),
				6.4,
				-0.6,
				0
			)
			local stars = Shape.lathe(
				{ { 0, 0.8 }, { 3.4, 0.4 }, { 5.6, -3.4 }, { 5.4, -6 }, { 3.2, -8.8 }, { 0, -9.8 } },
				{ sides = 12, smooth = 1, colour = 0xFFF6C9, soft = 180 }
			):Move(6.4, 0, 0)
			for i, row in { { -6, -32, BUTTER }, { 6.2, -38, CORAL } } do
				cap:Add(Plush.thread(Shape, { { row[1], -12, 0 }, { row[1], row[2], 0 } }, 0.4, CREAM))
				stars:Add(Plush.star(Shape, 5.4, row[3], 2):Turn(0, 0, i * 20), row[1], row[2] - 4, 0)
			end
			return make.Craft.pieces(pieces, Plush.plain(make, cap), { make.Craft.lamp(stars) })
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
		):Paint(
			function(_, y) -- one mostly sees them from below: rosy there, or they hang in the sky like rocks
				return Shape.Colour.mix(0xFFB9D6, Plush.WHITE, math.clamp((y + 9) / 11, 0, 1))
			end
		)
		cloud:Add(Plush.star(Shape, 3.4, BUTTER):Turn(10, 0, 14), -5, 1.4, 6.6)
		return Plush.plain(make, cloud)
	end,
}
