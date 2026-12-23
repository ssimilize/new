-- The weights of the high striker: three heads as big as town halls, blown up until they squeak, threaded on the mast. Their
-- faces are carved (Craft.Faces.carve), for one flies past them and looks up at them. About 95 across, the middle at the origin,
-- they look along +z. Told apart by their ears and by what they think of the flyer.
local CREAM = 0xFFF6E4

-- One ear, cut from two sheets like everything here: an outline, blown up. inner = its lining, smaller, on the front.
local function ear(
	Shape: any,
	outline: any,
	puff: number,
	colour: number,
	inner: number,
	side: number,
	at: any
): any
	local out = Shape.slab(outline, 0.6, { puff = puff, rings = 3, colour = colour })
	local lining = Shape.slab(outline, 0.2, { puff = puff * 0.62, rings = 2, colour = inner })
		:Scale(0.62, 0.66, 1)
		:Move(0, 0.6, puff * 0.52)
	out:Add(lining)
	return out:Turn(0, side * at[4], -side * at[3]):Move(side * at[1], at[2], at[5] or -2)
end

local function king(o: any)
	return {
		landmark = true,
		make = function(make: any)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, -35 },
				{ 17, -34 },
				{ 32, -28 },
				{ 42, -17 },
				{ 46, -3 },
				{ 45, 11 },
				{ 38, 24 },
				{ 25, 33 },
				{ 12, 36.5 },
				{ 0, 37 },
			}, { sides = 24, smooth = 1, colour = o.colour }):Scale(1, 1, 0.9)
			-- The lighter half of the face, up between the eyes.
			local function mask(x: number, y: number, z: number): number
				return if z < 0 then -5 else 1 - (x / o.mask[1]) ^ 2 - ((y - o.mask[2]) / o.mask[3]) ^ 2
			end
			body:Fine(8, function(x, y, z) -- its edge is a curve: short edges there
				return math.abs(mask(x, y, z)) < 0.4
			end)
			body:Split(mask, o.light)
			for side = -1, 1, 2 do
				body:Add(ear(Shape, o.ear(Shape), o.puff, o.colour, o.inner, side, o.at))
			end
			if o.more then
				o.more(Shape, body)
			end
			return make.Craft.foil(body, {
				unit = 80,
				fine = 0.25,
				rim = 0.05,
				wrinkles = 26,
				gloss = 2,
				seed = o.seed,
				sky = 0xEAF1FF,
				deep = 0x24308C,
				seam = function(_, _, z)
					return z + 2
				end,
				face = o.face,
				grain = 3, -- large folds: it is tight, not crumpled
			})
		end,
	}
end

return {
	-- The cat has seen better throws.
	["foil/king_cat"] = king({
		seed = 1,
		colour = 0xFFB52E,
		light = CREAM,
		inner = 0xFF6FB0,
		mask = { 23, -15, 15 },
		puff = 6,
		at = { 29, 33, 20, 12 },
		ear = function(Shape)
			return Shape.Outline.smooth(
				{ { 15, -10 }, { 10, 6 }, { 2.6, 21 }, { -2.6, 21 }, { -11, 6 }, { -15, -10 } },
				2
			)
		end,
		face = {
			cute = true,
			cell = 0.62,
			y = 3,
			size = 23,
			apart = 0.76,
			lid = 0.34,
			angle = 0.2,
			mouth = "smirk",
			wide = 0.86,
			drop = 0.92,
			iris = 0x35B7C9,
			cheeks = 0xFF8F9E,
			skin = 0xFFB52E,
			nose = { colour = 0xFF5C9E, wide = 0.34, tall = 0.26, deep = 0.3, y = 0.62 },
			look = { 0.1, -0.1 },
		},
	}),
	-- The bear cheers for everybody.
	["foil/king_bear"] = king({
		seed = 2,
		colour = 0x9DBBFF,
		light = CREAM,
		inner = 0xFF8FC8,
		mask = { 21, -14, 15 },
		puff = 6.5,
		at = { 34, 30, 30, 10 },
		ear = function(Shape)
			return Shape.Outline.circle(26, 14)
		end,
		face = {
			cute = true,
			cell = 0.62,
			y = 5,
			size = 21,
			apart = 0.82,
			mouth = "laugh",
			wide = 1.12,
			drop = 0.96,
			teeth = 2,
			iris = 0x7A4BE0,
			cheeks = 0xFF8FC8,
			skin = 0x9DBBFF,
			nose = { colour = 0x2B2360, wide = 0.42, tall = 0.3, deep = 0.32, y = 0.5 },
			look = { 0, -0.1 },
		},
	}),
	-- The bunny cannot believe how high it is.
	["foil/king_bunny"] = king({
		seed = 3,
		colour = 0xFF56AE,
		light = 0xFFE3F0,
		inner = 0xFFC1DF,
		mask = { 21, -16, 15 },
		puff = 6,
		at = { 19, 50, 14, 8, -4 },
		ear = function(Shape)
			return Shape.Outline.smooth({
				{ 7, -22 },
				{ 11, -4 },
				{ 9.5, 14 },
				{ 4, 26 },
				{ -4, 26 },
				{ -9.5, 14 },
				{ -11, -4 },
				{ -7, -22 },
			}, 2)
		end,
		face = {
			cute = true,
			cell = 0.62,
			y = 4,
			size = 24,
			apart = 0.72,
			mouth = "o",
			wide = 0.5,
			drop = 0.98,
			teeth = 2,
			iris = 0x3F6BE8,
			cheeks = 0xFF9CCB,
			skin = 0xFF56AE,
			nose = { colour = 0xFFF1F7, wide = 0.3, tall = 0.22, deep = 0.28, y = 0.55 },
			look = { 0, -0.14 },
		},
	}),
}
