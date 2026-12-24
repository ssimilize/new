-- She has wrung it out: a wall of gold runs over the meadow. Behind it everybody is golden, before it they still stare, and everybody rides there.
return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("toon", 0)
	local Air = require(game:GetService("ReplicatedStorage").Systems.Land.Air)
	local hour, latitude = 17.6, nil :: number?
	s.Core.Stage.Light:Hours(function(look)
		local now = Air.light(look, hour, "golden", 0.22)
		now.latitude = latitude or now.latitude
		return now
	end)
	W.tufts()
	W.hills()
	W.looks()
	local put = W.put
	local function height(x, z)
		local far = max(0, -z - 90) / 100
		return W.soft(x, z, 90, 1) * 0.5 + W.soft(x, z, 170, 5) * 2 * min(1.5, far * far)
	end
	-- where the front stands: gold to the left of this line
	local FROM, TO = V(-9, 0, 34), V(58, 0, -210)
	local way = (TO - FROM).Unit
	local out = V(-way.Z, 0, way.X) -- to the plain side
	local function gold(x, z)
		local d = V(x, 0, z) - FROM
		return -(d.X * out.X + d.Z * out.Z) + sin((d.X * way.X + d.Z * way.Z) * 0.32) * 1.1
	end
	local function paint(cx, cz, wave)
		return function(g)
			g:Split(function(x, _, z)
				return gold(x + cx, z + cz)
			end, 0xF2B32E)
			g:Split(function(x, _, z)
				return min(gold(x + cx, z + cz), W.soft(x + cx, z + cz, wave, 3) - 0.16)
			end, 0xFFD75A)
			g:Split(function(x, _, z)
				return min(gold(x + cx, z + cz), W.soft(x + cx, z + cz, wave * 0.8, 8) - 0.2)
			end, 0xDE8F1C)
		end
	end
	W.meadow("toon/wp_ground", 1200, 60, height, { z = -400, wave = 80, after = paint(0, -400, 80) })
	W.meadow("toon/wp_front", 190, 72, function(x, z)
		return height(x, z) + 0.05
	end, { z = 0, wave = 46, after = paint(0, 0, 46) })
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end

	-- the wall: a breaker of golden wool, low beside us, as high as a hill farther on, its crest leans over the green
	W.recipe("toon/wp_wall", function(make)
		local Shape = make.Shape
		local all = Shape.new()
		local s1, n = 6, 0
		while s1 < 250 do
			local tall = 1.6
				+ 46 * min(1, max(0, (s1 - 14) / 120)) ^ 1.25
				+ 5 * sin(s1 * 0.21) * min(1, s1 / 80)
			local r = max(1.5, tall * 0.2)
			local rows = max(1, math.floor(tall / (r * 1.05)))
			for k = 0, rows do
				local u = if rows == 0 then 0 else k / rows
				local lean = (sin(u * 2.6) * 0.1 + u ^ 2.4 * 0.34) * tall
				local wob = sin(n * 2.7 + k * 1.9)
				local p = FROM + way * (s1 + wob * r * 0.3) + out * (lean + wob * r * 0.35)
				local size = r * (1.15 + 0.3 * sin(n * 1.3 + k * 2.3)) * (1 - 0.18 * u)
				local colour = if u > 0.86
					then 0xFFF6C8
					elseif u > 0.6 then 0xFFD94F
					elseif u > 0.3 then 0xFFBE2B
					else 0xF39A1C
				all:Add(
					Shape.ball(V(2, 1.9, 2) * size, 3):Paint(colour),
					p.X,
					height(p.X, p.Z) + u * tall * 0.94,
					p.Z
				)
			end
			-- the lip that falls forward, and the foam in front of the foot
			local lip = FROM + way * s1 + out * (tall * 0.52)
			if tall > 9 then
				all:Add(
					Shape.ball(V(2, 1.7, 2) * r * 0.72, 3):Paint(0xFFF6C8),
					lip.X,
					height(lip.X, lip.Z) + tall * 0.82,
					lip.Z
				)
			end
			local foam = FROM + way * (s1 + r * 0.4) + out * (r * 1.25)
			all:Add(
				Shape.ball(V(2, 1.5, 2) * r * (0.5 + 0.14 * sin(n * 3.1)), 3):Paint(0xFFE98A),
				foam.X,
				height(foam.X, foam.Z) + r * 0.2,
				foam.Z
			)
			s1 += r * 1.25
			n += 1
		end
		return make.Craft.toon(
			all,
			{ unit = 30, line = 0.24, strokes = 0, shine = false, shade = 0.2, ink = 0x9A4B08 }
		)
	end)
	put("toon/wp_wall", 0, 0, 0)

	-- golden trees, grass and hills for the side it has passed
	for i, colour in { 0xF7B52C, 0xFFCE48 } do
		W.recipe("toon/wp_goldhill" .. i, function(make)
			local b = make.Shape.ball(V(120, 70, 90), 7):Paint(colour)
			b:Lumps(5, 50, i)
			b:Split(function(x, y, z)
				return W.soft(x + y, z, 40, i) - 0.2
			end, 0xFFE07A)
			return make.Craft.toon(b, { unit = 90, strokes = 0, line = 0.5, ink = 0x9A4B08 })
		end)
	end
	W.recipe("toon/wp_goldtree", function(make)
		local Shape = make.Shape
		local tree = Shape.lathe(
			{ { 1.7, 0 }, { 1.2, 5 }, { 1.4, 10 } },
			{ sides = 9, smooth = 2, colour = 0xA85A1C }
		)
		for i, b in { { 0, 15, 0, 7 }, { -4.6, 12, 1, 4.8 }, { 4.6, 12.6, -1, 5 }, { 0.6, 20, 0, 4.6 } } do
			tree:Add(
				Shape.ball(V(2, 1.8, 2) * b[4], 4):Paint(if i % 2 == 0 then 0xFFD95A else 0xFFC02E),
				b[1],
				b[2],
				b[3]
			)
		end
		return make.Craft.toon(tree, { unit = 18, line = 0.24, strokes = 0, ink = 0x9A4B08 })
	end)
	W.recipe("toon/wp_goldtuft", function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for i = 1, 9 do
			local a, h = i * 2.4, 1.1 + (i * 0.37 % 1) * 1.1
			local o = 0.25 + (i * 0.61 % 1) * 0.6
			local blade = Shape.tube({ { 0, 0, 0 }, { o * 0.4, h * 0.6, 0 }, { o * 1.3, h, 0 } }, function(t)
				return 0.17 * (1 - t) + 0.02
			end, {
				sides = 5,
				smooth = 2,
				cap = "point",
				colour = if i % 3 == 0 then 0xFFF1A0 else 0xE8961C,
			})
			all:Add(blade:Turn(0, math.deg(a), 0), cos(a) * 0.35, -0.1, sin(a) * 0.35)
		end
		return { make.Craft.piece(all, "SmoothPlastic", { tile = false }) }
	end)
	for i, t in
		{
			{ -46, -34, 1.1 },
			{ -64, -58, 1.5 },
			{ -30, -70, 1.2 },
			{ -86, -40, 1.6 },
			{ -20, -104, 1.6 },
			{ -52, -110, 1.9 },
		}
	do
		put("toon/wp_goldtree", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i, t in { { 62, -40, 1.3 }, { 50, -62, 1.2 }, { 80, -70, 1.7 }, { 76, -18, 1.1 }, { 98, -110, 2 } } do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	put("toon/cottage", up(56, -30, -34), nil, nil, nil, 0.7)
	for i, h in { { -190, -220, 1.3 }, { -80, -290, 1.3 }, { -300, -300, 1.9 }, { 10, -330, 1.4 } } do
		put("toon/wp_goldhill" .. (i % 2 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	for i, h in { { 170, -200, 1.1 }, { 240, -280, 1.6 } } do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	for i = 1, 90 do
		local x, z = (i * 37.7) % 96 - 48, 40 - (i * 13.3) % 62
		if abs(gold(x, z)) > 2.4 then
			put(
				if gold(x, z) > 0 then "toon/wp_goldtuft" else "toon/wp_tuft",
				up(x, z, i * 77),
				nil,
				nil,
				nil,
				0.55 + i % 4 * 0.15
			)
		end
	end
	for i, f in { { 14, 32 }, { 26, 22 }, { 34, 10 }, { 20, 8 }, { 40, 24 } } do
		put(
			if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
			up(f[1], f[2], i * 50),
			nil,
			nil,
			nil,
			0.95
		)
	end

	-- behind it: golden, and delighted
	local function wild(line, form, size, x, z, turn, coat, mood, act)
		local pet = W.pet(line, form, size, up(x, z, turn), { coat = coat })
		pet:Mood(mood)
		if act then
			pet:Do(act)
		end
		return pet
	end
	wild("mossbun", 3, 11, -25, 2, 200, "golden", "excited", "proud")
	wild("budling", 2, 7.4, -15.5, 11, 165, "golden", "excited", "cheer")
	wild("bubblin", 3, 11, -43, -10, 205, "golden", "excited")
	wild("cindlet", 1, 3.6, -20, 19, 190, "golden", "excited", "cheer")
	wild("drizzlet", 2, 8, -9, -16, 170, "golden", "excited")
	-- before it: they still have their own colours, and look at it
	local LOOK = FROM + way * 50 + V(0, 16, 0)
	wild("mochibun", 2, 6.4, 24, -2, 116, nil, "scared"):LookAt(LOOK)
	wild("gravitoad", 2, 6.6, 34, -10, 108, nil, "scared"):LookAt(LOOK)
	wild("lodebug", 1, 3.2, 19, 7, 120, nil, "scared"):LookAt(LOOK)

	-- and everybody rides there
	local function rider(line, form, size, x, z, turn, look, pose, coat)
		local horse = W.pet(line, form, size, up(x, z, turn), { coat = coat, still = false })
		horse:Mood("excited")
		horse:Drive(size * 2.6, 0)
		W.run(0.7)
		local seat = horse:Anchor("back").WorldCFrame.Position
		local friend = W.hero(
			CFrame.new(seat + V(0, 0.35, 0)) * horse.place.Rotation,
			pose,
			{ look = look, floor = false }
		)
		friend.Still = true
		friend:Wind(horse.place.LookVector * -30)
		horse:LookAt(horse.place.Position + horse.place.LookVector * 40 + V(0, 8, 16))
		friend:LookAt(friend:Feet().Position + horse.place.LookVector * 40 + V(0, 10, 22))
	end
	rider("staticat", 2, 10, 5, 17, 112, W.storm, "sit")
	rider("cindlet", 2, 8.6, 25, 17, 104, W.fall, "sit")
	rider("budling", 2, 8.6, 45, 2, 98, W.mint, "sit")

	-- far behind the gold: she who made it, and what is left of the cloud
	local maker = W.pet("staticat", 4, 74, CFrame.new(-82, 0, -205) * CFrame.Angles(0, rad(196), 0))
	maker:Mood("excited")
	W.recipe("toon/wp_full", function(make)
		local body = make.Shape.puff(
			{ { 0, 0, 0, 11 }, { -9, -1.5, 0, 8 }, { 9, -1, 0, 8.4 }, { -5, 6.5, -1, 7.4 }, { 5, 7, -1, 7.8 } },
			{ detail = 7, blend = 0.32, colour = 0xFFC531 }
		)
		body:Split(function(x, y)
			return y - 5 - sin(x * 0.6)
		end, 0xFFF0B0)
		return make.Craft.toon(
			body,
			{
				unit = 24,
				line = 0.34,
				strokes = 0,
				shine = false,
				shade = 0.16,
				ink = 0x9A4B08,
				face = {
					x = 0,
					y = 1.4,
					size = 5.4,
					mouth = "laugh",
					cute = true,
					cheeks = 0xFF8A5A,
					cell = 0.7,
					apart = 0.95,
					wide = 0.6,
				},
			}
		)
	end)
	put("toon/wp_full", CFrame.new(-76, 34, -166) * CFrame.Angles(0, rad(12), 0), nil, nil, nil, 1.15)

	-- gold in the air on that side, dust before the wall
	for i = 1, 26 do
		local x, z = -6 - (i * 17.3) % 46, 26 - (i * 11.9) % 60
		W.sprite(
			V(x, 3 + (i * 7.7) % 24, z),
			1.2 + i % 3 * 0.6,
			if i % 2 == 0 then "spark" else "glow",
			0xFFE9A0,
			0.05,
			1,
			i * 20
		)
	end
	for i = 1, 16 do
		local p = FROM + way * (i * 5.4 - 4) + out * (3 + i * 0.55 + (i % 3))
		W.sprite(p + V(0, 1.2 + i * 0.1, 0), 4 + i * 0.45, "puff", 0xFFE7A8, 0.25, 0.2, i * 50)
	end
	W.ready()
	W.cam(V(10, 5.4, 56), V(0, 14.5, -20), 56)
	W.run(1)
	if not TRY then
		s:Shot("a")
		return
	end
	print("sun", game:GetService("Lighting"):GetSunDirection())
	s:Shot("try1")
	hour = 6.9
	W.cam(V(20, 7, 58), V(-4, 15, -20), 56)
	W.run(1)
	s:Shot("try2")
	hour, latitude = 17.9, -20
	W.cam(V(2, 9, 60), V(6, 16, -30), 54)
	W.run(1)
	s:Shot("try3")
end
