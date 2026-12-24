--!native
--[[
	Make a Wish. Her flame goes out, it is dark, and in the dark giant eyes open all around her. She lights one small flame; the
	light comes back, and she turns out to be the candle on a birthday cake, and the eyes are kittens with party hats. They blow
	with all the breath they have. She does not go out.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Candle = require(Build.Candle)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Kittens = require(Build.Kittens)
local Room = require(Build.Room)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, rad, clamp, floor = math.sin, math.cos, math.rad, math.clamp, math.floor

local DARK, EYES, SPARK, GATHER, HOLD = 0.15, 0.95, 2.05, 2.6, 3.85
local BORN, NAME, BLOW, BACK, DAY = 4.4, 4.85, 5.75, 6.35, 7.2
local COVER = 0.24 -- so long after DAY the fire hides everything

-- Where the kittens look over the edge: degrees around her (180 = behind her), how far, how high, coat, how large, when their
-- eyes open; and where those eyes seem to be in the dark: so much higher, so much larger.
local ROWS = {
	{ 180 - 30, 9.6, 4.1, 3, 1.3, 0.0, 0.4, 1.1 },
	{ 180 + 32, 9.8, 3.8, 2, 1.25, 0.3, -1.2, 1.35 },
	{ 180 - 64, 9.6, 3.6, 1, 1.2, 0.85, 1.9, 1.5 },
	{ 180 + 66, 9.4, 4.2, 4, 1.32, 0.6, 1.4, 0.95 },
	{ 180 + 101, 9.6, 3.6, 5, 1.2, 0.95, 0, 1.2 },
}

local function around(turn: number, far: number, up: number): Vector3
	local a = rad(turn)
	return V(sin(a) * far, up, -cos(a) * far)
end

-- ─── The two rooms ───────────────────────────────────────────────────────────────────

local function dark(kit: any): any
	return Toon.thing(kit, "surge.dark", function(w, c)
		local mix = w.Colour.mix
		local deep, night = mix(c.main, 0x140A2C, 0.8), 0x0C0720
		local room = Room.new(w, { far = 13 })
		room:Wall({ { 0, mix(deep, 0x4A2A5E, 0.35) }, { 14, deep }, { 50, night }, { 90, night } })
		room:Floor({ { 0, mix(deep, 0x4A2A5E, 0.3) }, { 6, deep }, { 13, mix(deep, 0x4A2A5E, 0.35) } })
		return room.shape
	end, Room.PLAIN)
end

local function party(kit: any): any
	return Toon.thing(kit, "surge.party", function(w, c)
		local mix = w.Colour.mix
		local Brush = Toon.Brush
		local coral = mix(c.main, 0xFF6A52, 0.62)
		local wine = mix(c.main, 0x7A1C4A, 0.35)
		local room = Room.new(w, { far = 13, sides = 40 })
		room:Wall({
			{ 0, coral },
			{ 12, coral },
			{ 34, mix(coral, wine, 0.6) },
			{ 60, wine },
			{ 90, mix(wine, 0x2A0C38, 0.5) },
		})
		for i = 0, 17 do
			room:Ray(i * 20 + 8, 4.2, 74, mix(coral, c.tip, 0.36), mix(wine, coral, 0.3))
		end
		-- The top of the cake: icing to the edge, then the table deep below it.
		local ice, shade = mix(c.second, 0xFFB7B0, 0.42), mix(c.main, 0x5A1238, 0.4)
		room:Floor({
			{ 0, mix(ice, 0xFFFFFF, 0.25) },
			{ 7.1, ice },
			{ 7.1, mix(ice, coral, 0.45) },
			{ 8.2, mix(ice, coral, 0.45) },
			{ 8.2, shade },
			{ 13, wine },
		})
		-- Two strings of little flags.
		local colours = { c.second, c.tip, c.main, c.accent, mix(0xFF8FA6, c.tip, 0.2) }
		for line = 0, 1 do
			for i = 0, 23 do
				local s = (i % 6 + 0.5) / 6
				local up = 45 - line * 9 - 13 * 4 * s * (1 - s)
				local turn = i * 15 + line * 7
				local flag = { -0.62, 0.5, 0.62, 0.5, 0, -0.95 }
				room:Draw(Toon.grow(flag, 0.1), turn, up, Toon.ink(c), 0.5 + line * 0.3)
				room:Draw(flag, turn, up, colours[(i + line * 2) % 5 + 1], 0.56 + line * 0.3)
				room:Draw(Brush.oval(1.0, 0.52, 0.42, 0.05), turn, up, Toon.ink(c), 0.5 + line * 0.3)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

-- Whipped cream and strawberries along the back edge of the cake; in front stands the camera.
local function edge(kit: any): any
	return Toon.thing(kit, "surge.edge", function(w, c)
		local S = w.Shape
		local shape = S.new()
		local white = w.Colour.mix(c.second, 0xFFFFFF, 0.35)
		local red = w.Colour.mix(0xF03A4A, c.tip, 0.12)
		for i = 0, 14 do
			local turn = 68 + i * 16
			local at = around(turn, 7.55, 0.02)
			for _, ring in { { 1.62, 0.7, 0.22, 2 }, { 1.2, 0.6, 0.58, 2 }, { 0.78, 0.52, 0.92, 1 } } do
				shape:Add(
					S.ball(V(ring[1], ring[2], ring[1]), ring[4]):Paint(white),
					CFrame.new(at + V(0, ring[3], 0))
				)
			end
			if i % 2 == 0 then
				local tip = S.lathe(
					{ { 0.24, 0 }, { 0.13, 0.22 }, { 0, 0.42 } },
					{ sides = 8, smooth = 2, colour = white, soft = 85, open = true }
				)
				shape:Add(tip, CFrame.new(at + V(0, 1.06, 0)) * CFrame.Angles(0.2, i, 0))
			end
			if i % 2 == 1 then
				local berry = S.lathe(
					{ { 0, 0 }, { 0.2, 0.08 }, { 0.42, 0.42 }, { 0.36, 0.68 }, { 0, 0.76 } },
					{ sides = 12, smooth = 3, colour = red, soft = 85 }
				)
				shape:Add(
					berry,
					CFrame.new(at + V(0, 0.85, 0))
						* CFrame.Angles(rad(12), i, rad(180 - 14))
						* CFrame.new(0, -0.8, 0)
				)
			end
		end
		return shape
	end, { line = 0.05, tones = { level = -0.05, depth = 0.7 } })
end

-- What holds a candle on a cake: a small rosette of icing around her feet.
local function holder(kit: any): any
	return Toon.thing(kit, "surge.holder", function(w, c)
		local S = w.Shape
		local shape = S.new()
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi
			shape:Add(S.ball(V(0.98, 0.62, 0.98), 2), CFrame.new(cos(a) * 1.5, 0.16, sin(a) * 1.5))
		end
		return shape:Paint(w.Colour.mix(c.tip, 0xFF8FA0, 0.45))
	end, { line = 0.045, tones = { level = 0, depth = 0.8 } })
end

-- The great flame behind her: light at the rim and dark at the heart, so that her light hair stands out before it.
local TONGUES = {
	{
		{ 0, 0 },
		{ 0.2, 0.015 },
		{ 0.36, 0.11 },
		{ 0.42, 0.25 },
		{ 0.4, 0.38 },
		{ 0.47, 0.6 },
		{ 0.32, 0.5 },
		{ 0.25, 0.47 },
		{ 0.22, 0.6 },
		{ 0.2, 0.76 },
		{ 0.08, 1 },
		{ 0.02, 0.8 },
		{ -0.1, 0.66 },
		{ -0.19, 0.57 },
		{ -0.25, 0.62 },
		{ -0.35, 0.8 },
		{ -0.35, 0.58 },
		{ -0.43, 0.4 },
		{ -0.41, 0.2 },
		{ -0.24, 0.03 },
	},
	{
		{ 0, 0 },
		{ 0.2, 0.015 },
		{ 0.37, 0.12 },
		{ 0.44, 0.27 },
		{ 0.37, 0.42 },
		{ 0.4, 0.71 },
		{ 0.28, 0.56 },
		{ 0.22, 0.53 },
		{ 0.17, 0.64 },
		{ 0.12, 0.78 },
		{ -0.03, 0.97 },
		{ -0.03, 0.78 },
		{ -0.12, 0.62 },
		{ -0.2, 0.5 },
		{ -0.28, 0.52 },
		{ -0.43, 0.66 },
		{ -0.38, 0.48 },
		{ -0.44, 0.33 },
		{ -0.4, 0.17 },
		{ -0.23, 0.03 },
	},
}
local function great(kit: any, which: number): any
	return Toon.thing(kit, "surge.great" .. which, function(w, c)
		local mix = w.Colour.mix
		local card = Toon.card(w)
		local first = Toon.Brush.smooth(TONGUES[which], true, 6)
		local function layer(wide: number, share: number, colour: any)
			local path = {}
			for i = 1, #first, 2 do
				path[i], path[i + 1] = first[i] * wide, first[i + 1] * share + (1 - share) * 0.07
			end
			card:Fill(path, colour)
			card:Up(0.004)
		end
		card:Rim(first, 0.016, mix(c.main, 0x3A0C24, 0.35))
		layer(1, 1, mix(c.second, 0xFFFFFF, 0.3))
		layer(0.93, 0.945, c.glow)
		layer(0.84, 0.86, mix(c.tip, 0xFF8A2A, 0.4))
		layer(0.72, 0.74, mix(c.tip, 0xE8482A, 0.72))
		layer(0.58, 0.6, mix(c.main, 0xB8243A, 0.45))
		return card.shape
	end, { line = 0, tones = false })
end

-- A wall of fire that runs up the picture: behind it the world is back.
local function wipe(kit: any): any
	return Toon.thing(kit, "surge.wipe", function(w, c)
		local mix = w.Colour.mix
		local card = Toon.card(w)
		local rows = {
			mix(c.main, 0x3A0C24, 0.35),
			mix(c.second, 0xFFFFFF, 0.3),
			c.glow,
			mix(c.tip, 0xFF8A2A, 0.4),
			mix(c.tip, 0xE8482A, 0.72),
		}
		for k, colour in rows do
			local less = ({ 0, 0.05, 0.22, 0.5, 0.95 })[k]
			local points = {}
			for i = 0, 10 do
				local x = -2.7 + 5.4 * i / 10
				table.insert(
					points,
					{ x, if i % 2 == 0 then 1.75 - less else 2.6 - less * 1.15 + 0.35 * sin(i * 2.1) }
				)
			end
			for i = 10, 0, -1 do
				local x = -2.7 + 5.4 * i / 10
				table.insert(
					points,
					{ x, if i % 2 == 0 then -2.5 + less * 0.6 else -1.7 + less * 0.9 + 0.2 * sin(i * 1.7) }
				)
			end
			card:Fill(Toon.Brush.smooth(points, true, 5), colour)
		end
		return card.shape
	end, { line = 0, tones = false })
end

-- The light a flame throws on the ground: two flat rings with a wavy edge.
local function shine(kit: any): any
	return Toon.thing(kit, "surge.shine", function(w, c)
		local mix = w.Colour.mix
		local card = Toon.card(w)
		for i, row in
			{
				{ 1, mix(c.main, 0x2A1238, 0.5) },
				{ 0.72, mix(c.main, 0x5A2040, 0.3) },
				{ 0.42, mix(c.main, c.tip, 0.42) },
			}
		do
			local path = {}
			for k = 0, 71 do
				local a = k / 72 * 2 * math.pi
				local r = row[1] * (1 + 0.025 * sin(a * 9 + i * 2))
				table.insert(path, cos(a) * r)
				table.insert(path, sin(a) * r)
			end
			card:Fill(path, row[2])
		end
		return card.shape:Turn(90, 0, 0)
	end, { line = 0, tones = false })
end

-- What a puff of breath looks like when one can see it: three lines that curl at the end.
local function breath(kit: any): any
	return Toon.thing(kit, "surge.breath", function(w, c)
		local card = Toon.card(w)
		local white, line = w.Colour.mix(c.second, 0xFFFFFF, 0.7), w.Colour.mix(c.main, 0x3A0C24, 0.35)
		-- One long gust that rolls up at its end, and a short one under it.
		local rows = {
			{
				{ -1.5, -0.1 },
				{ -0.6, 0.1 },
				{ 0.3, 0.02 },
				{ 1.0, 0.12 },
				{ 1.45, 0.48 },
				{ 1.3, 0.86 },
				{ 0.95, 0.8 },
				{ 0.98, 0.52 },
			},
			{
				{ -0.7, -0.42 },
				{ 0.1, -0.34 },
				{ 0.8, -0.42 },
				{ 1.15, -0.7 },
				{ 0.92, -0.92 },
				{ 0.7, -0.74 },
			},
		}
		for _, points in rows do
			card:Line(points, { 0.06, 0.24, 0.3, 0.3, 0.27, 0.23, 0.18, 0.12 }, line)
		end
		for _, points in rows do
			card:Line(points, { 0.01, 0.13, 0.18, 0.18, 0.16, 0.12, 0.08, 0.03 }, white)
		end
		return card.shape
	end, { line = 0, tones = false })
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function close(t: number): (Vector3, Vector3, number)
	-- Near her face while the light goes, then back, so that one sees what stands behind her.
	local s = Ease.soft(Ease.at(t, 0.75, 2.0))
	return V(0.5 - 0.5 * s, 4.7 - 2.0 * s, 4.6 + 3.2 * s), V(0, 4.75 - 0.55 * s, 0), 50 + 12 * s
end
local function spark(t: number): (Vector3, Vector3, number)
	local s = Ease.soft(Ease.at(t, 0.5, 1.9))
	return V(1.1 - 1.7 * s, 5.0 - 2.6 * s, 5.2 + 2.2 * s), V(0, 5.5 - 1.6 * s, 0), 52 + 8 * s
end
local function peak(t: number): (Vector3, Vector3, number)
	local s = 1 - math.exp(-t * 8)
	return V(-0.5 + 0.3 * t, 1.15 + 0.1 * t, 4.5 + 3.1 * s + 0.1 * t), V(0, 3.2 + 0.95 * s, 0), 64
end
local function wish(t: number): (Vector3, Vector3, number)
	local s = Ease.soft(Ease.at(t, 0, 0.9))
	return V(2.4 - 1.2 * s, 3.2 - 0.5 * s, 7.4 - 0.7 * s), V(0, 4.5, 0), 60
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local function play(state: any): any
	return state.kit.as or "film"
end

local piece: any = {
	id = "surge",
	slot = "awakening",
	name = "Make a Wish",
	line = "It goes dark, giant eyes open, and then it is your birthday.",
	set = "surge",
	tier = 4,
	seconds = 8.2,
	channels = { "second", "main", "tip", "accent", "glow", "metal" },
	budget = { particles = 110, parts = 60, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFFFFFF, 0.35), mix(c.tip, 0xFF7A1E, 0.45)
	c.accent = mix(c.accent, c.glow, 0.5)
	c.ink = mix(c.main, 0x2A0A20, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.brow = mix(c.tip, c.main, 0.6)
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local state: any = { kit = kit, at = 0, flames = {}, kittens = {}, light = 0, puffs = {} }
	local as = kit.as or "film"
	state.small = Toon.flip(kit, { Candle.flame(kit, 1), Candle.flame(kit, -1) })
	state.puff = Candle.puff(kit)
	Toon.rest()
	for i = 1, if as == "film" then 9 elseif as == "flight" then 6 else 4 do
		state.flames[i] = Candle.flame(kit, if i % 2 == 0 then 1 else -1)
	end
	state.great = Toon.flip(kit, { great(kit, 1), great(kit, 2) })
	Toon.rest()
	state.spot = kit:Point()
	state.sparks = kit:Spray(state.spot, {
		sprite = "spark",
		n = if as == "film" then 40 else 16,
		life = { 0.5, 1.1 },
		speed = { 6, 17 },
		size = { { 0, 0.8 }, { 1, 0 } },
		colour = { 0xFFFFFF, c.glow },
		from = "ball",
		drag = 3,
		glow = 0.8,
		behind = 1.6,
	})
	state.above = kit:Point()
	state.above.Size = if as == "film" then V(12, 1, 9) else V(1.6, 1.6, 1)
	state.paper = {}
	for i, colour in { c.accent, c.second, kit.mix(0xFF6F86, c.tip, 0.3) } do
		state.paper[i] = kit:Spray(state.above, {
			sprite = "paper",
			n = if as == "film" then 20 elseif as == "flight" then 12 else 6,
			life = if as == "film" then { 2.2, 3.2 } else { 0.8, 1.4 },
			speed = if as == "film" then { 0.5, 2 } else { 5, 12 },
			from = if as == "film" then nil else "ball",
			size = { { 0, 0.34 }, { 0.9, 0.34 }, { 1, 0 } },
			see = { { 0, 0 }, { 0.92, 0 }, { 1, 1 } },
			colour = colour,
			gravity = 5,
			drag = 1.1,
			turn = 260,
			glow = 0,
		})
	end
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as ~= "film" then
		return state
	end
	state.dark = dark(kit)
	Toon.rest()
	state.party = party(kit)
	Toon.rest()
	state.edge = edge(kit)
	Toon.rest()
	state.holder, state.shine, state.wipe = holder(kit), shine(kit), wipe(kit)
	Toon.rest()
	state.face = Toon.flip(kit, { Candle.face(kit, "calm"), Candle.face(kit, "joy") })
	for i, row in ROWS do
		state.kittens[i] = {
			row = row,
			eyes = Kittens.eyes(kit),
			body = Kittens.body(kit, row[4]),
			face = Toon.flip(
				kit,
				{ Kittens.face(kit, "wonder"), Kittens.face(kit, "blow"), Kittens.face(kit, "joy") }
			),
			breath = if i ~= 3 and i ~= 5 then breath(kit) else nil,
		}
		Toon.rest()
	end
	return state
end

function piece.step(state: any, dt: number)
	local kit = state.kit
	local hero, t = kit.hero, state.t or 0
	state.t = t + dt
	local as = play(state)
	local feet = Away.at(hero)
	local ground = CFrame.new(feet.Position) * feet.Rotation
	local head = hero:Head().Position
	local beat = 1 + floor(t * 6.5) % 2

	if as ~= "film" then
		-- The short one: small flames chase her from behind and jump into her, one great flame opens around her, paper flies back.
		local open = if as == "flight" then 0.55 else 0.8
		local middle = hero:Middle().Position
		local own = CFrame.new(middle) * feet.Rotation
		for i, flame in state.flames do
			local s = Ease.at(t, i * 0.03, open - 0.04 + i * 0.012)
			if s <= 0 or s >= 1 then
				flame:Hide()
			else
				local a = i * 2.1 + s * 6.5
				local far = 2.9 * (1 - s * s) + 0.2
				local at = own * V(cos(a) * far, sin(a) * far * 0.8, 1.4 + 3.4 * (1 - Ease.soft(s)))
				local size = 1.35 * math.min(1, s * 7) * (1 - 0.45 * s)
				flame:Put(Toon.upright(kit, at, own:VectorToWorldSpace(V(-cos(a) * 0.3, 1, 0.5))), size)
			end
		end
		local s = t - open
		if s > 0 and s < 0.8 then
			local size = 7.4 * Ease.pop(s, 1.1) * (1 - Ease.into(Ease.at(s, 0.42, 0.8)))
			local out = kit:Facing(middle).LookVector
			local foot = if hero.Floor
				then V(middle.X, hero.Floor + 0.08, middle.Z)
				else middle - V(0, 0.36 * size, 0)
			state.great:Show(beat, Toon.upright(kit, foot - out * 1.7), V(size * 0.92, size, size * 0.2))
		else
			state.great:Hide()
		end
		if s > 0 and not state.burst then
			state.burst = true
			state.sparks:Burst(if as == "flight" then 16 else 10)
			for _, paper in state.paper do
				paper:Burst(if as == "flight" then 12 else 6)
			end
		end
		kit:Put(state.spot, own)
		kit:Put(state.above, own * CFrame.new(0, 0.6, 0.4))
		state.small:Hide()
		state.puff:Hide()
		return
	end

	-- The rooms. The dark one closes around her where she stands; only then it is taken away from the world.
	local shut = Ease.out(Ease.at(t, DARK, DARK + 0.35))
	local over = t >= DAY + COVER
	local bright = t >= BORN and not over
	if t > DARK and t < BORN then
		state.dark:Put(ground, 6 - 5 * shut)
	else
		state.dark:Hide()
	end
	if bright then
		state.party:Put(ground)
		state.edge:Put(ground)
		state.holder:Put(ground)
	else
		state.party:Hide()
		state.edge:Hide()
		state.holder:Hide()
	end
	local eye = workspace and workspace.CurrentCamera
	state.soft:Step(eye, t, { DARK + 0.42, BORN, { DAY, DAY + COVER } })
	if eye and t > DAY and t < DAY + 2 * COVER then
		local s = (t - DAY) / (2 * COVER)
		state.wipe:Put(eye.CFrame * CFrame.new(0, -4.5 + 9 * s, -1.3) * CFrame.Angles(0, math.pi, 0))
	else
		state.wipe:Hide()
	end

	-- Her own flame goes out: a curl of smoke over her hair.
	if t < 1.15 then
		local s = t / 1.15
		local thin = 1.15 * (1 - Ease.into(s))
		state.puff:Put(
			Toon.upright(kit, head + V(0.1, 1.15 + 0.8 * s, 0)),
			V(thin, thin * Ease.out(math.min(1, s * 2.4)), 1)
		)
	else
		state.puff:Hide()
	end

	-- One small flame comes back, and it has a face.
	local small = Ease.pop(t - SPARK, 0.9)
	if small > 0 and t < BORN then
		local gone = Ease.at(t, HOLD, HOLD + 0.35)
		local size = (1.05 * small + 0.5 * Ease.soft(Ease.at(t, GATHER, HOLD))) * (1 - 0.75 * gone)
		local bob = 0.07 * sin(t * 5)
		local at = Toon.upright(
			kit,
			(hero:Head() * CFrame.new(0.12, 1.92 + bob, 0)).Position,
			V(0.1 * sin(t * 6), 1, 0)
		) * CFrame.new(0, 0, -0.5)
		state.small:Show(beat, at, size)
		if gone < 0.5 then
			local k = size * 1.05
			state.face:Show(
				if t < GATHER + 0.2 then 1 else 2,
				at * CFrame.new(0, -0.21 * k, 0.12 * k),
				V(k, k, k)
			)
		else
			state.face:Hide()
		end
		state.light += (1 - state.light) * (1 - math.exp(-dt * 9))
	else
		state.small:Hide()
		state.face:Hide()
	end
	-- Its light on the ground: it grows with every flame that comes, and holds its breath before the end.
	if t > SPARK and t < BORN then
		local wide = 1.3 * small
			+ 3.6 * Ease.soft(Ease.at(t, GATHER, HOLD))
			- 3.4 * Ease.soft(Ease.at(t, HOLD, HOLD + 0.35))
		wide *= 1 + 0.03 * sin(t * 17)
		state.shine:Put(ground * CFrame.new(0, 0.07, 0), V(wide, 1, wide))
	else
		state.shine:Hide()
	end
	for i, flame in state.flames do
		local s = Ease.at(t, GATHER + i * 0.07, GATHER + 0.55 + i * 0.075)
		if s <= 0 or s >= 1 then
			flame:Hide()
		else
			local a = i * 2.4 + 3.6 * s
			local far = 6.4 * (1 - Ease.soft(s)) + 0.2
			local at = ground
				* V(
					cos(a) * far,
					0.6 + i % 3 * 1.1 + (3.4 - i % 3 * 1.1) * s * s + 0.9 * sin(s * 3.14),
					sin(a) * far
				)
			flame:Put(
				Toon.upright(kit, at, V(-cos(a) * 0.4, 1, -sin(a) * 0.4)),
				1.25 * math.min(1, s * 5) * (1 - 0.6 * s)
			)
		end
	end

	-- What looks at her.
	local blown = Ease.soft(Ease.at(t, BLOW, BLOW + 0.16))
		* (1 - Ease.soft(Ease.at(t, BACK - 0.05, BACK + 0.1)))
	for i, one in state.kittens do
		local row = one.row
		local place = ground * around(row[1], row[2], row[3])
		local face = kit:Facing(place)
		local size = row[5]
		if not bright then
			one.body:Hide()
			one.face:Hide()
			if one.breath then
				one.breath:Hide()
			end
			-- One pair after the other, slowly; they blink when the light comes, and shut when it is gone.
			local since = t - EYES - row[6]
			local open = Ease.soft(clamp(since / 0.3, 0, 1))
				* (1 - Ease.soft(Ease.at(t, BORN - 0.3, BORN - 0.12)))
			local blink = Ease.bump((t + i * 0.37) % 1.7, 0, 0.18, 0.08)
			open *= 1 - 0.95 * blink
			if t > SPARK then
				open *= 1 + 0.25 * Ease.bump(t, SPARK, SPARK + 0.6, 0.15)
			end
			-- While she holds her breath they come nearer.
			local near = Ease.soft(Ease.at(t, GATHER, BORN - 0.3))
			if since > 0 and open > 0.03 then
				size *= row[8] * (1 + 0.35 * near)
				one.eyes:Put(
					face
						* CFrame.new(0, row[7] * (1 - 0.6 * near) + 0.12 * sin(t * 1.4 + i), -1.2 * near)
						* CFrame.Angles(0, 0, rad(5) * sin(i * 2.6)),
					V(size, size * open, 1)
				)
			else
				one.eyes:Hide()
			end
		else
			one.eyes:Hide()
			local s = t - BORN
			local wide, tall = Ease.squash(s - 0.02 * i, 0.5)
			local lean = CFrame.Angles(0, 0, rad(4) * sin(t * 2.3 + i * 1.7))
			local mood, near = 1, 0
			if t > BLOW - 0.35 and t < BLOW then
				-- They breathe in.
				local k = Ease.soft(Ease.at(t, BLOW - 0.35, BLOW))
				tall, wide = 1 + 0.09 * k, 1 + 0.05 * k
				mood = 2
			elseif t >= BLOW and t < BACK then
				mood, near = 2, 0.9 * blown
				wide, tall = 1 + 0.05 * blown, 1 - 0.06 * blown
			elseif t >= BACK then
				mood = 3
				local hop = Ease.hop(((t - BACK) * 2.6 + i * 0.3) % 1)
				near = 0
				lean *= CFrame.new(0, 0.45 * hop, 0)
			end
			do
				local own = face * lean * CFrame.new(0, 0, -near)
				local scale = V(size * wide, size * tall, 1)
				one.body:Put(own, scale)
				one.face:Show(mood, own * CFrame.new(0, 0, -0.35), scale)
			end
			if not one.breath then
				continue
			end
			if blown > 0.05 then
				-- Lines of air on their way to her.
				local go = ((t - BLOW) * 2.4 + i * 0.16) % 1
				local from, to = place + V(0, -1.4, 0), head + V(0, 0.6, 0)
				local at = from:Lerp(to, 0.2 + 0.5 * go) + V(0, 0.5, 0)
				local flat = kit:Facing(at)
				local way = flat:VectorToObjectSpace(to - from)
				local turn = math.atan2(way.Y, -way.X)
				local k = 1.9 * blown * math.min(1, (1 - go) * 4, go * 6)
				one.breath:Put(flat * CFrame.Angles(0, 0, -turn), V(k, k, 1))
			else
				one.breath:Hide()
			end
		end
	end

	-- The great flame, and how it leans when they blow, and that it does not go out.
	if bright then
		local s = t - BORN
		local size = 9.7 * Ease.pop(s, 0.8) * (1 - 0.5 * blown)
		if t > BACK then
			size *= 1 + 0.12 * Ease.pop(t - BACK, 0.8)
		end
		local out = (kit:Facing(ground.Position + V(0, 3, 0)).LookVector * V(1, 0, 1)).Unit
		local place = ground.Position + V(0, 0.12, 0) - out * 2.1
		local shiver = 0.04 * sin(t * 7) + 0.14 * blown * sin(t * 24) + 0.55 * blown
		local at = Toon.upright(kit, place, V(shiver, 1, 0))
		state.great:Show(
			beat,
			at,
			V(size * (1.2 + 0.03 * sin(t * 11)), size * (1 + 0.035 * sin(t * 8.3)), size * 0.2)
		)
	else
		state.great:Hide()
	end
	kit:Put(state.spot, CFrame.new(ground.Position + V(0, 3.4, 0)))
	kit:Put(state.above, ground * CFrame.new(0, 9.4, 1.5))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

piece.rows = {
	{
		0,
		function(s)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
			Away.camera(s, "surge.close", close)
			s:Duck(0.1, 7)
			s:Sound("deflate")
			s:Aura(0)
		end,
	},
	{
		DARK,
		function(s)
			s:Sound("whoosh")
		end,
	},
	{
		DARK + 0.42,
		function(s)
			Away.go(s)
		end,
	},
	{
		EYES,
		function(s)
			s.hero:Face("surprised")
			s:Sound("creak")
		end,
	},
	{
		EYES + 0.55,
		function(s)
			s:Sound("thunder")
		end,
	},
	{
		SPARK,
		function(s)
			Away.camera(s, "surge.spark", spark)
			s.hero:Face("happy")
			s:Sound("flick")
		end,
	},
	{
		GATHER,
		function(s)
			s.hero:Pose("gather")
			s.hero:Face("determined")
			s:Lift(1, 1)
			s:Sound("charge")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.surge")
		end,
	},
	{
		HOLD,
		function(s)
			s:Lift(0, 0.2)
			s:Slow(0.6, 0.4)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("power")
			s.hero:Face("joy")
			Away.camera(s, "surge.peak", peak)
			s:Flash(0xFFE9B8, 0.12, 0.45)
			s:Shake(0.7)
			s:Lift(0.9, 0.2)
			s:Sound("awake.surge")
			s.state.sparks:Burst(40)
			for _, paper in s.state.paper do
				paper:Burst(20)
			end
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, BLOW - NAME - 0.05, 1.1)
			s:Sound("cheer")
		end,
	},
	{
		BLOW - 0.35,
		function(s)
			s:Sound("breath")
		end,
	},
	{
		BLOW,
		function(s)
			Away.camera(s, "surge.wish", wish)
			s.hero:Pose("brace")
			s.hero:Face("surprised")
			s:Lift(0, 0.15)
			s:Sound("gust")
		end,
	},
	{
		BACK,
		function(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 1.6)
			s:Lift(0.8, 0.2)
			s:Sound("fire")
			s:Sound("giggle")
			s:Shake(0.25)
			s.state.sparks:Burst(24)
		end,
	},
	{
		DAY,
		function(s)
			s:Sound("whoosh")
			s:Lift(0.25, 0.8)
			s:Aura(0.8)
		end,
	},
	{
		DAY + COVER,
		function(s)
			Away.home(s)
		end,
	},
}

local function awake(at: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("charge")
				s:Aura(0)
			end,
		},
		{
			at,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.surge")
				s:Shake(0.25)
			end,
		},
		{
			at + 0.75,
			function(s)
				s:Lift(0.3, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

-- In the flight: 1.6 s, no room, no camera, nothing before her. For the others: the same, slower and cheaper.
piece.flight = { seconds = 1.6, rows = awake(0.55), budget = { particles = 60, parts = 16, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.8), budget = { particles = 30, parts = 12, lights = 0 } }

piece.hold = { 1.02, 1.19 } -- the great flame, before it goes down
piece.aura = Glory.of(piece)
return piece
