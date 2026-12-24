--!native
--[[
	Someone Else's Door: two doors and a very small one come along. Now and then one of them opens and a duck looks out, sees
	her, says sorry and shuts it. Then it tries the next one. The small door is for it too, somehow.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Halls = require(Build.Halls)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, abs, min, max, floor = math.sin, math.exp, math.abs, math.min, math.max, math.floor
local at, into, pop = Ease.at, Ease.into, Ease.pop

local ROUND = 9
local SIZES = { 0.62, 0.62, 0.34 }
-- When which door opens, and what the duck thinks.
local OPENS = { { 1.6, "oh" }, { 4.2, "blink" }, { 6.6, "happy" } }
local LONG = 1.7

return {
	id = "yellowrooms",
	slot = "aura",
	name = "Someone Else's Door",
	line = "Three doors follow you. A duck opens them, one after the other. Sorry, wrong door.",
	set = "yellowrooms",
	tier = 3,
	channels = { "main" },
	budget = { particles = 10, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, doors = {}, shades = {}, ducks = {}, clock = 0 }
		for i = 1, 3 do
			state.doors[i] = Toon.flip(kit, {
				Halls.door(kit, ({ 1, 2, 4 })[i], "shut"),
				Halls.door(kit, ({ 1, 2, 4 })[i], "ajar"),
				Halls.door(kit, ({ 1, 2, 4 })[i], "dark"),
			})
			Toon.rest()
			state.shades[i] = Toon.shade(kit)
		end
		for i, row in OPENS do
			state.ducks[i] = Halls.peep(kit, "duck", row[2])
		end
		state.pack = Pack.new(kit, {
			{ at = V(-2.7, 0, 0.5), air = V(-2.0, -1.4, 2.4) },
			{ at = V(2.7, 0, 0.7), air = V(2.0, -1.2, 2.8) },
			{ at = V(4.1, 0, -0.5), air = V(0, -2.4, 3.2) },
		}, "hop")
		state.spot = kit:Point()
		state.feather = kit:Spray(state.spot, {
			sprite = "feather",
			n = 4,
			life = { 0.8, 1.2 },
			speed = { 1.4, 2.6 },
			size = { { 0, 0 }, { 0.2, 0.3 }, { 0.8, 0.26 }, { 1, 0 } },
			colour = { 0xFFE46A, 0xFFF6C0 },
			from = "up",
			gravity = 3,
			drag = 1.4,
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
				state.doors[i]:Hide()
				state.shades[i]:Hide()
				state.ducks[i]:Hide()
			end
			return
		end
		local t = kit.time
		for i, own in pack.ones do
			local s = SIZES[i] * size
			local place, roll = own.place, 0
			local ground = pack.floor or place.Y
			local fast = own.fast.Magnitude
			if pack.air then
				place += V(0, 0.2 * sin(t * 3 + i * 2), 0)
				roll = 0.2 * sin(t * 2.4 + i)
			else
				place = V(place.X, max(place.Y, ground) + 0.03, place.Z)
				roll = 0.08 * sin(t * 12 + i) * min(fast / 6, 1)
			end
			local which, w, h = 1, own.wide or 1, own.tall or 1
			local e = if pack.quiet and not pack.air then p - OPENS[i][1] else -1
			local duck = 0
			if e > -0.5 and e < 0 then
				-- Somebody tries the handle.
				roll += 0.035 * sin(e * 70)
			elseif e >= 0 and e < LONG then
				which = if e < 0.09 or e > LONG - 0.09 then 2 else 3
				duck = min(pop(e - 0.08, 0.35), 1.1) * (1 - into(at(e, LONG - 0.22, LONG - 0.08)))
				if e < 0.08 then
					duck = 0
				end
			elseif e >= LONG and e < LONG + 0.6 then
				-- That was loud.
				local q = e - LONG
				w = 1 + 0.12 * exp(-q * 8) * sin(q * 40)
				h = 1 - 0.1 * exp(-q * 8) * sin(q * 40)
			end
			local upright = Toon.upright(kit, place) * CFrame.Angles(0, 0, roll)
			state.doors[i]:Show(which, upright, V(s * w, s * h, 0.3))
			if duck > 0.04 then
				local nod = 0.12 * sin(e * 6)
				state.ducks[i]:Put(
					upright
						* CFrame.new(-0.15 * s, (1.75 + 0.12 * abs(sin(e * 5))) * s, -0.16)
						* CFrame.Angles(0, 0, nod),
					V(s, s, 0.3) * duck
				)
			else
				state.ducks[i]:Hide()
			end
			if pack.floor and not pack.air then
				state.shades[i]:Put(
					CFrame.new(place.X, ground + 0.03, place.Z),
					V(1.7 * SIZES[i], 1, 0.5 * SIZES[i]) * size
				)
			else
				state.shades[i]:Hide()
			end
			if i == 1 + floor(p / 3) % 3 then
				kit:Put(state.spot, upright * CFrame.new(0, 2 * s, -0.3))
			end
		end
		-- A door that shuts loses a feather.
		local shut = 0
		for i, row in OPENS do
			if pack.quiet and p > row[1] + LONG - 0.06 and p < row[1] + LONG + 0.3 then
				shut = i
			end
		end
		if shut ~= state.shut then
			state.shut = shut
			if shut > 0 then
				state.feather:Burst(3)
			end
		end
	end,
}
