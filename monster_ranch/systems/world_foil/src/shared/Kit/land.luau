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
	out:Paint(0x3D57C4, function(_, y, _, _, ny)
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
			local isle = cushion(Shape, 22, 24, Tin.BLUE, Tin.SKY, 6)
			-- Eight fat ribs, blown up: no corner anywhere.
			local function ribs(a: number): number
				return 0.92 + 0.1 * math.abs(math.sin(a * 4))
			end
			local tent = Shape.lathe({
				{ 0, 35 },
				{ 2.4, 33 },
				{ 6, 26 },
				{ 12, 20 },
				{ 17, 16.4 },
				{ 17.4, 13.6 },
				{ 14, 12.6 },
				{ 13.6, 6 },
				{ 13, 0 },
				{ 0, 0 },
			}, { sides = 32, smooth = 1, colour = Tin.CREAM, soft = 60, wave = ribs })
			tent:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 4)
			end, Tin.GOLD)
			tent:Add(Shape.slab({ { 0, 0 }, { 9, 2.4 }, { 0, 5 } }, 0.5, { colour = Tin.PINK }), 0.4, 35, 0)
			-- The way in, wide open.
			local door = Shape.new()
			Tin.on(tent, Tin.disc(Shape, 8, 17, Tin.INK, 12), 0, 0.5, door, 0.3)
			isle:Add(tent, 0, 0, -3)
			return Tin.with(
				make,
				Tin.sheen(make, isle, { soft = 45 }),
				door:Move(0, 0, -3),
				Tin.lamps(Shape, rim(22.2, -3, 8), 2, { Tin.WARM })
			)
		end,
	},

	-- A chain carousel from below: chairs fly outwards on their chains. It spins around the origin, 60 across.
	["foil/swing"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local top = Shape.lathe({
				{ 0, 17 },
				{ 4, 14 },
				{ 10, 9 },
				{ 17, 6 },
				{ 19.6, 3 },
				{ 18.6, 0 },
				{ 14, -1.4 },
				{ 5, -1 },
				{ 4, -14 },
				{ 4, -30 },
				{ 0, -34 },
			}, {
				sides = 32,
				smooth = 1,
				colour = Tin.CREAM,
				soft = 60,
				wave = function(a: number, t: number): number
					return if t < 0.5 then 0.93 + 0.09 * math.abs(math.sin(a * 4)) else 1
				end,
			})
			top:Split(function(x, y, z)
				return if y > -1.5
					then math.sin(math.atan2(z, x) * 4)
					else math.sin(y * 0.4 + math.atan2(z, x))
			end, Tin.GOLD)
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
				local tone = if i % 2 == 0 then Tin.PINK else Tin.SKY
				local one = Shape.ball(Vector3.new(4.4, 4.8, 4.4), 2):Paint(tone)
				one:Add(Shape.ball(Vector3.new(1.5, 3, 1.2), 1):Soft(180):Paint(tone), -1.4, 3, 0)
				one:Add(Shape.ball(Vector3.new(1.5, 3, 1.2), 1):Soft(180):Paint(tone), 1.4, 3, 0)
				one:Add(Shape.box(Vector3.new(5, 1, 4.4), { colour = Tin.BLUE }), 0, -2.6, 0)
				top:Add(one:Turn(0, -math.deg(a), -28), x * 29, -20.5, z * 29)
			end
			return Tin.with(
				make,
				Tin.sheen(make, top, { soft = 45 }),
				nil,
				Tin.lamps(Shape, rim(18.6, 0.6, 8), 1.8, { Tin.WARM })
			)
		end,
	},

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
		return Tin.with(make, Tin.sheen(make, heart), face, Tin.lamps(Shape, lamps, 1.5, { Tin.WARM }))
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
		local tones = { Tin.GOLD, Tin.CREAM, Tin.SKY }
		for i = 0, 11 do
			local x = (i + 0.5) / 12 * 100 - 50
			line:Add(
				Shape.slab({ { -3, 0 }, { 0, -7.5 }, { 3, 0 } }, 0.5, { colour = tones[i % 3 + 1] })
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
			Tin.lamps(Shape, lamps, 1.9, { Tin.WARM })
		)
	end,

	-- A blimp that has eaten too much, a basket under it. 50 long, flies towards +z.
	["foil/blimp"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ship = Shape.lathe({
				{ 0, 25.5 },
				{ 6, 24 },
				{ 11, 19 },
				{ 14, 10 },
				{ 14, -2 },
				{ 10, -14 },
				{ 4, -23 },
				{ 0, -25 },
			}, { sides = 24, smooth = 1, colour = Tin.CREAM }):Turn(90, 0, 0)
			ship:Split(function(x, y, z)
				return if z > 12 then -1 else math.sin(math.atan2(y, x) * 4)
			end, Tin.PINK)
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
				Shape.box(Vector3.new(7, 5, 12), { round = 1.6, steps = 2, colour = Tin.BLUE }),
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
			for i = 0, 4 do
				lamps[i + 1] = { 0, -14.6 + 0.48 * (i - 2) ^ 2, i * 7 - 13 }
			end
			local pieces = make.Craft.foil(ship, {
				unit = 30,
				fine = 0.5,
				seam = false,
				wrinkles = 0,
				gloss = 2,
				seed = 9,
				grain = 2.4,
				deep = 0x24308C,
				face = {
					cute = true,
					cell = 0.75,
					sides = 16,
					y = 3,
					size = 8,
					apart = 0.62,
					mouth = "o",
					wide = 0.6,
					drop = 0.95,
					iris = 0x3F6BE8,
					cheeks = 0xFF9CCB,
					skin = Tin.CREAM,
					look = { 0, -0.4 },
				},
			})
			return Tin.with(make, pieces, nil, Tin.lamps(Shape, lamps, 1.7, { Tin.WARM }))
		end,
	},
}
