--!native
--[[
	Old Friends: three pigeons. They have sat on her for two thousand years and see no reason to stop because she walks now. One
	is on her head, and when she turns it has to walk; one comes down for a crumb and goes up again; one sleeps.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Marble = require(Build.Marble)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, abs, min, max, floor, pi = math.sin, math.abs, math.min, math.max, math.floor, math.pi
local at, soft = Ease.at, Ease.soft

local ROUND = 10
local HEAD = V(-0.6, 5.55, -0.55)
-- When the first one leaves its place on her head, sits before her, and is up there again.
local DOWN, SITS, CRUMB, UP, THERE = 2.0, 2.8, 3.6, 5.0, 5.8

return {
	id = "laurel",
	slot = "aura",
	name = "Old Friends",
	line = "Three pigeons have sat on you for two thousand years. They see no reason to stop now.",
	set = "laurel",
	tier = 3,
	channels = { "main" },
	budget = { particles = 10, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, birds = {}, shades = {}, clock = 0 }
		for i = 1, 3 do
			state.birds[i] = Toon.flip(kit, {
				Marble.pigeon(kit, "sit"),
				Marble.pigeon(kit, "oh"),
				Marble.pigeon(kit, "sleep"),
				Marble.pigeon(kit, "fly"),
				Marble.pigeon(kit, "fly2"),
			})
			Toon.rest()
			state.shades[i] = Toon.shade(kit)
		end
		state.pack = Pack.new(kit, {
			{ at = V(-2.5, 0, 0.5), air = V(-1.6, -1.0, 2.4) },
			{ at = V(2.4, 0, 0.6), air = V(1.8, -0.7, 2.6) },
			{ at = V(3.7, 0, -0.4), air = V(0.2, -2.0, 3.2) },
		}, "hop")
		state.spot = kit:Point()
		state.feather = kit:Spray(state.spot, {
			sprite = "feather",
			n = 5,
			life = { 0.8, 1.3 },
			speed = { 1.0, 2.2 },
			size = { { 0, 0 }, { 0.2, 0.26 }, { 0.8, 0.22 }, { 1, 0 } },
			colour = { 0x9AA6C4, 0xE8ECF8 },
			from = "up",
			gravity = 2.4,
			drag = 1.6,
			spin = { -120, 120 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		state.clock = if pack.quiet then state.clock + dt else 0
		local p = state.clock % ROUND
		local size = pack.shown * (0.8 + 0.2 * pack.much)
		if size < 0.05 then
			for i = 1, 3 do
				state.birds[i]:Hide()
				state.shades[i]:Hide()
			end
			return
		end
		local t = kit.time
		local quiet = pack.quiet and not pack.air
		for i, own in pack.ones do
			local place, roll, up = own.place, 0, 0
			local ground = pack.floor or place.Y
			local fast = own.fast.Magnitude
			local which = 1
			local flap = 4 + floor(t * 11 + i) % 2
			local w, h = own.wide or 1, own.tall or 1
			if pack.air then
				which = flap
				place += V(0, 0.2 * sin(t * 4 + i * 2), 0)
				roll = 0.14 * sin(t * 3 + i * 1.7)
			else
				place = V(place.X, max(place.Y, ground) + 0.03, place.Z)
				if fast > 5 then
					-- Running is beneath a pigeon.
					which = flap
					up = 0.5 + 0.1 * sin(t * 9 + i)
				elseif quiet then
					if i == 1 then
						local head = kit.hero:Feet() * HEAD
						local e, high = 1, 1
						if p < 0.9 then
							e = soft(at(p, 0.1, 0.9))
							which = flap
						elseif p < DOWN then
							which = if p % 1.1 < 0.2 then 2 else 1
						elseif p < SITS then
							e, which = 1 - soft(at(p, DOWN, SITS)), flap
						elseif p < UP then
							e = 0
							which = if p > CRUMB and p < CRUMB + 0.9 then 2 else 1
							-- Something lies there.
							h = if p > CRUMB and p < CRUMB + 0.9
								then 1 - 0.3 * abs(sin((p - CRUMB) * 7))
								else 1
						elseif p < THERE then
							e, which = soft(at(p, UP, THERE)), flap
						else
							which = if p % 1.7 < 0.2 then 2 else 1
							roll = 0.05 * sin(t * 2)
						end
						high = 0.9 * sin(e * pi)
						place = place:Lerp(head, e) + V(0, high, 0)
						up = if e > 0 and e < 1 then -0.1 else 0
					elseif i == 2 then
						-- To and fro, as they do, one nod for every step.
						local e = (p % 5) / 5
						local go = 0.9 * sin(e * 2 * pi)
						place += (Toon.upright(kit, place).RightVector * go)
						up = 0.07 * abs(sin(p * 9))
						h = 1 + 0.05 * sin(p * 18)
						which = if p > 7 and p < 7.4 then 2 else 1
					else
						which = if p > THERE and p < THERE + 0.5 then 2 else 3
						h = 1 + 0.05 * sin(t * 2.4)
					end
				end
			end
			local s = size * 0.95
			local upright = Toon.upright(kit, place + V(0, up, 0)) * CFrame.Angles(0, 0, roll)
			state.birds[i]:Show(which, upright, V(s * w, s * h, 0.3))
			if pack.floor and not pack.air then
				local high = max(place.Y + up - ground, 0)
				local small = max(1 - high * 0.25, 0)
				if small > 0.05 then
					state.shades[i]:Put(
						CFrame.new(place.X, ground + 0.03, place.Z),
						V(0.62, 1, 0.36) * size * small
					)
				else
					state.shades[i]:Hide()
				end
			else
				state.shades[i]:Hide()
			end
			if i == 1 then
				kit:Put(state.spot, upright * CFrame.new(0, 0.7, -0.2))
			end
		end
		local leaves = if quiet and ((p > DOWN and p < DOWN + 0.3) or (p > UP and p < UP + 0.3)) then 1 else 0
		if leaves ~= state.leaves then
			state.leaves = leaves
			if leaves > 0 then
				state.feather:Burst(min(3, 4))
			end
		end
	end,
}
