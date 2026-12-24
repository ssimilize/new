--!native
-- The night over the Patchwork, one for all lands: violet above, teal at the horizon, big stars drawn by hand, banks of cloud that the
-- moon rims with silver, and a kitten and a sleeping dog in the stars. The moon herself is Suns.night. Nothing in it is a pure blue.

local Brushes = require(script.Parent.Parent.Brushes)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local CREAM, SILVER, MINT, ROSE = rgb(0xFFF3CF), rgb(0xE4ECFF), rgb(0xBFF2E4), rgb(0xFFD0DE)

-- Joined stars, in degrees: a kitten that sits, a dog that sleeps.
local FIGURES = {
	{ -4, -7, -5, 0, -4, 5, -5, 9, -2, 7, 1, 7, 4, 9, 3, 5, 4, 0, 7, -3, 11, -2, 12, 2 },
	{ -13, -3, -12, 1, -8, 3, -7, 6, -5, 3, 1, 5, 7, 4, 11, 0, 12, -4, 4, -5, -4, -4, -13, -3 },
}

return {
	Turn = 0.03,

	Paint = function(c: any, look: any, rng: any)
		local way, fbm = Brushes.way, Brushes.fbm
		c:Sweep({
			{ -90, look.ground:Lerp(look.top, 0.5) },
			{ -30, look.ground },
			{ -4, look.ground:Lerp(look.low, 0.45) },
			{ 3, look.low },
			{ 13, look.low:Lerp(look.high, 0.62) },
			{ 32, look.high },
			{ 68, look.top },
			{ 90, look.top },
		})

		-- The way of milk: a soft band from one side to the other, rose and lilac in the middle.
		local nx, ny, nz = 0.62, 0.58, 0.53
		c:Field(6, 90, 1.6, function(az, el)
			local x, y, z = way(az, el)
			local d = x * nx + y * ny + z * nz
			local dust = fbm(x * 2.1, y * 2.1, z * 2.1)
			local band = math.exp(-((d + dust * 0.12) / 0.17) ^ 2)
			local lane = math.clamp(fbm(x * 4.6 + 3, y * 4.6, z * 4.6) * 1.5 + 0.45, 0, 1)
			local rise = math.clamp((el - 8) / 16, 0, 1)
			return 0.66 + 0.16 * lane, 0.56 + 0.2 * lane, 0.8 + 0.08 * lane, band * rise * (0.1 + 0.3 * lane)
		end)

		-- Small stars everywhere, more of them in the band.
		for _ = 1, 900 do
			local az, el = rng:Float(0, 360), math.deg(math.asin(rng:Float(0.05, 1)))
			local x, y, z = way(az, el)
			local near = math.exp(-((x * nx + y * ny + z * nz) / 0.22) ^ 2)
			if rng:Chance(0.4 + 0.6 * near) then
				local tint = rng:Float(0, 1)
				local colour = if tint < 0.55
					then CREAM
					elseif tint < 0.8 then SILVER
					elseif tint < 0.92 then MINT
					else ROSE
				c:Disc(az, el, 0.1 + 0.2 * rng:Float(0, 1) ^ 3, colour, rng:Float(0.45, 1))
			end
		end

		-- The big ones, each with a shine around it: four long points, or five round ones like out of a picture book.
		for i = 1, 54 do
			local az = i * 137.5 + rng:Float(-9, 9)
			local el = 13 + 70 * rng:Float(0, 1) ^ 1.35
			local size = if i % 6 == 0 then rng:Float(2.3, 3.1) else rng:Float(0.9, 1.7)
			local colour = if i % 7 == 3 then ROSE elseif i % 5 == 2 then MINT else CREAM
			c:Glow(az, el, size * 2.4, size * 2.4, colour, 0.34)
			if i % 3 == 0 then
				c:Shape(az, el, Brushes.star(5, size * 0.72, size * 0.36), colour, 1, rng:Float(-16, 16))
			else
				c:Shape(az, el, Brushes.star(4, size, size * 0.2), colour, 1, rng:Float(-10, 10))
				c:Shape(az, el, Brushes.star(4, size * 0.5, size * 0.17), Color3.new(1, 1, 1), 1, 45)
			end
		end

		for index, figure in FIGURES do
			local az, el = index * 168 - 40, 41
			local points = {}
			for i = 1, #figure, 2 do
				local a, e = c:At(az, el, figure[i] * 1.15, figure[i + 1] * 1.15)
				table.insert(points, a)
				table.insert(points, e)
			end
			c:Line(points, 0.17, SILVER, 0.36)
			for i = 1, #points, 2 do
				c:Glow(points[i], points[i + 1], 1.1, 1.1, CREAM, 0.6)
				c:Disc(points[i], points[i + 1], 0.3, CREAM)
			end
		end

		-- A few that fall and never land.
		for i = 1, 3 do
			local az, el = i * 120 + rng:Float(-25, 25), rng:Float(34, 56)
			for k = 0, 16 do
				local t = k / 16
				local a, e = c:At(az, el, t * 9, t * 4.6)
				c:Disc(a, e, 0.27 * (1 - t) + 0.03, CREAM, 0.95 * (1 - t))
			end
		end

		local ink = look.top:Lerp(rgb(0x141230), 0.55)
		local dim, body = look.high:Lerp(look.top, 0.35), look.high:Lerp(look.low, 0.3)
		-- Long thin clouds.
		for i = 1, 9 do
			local long, thick = rng:Float(10, 22), rng:Float(0.6, 1.2)
			local points = {}
			for k = 0, 20 do
				local t = k / 20
				table.insert(points, (t - 0.5) * long)
				table.insert(points, 1.4 * math.sin(math.pi * t) + thick * math.sin(math.pi * t) ^ 0.7)
			end
			for k = 20, 0, -1 do
				local t = k / 20
				table.insert(points, (t - 0.5) * long)
				table.insert(points, 1.4 * math.sin(math.pi * t))
			end
			c:Shape(
				i * 40 + rng:Float(-9, 9),
				rng:Float(20, 44),
				points,
				body:Lerp(SILVER, 0.25),
				0.42,
				rng:Float(-6, 6)
			)
		end
		-- Round ones, silver on the side of the light.
		for i = 1, 8 do
			Brushes.cloud(
				c,
				i * 45 + rng:Float(-12, 12),
				rng:Float(9, 22),
				rng:Float(5, 10),
				Brushes.puffs(rng, rng:Int(4, 6)),
				{ body = body, shade = dim, light = body:Lerp(SILVER, 0.42), ink = ink, line = 0.3 }
			)
		end
		-- Banks at the horizon, each a little nearer and darker, with a silver edge.
		for i = 1, 3 do
			local near = i / 3
			c:Ridge({
				top = Brushes.bank(rng, 24 + i * 8, 1.6 - i * 1.5, 8.4 - i * 1.9),
				low = -14,
				colour = look.low:Lerp(dim, 0.35 + 0.4 * near),
				below = look.ground,
				fade = 6,
				line = 0.26,
				ink = look.low:Lerp(SILVER, 0.5 - 0.25 * near),
			})
		end
		Brushes.sea(c, rng, -10, look.ground:Lerp(look.low, 0.4), look.ground:Lerp(look.top, 0.45))
	end,
}
