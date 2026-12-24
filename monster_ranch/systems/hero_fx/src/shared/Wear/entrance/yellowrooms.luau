--!native
--[[
	The Other Door: a door stands there, it opens, very festively: a duck. Sorry. A second door: the duck. Then one opens where
	nobody looked, high up in the air, and she falls out. Both doors want to see that, and behind each stands the duck.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Halls = require(Build.Halls)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, exp, abs, min = math.sin, math.exp, math.abs, math.min
local at, into, pop = Ease.at, Ease.into, Ease.pop

local ONE, ONE_SHUT, TWO, TWO_SHUT = 0.44, 1.0, 1.3, 1.74
local HIGH, FALLS, LANDS, LOOK, GONE = 1.86, 2.1, 2.46, 2.62, 3.24
local TOP = 7.4
local SHUT, AJAR, LIGHT, DARK = 1, 2, 3, 4

return {
	id = "yellowrooms",
	slot = "entrance",
	name = "The Other Door",
	line = "Behind the first door is a duck. Behind the second door is the duck. You fall out of the third.",
	set = "yellowrooms",
	tier = 3,
	seconds = 3.6,
	channels = { "main" },
	budget = { particles = 30, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), doors = {}, ducks = {}, shades = {} }
		for i, tone in { 1, 2, 4 } do
			state.doors[i] = Toon.flip(kit, {
				Halls.door(kit, tone, "shut"),
				Halls.door(kit, tone, "ajar"),
				Halls.door(kit, tone, "light"),
				Halls.door(kit, tone, "dark"),
			})
			state.shades[i] = Toon.shade(kit)
			Toon.rest()
		end
		for i = 1, 2 do
			state.ducks[i] = Toon.flip(kit, {
				Halls.peep(kit, "duck", "oh"),
				Halls.peep(kit, "duck", "blink"),
				Halls.peep(kit, "duck", "happy"),
			})
			Toon.rest()
		end
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 16,
			life = { 0.5, 1.0 },
			speed = { 4, 9 },
			size = { { 0, 0 }, { 0.2, 0.4 }, { 0.8, 0.32 }, { 1, 0 } },
			colour = { 0xFFF6C0, 0xFFE27A, 0xFFFFFF },
			drag = 1.5,
		})
		state.puff = kit:Spray(state.spot, {
			sprite = "puff",
			n = 14,
			life = { 0.3, 0.6 },
			speed = { 3, 7 },
			size = { { 0, 0.2 }, { 0.4, 0.9 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFF0C8 },
			from = "ring",
			drag = 2.5,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local gone = 1 - into(at(t, GONE, GONE + 0.24))

		-- ─── Two doors on the ground ───
		for i = 1, 2 do
			local x = if i == 1 then -3.6 else 3.6
			local from = if i == 1 then 0.06 else 1.06
			local open, shut = if i == 1 then ONE else TWO, if i == 1 then ONE_SHUT else TWO_SHUT
			local size = (if t > from then min(pop(t - from, 0.35), 1.12) else 0) * gone
			if size < 0.04 then
				state.doors[i]:Hide()
				state.ducks[i]:Hide()
				state.shades[i]:Hide()
				continue
			end
			local which, duck, mood, roll, w, h = SHUT, 0, i, 0, 1, 1
			if t > open - 0.2 and t < open then
				roll = 0.03 * sin(t * 90)
			elseif t >= open and t < shut then
				which = if t < open + 0.06 or t > shut - 0.06 then AJAR else DARK
				duck = if t > open + 0.06
					then min(pop(t - open - 0.06, 0.3), 1.1) * (1 - into(at(t, shut - 0.16, shut - 0.05)))
					else 0
			elseif t >= shut and t < LOOK then
				local e = t - shut
				w = 1 + 0.12 * exp(-e * 9) * sin(e * 44)
				h = 1 - 0.1 * exp(-e * 9) * sin(e * 44)
			elseif t >= LOOK then
				which, mood = DARK, 3
				duck = min(pop(t - LOOK, 0.3), 1.1)
			end
			local own = come:At(x, 0.03, 0.2) * CFrame.Angles(0, 0, roll)
			state.doors[i]:Show(which, own, V(1.05 * w, 1.05 * h, 0.3) * size)
			state.shades[i]:Put(come:Flat(x, 0.2), V(1.8, 1, 0.5) * size)
			if duck > 0.04 then
				local hop = 0.16 * abs(sin(t * 9 + i))
				state.ducks[i]:Show(
					mood,
					own * CFrame.new(-0.15, 1.75 + hop, -0.3) * CFrame.Angles(0, 0, 0.1 * sin(t * 6 + i)),
					V(1.05, 1.05, 0.3) * duck * gone
				)
			else
				state.ducks[i]:Hide()
			end
		end

		-- ─── And one where nobody looks ───
		local size = (if t > HIGH then min(pop(t - HIGH, 0.3), 1.12) else 0)
			* (1 - into(at(t, LOOK + 0.1, LOOK + 0.34)))
		if size > 0.04 then
			local which = if t < FALLS - 0.08 then SHUT elseif t < FALLS then AJAR else LIGHT
			state.doors[3]:Show(
				which,
				come:At(0, TOP + 0.1 * sin(t * 6), -0.8) * CFrame.Angles(0, 0, 0.07 * sin(t * 5)),
				V(1.05, 1.05, 0.3) * size
			)
		else
			state.doors[3]:Hide()
		end

		-- ─── She ───
		if t >= FALLS and t < LANDS then
			local e = at(t, FALLS, LANDS)
			come:She(0, TOP * (1 - e * e))
			state.shades[3]:Put(come:Flat(0, 0), V(0.8 + 0.7 * e, 1, 0.5 + 0.5 * e))
		elseif t >= LANDS then
			state.shades[3]:Put(come:Flat(0, 0), V(1.5, 1, 1))
		else
			state.shades[3]:Hide()
		end

		kit:Put(state.spot, if t < LANDS - 0.08 then come:At(0, TOP + 2.2, 0.4) else come:At(0, 0.3, 0.7))
		if come:Once("one", 0.06) or come:Once("two", 1.06) or come:Once("high", HIGH) then
			come:Sound("pop")
		elseif come:Once("open", ONE) then
			come:Sound("creak")
			come:Sound("proud", 0.5)
		elseif come:Once("sorry", ONE + 0.2) or come:Once("again", TWO + 0.16) then
			come:Sound("honk", 0.6)
		elseif come:Once("shut", ONE_SHUT) or come:Once("shut two", TWO_SHUT) then
			come:Sound("thud", 0.8)
		elseif come:Once("open two", TWO) then
			come:Sound("creak")
		elseif come:Once("falls", FALLS) then
			come:Here("fall", "surprised", 0.4)
			come:Sound("unlock")
			come:Sound("fall", 0.7)
			state.stars:Burst(10)
		elseif come:Once("lands", LANDS) then
			come:Home()
			come:Here("royal", "smile", 1)
			come:Sound("land")
			state.puff:Burst(8)
			state.stars:Burst(6)
		elseif come:Once("look", LOOK) then
			come:Sound("creak", 0.6)
			come:Sound("cheer", 0.6)
		elseif come:Once("gone", GONE) then
			come:Sound("poof", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
