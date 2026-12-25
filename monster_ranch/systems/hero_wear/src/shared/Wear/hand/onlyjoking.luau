--!native
--[[
	Only Joking: the mallet with which one rings the bell at the fair, only that it is a balloon, foil, taut, welded all round. Whoever sees
	it takes a step back; then it goes round in her hand with a jerk, and at the other end of the stick there is a flower. She was only
	joking. The first shape is never the one that stays.
	For whoever beats Puck, whose first one is a fib. Page: design/hero/champions.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Build = script.Parent.Parent.Parent.Build
local Foil = require(Build.Foil)
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, sqrt, clamp =
	math.rad, math.sin, math.cos, math.abs, math.max, math.sqrt, math.clamp

local TURN = 9 -- seconds: so long the mallet, then the flower for a while
local FLOWER = 5.6

return {
	id = "onlyjoking",
	slot = "hand",
	name = "Only Joking",
	tier = 3,
	sound = "pop",
	channels = {},
	make = function(w)
		local far, Cut, Move = w.far, w.Cut, w.Move
		local red, sun, pink, green, silver, dark = 0xF2385A, 0xFFC93F, 0xFF7DB4, 0x57C785, 0xE7EBF7, 0x3A1E52
		local held = Held.new(w, {
			lean = 15,
			low = 22,
			high = 42,
			bones = {
				{ at = V(0, 0, 0) },
				{ at = V(0, 0.78, 0), from = 2 },
				{ at = V(0, -0.72, 0), from = 2 },
			},
			move = function(i, s)
				local own = s.own
				if i == 1 then
					-- Half a turn, too quick to follow, and a little too far.
					local t = s.time % TURN
					local joke = t > FLOWER
					if (s.event == "use" or s.event == "launch" or s.event == "gift") and s.since < 3 then
						joke = s.since > 0.35
					end
					local turn = Move.spring(own, "turn", if joke then 180 else 0, 17, 0.36, s.dt)
					return CFrame.Angles(0, 0, rad(turn))
				end
				-- What is full of air lags behind, and quivers after every blow.
				local x =
					Move.spring(own, "x" .. i, clamp(s.jolt.X * 0.06 - s.turn * 0.04, -13, 13), 12, 0.1, s.dt)
				local z =
					Move.spring(own, "z" .. i, clamp(s.jolt.Z * 0.06 + s.air.Z * 0.5, -13, 18), 12, 0.1, s.dt)
				return CFrame.Angles(rad(z), 0, rad(x + 1.4 * sin(s.time * 2.3 + i)))
			end,
		})
		local look =
			{ finish = "satin", line = 0.034, far = true, thin = false, tones = { tint = Foil.tone } }
		local function with(name: string, line: number?): any
			local o = table.clone(look) :: any
			o.name, o.line = name, line or look.line
			return o
		end

		-- ── The stick: striped, a balloon as well, with a twist above and below her hand ──
		local stick = w.Loft.make({
			{ -0.64, 0.05 },
			{ -0.52, 0.085 },
			{ -0.24, 0.075 },
			{ -0.18, 0.045 },
			{ -0.12, 0.066 },
			{ 0.12, 0.066 },
			{ 0.18, 0.045 },
			{ 0.24, 0.078 },
			{ 0.52, 0.088 },
			{ 0.68, 0.05 },
		}, { sides = if far then 4 else 8, crisp = 70, colour = silver })
		if not far then
			Cut.split(stick, function(x, y, z)
				local k = (math.atan2(x, z) / (2 * math.pi) + y * 2.6) % 1 - 0.5
				return 0.1 - abs(k) * 0.4
			end, red)
		end
		held:Put(stick, with("stick", 0.028), 2)

		-- ── The mallet: a barrel on its side, its two ends flat and yellow, a face that winks ──
		local R = 0.33
		local barrel = w.Loft.make({
			{ -0.5, 0.05 },
			{ -0.49, R * 0.72 },
			{ -0.44, R * 0.96 },
			{ -0.3, R * 0.88 },
			{ 0, R * 1.02 },
			{ 0.3, R * 0.88 },
			{ 0.44, R * 0.96 },
			{ 0.49, R * 0.72 },
			{ 0.5, 0.05 },
		}, { sides = if far then 7 else 16, crisp = 60, colour = red })
		if not far then
			Foil.mirror(w, barrel, red, {
				weld = function(_, y)
					return abs(abs(y) - 0.3)
				end,
				turn = 90,
				step = 0.13,
				calm = 0.35,
			})
		end
		Cut.split(barrel, function(_, y)
			return abs(y) - 0.445
		end, sun)
		local lie = CFrame.new(0, 0.96, 0) * CFrame.Angles(0, 0, rad(90))
		held:Put(Small.move(w, barrel, lie), with("mallet"), 3)
		if not far then
			-- (Its face looks to both sides: from behind one wants to see it too.)
			for side = -1, 1, 2 do
				local face = Small.plate(
					w,
					Small.smooth({
						{ 0, 0.21 },
						{ 0.24, 0.16 },
						{ 0.27, -0.06 },
						{ 0, -0.2 },
						{ -0.27, -0.06 },
						{ -0.24, 0.16 },
					}, 2),
					{
						front = function(q)
							return -0.04 * sqrt(max(1 - q * q, 0))
						end,
						back = false,
						rings = 2,
						middle = { 0, 0 },
						colour = 0xFFF6E6,
					}
				)
				Cut.split(face, function(x, y)
					local eye = 0.045 - sqrt((x + 0.1) ^ 2 + ((y - 0.04) * 0.75) ^ 2)
					local d = sqrt((x - 0.1) ^ 2 + (y - 0.015) ^ 2)
					local wink = if y < 0.02 then -1 else 0.014 - abs(d - 0.05)
					local mouth = if y > -0.05
						then -1
						else 0.014 - abs(sqrt((x - 0.02) ^ 2 + (y + 0.05) ^ 2) - 0.06)
					return max(eye, wink, mouth)
				end, dark)
				held:Put(
					Small.move(
						w,
						face,
						CFrame.new(0, 0.96, side * R * 0.95)
							* CFrame.Angles(0, if side > 0 then math.pi else 0, 0)
					),
					with("face", 0.02),
					3
				)
			end
		end

		-- ── The flower at the other end: seven petals and a round heart, two leaves ──
		local flower = Foil.pillow(
			w,
			function(a)
				return 0.36 + 0.085 * abs(sin(a * 3.5)) ^ 0.7 - 0.04
			end,
			0.13,
			{
				many = 21,
				few = 10,
				rings = if far then nil else { 0.45, 0.8, 1 },
				colour = pink,
				weld = 0.035,
				edge = silver,
			}
		)
		local down = CFrame.new(0, -0.98, 0) * CFrame.Angles(0, 0, math.pi)
		held:Put(Small.move(w, flower, down), with("flower"), 4)
		held:Put(
			Small.move(w, Small.ball(w, 0.155, sun, { sides = 10, rows = 6, front = 1.25 }), down),
			with("heart", 0.026),
			4
		)
		if not far then
			for side = -1, 1, 2 do
				local leaf = Foil.pillow(w, function(a)
					return 0.1 + 0.08 * abs(cos(a)) ^ 1.6
				end, 0.05, { many = 8, rings = { 0.6, 1 }, colour = green, weld = 0.02, edge = silver })
				held:Put(
					Small.move(
						w,
						leaf,
						CFrame.new(0.17 * side, -0.46, 0) * CFrame.Angles(0, 0, rad(-32 * side))
					),
					with("leaf", 0.022),
					2
				)
			end
		end
	end,
}
