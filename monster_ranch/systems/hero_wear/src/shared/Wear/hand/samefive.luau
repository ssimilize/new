--!native
--[[
	From the Top: a banjo with twelve strings, two of them broken and curled up, the drum as white as the moon in an old film. On its neck
	stand five notes and hop, one after the other, always in the same order; and the fourth is always a little late. When she plays they
	do it all at double speed, and the fourth is late all the same.
	For whoever beats Twelve-String: five bodies, the same tune. Page: design/hero/champions.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Film = require(Build.Film)
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp

local DRUM = V(0, -0.5, 0) -- the middle of the drum
local R = 0.4
local TOP = 1.02 -- as high goes its neck
-- When each note hops, in beats; the fourth should come at 3.
local WHEN = { 0, 1, 2, 3.42, 4 }
local BEATS = 8

return {
	id = "samefive",
	slot = "hand",
	name = "From the Top",
	tier = 3,
	sound = "pluck",
	channels = {},
	make = function(w)
		local far, Cut, Move = w.far, w.Cut, w.Move
		local white, silver, grey, black, dark = 0xFFFDF5, 0xD5D7E2, 0x8E8EA2, 0x33333F, 0x17171F
		local bones = {}
		for i = 1, 5 do
			bones[i] = { at = V(0.13, 0.12 + 0.18 * i, -0.02) }
		end
		local held = Held.new(w, {
			lean = 13,
			low = 18,
			high = 42,
			bones = bones,
			move = function(i, s)
				local fast = (s.event == "use" or s.event == "cheer" or s.event == "launch") and s.since < 3
				local beat = if fast then s.since * 5.6 else s.time * 2.1
				local t = beat % BEATS - WHEN[i]
				-- (Drawn film: they stand still between two pictures.)
				t = Film.held(s.own, "t" .. i, t, s)
				local up = if t > 0 and t < 1 then sin(t * math.pi) else 0
				local late = if i == 4 and t > -0.42 and t < 0 then 8 * sin(t * 40) else 0
				local swing = Move.spring(s.own, "s" .. i, clamp(s.jolt.X * 0.05, -14, 14), 11, 0.2, s.dt)
				return CFrame.new(0.2 * up, 0.05 * up, 0)
					* CFrame.Angles(0, 0, rad(-20 * up + late + Film.held(s.own, "h" .. i, swing, s)))
			end,
		})
		local function look(name: string, line: any?, finish: string?): any
			return {
				name = name,
				finish = finish or "satin",
				line = if line == nil then 0.032 else line,
				far = true,
				thin = false,
				tones = { tint = Film.tone },
			}
		end

		-- ── The drum: a silver hoop, skin on both sides, a moon face where the bridge would be ──
		local drum = w.Loft.make({
			{ -0.12, 0.02 },
			{ -0.125, R * 0.84 },
			{ -0.15, R * 0.9 },
			{ -0.13, R },
			{ 0.13, R },
			{ 0.15, R * 0.9 },
			{ 0.125, R * 0.84 },
			{ 0.12, 0.02 },
		}, { sides = if far then 9 else 18, crisp = 50, colour = silver })
		-- (The lathe stands; the drum lies on its side: its lower end looks to -Z afterwards.)
		Cut.split(drum, function(x, y, z)
			return if abs(y) < 0.11 then -1 else R * 0.84 - sqrt(x * x + z * z)
		end, white)
		if not far then
			Cut.split(drum, function(x, y, z)
				-- Twelve screws round the hoop.
				local r = sqrt(x * x + z * z)
				local k = (math.atan2(x, z) / rad(30)) % 1 - 0.5
				return if r < R * 0.95 then -1 else min(0.035 - abs(k) * rad(30) * R, 0.09 - abs(y))
			end, black)
			Cut.split(drum, function(x, y, z)
				if abs(y) < 0.11 then
					return -1
				end
				-- The face of the moon, by an old hand: two eyes with a slice out of them, a smile. (z is up there.)
				local side = if y < 0 then 1 else -1
				local u, v = x * side, -z
				local best = -1
				for e = -1, 1, 2 do
					local a, b = u - 0.13 * e, v - 0.03
					local eye = 0.052 - sqrt(a * a + (b * 0.62) ^ 2)
					local slice = if a > 0
							and b > 0
							and abs(math.atan2(a, b) - rad(45)) < rad(24)
						then -1
						else eye
					best = max(best, min(eye, slice))
				end
				local smile = if v > -0.09 then -1 else 0.013 - abs(sqrt(u * u + (v + 0.05) ^ 2) - 0.115)
				return max(best, smile)
			end, dark)
		end
		held:Put(Small.move(w, drum, CFrame.new(DRUM) * CFrame.Angles(rad(90), 0, 0)), look("drum"))

		-- ── The neck, black, with silver frets; the head with its pegs ──
		local neck = Small.plate(w, {
			{ -0.075, DRUM.Y + R - 0.03 },
			{ 0.075, DRUM.Y + R - 0.03 },
			{ 0.066, TOP },
			{ 0.13, TOP + 0.1 },
			{ 0.12, TOP + 0.34 },
			{ 0, TOP + 0.4 },
			{ -0.12, TOP + 0.34 },
			{ -0.13, TOP + 0.1 },
			{ -0.066, TOP },
		}, { thick = 0.13, rings = 2, middle = { 0, 0.5 }, colour = black })
		if not far then
			Cut.split(neck, function(_, y)
				local k = ((y - 0.16) / 0.18) % 1 - 0.5
				return if y < 0.12 or y > TOP + 0.02 then -1 else 0.014 - abs(k) * 0.18
			end, silver)
			Cut.split(neck, function(x, y)
				return 0.05 - sqrt(x * x + (y - TOP - 0.21) ^ 2)
			end, white)
		end
		held:Put(neck, look("neck"))
		if not far then
			for i = 0, 5 do
				local side = if i % 2 == 0 then 1 else -1
				held:Put(
					Small.move(
						w,
						Small.bead(w, 0.052, silver, { sides = 6, rows = 3 }),
						CFrame.new(0.17 * side, TOP + 0.12 + 0.09 * (i // 2), 0)
					),
					look("peg", 0.02)
				)
			end
			-- ── The strings: what is whole is one sheet of thin lines; two have sprung ──
			for side = -1, 1, 2 do
				for i = -1, 1 do
					held:Put(
						Clay.roll(w, {
							V(i * 0.045, DRUM.Y - 0.24, side * 0.165),
							V(i * 0.034, TOP + 0.08, side * 0.082),
						}, 0.009, { colour = if i == 0 then white else grey, sides = 3, uneven = 0 }),
						look("string", false)
					)
				end
			end
			for n, one in { { -0.05, 0.5, -1 }, { 0.03, 0.86, 1 } } do
				local path = {}
				for i = 0, 9 do
					local t = i / 9
					local a = t * 620 + n * 60
					path[i + 1] = V(
						one[1]
							+ one[3] * -0.02
							- 0.16 * t * (if n == 1 then 1 else -0.2)
							+ 0.07 * t * sin(rad(a)),
						one[2] + TOP * 0.1 + 0.3 * t + 0.07 * t * cos(rad(a)),
						-0.09 - 0.17 * t
					)
				end
				held:Put(
					Clay.roll(w, path, 0.014, { colour = silver, sides = 3, uneven = 0 }),
					look("curl", 0.014)
				)
			end
		end

		-- ── The five notes: each a little longer in the leg than the one before; the fourth has its flag on the wrong side ──
		for i = 1, 5 do
			local head = Small.bead(w, 0.075, dark, { sides = 8, rows = 4, flat = 0.78 })
			local at = bones[i].at
			held:Put(
				Small.move(w, head, CFrame.new(at + V(0.06, 0, 0)) * CFrame.Angles(0, 0, rad(24))),
				look("note", if far then false else 0.02),
				i + 1
			)
			if not far then
				local turned = if i == 4 then -1 else 1
				local stem = Small.plate(w, {
					{ -0.013, 0 },
					{ 0.013, 0 },
					{ 0.013, 0.15 },
					{ 0.09 * turned, 0.11 },
					{ 0.1 * turned, 0.06 },
					{ 0.12 * turned, 0.13 },
					{ 0.013, 0.24 },
					{ -0.013, 0.24 },
				}, { thick = 0.035, rings = 1, middle = { 0, 0.17 }, colour = dark })
				held:Put(Small.move(w, stem, CFrame.new(at + V(0.125, 0.02, 0))), look("flag", false), i + 1)
			end
		end
	end,
}
