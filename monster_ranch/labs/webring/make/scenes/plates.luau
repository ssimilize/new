-- The meadow from four heights of the eye. ARGS: level (1 kitten .. 4 hill), look of the stage; the horizon lies at 63 % of the picture
return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	if ARGS[2] and ARGS[2] ~= "toon" then
		s.Core.Stage.World(ARGS[2], 0)
	end
	W.tufts()
	W.hills()
	local put, level = W.put, tonumber(ARGS[1])
	local eye = ({ 1.5, 4.2, 10, 30 })[level]
	local wave = ({ 0.25, 0.5, 0.8, 2 })[level]
	local function height(x, z)
		local far = max(0, -z - 60) / 100
		return W.soft(x, z, 90, 1) * wave + W.soft(x, z, 170, 5) * 2 * min(1.5, far * far)
	end
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end
	W.meadow("toon/wp_ground", 1100, 44, height, { z = -380, wave = if level == 4 then 110 else 70 })
	local function way(z)
		return ({ 0, -4, -10, -30 })[level]
			+ 6 * sin(z / 17 + 0.6) * (if level == 4 then 4 else 1)
			+ (z - 20) * 0.3
	end
	W.meadow("toon/wp_front", if level == 4 then 320 else 150, 50, function(x, z)
		return height(x, z) + 0.05
	end, {
		z = if level == 4 then -110 else -25,
		wave = ({ 14, 30, 46, 90 })[level],
		after = function(g)
			g:Split(function(x, _, z)
				return (if level == 1 then 1.6 elseif level == 4 then 5 else 2.4) - abs(x - way(z))
			end, 0xF6DB9B)
		end,
	})
	-- near things, by level
	if level == 1 then
		for i = 1, 110 do
			local x, z = (i * 37.7) % 60 - 30, 6 - (i * 13.3) % 44
			if abs(x - way(z)) > 2.2 and (z < -6 or abs(x) > 4 + z * 0.4) then
				put("toon/wp_tuft", up(x, z, i * 77), nil, nil, nil, 0.9 + i % 4 * 0.3)
			end
		end
		for i, f in
			{
				{ -9, -4, 1.7 },
				{ -13, -9, 2.4 },
				{ 10, -5, 1.9 },
				{ 15, -11, 2.6 },
				{ -5, -14, 1.8 },
				{ 5, -17, 1.8 },
				{ 21, -16, 2.8 },
				{ -22, -15, 3 },
				{ 1, -26, 2 },
			}
		do
			put(
				if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
				up(f[1], f[2], i * 50),
				nil,
				nil,
				nil,
				f[3]
			)
		end
		put("toon/hat_mushroom", up(-17, -17, 30), nil, nil, nil, 3)
		put("toon/hat_mushroom", up(13, -23, 70), nil, nil, nil, 4)
		put("toon/cottage", up(-46, -74, 24), nil, nil, nil, 1.1)
	elseif level == 2 then
		for i = 1, 90 do
			local x, z = (i * 37.7) % 90 - 45, 8 - (i * 13.3) % 56
			if abs(x - way(z)) > 3 then
				put("toon/wp_tuft", up(x, z, i * 77), nil, nil, nil, 0.5 + i % 4 * 0.13)
			end
		end
		for i, f in
			{ { -9, -3 }, { -16, -9 }, { 10, -4 }, { 17, -12 }, { -5, -18 }, { 24, -20 }, { -27, -18 } }
		do
			put(
				if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
				up(f[1], f[2], i * 50),
				nil,
				nil,
				nil,
				1
			)
		end
		put("toon/cottage", up(-30, -40, 24), nil, nil, nil, 0.85)
		put("toon/sheep", up(26, -34, -30), nil, nil, nil, 1)
	elseif level == 3 then
		for i = 1, 70 do
			local x, z = (i * 37.7) % 120 - 60, -4 - (i * 13.3) % 70
			if abs(x - way(z)) > 3 then
				put("toon/wp_tuft", up(x, z, i * 77), nil, nil, nil, 0.6)
			end
		end
		put("toon/cottage", up(-27, -24, 30), nil, nil, nil, 0.62)
		put("toon/cottage", up(36, -52, -24), nil, nil, nil, 0.7)
		put("toon/sheep", up(16, -16, -30), nil, nil, nil, 0.8)
		put("toon/sheep", up(21, -22, 60), nil, nil, nil, 0.8)
	end
	if level < 4 then
		for i, t in
			{
				{ -52, -58, 1.5 },
				{ -40, -84, 1.9 },
				{ 58, -48, 1.3 },
				{ 14, -66, 1 },
				{ 74, -66, 1.5 },
				{ -80, -84, 2 },
				{ 4, -106, 1.8 },
				{ -12, -130, 2.1 },
				{ 88, -116, 2 },
				{ 46, -96, 1.7 },
			}
		do
			put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
		end
	else
		for i = 1, 46 do
			local x, z = (i * 71.3) % 300 - 150, -28 - (i * 47.9) % 190
			if abs(x - way(z)) > 9 and (z < -66 or abs(x) > 34) then
				put("toon/lolly", up(x, z, i * 70), nil, nil, nil, 0.55 + i % 5 * 0.1)
			end
		end
		for i, c in
			{ { -34, -40, 30 }, { -52, -62, 80 }, { 40, -52, -40 }, { 62, -84, 10 }, { 12, -112, 50 } }
		do
			put("toon/cottage", up(c[1], c[2], c[3]), nil, nil, nil, 0.42)
		end
	end
	local lift = if level == 4 then 1.6 else 1
	for i, h in
		{
			{ -190, -210, 1.1 },
			{ -82, -260, 1.15 },
			{ 30, -340, 1.6 },
			{ 138, -240, 1 },
			{ 240, -270, 1.5 },
			{ -290, -300, 1.9 },
			{ 340, -330, 1.8 },
		}
	do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3] * lift)
	end
	put("toon/mill", -82, 66 * lift - 8 * (lift - 1), -260, 12, 0.4)
	put("toon/mill_sails", -82, 66 * lift - 8 * (lift - 1), -260, 12, 0.4)
	W.ready()
	W.run(1)
	local fov = 60
	local focal = 0.5 / math.tan(rad(fov) / 2)
	W.cam(V(0, eye, 14), V(0, eye + 0.13 / focal * 100, -86), fov)
	W.run(0.4)
	s:Shot("plate")
end
