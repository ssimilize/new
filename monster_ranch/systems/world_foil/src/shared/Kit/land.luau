-- What stands around in Foil Fair. People look up here: every island has a belly with lamps, a pattern or somebody on it.
local Tin = require(script.Parent.Parent.Tin)

-- A cushion of foil with a flat top at 0, `r` across from the middle, its belly striped to a tassel at -deep.
local function cushion(Shape, r: number, deep: number, a, b, stripes: number)
	local out = Shape.lathe({
		{ 0, 0 },
		{ r * 0.9, 0 },
		{ r, -deep * 0.12 },
		{ r * 0.86, -deep * 0.38 },
		{ r * 0.4, -deep * 0.72 },
		{ r * 0.1, -deep * 0.86 },
		{ 0, -deep * 0.86 },
	}, { sides = 20, smooth = 1, colour = a })
	out:Split(function(x, y, z)
		return if y < -0.5 then math.sin(math.atan2(z, x) * stripes) else -1
	end, b)
	out:Paint(0x4B2FC0, function(_, y, _, _, ny)
		return ny > 0.7 and y > -1
	end)
	out:Add(Shape.ball(r * 0.24, 2):Paint(Tin.GOLD), 0, -deep * 0.9, 0)
	return out
end
local function rim(r: number, y: number, count: number): { { number } }
	local lamps = {}
	for i = 1, count do
		local a = i / count * 2 * math.pi
		lamps[i] = { math.cos(a) * r, y, math.sin(a) * r }
	end
	return lamps
end

return {
	-- A small circus on a cushion, 44 across.
	["foil/isle_tent"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = cushion(Shape, 22, 24, Tin.VIOLET, Tin.CYAN, 6)
			local tent = Shape.lathe(
				{ { 0, 33 }, { 1.6, 27 }, { 6, 20 }, { 14.5, 14 }, { 13.4, 13 }, { 12.6, 0 }, { 0, 0 } },
				{ sides = 16, colour = Tin.SILVER, soft = 40 }
			)
			tent:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 8)
			end, Tin.RED)
			tent:Add(Shape.slab({ { 0, 0 }, { 9, 2.4 }, { 0, 5 } }, 0.5, { colour = Tin.GOLD }), 0.4, 33, 0)
			-- The way in, wide open.
			local door = Shape.new()
			Tin.on(tent, Tin.disc(Shape, 8, 17, Tin.INK, 12), 0, 0.5, door, 0.3)
			isle:Add(tent, 0, 0, -3)
			return Tin.with(
				make,
				Tin.sheen(make, isle, { soft = 45 }),
				door:Move(0, 0, -3),
				Tin.lamps(Shape, rim(22.2, -3, 12), 2, { Tin.WARM, 0xFF8AD0 })
			)
		end,
	},

	-- A box of popcorn as big as a house, laughing so that it spills. 30 high, stands at 0.
	["foil/popcorn"] = function(make)
		local Shape = make.Shape
		local box = Shape.lathe(
			{ { 0, 0 }, { 7, 0 }, { 10.5, 18 }, { 9.6, 18 }, { 0, 16 } },
			{ sides = 16, colour = Tin.SILVER, soft = 40 }
		)
		box:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 8 + math.pi / 2) + 0.1
		end, Tin.RED)
		local face = Tin.face(Shape, box, { y = 12, apart = 3.2, size = 3, mouth = "laugh", low = 3.4 })
		local corn = {}
		for i = 0, 9 do
			local a, r = i * 2.4, if i < 7 then 7 else 2.6
			corn[i + 1] =
				{ math.cos(a) * r, 18.5 + (if i < 7 then i % 3 else 5), math.sin(a) * r, 3.6 + 0.6 * (i % 3) }
		end
		for i, at in { { 13, 24, 3 }, { -12, 28, 2 }, { 4, 34, 5 } } do
			corn[10 + i] = { at[1], at[2], at[3], 2.2 }
		end
		for i, c in corn do
			box:Add(
				Shape.ball(c[4] * 2, if i < 7 then 2 else 1, 2.5)
					:Paint(if i % 3 == 0 then 0xFFE08A else 0xFFF6DA)
					:Turn(i * 40, i * 70, 0),
				c[1],
				c[2],
				c[3]
			)
		end
		return Tin.with(make, Tin.sheen(make, box, { soft = 60 }), face)
	end,

	-- A chain carousel from below: chairs fly outwards on their chains. It spins around the origin, 60 across.
	["foil/swing"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local top = Shape.lathe(
				{ { 0, 16 }, { 4, 11 }, { 17, 5 }, { 19, 1 }, { 17, -1 }, { 5, 0 }, { 4, -30 }, { 0, -34 } },
				{
					sides = 16,
					colour = Tin.GOLD,
					soft = 40,
				}
			)
			top:Split(function(x, y, z)
				return if y > -1.5
					then math.sin(math.atan2(z, x) * 8)
					else math.sin(y * 0.7 + math.atan2(z, x))
			end, Tin.PINK)
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				local x, z = math.cos(a), math.sin(a)
				for side = -1, 1, 2 do
					top:Add(Shape.tube({
						{ x * 17 - z * side * 0.6, -1, z * 17 + x * side * 0.6 },
						{ x * 28 - z * side * 1.4, -20, z * 28 + x * side * 1.4 },
					}, 0.22, { sides = 3, colour = Tin.SILVER, cap = "flat" }):Minor())
				end
				-- In each chair somebody small and round, ears in the wind.
				local tone = ({ Tin.CYAN, Tin.LIME, Tin.ORANGE, Tin.PINK })[i % 4 + 1]
				local one = Shape.ball(Vector3.new(4.4, 4.8, 4.4), 2):Paint(tone)
				one:Add(Shape.ball(Vector3.new(1.5, 3, 1.2), 1):Soft(180):Paint(tone), -1.4, 3, 0)
				one:Add(Shape.ball(Vector3.new(1.5, 3, 1.2), 1):Soft(180):Paint(tone), 1.4, 3, 0)
				one:Add(Shape.box(Vector3.new(5, 1, 4.4), { colour = Tin.VIOLET }), 0, -2.6, 0)
				top:Add(one:Turn(0, -math.deg(a), -28), x * 29, -20.5, z * 29)
			end
			return Tin.with(
				make,
				Tin.sheen(make, top, { soft = 45 }),
				nil,
				Tin.lamps(Shape, rim(18.6, 0.6, 16), 1.8, { Tin.WARM, 0x9DF1FF })
			)
		end,
	},

	-- Three ducks for the shooting gallery and a target with a hole in the middle, 40 wide. They won: nobody ever hit one.
	["foil/gallery"] = function(make)
		local Shape = make.Shape
		local stall = Shape.box(Vector3.new(42, 7, 12), { round = 1.2, steps = 1, colour = Tin.RED })
			:Move(0, -4, 0)
		stall:Split(function(x, _, _)
			return math.sin(x * 0.75)
		end, Tin.SILVER)
		stall:Add(
			Shape.lathe(
				{ { 0, -8 }, { 9, -7 }, { 4, -16 }, { 0, -18 } },
				{ sides = 12, smooth = 1, colour = Tin.VIOLET }
			)
		)
		local face = Shape.new()
		for i = -1, 1 do
			local duck = Shape.ball(Vector3.new(8, 7, 8), 2):Paint(Tin.GOLD)
			local head = Shape.ball(6.4, 2):Paint(Tin.GOLD)
			local print = Tin.face(Shape, head, {
				y = 0.6,
				apart = 1.3,
				size = 1.3,
				mouth = "smile",
				low = 9,
				mood = if i == 0 then "wide" else nil,
			})
			duck:Add(head, 0, 5.6, 1.4)
			duck:Add(Shape.ball(Vector3.new(3.6, 1.3, 3), 1):Soft(180):Paint(Tin.ORANGE), 0, 4.6, 5)
			duck:Add(Shape.ball(Vector3.new(3, 3, 3), 1):Soft(180):Paint(Tin.GOLD), 0, 1.6, -4.6)
			face:Add(print, i * 12.5, 8.6 + 0.8 * math.abs(i), 1.4)
			stall:Add(duck, i * 12.5, 3 + 0.8 * math.abs(i), 0)
		end
		for k, tone in { Tin.RED, 0xFFFFFF, Tin.RED } do
			face:Add(Tin.disc(Shape, 6 - 1.8 * k, 6 - 1.8 * k, tone, 12), 0, -4, 6.1 + 0.08 * k)
		end
		return Tin.with(make, Tin.sheen(make, stall, { soft = 50 }), face)
	end,

	-- A heart of lamps with an arrow through it: 26 across, hangs in the middle.
	["foil/heart"] = function(make)
		local Shape = make.Shape
		local heart =
			Shape.slab(Shape.Outline.heart(24, 18), 0.8, { puff = 3.4, rings = 2, colour = Tin.RED })
		local face = Tin.face(Shape, heart, { y = 3, apart = 4, size = 3.6, mouth = "smile", low = 4 })
		Tin.glint(Shape, heart, -7.5, 7, 3, face)
		heart:Add(Shape.tube({ { -17, -9, -2 }, { 17, 9, -2 } }, 0.7, { sides = 5, colour = Tin.GOLD }))
		heart:Add(
			Shape.slab({ { 0, 3 }, { -2.6, -2 }, { 2.6, -2 } }, 0.8, { colour = Tin.GOLD }):Turn(0, 0, -62),
			17.4,
			9.2,
			-2
		)
		local lamps = {}
		for _, p in Shape.Outline.heart(28, 20) do
			table.insert(lamps, { p[1], p[2], 0 })
		end
		return Tin.with(
			make,
			Tin.sheen(make, heart),
			face,
			Tin.lamps(Shape, lamps, 1.5, { Tin.WARM, 0xFF8AD0 })
		)
	end,

	-- A garland with flags and lamps from -50 to 50, its middle 14 lower.
	["foil/garland"] = function(make)
		local Shape = make.Shape
		local function low(x: number): number
			return (x / 50) ^ 2 * 14 - 14
		end
		local points, lamps = {}, {}
		for i = 0, 12 do
			local x = i / 12 * 100 - 50
			points[i + 1] = { x, low(x), 0 }
		end
		local line = Shape.tube(points, 0.3, { sides = 3, colour = Tin.SILVER })
		local tones = { Tin.PINK, Tin.CYAN, Tin.GOLD, Tin.LIME, Tin.VIOLET }
		for i = 0, 11 do
			local x = (i + 0.5) / 12 * 100 - 50
			line:Add(
				Shape.slab({ { -3, 0 }, { 0, -7.5 }, { 3, 0 } }, 0.5, { colour = tones[i % 5 + 1] })
					:Turn(0, i * 40 % 50 - 25, 0),
				x,
				low(x),
				0
			)
			lamps[i + 1] = { i / 12 * 100 - 50, low(i / 12 * 100 - 50) - 1.4, 0 }
		end
		return Tin.with(
			make,
			Tin.sheen(make, line, { soft = 40 }),
			nil,
			Tin.lamps(Shape, lamps, 1.9, { Tin.WARM, 0xFF8AD0, 0x9DF1FF })
		)
	end,

	-- Candyfloss: the clouds of this world, on a stick. This one sleeps. 24 across.
	["foil/floss"] = function(make)
		local Shape = make.Shape
		local floss = Shape.puff({
			{ 0, 2, 0, 8 },
			{ -7, 0, 0, 6 },
			{ 7, 0.5, 0, 6 },
			{ 3, 7.5, -1, 6 },
			{ -4, 6.5, 1, 6 },
			{ 0, -5, 0, 5 },
		}, { detail = 5, colour = 0xFF9ED2 })
		local face = Tin.face(Shape, floss, {
			y = 2.6,
			apart = 3.4,
			size = 2.6,
			mood = "shut",
			mouth = "o",
			low = 3,
			lash = false,
			cheek = 0xFF5FA8,
		})
		floss:Add(
			Shape.lathe(
				{ { 0, 0 }, { 1.6, 0 }, { 0.5, -18 }, { 0, -18 } },
				{ sides = 6, colour = Tin.SILVER }
			),
			0,
			-7,
			0
		)
		return Tin.with(make, {
			make.Craft.piece(
				floss:Soft(180):Paint(function(_, _, _, _, ny, _, colour)
					return Shape.Colour.mix(colour, if ny > 0 then 0xFFFFFF else 0xA55CFF, 0.4 * math.abs(ny))
				end),
				"SmoothPlastic"
			),
		}, face)
	end,

	-- A blimp that has eaten too much, a basket under it. 50 long, flies towards +z.
	["foil/blimp"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ship = Shape.lathe(
				{ { 0, 25 }, { 7, 22 }, { 12.5, 11 }, { 13, -2 }, { 8, -16 }, { 2, -25 }, { 0, -25 } },
				{ sides = 18, smooth = 2, colour = Tin.SILVER }
			):Turn(90, 0, 0)
			ship:Split(function(x, y)
				return math.sin(math.atan2(y, x) * 6)
			end, Tin.CYAN)
			local face = Tin.face(
				Shape,
				ship,
				{ y = 2.4, apart = 4.4, size = 4.2, mouth = "o", mood = "wide", low = 5, look = { 0, -0.7 } }
			)
			for i = 0, 3 do
				ship:Add(
					Shape.slab(
						Shape.Outline.leaf(15, 9, 5),
						0.8,
						{ puff = 0.7, rings = 1, colour = Tin.PINK }
					)
						:Turn(-90, 0, 0)
						:Move(0, 0, 0)
						:Turn(0, 0, 0)
						:Move(0, 7, -20)
						:Turn(0, 0, 45 + i * 90)
				)
			end
			ship:Add(
				Shape.box(Vector3.new(7, 5, 12), { round = 1.6, steps = 2, colour = Tin.VIOLET }),
				0,
				-16,
				2
			)
			for _, z in { -2.5, 6.5 } do
				ship:Add(
					Shape.tube({ { 0, -10, z }, { 0, -15, z } }, 0.5, { sides = 4, colour = Tin.GOLD })
						:Minor()
				)
			end
			local lamps = {}
			for i = 0, 8 do
				lamps[i + 1] = { 0, -13.4 + 0.12 * (i - 4) ^ 2, i * 4 - 14 }
			end
			return Tin.with(
				make,
				Tin.sheen(make, ship, { soft = 60 }),
				face,
				Tin.lamps(Shape, lamps, 1.7, { Tin.WARM, 0xFF8AD0, 0x9DF1FF })
			)
		end,
	},
}
