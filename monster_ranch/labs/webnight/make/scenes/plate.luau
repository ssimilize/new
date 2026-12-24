-- The hill with its two ways, as rules and page know it (parts/stage.js has the same numbers): camera 45 degrees, 28 high, 76 studs away.
return function(s)
	W.open(s)
	W.bare()
	W.tufts()
	W.hills()
	local put = W.put
	local LEFT =
		{ { -3.5, 20 }, { -12, 18.5 }, { -19, 13 }, { -20.5, 4 }, { -16, -4 }, { -9, -10 }, { -1.5, -17 } }
	-- the same smooth line as in the page: Catmull-Rom, 8 steps a piece
	local line = {}
	for i = 1, #LEFT - 1 do
		local a, b, c, d = LEFT[max(1, i - 1)], LEFT[i], LEFT[i + 1], LEFT[min(#LEFT, i + 2)]
		for k = 0, 7 do
			local t = k / 8
			local function f(n)
				return 0.5
					* (
						2 * b[n]
						+ (c[n] - a[n]) * t
						+ (2 * a[n] - 5 * b[n] + 4 * c[n] - d[n]) * t * t
						+ (3 * b[n] - a[n] - 3 * c[n] + d[n]) * t ^ 3
					)
			end
			table.insert(line, { f(1), f(2) })
		end
	end
	table.insert(line, LEFT[#LEFT])
	local function away(x, z)
		x = -abs(x)
		local best = 1e9
		for i = 1, #line - 1 do
			local a, b = line[i], line[i + 1]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
			best = min(best, sqrt((x - a[1] - dx * t) ^ 2 + (z - a[2] - dz * t) ^ 2))
		end
		return best
	end
	local function height(x, z)
		local r = sqrt((x / 52) ^ 2 + (min(z, 0) / 25) ^ 2)
		return if r > 1 then -((r - 1) * 46) ^ 1.6 else 0
	end
	W.meadow("toon/wn_ground", 170, 96, height, {
		grass = 0x4DBB45,
		light = 0x74D24E,
		dark = 0x379F48,
		wave = 26,
		after = function(g)
			g:Split(function(x, _, z)
				return 2.75 + 0.35 * sin(x * 1.1 + z * 0.8) - away(x, z)
			end, 0xD79A54)
			g:Split(function(x, _, z)
				return 2.2 + 0.3 * sin(x * 1.1 + z * 0.8) - away(x, z)
			end, 0xF7D791)
		end,
	})
	for i = 1, 230 do
		local x, z = (i * 37.71) % 110 - 55, (i * 13.37) % 50 - 26
		if away(x, z) > 3.6 and height(x, z) == 0 then
			put("toon/wp_tuft", x, 0, z, i * 77, 0.55 + i % 4 * 0.14)
		end
	end
	for i, f in
		{
			{ -31, 15 },
			{ -8, 15.5 },
			{ 7, 16 },
			{ 32, 13 },
			{ -34, -3 },
			{ 35, -5 },
			{ -4, 9 },
			{ 5, -9 },
			{ -25, -16 },
			{ 24, -17 },
			{ -44, 8 },
			{ 45, 6 },
			{ 16, 21 },
			{ -18, 22 },
		}
	do
		if away(f[1], f[2]) > 3 then
			put(if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies", f[1], 0, f[2], i * 50, 0.8)
		end
	end
	for i, t in
		{
			{ -40, -10, 0.62 },
			{ -46, 2, 0.8 },
			{ 41, -10, 0.62 },
			{ 47, 1, 0.8 },
			{ -32, -16, 0.5 },
			{ 33, -16, 0.5 },
			{ -52, 14, 0.9 },
			{ 53, 15, 0.9 },
		}
	do
		put("toon/lolly", t[1], 0, t[2], i * 70, t[3])
	end
	put("toon/cottage", 13, 0, -20.5, -14, 0.36)
	put("toon/hat_mushroom", -13, 0, -20, 30, 1.4)
	put("toon/hat_mushroom", -15.5, 0, -19, 70, 1)
	W.ready()
	W.run(0.6)
	local far = 76 * sin(rad(45))
	W.cam(V(0, far, far), V(0, 0, 0), 28)
	W.run(0.2)
	s:Shot("plate")
end
