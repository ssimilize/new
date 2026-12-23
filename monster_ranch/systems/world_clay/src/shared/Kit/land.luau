-- The potter's wheel that is the ground of Clay Canyon, its islands, mesas, and what stands on them.
local Clay = require(script.Parent.Parent.Clay)

local RED, OCHRE, CREAM, TEAL, BROWN = Clay.RED, Clay.OCHRE, Clay.CREAM, Clay.TEAL, Clay.BROWN

-- A piece of the wheel: ropes of clay laid in rings around the tower, seen from below and from above. The tower is towards
-- -z, `middle` studs away; the piece covers `share` degrees. bend = moves the points the ropes go through.
local function wheel(
	Shape,
	middle: number,
	from: number,
	to: number,
	share: number,
	steps: number,
	bend: any?
): any
	local out = Shape.new()
	local tones = { CREAM, RED, OCHRE, RED, CREAM, BROWN, TEAL, BROWN, CREAM }
	local count = math.floor((to - from) / 17 + 0.5)
	for i = 0, count do
		local r = from + (to - from) * i / count
		local points = {}
		for k = 0, steps do
			local a = math.rad((k / steps - 0.5) * share)
			local x, z = math.sin(a) * r, math.cos(a) * r - middle
			local y = 1.6 * math.sin(i * 2.4)
			if bend then
				x, y, z = bend(x, y, z, r >= middle)
			end
			points[k + 1] = { x, y, z }
		end
		out:Add(Shape.tube(points, 10.6 + 1.1 * math.sin(i * 1.7), {
			sides = 6,
			smooth = 1,
			cap = "flat",
			colour = tones[(i + (if from < 190 then 4 else 0)) % #tones + 1],
			soft = 180,
		}))
	end
	return out
end

-- The same thirty degrees with a hole of 64 in the middle: the ropes have made room, their edges are `lift` studs up.
local function opened(Shape, lift: number): any
	return wheel(Shape, 242, 174, 310, 30.4, 12, function(x, y, z, outside)
		-- A rope stays on its side of the hole.
		z = if outside then math.max(z, 3) else math.min(z, -3)
		local far = math.max(math.sqrt(x * x + z * z), 1)
		if far > 74 then
			return x, y, z
		end
		local a = math.atan2(z, x)
		local open = 32 * (1 + 0.16 * math.sin(a * 5))
		local new = open + (74 - open) * (far / 74) ^ 0.8
		return x / far * new, y + lift * (1 - far / 74) ^ 1.4, z / far * new
	end)
end

-- Slabs pressed on top of each other, each a little off: the ground at 0, a belly that gets narrow.
local function strata(Shape, rows: any, seed: number, sides: number): any
	local out = Shape.new()
	local y = 0
	for i, row in rows do
		out:Add(Clay.slab(Shape, row[1], row[2], row[3], i * 1.3 + seed, sides), row[4] or 0, y, row[5] or 0)
		y -= row[2] * 0.82
	end
	return out
end

-- Worms that hang out of the ground and look for the way: who climbs sees them first.
local function worm(
	Shape,
	x: number,
	y: number,
	z: number,
	long: number,
	colour,
	seed: number,
	front: any
): any
	local points = {}
	for i = 0, 3 do
		local t = i / 3
		points[i + 1] =
			{ x + 2.4 * math.sin(t * 5 + seed), y - long * t, z + 1.8 * math.sin(t * 4 + seed * 2) }
	end
	local last = points[4]
	for _, side in { -1, 1 } do
		front:Add(
			Clay.eye(Shape, 1.5, { look = { 0, -0.5 } }),
			last[1] + side * 0.85,
			last[2] + 0.4,
			last[3] + 1.35
		)
	end
	return Shape.tube(points, 1.5, { sides = 6, smooth = 2, cap = "round", colour = colour, soft = 180 })
end

return {
	-- The wheel, outer ring, 30 degrees of it: from 163 to 321 studs. Its middle at 242, outwards is +z, the ropes at 0.
	["clay/wheel"] = {
		landmark = true,
		make = function(make)
			return Clay.craft(
				make,
				wheel(make.Shape, 242, 174, 310, 30.4, 5),
				{ unit = 60, dents = 9, print = 0.19, fine = 0.62, lumps = 0.012, seed = 2 }
			)
		end,
	},
	-- The same with somebody in it, seen from below. His mouth is a real hole, 64 wide: that is where the way goes, and the
	-- picture stands still there for a second, so the lens looks through him and not at him.
	-- The one who comes flies towards +x and looks up: for him up is -x.
	["clay/wheel_face"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plate = opened(Shape, 9)
			local face = Shape.new()
			local z = 12.5
			for _, side in { -1, 1 } do
				face:Add(
					Clay.eye(Shape, 46, { look = { -side * 0.45, -0.75 }, sides = 14 }),
					side * 31,
					61,
					z
				)
				face:Add(
					Clay.roll(Shape, { { -24, 0, 0 }, { 24, 0, 0 } }, 4.5, Clay.INK, 5):Turn(0, 0, side * -9),
					side * 33,
					90,
					z
				)
				face:Add(Clay.dome(Shape, 26, 19, 4, Clay.PINK, 9), side * 56, 18, z)
				-- Two teeth in the upper lip, short enough to fly past.
				face:Add(
					Shape.box(Vector3.new(15, 15, 7), { round = 3, steps = 1, colour = Clay.WHITE })
						:Turn(0, 0, side * -14),
					side * 9.5,
					33,
					7
				)
			end
			local lips = {}
			for i = 0, 13 do
				local a = i / 14 * 2 * math.pi
				lips[i + 1] = { math.cos(a) * 41, math.sin(a) * 40, 9 }
			end
			face:Add(
				Shape.tube(lips, 6.5, { closed = true, sides = 6, smooth = 1, colour = 0x8E2F2A, soft = 180 })
			)
			-- The tongue hangs out over the lower lip, towards whoever comes.
			face:Add(
				Clay.roll(
					Shape,
					{ { 0, -34, 6 }, { 0, -45, 18 }, { 0, -62, 19 }, { 2, -76, 15 } },
					function(t)
						return 9 + 3 * math.sin(t * math.pi)
					end,
					0xE2574F,
					7
				),
				0,
				0,
				0
			)
			face:Turn(90, 0, 0):Turn(0, -90, 0)
			return Clay.done(
				make,
				plate,
				face,
				{ unit = 60, dents = 4, print = 0.17, fine = 0.9, lumps = 0.02, seed = 5 }
			)
		end,
	},
	-- Where somebody flew through: the ropes have made room, their edges are bent up.
	["clay/wheel_hole"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plate = opened(Shape, 13)
			return Clay.craft(
				make,
				plate,
				{ unit = 60, dents = 5, print = 0.17, fine = 0.9, lumps = 0.02, seed = 3 }
			)
		end,
	},
	-- The inner ring, 45 degrees: from 55 to 171 studs, its middle at 114.
	["clay/wheel_in"] = {
		landmark = true,
		make = function(make)
			return Clay.craft(
				make,
				wheel(make.Shape, 114, 66, 160, 45.6, 6),
				{ unit = 60, dents = 4, print = 0.17, fine = 0.62, lumps = 0.012, seed = 7 }
			)
		end,
	},
	-- The wheel from far away: all of it in one piece, for the silhouette. 680 across.
	["clay/wheel_far"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, row in { { 100, 36, OCHRE }, { 165, 34, RED }, { 230, 36, CREAM }, { 298, 38, RED } } do
			out:Add(
				Shape.tube(
					Clay.ring(20, function()
						return row[1]
					end),
					row[2],
					{ closed = true, smooth = 1, sides = 5, colour = row[3], soft = 180 }
				)
					:Turn(90, 0, 0)
					:Scale(1, 0.4, 1),
				0,
				if i % 2 == 0 then 1 else 0,
				0
			)
		end
		return Clay.craft(make, out, { unit = 200, dents = 0, fine = 1, lumps = 0.01 })
	end,
	-- A print of the thumb that made all this, 60 across, for lying on the wheel: its lines are what the dive sees.
	["clay/print"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 27, 0 }, { 30, 2.2 }, { 33, 0 } },
			{ sides = 20, colour = CREAM, open = true }
		)
		out:Add(Shape.lathe({ { 0, 0.5 }, { 28, 0.5 } }, { sides = 20, colour = 0xB9553C, open = true }))
		for i = 1, 5 do
			out:Add(
				Shape.tube(
					Clay.ring(16, function()
						return i * 4.9
					end),
					0.9,
					{ closed = true, smooth = 1, sides = 3, colour = 0xE79A7C }
				):Turn(90, 0, 0),
				0,
				0.6,
				0
			)
		end
		return { make.Craft.piece(out:Scale(0.8, 1, 1.06):Shade(), "Plaster") }
	end,

	-- An island of 36: slabs pressed on each other, two worms below who want to know who is coming.
	["clay/isle_slab"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = strata(Shape, {
				{ 18, 4.4, OCHRE },
				{ 16, 5, RED, 0.8, 0.4 },
				{ 12.4, 5, CREAM, -0.7, 0.3 },
				{ 8.6, 5.4, RED, 0.5, -0.4 },
				{ 4.8, 6, BROWN },
			}, 2, 14)
			local front = Shape.new()
			isle:Add(worm(Shape, 8, -11, 7, 13, Clay.PINK, 1, front))
			isle:Add(worm(Shape, -7, -13, 6, 9, TEAL, 3, front))
			return Clay.done(
				make,
				isle,
				front,
				{ unit = 26, dents = 4, print = 0.13, fine = 0.5, lumps = 0.016, seed = 2 }
			)
		end,
	},
	-- An island on a pot that stands on its head: its mouth looks down, a lamp is in it, and two who live there.
	["clay/isle_pot"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local isle = strata(Shape, { { 17, 4.6, CREAM }, { 13.6, 4.6, TEAL, 0.5, 0.3 } }, 5, 14)
			isle:Add(Shape.lathe({
				{ 7, -6 },
				{ 12, -10 },
				{ 13.4, -16 },
				{ 9.4, -22 },
				{ 10.6, -25 },
				{ 9, -25 },
				{ 7.8, -22 },
				{ 11, -16 },
				{ 0, -12 },
			}, { sides = 14, colour = RED, open = true }))
			isle:Paint(0x5A2A1E, function(x, y, z)
				return y < -11 and x * x + z * z < 64
			end)
			local front = Shape.new()
			for i, at in { { -4.4, 1 }, { 4.2, -2 } } do
				front:Add(
					Shape.ball(Vector3.new(5, 5.4, 5), 2):Paint(if i == 1 then OCHRE else Clay.PINK),
					at[1],
					-23,
					at[2]
				)
				for _, side in { -1, 1 } do
					front:Add(
						Clay.eye(Shape, 1.8, { look = { 0, -0.4 } }):Turn(38, 0, 0),
						at[1] + side * 1,
						-24.2,
						at[2] + 2.1
					)
				end
			end
			local lamp = Shape.ball(4.4, 2):Paint(0xFFDE8A):Move(0, -17.5, 0)
			return Craft.pieces(
				Clay.done(
					make,
					isle,
					front,
					{ unit = 26, dents = 4, print = 0.12, fine = 0.55, lumps = 0.012, seed = 4 }
				),
				{ Craft.piece(lamp, "Neon", { light = true }) }
			)
		end,
	},
	-- A far island with an arch, 76 across and 66 high: hills one sees through.
	["clay/isle_arch"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = strata(Shape, {
				{ 36, 9, OCHRE },
				{ 32, 10, RED, 1, 0 },
				{ 25, 10, CREAM, -2, 1 },
				{ 17, 11, BROWN, 1, 0 },
				{ 9, 12, RED },
			}, 7, 16)
			local arch = Shape.tube(
				{ { -24, -2, 0 }, { -21, 24, 0 }, { -3, 40, -2 }, { 17, 30, 0 }, { 22, -2, 2 } },
				function(t)
					return 9 - 2.6 * math.sin(t * math.pi)
				end,
				{ sides = 9, smooth = 2, colour = RED }
			)
			arch:Split(function(_, y)
				return math.sin(y * 0.42)
			end, OCHRE)
			isle:Add(arch)
			return Clay.craft(
				make,
				isle,
				{ unit = 56, dents = 4, print = 0.12, fine = 0.6, lumps = 0.018, seed = 6 }
			)
		end,
	},
	-- A table hill that somebody gave a face, 60 across, 92 high from its foot to its hat, floating on a tip.
	["clay/mesa"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mesa = Shape.new()
			for i, row in
				{
					{ 30, 13, 46, CREAM, 0, 0 },
					{ 25, 15, 35, RED, -1, 0 },
					{ 27, 14, 22, OCHRE, 1, 1 },
					{ 26, 15, 10, RED, 0, 0 },
					{ 30, 13, -3, CREAM, 1, 0 },
					{ 23, 13, -14, BROWN, 0, 0 },
					{ 13, 18, -25, RED, 0, 0 },
				}
			do
				mesa:Add(Clay.slab(Shape, row[1], row[2], row[4], i * 2.1, 15), row[5], row[3], row[6])
			end
			local front = Clay.face(
				Shape,
				mesa,
				0,
				20,
				12,
				{ apart = 0.8, mouth = "wave", wide = 1.5, drop = 1.15, brow = -12, hair = BROWN }
			)
			return Clay.done(
				make,
				mesa,
				front,
				{ unit = 50, dents = 4, print = 0.12, fine = 0.6, lumps = 0.018, seed = 9 }
			)
		end,
	},
	-- Three stones that somebody stacked to see if it holds, 34 high.
	["clay/hoodoo"] = function(make)
		local Shape = make.Shape
		local stack = Shape.ball(Vector3.new(15, 12, 14), 3, 2.6):Paint(BROWN):Move(0, 5, 0):Flat(0)
		stack:Add(Shape.ball(Vector3.new(11, 11, 10), 3, 2.5):Paint(OCHRE):Turn(0, 20, 7), 0.8, 14, 0)
		stack:Add(Shape.ball(Vector3.new(16, 6.4, 14), 3, 2.6):Paint(TEAL):Turn(0, 0, -8), -0.6, 22, 0)
		stack:Add(Shape.ball(Vector3.new(6, 6.4, 6), 2, 2.4):Paint(CREAM), -1.4, 28, 0)
		return Clay.craft(make, stack, { unit = 15, dents = 2, print = 0.15, fine = 0.5, lumps = 0.02 })
	end,

	-- A cactus that waves, 15 high. Its prickles are little balls: it wants to be touched.
	["clay/cactus"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 0 }, { 2.5, 0 }, { 3, 5 }, { 2.8, 11 }, { 1.7, 14 }, { 0, 14.8 } },
			{ sides = 10, smooth = 1, colour = Clay.GREEN }
		)
		body:Add(Clay.roll(Shape, { { 2.2, 5, 0 }, { 5.2, 5.8, 0 }, { 6.2, 10, 0 } }, 1.35, Clay.GREEN))
		body:Add(Clay.roll(Shape, { { -2.2, 7, 0 }, { -5.2, 7.4, 0 }, { -6, 11.4, 0 } }, 1.2, Clay.GREEN))
		body:Scatter(Shape.ball(0.8, 1):Paint(CREAM), 9, 3, { apart = 2.2 })
		body:Add(Shape.ball(Vector3.new(3.4, 1.8, 3.2), 1):Paint(Clay.PINK), 0.4, 15.2, 0)
		body:Add(Shape.ball(1.5, 1):Paint(OCHRE), 0.4, 16.2, 0.2)
		local face = Clay.face(Shape, body, 0, 8.4, 1.8, { mouth = "smile", wide = 1.1 })
		return Clay.done(make, body, face, { unit = 9, dents = 0, print = 0.12, fine = 0.55 })
	end,
	-- A tree that was a sausage and three balls, 19 high.
	["clay/tree"] = function(make)
		local Shape = make.Shape
		local tree = Shape.tube({ { 0, -0.5, 0 }, { 1.2, 5, 0 }, { -0.4, 11, 0 } }, function(t)
			return 1.9 - 0.8 * t
		end, { sides = 7, smooth = 2, cap = "round", colour = BROWN })
		for i, row in { { 13.5, 7, 11, 0x6E9A48 }, { 10.4, 6, 15, 0x86B05A }, { 6.4, 5, 18.6, 0xA3C873 } } do
			tree:Add(
				Shape.ball(Vector3.new(row[1], row[2], row[1] * 0.92), 3, 2.3)
					:Paint(row[4])
					:Turn(0, i * 40, 0),
				0.4 - i * 0.3,
				row[3],
				0
			)
		end
		return Clay.craft(make, tree, { unit = 11, dents = 1, print = 0.14, fine = 0.5 })
	end,
	-- Pots put out to dry, 14 high: one tall, one fat, one that did not work out.
	["clay/pots"] = function(make)
		local Shape = make.Shape
		local pots = Shape.lathe({
			{ 0, 0 },
			{ 2.4, 0 },
			{ 3.8, 4 },
			{ 3.4, 8 },
			{ 1.6, 11 },
			{ 2.4, 13.6 },
			{ 1.5, 13.4 },
			{ 0, 10 },
		}, { sides = 11, smooth = 1, colour = TEAL })
		pots:Split(function(x, y, z)
			return 1 - math.abs(y - 5.4 - 0.7 * math.sin(math.atan2(z, x) * 5))
		end, CREAM)
		pots:Add(
			Shape.lathe(
				{ { 0, 0 }, { 2.6, 0 }, { 4.4, 2.6 }, { 3.6, 5.6 }, { 4, 6.6 }, { 3, 6.4 }, { 0, 4 } },
				{ sides = 11, smooth = 1, colour = RED }
			),
			7,
			0,
			2
		)
		pots:Add(
			Shape.lathe(
				{ { 0, 0 }, { 2, 0 }, { 2.8, 2.4 }, { 1.6, 5 }, { 2.6, 6.4 }, { 1.4, 6 }, { 0, 4 } },
				{ sides = 9, smooth = 1, colour = OCHRE }
			):Bend(48, 20),
			-6,
			0,
			3
		)
		return Clay.craft(make, pots, { unit = 9, dents = 4, print = 0.13, fine = 0.55 })
	end,
	-- A jug that nobody holds: slip runs out of it, 70 down, and never stops.
	["clay/jug"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local jug = Shape.lathe({
				{ 0, -13 },
				{ 8, -13 },
				{ 13, -4 },
				{ 11, 7 },
				{ 6.6, 13 },
				{ 9, 18 },
				{ 7, 17.6 },
				{ 4.6, 12 },
				{ 0, 6 },
			}, { sides = 15, smooth = 1, colour = OCHRE })
			jug:Split(function(x, y, z)
				return 2 - math.abs(y + 1 - 1.6 * math.sin(math.atan2(z, x) * 6))
			end, BROWN)
			jug:Add(
				Clay.roll(Shape, { { -8, 13, 0 }, { -18, 10, 0 }, { -17, -2, 0 }, { -11, -5, 0 } }, 2, BROWN)
			)
			local face = Clay.face(Shape, jug, 0, 1, 5.4, { sleep = true, mouth = "o", wide = 1 })
			jug:Turn(0, 0, -78)
			face:Turn(0, 0, -78)
			local slip = Shape.tube(
				{ { 12, -1, 0 }, { 19, -4, 0 }, { 22, -14, 0 }, { 22.6, -40, 0 }, { 22, -66, 0 } },
				function(t)
					return 3.6 - 1.5 * math.sin(t * math.pi) + 1.4 * math.max(0, t - 0.8) * 5
				end,
				{ sides = 8, smooth = 2, colour = CREAM, soft = 180 }
			)
			for _, side in { -1, 1 } do
				face:Add(Clay.eye(Shape, 2.2, { look = { 0, -0.7 } }), 22 + side * 1.4, -65, 3.4)
			end
			jug:Add(slip)
			return Clay.done(
				make,
				jug,
				face,
				{ unit = 22, dents = 4, print = 0.13, fine = 0.5, lumps = 0.014 }
			)
		end,
	},
}
