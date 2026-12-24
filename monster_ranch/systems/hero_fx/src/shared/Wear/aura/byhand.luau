--!native
--[[
	Work in Progress: three lumps hop along with her. Somebody one does not see takes one of them and squeezes it, from both sides,
	twice. Then it is a snail, an elephant or a duck; it looks round, bows very politely, and is a lump again. Next time it will be
	something else. When she walks they roll after her, in the air they tumble.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Thumb = require(Build.Thumb)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, abs, max, floor = math.sin, math.abs, math.max, math.floor

local ROUND, SQUEEZE, MADE, BOW, UP, LUMP = 5.0, 0.9, 1.75, 2.75, 3.5, 4.1
local SIZE = 1.1

return {
	id = "byhand",
	slot = "aura",
	name = "Work in Progress",
	line = "Three lumps are kneaded into animals by nobody. Each one bows, and is a lump again.",
	set = "byhand",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 0, parts = 36, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, clock = 0, ones = {} }
		for i = 1, 3 do
			local all: any = { ball = Thumb.ball(kit, i), worm = Thumb.worm(kit, i) }
			for a = 1, 3 do
				all[a .. "stand"] = Thumb.animal(kit, a, "stand", i)
				all[a .. "bow"] = Thumb.animal(kit, a, "bow", i)
			end
			state.ones[i] = { now = Toon.flip(kit, all), shade = Toon.shade(kit), press = Thumb.squeeze(kit) }
			Toon.rest()
		end
		state.pack = Pack.new(kit, {
			{ at = V(3.2, 0, -1.0), air = V(1.9, -1.6, 2.2) },
			{ at = V(-3.1, 0, -1.2), air = V(-2.0, -1.4, 2.6) },
			{ at = V(-6.1, 0, 0.4), air = V(0.1, -2.2, 3.2) },
		}, "hop")
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		state.clock += dt
		local shown = pack.shown * (0.8 + 0.2 * pack.much)
		for i, own in state.ones do
			local one = pack.ones[i]
			if shown < 0.05 then
				own.now:Hide()
				own.shade:Hide()
				own.press:Hide()
				continue
			end
			local clock = state.clock + i * 1.67
			local round = floor(clock / ROUND)
			local p = Thumb.twos(clock - round * ROUND)
			local animal = (round + i) % 3 + 1
			local what, w, h, lift, roll = "ball", 1, 1, 0, 0
			local pressed = 0
			if not pack.quiet then
				-- On the way it is only a lump: it rolls.
				roll = -Thumb.twos(clock) * (if pack.air then 5 else 7) * (if i == 2 then -1 else 1)
				w, h = one.wide, one.tall
				lift = one.lift
			elseif p < SQUEEZE then
				local s = p / SQUEEZE * 2 % 1
				lift = 0.7 * Ease.hop(s)
				h = if s < 0.15 then 0.72 else 1.08
				w = 2 - h
			elseif p < MADE then
				-- Two times: squeezed, let go.
				local n = floor((p - SQUEEZE) * 8)
				local hard = n % 3 < 2
				what = if hard then "worm" else "ball"
				w, h = if hard then 0.92 else 1.12, if hard then 1.06 else 0.86
				pressed = if hard then 1 - 0.1 * (n % 3) else 0
			elseif p < LUMP then
				local e = p - MADE
				what = animal .. (if p > BOW and p < UP then "bow" else "stand")
				h = if e < 0.12 then 0.7 elseif e < 0.25 then 1.18 else 1
				w = if e < 0.12 then 1.25 elseif e < 0.25 then 0.9 else 1
				if p > MADE + 0.4 and p < BOW - 0.2 then
					-- It is proud of itself.
					lift = 0.3 * abs(sin((p - MADE) * 7))
				end
			else
				local e = p - LUMP
				h = if e < 0.12 then 0.55 elseif e < 0.25 then 1.2 else 1
				w = if e < 0.12 then 1.35 elseif e < 0.25 then 0.88 else 1
			end
			local s = SIZE * shown
			local ground = V(
				one.place.X,
				if pack.air then one.place.Y else max(one.place.Y, pack.floor or -1e5) + 0.03,
				one.place.Z
			)
			local card = Toon.upright(kit, ground + V(0, lift, 0)) * Thumb.nudge(clock, i)
			own.now:Show(
				what,
				card * CFrame.new(0, 0.8 * s, 0) * CFrame.Angles(0, 0, roll) * CFrame.new(0, -0.8 * s, 0),
				V(s * w, s * h, 0.3)
			)
			if pressed > 0 then
				own.press:Put(card * CFrame.new(0, 1.05 * s, -0.2), V(s * pressed, s, 0.3))
			else
				own.press:Hide()
			end
			if pack.floor and not pack.air then
				own.shade:Put(CFrame.new(ground), V(0.95, 1, 0.5) * s * max(1 - lift * 0.4, 0.3))
			else
				own.shade:Hide()
			end
		end
	end,
}
