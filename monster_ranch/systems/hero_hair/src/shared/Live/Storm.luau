--!native
--[[
	Storm: hair that is lightning. Small bolts jump from tip to tip; the faster she goes, the more often. In the awakening they
	strike out of her hair into the air. Wants spots called "tip".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hop = require(script.Parent.Hop)
local Move = require(ReplicatedStorage.Packages.Wear.Move)

local Storm = { budget = { particles = 60 } }

-- A bolt from 0 to 1 along its Y, as half widths and steps aside; three of them.
local BOLTS = {
	{ { 0, 0 }, { 0.24, 0.13 }, { 0.36, -0.03 }, { 0.6, 0.12 }, { 0.72, -0.08 }, { 1, 0 } },
	{ { 0, 0 }, { 0.2, -0.1 }, { 0.44, 0.1 }, { 0.54, -0.04 }, { 0.82, 0.08 }, { 1, 0 } },
	{ { 0, 0 }, { 0.3, -0.14 }, { 0.42, 0.04 }, { 0.68, -0.12 }, { 0.8, 0.05 }, { 1, 0 } },
}

local function band(points: any, wide: number): { number }
	local path, count = {}, #points
	local function add(i: number, side: number)
		local p = points[i]
		local half = wide * (0.35 + 0.65 * math.sin(math.pi * math.clamp(p[1] * 0.8 + 0.1, 0, 1)))
		table.insert(path, p[2] + side * half)
		table.insert(path, p[1])
	end
	for i = 1, count do
		add(i, -1)
	end
	for i = count, 1, -1 do
		add(i, 1)
	end
	return path
end

-- Which tips are neighbours: far enough for a bolt, near enough to jump.
local function pairsOf(spots: { any }): { any }
	local list = {}
	for i, a in spots do
		for j = i + 1, #spots do
			local far = (a.at - spots[j].at).Magnitude
			if far > 0.45 and far < 1.5 then
				table.insert(list, { a, spots[j] })
			end
		end
	end
	return list
end

function Storm.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local c = kit.colours
	local tips = kit:Spots("tip")
	local rim, core = c.tip, kit.mix(c.hair, 0xFFFFFF, 0.82)
	local s: any =
		{ Toon = Toon, tips = tips, pairs = pairsOf(tips), live = {}, next = 0.3, turn = 0, flash = 0 }
	for slot = 1, if kit.own then 6 else 2 do
		local things = {}
		for i, points in BOLTS do
			things[i] = Toon.thing(kit, "storm.bolt" .. i, function(w)
				local card = Toon.card(w)
				card:Fill(band(points, 0.14), rim)
				card:Fill(band(points, 0.06), core)
				return card.shape
			end, { line = 0, tones = false })
		end
		s.live[slot] = { flip = Toon.flip(kit, things), ends = 0 }
	end
	s.sparks = Hop.new(kit, tips, 5, {
		sprite = "spark",
		life = { 0.18, 0.4 },
		speed = { 0.5, 2.5 },
		size = { { 0, 0.34 }, { 1, 0 } },
		see = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
		colour = { 0xFFFFFF, c.hair },
		turn = 120,
		glow = 1,
		n = 18,
	})
	if kit.own then
		s.lamp = kit:Point()
		s.light = kit:Light(s.lamp, { range = 10, strength = 0, colour = c.hair })
	end
	return s
end

local function strike(s: any, wild: number)
	s.turn += 1
	local n = s.turn
	for _, one in s.live do
		if one.ends > 0 or #s.pairs == 0 then
			continue
		end
		local pair = s.pairs[math.floor(n * 0.618034 % 1 * #s.pairs) + 1]
		one.a, one.b = pair[1], if n % 100 / 100 < wild then nil else pair[2]
		one.long = 1.3 + 1.1 * (n * 0.37 % 1)
		one.ends, one.shape, one.mirror = 0.16 + 0.05 * (n % 3), n % 3 + 1, if n % 2 == 0 then 1 else -1
		s.flash = 1
		return
	end
end

function Storm.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local fast = math.clamp(math.max(speed, math.abs(fall)) / 40, 0, 1)
	local on = kit.strength
	s.next -= dt * (1 + 1.6 * fast + 7 * lift) * (if on > 0.3 then 1 else 0)
	if s.next <= 0 then
		-- Two or three quick ones, then it is still for a moment.
		local n = s.turn
		s.next = if n % 4 == 3 then 0.5 + 0.3 * Move.wave(n * 2.3, 2) else 0.07
		strike(s, 0.75 * lift)
	end
	local head = kit.hero:Head().Position
	for _, one in s.live do
		if one.ends <= 0 then
			one.flip:Hide()
			continue
		end
		one.ends -= dt
		-- On the outside of the hair, where one sees it.
		local a = kit:Where(one.a)
		a += (a - head).Unit * 0.16
		local b = if one.b then kit:Where(one.b) else a + (a - head).Unit * one.long
		if one.b then
			b += (b - head).Unit * 0.16
		end
		local way = b - a
		local long = math.max(way.Magnitude, 0.05)
		-- It jumps to another form twice in its short life.
		local which = (one.shape + (if one.ends < 0.07 then 1 else 0)) % 3 + 1
		local wide = one.mirror * (0.55 + 0.45 * long)
		local place = s.Toon.upright(kit, a, way / long)
		one.flip:Show(
			which,
			place * CFrame.Angles(0, if wide < 0 then math.pi else 0, 0),
			Vector3.new(math.abs(wide), long, 1)
		)
		if one.ends <= 0 then
			s.sparks:Throw(2, b)
		end
	end
	s.sparks:Step(dt, on * (0.6 + fast + 2 * lift))
	s.flash = math.max(s.flash - dt / 0.12, 0)
	if s.light then
		kit:Put(s.lamp, kit.hero:Head() * CFrame.new(0, 1.2, 0))
		s.light.Brightness = on * (0.35 + 2 * s.flash)
	end
end

return Storm
