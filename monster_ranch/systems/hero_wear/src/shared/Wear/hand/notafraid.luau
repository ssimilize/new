--!native
--[[
	Not Afraid at All: the sword of Sir Thimble. It is a pin with a pearl, and the thimble over her fist is the finest guard a knight can have.
	If one looks closely it trembles a little, all the time. That is the wind. When she uses it, it stands quite still and shines.
	Won from Sir Thimble, the third champion of Plush Hills (systems/folk Cast: thimble), who carries the same one.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, abs, min, clamp, atan2 = math.rad, math.sin, math.abs, math.min, math.clamp, math.atan2

local LOW, TOP = -0.62, 2.05

return {
	id = "notafraid",
	slot = "hand",
	name = "Not Afraid at All",
	tier = 3,
	sound = "clank",
	channels = {},
	make = function(w)
		local far, mix, Cut, Move = w.far, w.Colour.mix, w.Cut, w.Move
		local steel, dusk, glint = 0xC9D6E8, 0x8395B8, 0xFFFFFF
		local pearl, rose, red = 0xFF7FA0, 0xD94A78, 0xE8493F
		local held
		held = Held.new(w, {
			lean = 6,
			bones = {
				{ at = V(0, 0.1, 0) }, -- 2: the pin in the thimble
				{ at = V(0, 0.62, 0), from = 1 }, -- 3: the ribbon
				{ at = V(0, TOP, 0), from = 2 }, -- 4: what flashes at its point
			},
			move = function(i, s)
				local own, t = s.own, s.time
				local brave = Held.swell(s, 0.9)
				if i == 1 then
					-- It trembles; more when something frightens her, not at all when it counts.
					local fear = if (s.event == "bump" or s.event == "fright") and s.since < 1.4
						then 3.2
						else 1
					local much = Move.spring(own, "fear", if brave > 0 then 0 else fear, 12, 0.7, s.dt)
					return CFrame.new(0, 0.14 * brave, 0)
						* Move.turn(1.1 * much * sin(t * 31), 0, 1.4 * much * sin(t * 37 + 1))
				elseif i == 2 then
					local x =
						Move.spring(own, "x", clamp(s.jolt.X * 0.12 - s.turn * 0.14, -50, 50), 8, 0.16, s.dt)
					local z =
						Move.spring(own, "z", clamp(s.air.Z * 1.6 + s.jolt.Z * 0.1, -30, 64), 8, 0.2, s.dt)
					return Move.turn(z + 5 * sin(t * 2.1), 0, x + 4 * sin(t * 1.7))
				end
				-- In the steel, until she draws it; then once out of the point and around.
				local k = if brave > 0.02 then 1 else 0
				return CFrame.new(0, 0, 0)
					* CFrame.Angles(0, 0, rad(200 * brave))
					* CFrame.new(0, -0.5 * (1 - k), 0)
			end,
		})
		local function own(name: string, more: any?): any
			local put =
				{ name = name, line = 0.03, thin = false, far = true, finish = "satin", tones = false } :: any
			for key, v in more or {} do
				put[key] = v
			end
			return put
		end

		-- ── The pin ──
		local pin = w.Loft.make({
			{ LOW, 0.05 },
			{ 0.3, 0.058 },
			{ 1.2, 0.052 },
			{ 1.72, 0.036 },
			{ TOP, 0.004 },
		}, { sides = if far then 5 else 8, crisp = 60, colour = steel, bottom = false, top = false })
		if not far then
			Cut.split(pin, function(x, _, z)
				return if z > 0 then -1 else 0.014 - abs(x + 0.018)
			end, glint)
			Cut.split(pin, function(x)
				return x - 0.022
			end, dusk)
		end
		held:Put(pin, own("pin"), 2)

		-- ── The pearl at its end ──
		local ball = Small.ball(w, 0.2, pearl, { sides = 14, rows = 8 })
		if not far then
			Cut.split(ball, function(x, y, z)
				return -0.075 - y * 0.8 + x * 0.35 + 0.1 * z
			end, rose)
			Cut.split(ball, function(x, y, z)
				return if z > 0
					then 0.045 - math.sqrt((x - 0.07) ^ 2 + (y - 0.09) ^ 2)
					else 0.045 - math.sqrt((x + 0.07) ^ 2 + (y - 0.09) ^ 2)
			end, glint)
		end
		held:Put(Small.move(w, ball, CFrame.new(0, LOW - 0.12, 0)), own("pearl"), 2)

		-- ── The thimble: it stands over her fist like a bell, open below ──
		local rows = {
			{ -0.26, 0.43 },
			{ -0.29, 0.475 },
			{ -0.24, 0.505 },
			{ -0.18, 0.475 },
			{ -0.15, 0.43 },
			{ 0.24, 0.375 },
			{ 0.42, 0.33 },
			{ 0.5, 0.24 },
			{ 0.52, 0.05 },
		}
		local bell = w.Loft.make(rows, {
			sides = if far then 8 else 20,
			crisp = 55,
			bottom = false,
			top = false,
			colour = steel,
		})
		if not far then
			-- Rows of dimples, dark above and light below; a band of flowers would have been too much, says he.
			local function dimple(x: number, y: number, z: number): (number, number)
				local row = (y / 0.108 + 0.5) // 1
				local a = (atan2(x, z) / rad(30) + row * 0.5) % 1 - 0.5
				return a * rad(30) * 0.38, y - row * 0.108
			end
			Cut.split(bell, function(x, y, z)
				if y < -0.08 or y > 0.4 then
					return -1
				end
				local u, v = dimple(x, y, z)
				return 0.034 - math.sqrt(u * u + v * v)
			end, dusk)
			Cut.split(bell, function(x, y, z)
				if y < -0.08 or y > 0.4 then
					return -1
				end
				local u, v = dimple(x, y, z)
				return min(0.034 - math.sqrt(u * u + v * v), -0.012 - v)
			end, glint)
			Cut.split(bell, function(x, y, z)
				local a = atan2(x, -z)
				return if y < -0.13 or y > 0.44 then -1 else 0.035 - abs(a + 0.75 + 0.1 * y) * 0.4
			end, mix(steel, glint, 0.7))
		end
		held:Put(bell, own("thimble", { line = 0.034 }))
		-- One looks into it from below: its inside.
		held:Put(
			w.Loft.make({ { 0.4, 0.05 }, { 0.36, 0.3 }, { -0.15, 0.4 }, { -0.26, 0.43 } }, {
				sides = if far then 8 else 20,
				crisp = 80,
				bottom = false,
				top = false,
				colour = mix(dusk, w.ink, 0.35),
			}),
			own("lining", { line = false, finish = "matt" })
		)

		-- ── His ribbon with the only medal: a button ──
		local tie = w.Loft.make({
			{ 0.5, 0.085 },
			{ 0.55, 0.12 },
			{ 0.62, 0.12 },
			{ 0.67, 0.08 },
		}, { sides = if far then 6 else 10, crisp = 80, bottom = false, top = false, colour = red })
		held:Put(tie, own("tie", { finish = "matt" }))
		for i = 1, 2 do
			local long = if i == 1 then 0.62 else 0.44
			local wide = 0.1
			local out = CFrame.new(0, 0.62, 0) * CFrame.Angles(0, rad(if i == 1 then 24 else -30), 0)
			local tail = w.Shape.new()
			local strip = w.Loft.make({
				{ -long, wide * 1.05, 0.016, 0.016, 0, 0.3 },
				{ -long * 0.98 + 0.02, wide * 1.05, 0.016, 0.016, 0, 0.3 },
				{ -long * 0.6, wide, 0.02, 0.02, 0, 0.26 },
				{ -long * 0.25, wide * 0.8, 0.02, 0.02, 0, 0.17 },
				{ 0.02, wide * 0.4, 0.02, 0.02, 0, 0.08 },
			}, { sides = 6, crisp = 60, colour = if i == 1 then red else mix(red, w.ink, 0.22) })
			tail:Add(strip, out)
			held:Put(tail, own("ribbon", { finish = "matt", line = 0.026 }), 3)
			if i == 1 then
				local button = Small.disc(w, {
					{ 0.03, 0.12 },
					{ -0.02, 0.125 },
					{ -0.045, 0.105 },
					{ -0.03, 0.085 },
					{ -0.032, 0 },
				}, 0x5CC8E8, if far then 7 else 14)
				if not far then
					Cut.split(button, function(x, y, z)
						return if z > 0
							then -1
							else 0.018 - math.sqrt((abs(x) - 0.032) ^ 2 + (abs(y) - 0.032) ^ 2)
					end, w.ink)
				end
				held:Put(
					Small.move(
						w,
						button,
						out * CFrame.new(0, -long * 0.62, 0.3) * CFrame.Angles(0, math.pi, 0)
					),
					own("medal", { line = 0.024 }),
					3
				)
			end
		end

		-- ── The star at its point, only when it counts ──
		if not far then
			local star = w.Shape.new()
			for i = 0, 1 do
				star:Add(
					w.Loft.make({
						{ -0.34, 0.003 },
						{ -0.06, 0.03, 0.012, 0.012 },
						{ 0, 0.05, 0.016, 0.016 },
						{ 0.06, 0.03, 0.012, 0.012 },
						{ 0.34, 0.003 },
					}, { sides = 4, crisp = 60, colour = glint }),
					CFrame.new(0, TOP, 0) * CFrame.Angles(0, 0, rad(90 * i))
				)
			end
			held:Put(star, own("flash", { finish = "glow", line = false, far = false }), 4)
		end
	end,
}
