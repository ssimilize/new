--!native
-- Toon Meadows: a comic sky. Fat white clouds with a drawn line, far islands, a rainbow, a sea of clouds underneath.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE = Color3.new(1, 1, 1)

return {
	Turn = 0.14,

	Paint = function(c: any, look: any, rng: any)
		local ink = look.top:Lerp(look.paint.ink, 0.5)
		local shade = look.low:Lerp(look.high, 0.45)
		Brushes.air(c, look, rng, {
			{ -90, look.ground:Lerp(look.high, 0.55) },
			{ -40, look.ground:Lerp(look.high, 0.25) },
			{ -8, look.ground },
			{ 3, look.low },
			{ 27, look.high },
			{ 66, look.top },
			{ 90, look.top },
		})

		-- Rainbow, faint at its feet.
		local bow = { 0xFF6B6B, 0xFFA94D, 0xFFE066, 0x8CE99A, 0x74C0FC, 0xB197FC }
		for i, hex in bow do
			local colour = Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
			c:Arc(205, -12, 45 - i * 1.5, 1.52, 8, 172, colour:Lerp(look.low, 0.25), 0.5)
		end

		-- Long thin clouds, drawn with one stroke.
		for i = 1, 11 do
			local long, thick = rng:Float(9, 21), rng:Float(0.7, 1.5)
			local points = {}
			for k = 0, 20 do
				local t = k / 20
				table.insert(points, (t - 0.5) * long)
				table.insert(points, 1.6 * math.sin(math.pi * t) + thick * math.sin(math.pi * t) ^ 0.7)
			end
			for k = 20, 0, -1 do
				local t = k / 20
				table.insert(points, (t - 0.5) * long)
				table.insert(points, 1.6 * math.sin(math.pi * t))
			end
			c:Shape(i * 360 / 11 + rng:Float(-8, 8), rng:Float(36, 60), points, WHITE, 0.72, rng:Float(-7, 7))
		end

		-- Underneath: clouds as far as one can see, larger towards the feet.
		Brushes.sea(c, rng, -9, look.ground:Lerp(WHITE, 0.85), look.ground:Lerp(shade, 0.75))

		-- Four towers of cloud on the horizon, taller than anything the player has ever jumped.
		for i = 1, 4 do
			local wide = rng:Float(13, 19)
			local style = {
				body = look.low:Lerp(WHITE, 0.72),
				shade = look.low:Lerp(look.high, 0.5),
				light = WHITE,
				ink = look.high:Lerp(ink, 0.25),
				line = 0.3,
			}
			Brushes.cloud(c, i * 90 - 38 + rng:Float(-12, 12), -4, wide, Brushes.heap(rng, 4), style)
		end

		-- Far banks of cloud, each a little nearer and whiter.
		for i = 1, 3 do
			local near = i / 3
			c:Ridge({
				top = Brushes.bank(rng, 26 + i * 8, 1.5 - i * 1.6, 9.5 - i * 1.9),
				low = -14,
				colour = look.high:Lerp(WHITE, 0.45 + 0.25 * near),
				below = look.ground,
				fade = 7,
			})
		end

		-- Islands in the haze.
		for i = 1, 9 do
			local far = rng:Float(0.25, 0.55)
			Brushes.island(
				c,
				i * 40 + rng:Float(-12, 12),
				rng:Float(4, 17),
				rng:Float(1.8, 4.6),
				look.paint.base:Lerp(look.low, 1 - far),
				Color3.fromRGB(176, 108, 74):Lerp(look.low, 1 - far * 0.9),
				look.paint.base:Lerp(Color3.fromRGB(20, 120, 90), 0.4):Lerp(look.low, 1 - far)
			)
		end

		-- The clouds themselves.
		for i = 1, 12 do
			Brushes.cloud(
				c,
				i * 30 + rng:Float(-9, 9),
				rng:Float(8, 31),
				rng:Float(5.5, 12),
				Brushes.puffs(rng, rng:Int(4, 6)),
				{ body = WHITE, shade = shade, ink = ink, line = 0.34 }
			)
		end

		-- Birds.
		for _ = 1, 4 do
			local az, el = rng:Float(0, 360), rng:Float(14, 34)
			for k = 1, rng:Int(3, 5) do
				local a, e = c:At(
					az,
					el,
					k * 1.9 + rng:Float(-0.4, 0.4),
					math.abs(k - 3) * -0.9 + rng:Float(-0.3, 0.3)
				)
				local w = rng:Float(0.6, 0.95)
				local points = {}
				for side = -1, 1 do
					local p, q = c:At(a, e, side * w, if side == 0 then 0 else w * 0.42)
					table.insert(points, p)
					table.insert(points, q)
				end
				c:Line(points, 0.24, ink)
			end
		end
	end,
}
