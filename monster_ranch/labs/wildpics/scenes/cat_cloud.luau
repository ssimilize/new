-- The second week: a cat as tall as a hill sits in Toon Meadows with a cloud between her paws, half full of the low sun.
return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("toon", 0)
	local Air = require(game:GetService("ReplicatedStorage").Systems.Land.Air)
	local hour, latitude = 17.75, nil :: number?
	s.Core.Stage.Light:Hours(function(look)
		local now = Air.light(look, hour, "golden", 0.35)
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
	W.meadow("toon/wp_ground", 1200, 52, height, { z = -400, wave = 80 })
	W.meadow("toon/wp_front", 190, 64, function(x, z)
		return height(x, z) + 0.05
	end, { z = 0, wave = 46 })
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end

	-- she sits, both front paws around it
	local Acts = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Critters.Acts)
	local sit = Acts.list.sit
	local lift, bend, inward = 1.05, -0.5, 0.16
	Acts.list.wool = {
		own = 0.8,
		gaze = 1,
		joy = 0.5,
		pose = function(b, w, u, t, a)
			sit.pose(b, w, u, t, a)
			local rig, r = b.rig, b.r
			for i, leg in rig.legs do
				if leg.front then
					b.free[i] = max(b.free[i], w)
					r[leg.bone] = (r[leg.bone] or Vector3.zero) + V(lift * w, 0, leg.side * inward * w)
					r[leg.paw] = (r[leg.paw] or Vector3.zero) + V(bend * w, 0, 0)
				end
			end
		end,
	}
	local SIZE = 62
	local cat = W.pet("staticat", 4, SIZE, up(6, -48, 172))
	cat:Do("wool")
	W.run(2.5)

	-- the cloud: white wool, the evening rises in it from below
	W.recipe("toon/wp_wool", function(make)
		local Shape, Craft = make.Shape, make.Craft
		local PUFF = {
			{ 0, 0, 0, 11 },
			{ -9, -1.5, 0, 8 },
			{ 9, -1, 0, 8.4 },
			{ -5, 6.5, -1, 7.4 },
			{ 5, 7, -1, 7.8 },
			{ -4.5, -6, 0.5, 7 },
			{ 5, -6, 0.5, 7.2 },
		}
		local body = Shape.puff(PUFF, { detail = 8, blend = 0.32, colour = 0xFFFDF6 })
		body:Split(function(x, y)
			return -3.4 + sin(x * 0.55) * 0.9 - y
		end, 0xFFC531)
		body:Split(function(x, y)
			return -7.4 + sin(x * 0.55 + 1) * 0.8 - y
		end, 0xFF9E1F)
		return Craft.toon(body, {
			unit = 24,
			line = 0.3,
			strokes = 0,
			shine = false,
			shade = 0.16,
			ink = 0x4A3A78,
			face = {
				x = 0,
				y = 2.2,
				size = 5.4,
				mouth = "smile",
				lid = 1,
				cute = true,
				cheeks = 0xFF9FB0,
				cell = 0.7,
				apart = 0.95,
				wide = 0.6,
			},
		})
	end)
	W.recipe("toon/wp_thread", function(make)
		local Shape = make.Shape
		local points = {
			{ 9, -10, 5 },
			{ 12, -15, 6 },
			{ 8, -19, 7 },
			{ 14, -22, 8 },
			{ 20, -23.4, 11 },
			{ 23, -23.6, 16 },
			{ 18, -23.6, 19 },
			{ 15, -23.5, 16 },
			{ 19, -23.4, 13 },
			{ 27, -23.5, 17 },
			{ 33, -23.6, 22 },
		}
		return make.Craft.toon(
			Shape.tube(points, 0.62, { sides = 8, smooth = 6, colour = 0xFFF6DC }),
			{ unit = 20, line = 0.2, strokes = 0, shine = false, ink = 0x4A3A78 }
		)
	end)
	local at = cat.place * CFrame.new(0, SIZE * 0.385, -SIZE * 0.36) * CFrame.Angles(0, pi, 0)
	local wool = put("toon/wp_wool", at)
	local thread = put("toon/wp_thread", at)
	cat:LookAt((at * CFrame.new(3, -14, 60)).Position)

	-- her hero, tiny, up on her head
	local head = cat:Anchor("head").WorldCFrame.Position
	local hero = W.hero(
		CFrame.new(head + V(0, 0.5, 1)) * CFrame.Angles(0, rad(170), 0),
		"cheer",
		{ look = W.storm, floor = false }
	)
	hero.Still = true

	-- two friends on their horses look up
	local function rider(line, form, size, x, z, turn, look, pose)
		local horse = W.pet(line, form, size, up(x, z, turn))
		horse:Mood("excited")
		W.run(0.8)
		local seat = horse:Anchor("back").WorldCFrame.Position
		local friend = W.hero(
			CFrame.new(seat + V(0, 0.35, 0)) * horse.place.Rotation,
			pose,
			{ look = look, floor = false }
		)
		friend.Still = true
		horse:LookAt(at.Position + V(0, 6, 0))
		friend:LookAt(at.Position + V(0, 8, 0))
		return horse
	end
	rider("budling", 2, 9, -22, 6, -36, W.fall, "sit")
	rider("cindlet", 2, 8.4, 27, 10, 40, W.sun, "sit")
	W.pet("mossbun", 1, 3, up(-9, 16, -14)):LookAt(at.Position)

	put("toon/cottage", up(-46, -40, 30), nil, nil, nil, 0.85)
	for i, t in
		{
			{ -62, -60, 1.7 },
			{ -44, -84, 1.6 },
			{ 58, -52, 1.5 },
			{ 74, -76, 1.9 },
			{ 44, -100, 1.5 },
			{ -84, -96, 2 },
			{ -26, -120, 1.9 },
			{ 92, -120, 2.2 },
			{ -70, -22, 1.2 },
			{ 66, -22, 1.1 },
		}
	do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i = 1, 70 do
		put(
			"toon/wp_tuft",
			up((i * 37.7) % 110 - 55, 40 - (i * 13.3) % 56, i * 77),
			nil,
			nil,
			nil,
			0.55 + i % 4 * 0.15
		)
	end
	for i, f in
		{ { -16, 24 }, { 6, 26 }, { 18, 20 }, { -30, 16 }, { 38, 8 }, { -38, 0 }, { 0, 12 }, { 12, 32 } }
	do
		put(
			if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
			up(f[1], f[2], i * 50),
			nil,
			nil,
			nil,
			0.95
		)
	end
	for i, h in
		{
			{ -170, -210, 1.2 },
			{ -70, -270, 1.2 },
			{ 30, -350, 1.7 },
			{ 140, -240, 1.1 },
			{ 250, -290, 1.6 },
			{ -290, -310, 1.9 },
		}
	do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	-- two more clouds of the land, asleep, waiting their turn
	W.recipe("toon/wp_idle", function(make)
		local Shape = make.Shape
		local body = Shape.puff(
			{
				{ 0, 0, 0, 10 },
				{ -11, -2, 0, 7.5 },
				{ 11, -1.6, 0, 8 },
				{ -4, 5, -1, 7 },
				{ 6, 5, -1, 6.6 },
				{ -18, -3.4, 0, 5 },
				{ 18.5, -3, 0, 5 },
			},
			{ detail = 7, blend = 0.3, colour = 0xFFFDF6 }
		)
		return make.Craft.toon(
			body,
			{
				unit = 26,
				line = 0.34,
				strokes = 0,
				shine = false,
				shade = 0.16,
				ink = 0x4A3A78,
				face = {
					x = 0,
					y = 0.5,
					size = 5,
					mouth = "o",
					lid = 1,
					cute = true,
					cheeks = 0xFFB3C0,
					cell = 0.7,
					apart = 0.95,
					wide = 0.6,
				},
			}
		)
	end)
	put("toon/wp_idle", -92, 74, -150, 14, 1.5)
	put("toon/wp_idle", 104, 92, -190, -12, 1.7)
	-- light that drips out of the full half
	for i = 1, 9 do
		W.light(
			(at * CFrame.new(-10 + i * 2.4, -13 - (i * 5.3) % 13, 6 + i % 3)).Position,
			0.7 + i % 3 * 0.35,
			{ lamp = if i == 5 then 2 else nil }
		)
	end
	W.sprite((at * CFrame.new(0, -6, 11)).Position, 30, "glow", 0xFFA82A, 0.62, 1)
	W.ready()
	W.cam(V(-3, 4.5, 58), V(3, 27, -40), 51)
	W.run(1.2)
	print("head", head, "sun", game:GetService("Lighting"):GetSunDirection())
	if not TRY then
		s:Shot("a")
		return
	end
	for i, t in
		{
			{ 17.75, nil, 1.05, -0.5, 0.16 },
			{ 7, nil, 1.3, -0.9, 0.3 },
			{ 18.3, -10, 0.8, 0.3, -0.15 },
			{ 6.4, 20, 1.6, -0.6, 0 },
		}
	do
		hour, latitude, lift, bend, inward = t[1], t[2], t[3], t[4], t[5]
		W.run(1.5)
		print(i, "sun", game:GetService("Lighting"):GetSunDirection())
		s:Shot("try" .. i)
	end
end
