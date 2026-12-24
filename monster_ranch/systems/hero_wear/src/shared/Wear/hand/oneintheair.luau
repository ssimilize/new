--!native
--[[
	One in the Air: three balls, and one hand. That works as long as one of them is in the air, and one of them always is. They are quicker
	when she runs; when she uses them all three go up at once, make a ring above her hand, and come down in the right order after all.
	Won from Pulpino, the third champion of Jelly Lagoon (systems/folk Cast: octavio), who has eight arms for it.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, clamp, sqrt, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.clamp, math.sqrt, math.atan2

local R = { 0.245, 0.215, 0.23 }
local SEAT = 0.34 -- so high over the middle of her fist a ball lies on it
local HIGH = { 1.5, 1.24, 1.38 }

-- Where a ball is, at share t of its round: a throw is a parabola, then it lies on her hand for a moment.
local function way(t: number, high: number): (number, number)
	if t > 0.84 then
		local k = (t - 0.84) / 0.16
		return 0.2 - 0.36 * k, -0.07 * sin(k * math.pi)
	end
	local k = t / 0.84
	return -0.16 + 0.36 * k + 0.34 * sin(k * math.pi) * (k - 0.35), high * 4 * k * (1 - k)
end

return {
	id = "oneintheair",
	slot = "hand",
	name = "One in the Air",
	tier = 3,
	sound = "pop",
	channels = {},
	make = function(w)
		local far, Cut, mix, Move = w.far, w.Cut, w.Colour.mix, w.Move
		local sea, sun, red, cream, plum = 0x39C6C0, 0xFFC233, 0xFF5D6E, 0xFFF6E0, 0xB66BE0
		local COLOURS = { sun, sea, red }
		local homes = {}
		for i = 1, 3 do
			homes[i] = { at = V(0, SEAT + 0.42 * i, 0) }
		end
		local held
		held = Held.new(w, {
			lean = 17,
			low = 20,
			high = 40,
			bones = homes,
			move = function(i, s)
				local own = s.own
				-- One clock for all three, a little quicker when she is.
				local pace = 0.62 + 0.2 * min((s.speed or 0) / 30, 1)
				if own.clock == nil then
					own.clock = s.time * 0.62
				end
				if i == 1 then
					own.clock += pace * min(s.dt, 0.1)
				end
				local t = (own.clock + (i - 1) / 3) % 1
				local x, y = way(t, HIGH[i])
				local z = 0
				-- All at once: a ring above her hand.
				local ring =
					Move.spring(own, "ring" .. i, if Held.swell(s, 1.5) > 0.12 then 1 else 0, 13, 0.5, s.dt)
				if ring > 0.01 then
					local a = s.since * 7 + i * math.pi * 2 / 3
					x, y = x + (0.52 * cos(a) - x) * ring, y + (1.5 + 0.42 * sin(a) - y) * ring
				end
				-- What is in the air stays behind a little when she goes off.
				local free = clamp(y * 1.4, 0, 1)
				local bx = Move.spring(own, "bx" .. i, clamp(s.jolt.X * 0.004, -0.16, 0.16), 8, 0.3, s.dt)
				local bz = Move.spring(own, "bz" .. i, clamp(s.air.Z * 0.012, -0.1, 0.24), 6, 0.4, s.dt)
				local goal = V(x + bx * free, SEAT + max(y, -0.05), z + bz * free)
				return CFrame.new(goal - homes[i].at)
					* Move.turn(own.clock * 360 * (1 + i % 2), i * 40, own.clock * 210)
			end,
		})
		for i, r in R do
			local ball = Small.ball(w, r, COLOURS[i], { sides = if i == 1 then 16 else 14, rows = 9 })
			-- The broad band stays from afar as well: by it one sees them turn.
			if i == 2 then
				-- Six segments, like a beach ball, with white caps.
				Cut.split(ball, function(x, y, z)
					local a = atan2(x, z) / rad(60)
					return if a % 2 < 1 then 0.05 else -0.05 + 0 * y
				end, cream)
				Cut.split(ball, function(_, y)
					return abs(y) - r * 0.86
				end, plum)
			elseif i == 1 then
				Cut.split(ball, function(_, y)
					return 0.3 * r - abs(y)
				end, cream)
				if not far then
					Cut.split(ball, function(x, y, z)
						-- Stars on the band.
						local a = atan2(x, z) / rad(60)
						local u, v = (a % 1 - 0.5) * rad(60) * r, y
						local b = atan2(u, v)
						local d = sqrt(u * u + v * v)
						return 0.036 + 0.016 * cos(b * 5) - d
					end, red)
				end
			else
				Cut.split(ball, function(x, y, z)
					-- One stripe that winds from pole to pole.
					local a = atan2(x, z) / (2 * math.pi)
					local k = (a + y / r * 0.72) % 1 - 0.5
					return (0.2 - abs(k)) * r * 1.4
				end, cream)
			end
			if not far then
				Cut.split(ball, function(x, y, z)
					return 0.032 - sqrt((x + r * 0.5) ^ 2 + (y - r * 0.55) ^ 2 + (z + r * 0.66) ^ 2)
				end, 0xFFFFFF)
				Cut.split(ball, function(x, y, z)
					return 0.032 - sqrt((x - r * 0.5) ^ 2 + (y + r * 0.55) ^ 2 + (z - r * 0.66) ^ 2)
				end, mix(COLOURS[i], 0xFFFFFF, 0.8))
			end
			held:Put(Small.move(w, ball, CFrame.new(homes[i].at)), {
				name = "ball",
				finish = "satin",
				line = 0.032,
				far = true,
				thin = false,
				tones = false,
			}, i + 1)
		end
	end,
}
