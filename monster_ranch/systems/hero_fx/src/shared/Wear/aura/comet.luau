--!native
--[[
	Sidekicks: a frog, a chick and a mouse in masks and capes. They walk as she walks and fly when she flies, and when she stands
	they practise the landing: up, down, one knee, one fist. The mouse has not got that yet.
]]
local Build = script.Parent.Parent.Parent.Build
local Comics = require(Build.Comics)
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, abs, min, max, floor, pi = math.sin, math.abs, math.min, math.max, math.floor, math.pi
local at = Ease.at

local ROUND = 9
local SIZE = 0.92
local WHO = { "frog", "chick", "mouse" }
-- When each one jumps, how high, and for how long it stays as it came down.
local JUMPS = { { 1.6, 2.4, 1.5 }, { 2.1, 2.7, 1.5 }, { 2.7, 3.4, 2.2 } }
local FLIGHT = 0.62

return {
	id = "comet",
	slot = "aura",
	name = "Sidekicks",
	line = "Three small ones in masks follow you and practise the landing. One of them needs more practice.",
	set = "comet",
	tier = 3,
	channels = { "main" },
	budget = { particles = 12, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, mates = {}, shades = {}, clock = 0 }
		for i, who in WHO do
			state.mates[i] = Toon.flip(kit, {
				Comics.mate(kit, who, "smile", 1),
				Comics.mate(kit, who, "smile", 2),
				Comics.mate(kit, who, "happy", 1),
				if i == 3
					then Comics.mate(kit, who, "sulk", "flat")
					else Comics.mate(kit, who, "smile", "land"),
			})
			Toon.rest()
			state.shades[i] = Toon.shade(kit)
		end
		state.pack = Pack.new(kit, {
			{ at = V(-2.6, 0, 0.3), air = V(-2.4, -0.6, 1.6) },
			{ at = V(2.5, 0, 0.5), air = V(2.4, -0.3, 1.9) },
			{ at = V(4.2, 0, -0.5), air = V(0.4, -2.2, 3.0) },
		}, "hop")
		state.spot = kit:Point()
		state.puff = kit:Spray(state.spot, {
			sprite = "puff",
			n = 6,
			life = { 0.25, 0.5 },
			speed = { 1.6, 3.4 },
			size = { { 0, 0.1 }, { 0.4, 0.44 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFF0C8 },
			from = "ring",
			drag = 2.5,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		state.clock = if pack.quiet then state.clock + dt else 0
		local p = state.clock % ROUND
		local size = pack.shown * (0.8 + 0.2 * pack.much) * SIZE
		if size < 0.05 then
			for i = 1, 3 do
				state.mates[i]:Hide()
				state.shades[i]:Hide()
			end
			return
		end
		local t = kit.time
		local fell = 0
		for i, own in pack.ones do
			local place, roll, up = own.place, 0, 0
			local ground = pack.floor or place.Y
			local fast = own.fast.Magnitude
			local which = 1
			local w, h = own.wide or 1, own.tall or 1
			if pack.air then
				-- One fist first, and the cape behind.
				which = 1 + floor(t * 9 + i) % 2
				place += V(0, 0.18 * sin(t * 4 + i * 2), 0)
				roll = 0.16 * sin(t * 3 + i * 1.7)
			else
				place = V(place.X, max(place.Y, ground) + 0.03, place.Z)
				which = if fast > 1 then 1 + floor(t * 9 + i) % 2 else 1 + floor(t * 2.2 + i * 0.4) % 2
				local jump = JUMPS[i]
				local e = p - jump[1]
				if pack.quiet and e > -0.2 then
					if e < 0 then
						-- Knees first.
						h, w =
							1 - 0.24 * sin((e + 0.2) / 0.2 * pi * 0.5),
							1 + 0.16 * sin((e + 0.2) / 0.2 * pi * 0.5)
					elseif e < FLIGHT then
						local q = e / FLIGHT
						which = 3
						up = jump[2] * 4 * q * (1 - q)
						-- The mouse adds a turn that nobody asked for.
						roll = if i == 3 then 2 * pi * q * 0.86 else 0
					elseif e < FLIGHT + jump[3] then
						which = 4
						w, h = Ease.squash(e - FLIGHT, 0.3)
						fell = i
						if i == 3 and e > FLIGHT + jump[3] - 0.5 then
							roll = 0.05 * sin(e * 50)
						end
					elseif e < FLIGHT + jump[3] + 0.8 and i < 3 then
						which = 3
						up = 0.3 * abs(sin((e - FLIGHT - jump[3]) * 8))
					end
				end
			end
			local s = size
			-- It turns round its middle.
			local upright = Toon.upright(kit, place + V(0, up, 0))
				* CFrame.new(0, 0.8 * s, 0)
				* CFrame.Angles(0, 0, roll)
				* CFrame.new(0, -0.8 * s, 0)
			state.mates[i]:Show(which, upright, V(s * w, s * h, 0.3))
			if pack.floor and not pack.air then
				state.shades[i]:Put(
					CFrame.new(place.X, ground + 0.03, place.Z),
					V(1.0, 1, 0.5) * size * (1 - min(up * 0.16, 0.6))
				)
			else
				state.shades[i]:Hide()
			end
			if fell == i and state.fell ~= i then
				kit:Put(state.spot, CFrame.new(place.X, ground + 0.1, place.Z))
				state.want = 3
			end
		end
		state.fell = if fell > 0 then fell elseif at(p, 0, 1) < 1 then 0 else state.fell
		if state.want then
			state.want -= 1
			if state.want == 0 then
				state.want = nil
				state.puff:Burst(5)
			end
		end
	end,
}
