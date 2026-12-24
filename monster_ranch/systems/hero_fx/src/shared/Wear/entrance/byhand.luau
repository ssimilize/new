--!native
--[[
	Made to Order: a ball of clay drops. The Big Hands come down, press it with both thumbs, look at it, press again: now it has a
	head and arms. They turn it once, very fast; it is nearly she, only somebody has put the pot on with too much love and she is
	half as high as ordered. Everybody waits. Then she pops into shape, and both thumbs say: well done.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Thumb = require(Build.Thumb)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, abs, max, pi = math.sin, math.cos, math.exp, math.abs, math.max, math.pi
local at, soft, into, out3 = Ease.at, Ease.soft, Ease.into, Ease.out

local LAND, HANDS, ONE, TWO, TURN, HAT, POP, LEAVE = 0.2, 0.42, 0.78, 1.24, 1.5, 2.0, 2.56, 3.3

return {
	id = "byhand",
	slot = "entrance",
	name = "Made to Order",
	line = "Two very large thumbs press you into shape. They are quite pleased with it.",
	set = "byhand",
	tier = 3,
	seconds = 3.7,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 30, parts = 8, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.dough = {}
		for i = 1, 4 do
			state.dough[i] = Thumb.dough(kit, i)
			Toon.rest()
		end
		state.dough = Toon.flip(kit, state.dough)
		state.hands = { Thumb.fist(kit), Thumb.fist(kit, true) }
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 24,
			life = { 0.5, 1.0 },
			speed = { 7, 15 },
			size = { { 0, 0.34 }, { 0.7, 0.26 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.second, kit.colours.accent, kit.colours.metal },
			drag = 1.4,
			gravity = 22,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local clock = come.t
		local t = Thumb.twos(clock)

		-- ─── The clay ───
		local which, w, h, up = 1, 1, 1, 0
		if clock < LAND then
			up = 11 * (1 - (clock / LAND) ^ 2)
			w, h = 0.9, 1.12
		elseif t < ONE then
			local e = t - LAND
			h = if e < 0.12 then 0.62 elseif e < 0.25 then 1.1 else 1
			w = if e < 0.12 then 1.3 elseif e < 0.25 then 0.94 else 1
		elseif t < TWO then
			which = 2
			local e = t - ONE
			w, h = if e < 0.12 then 0.8 else 1, if e < 0.12 then 1.12 else 1
		elseif t < HAT then
			which = 3
			local e = t - TWO
			w, h = if e < 0.12 then 0.82 else 1, if e < 0.12 then 1.14 else 1
			if t > TURN then
				-- Round it goes; from the side it is thin.
				local s = (t - TURN) / (HAT - TURN)
				w = max(abs(cos(s * 3 * 2 * pi)), 0.3)
				which = if s > 0.5 then 4 else 3
			end
		elseif clock < POP then
			which = 4
			local e = t - HAT
			-- Too much love from above; and she stays like that.
			h = if e < 0.12 then 0.36 elseif e < 0.25 then 0.6 else 0.52
			w = if e < 0.12 then 1.6 elseif e < 0.25 then 1.25 else 1.36
			local e2 = clock - POP + 0.14
			if e2 > 0 then
				w, h = 1.36 - 3 * e2, 0.52 + 4.4 * e2
			end
		end
		if clock < POP then
			state.dough:Show(which, come:At(0, 0.03 + up, 0.4) * Thumb.nudge(clock, 1, 0.8), V(w, h, 0.3))
		else
			state.dough:Hide()
		end
		local under = if clock < LAND then 1.2 * clock / LAND else 2.1 * (if clock < POP then abs(w) else 0.5)
		state.shade:Put(come:Flat(0, 0), V(under, 1, under * 0.42) * (1 - at(clock, LEAVE, LEAVE + 0.3)))

		-- ─── The hands ───
		for i, hand in state.hands do
			local side = if i == 1 then 1 else -1
			local come2 = out3(at(t, HANDS, HANDS + 0.25))
			local gone = into(at(clock, LEAVE, LEAVE + 0.36))
			local x, y, turn, size = 2.6, 2.1, 0, 0.92
			if t < ONE then
				x = 2.9 - 2.2 * at(t, ONE - 0.13, ONE)
			elseif t < TWO then
				local e = t - ONE
				x = if e < 0.12 then 0.7 elseif e < 0.36 then 2.6 else 1.6
				y = if e < 0.12 then 2.1 else 2.3
			elseif t < TURN then
				x, y = if t - TWO < 0.12 then 0.6 else 2.4, 2.4
			elseif t < HAT then
				-- They turn it: one to the front, one to the back, and round again.
				x, y = 2.2 + 0.4 * sin(t * 25) * side, 2.5 + 0.3 * cos(t * 25) * side
			elseif clock < POP then
				local e = t - HAT
				-- From above, both at once; and then they wait.
				if e < 0.12 then
					x, y, turn = 0.7, 2.5, -side * 0.7
				else
					x, y, turn = 3.0, 3.6, -side * 0.25
				end
			else
				local e = clock - POP
				local s = soft(at(Thumb.twos(e), 0.1, 0.4))
				x, y = 3.0 + 1.6 * s, 3.6 + 1.1 * s
				turn = side * pi / 2 * s
				size = 0.92 - 0.2 * s
				y += 0.28 * abs(sin(e * 9)) * s
			end
			x += 7 * (1 - come2) + 6 * gone
			y += 6 * (1 - come2) + 7 * gone
			if come2 > 0 and gone < 1 then
				hand:Put(
					come:At(side * x, y, if t >= TURN and t < HAT and i == 2 then -0.6 else 1.1)
						* CFrame.Angles(0, 0, turn)
						* Thumb.nudge(clock, 3 + i, 0.6),
					V(size, size, 0.3)
				)
			else
				hand:Hide()
			end
		end

		if clock > POP then
			local e = clock - POP
			if e < 0.9 then
				come:She(0, max(0, 1.5 * Ease.hop(at(e, 0, 0.42)) + 0.05 * exp(-e * 6) * sin(e * 30)))
			else
				come:Home()
			end
		end
		kit:Put(state.spot, come:At(0, 2.4, 0.9))
		if come:Once("drops", 0.02) then
			come:Sound("whoosh", 0.7)
		elseif come:Once("land", LAND) then
			come:Sound("thud")
		elseif come:Once("one", ONE) then
			come:Sound("squeak")
		elseif come:Once("two", TWO) then
			come:Sound("squeak", 0.9)
		elseif come:Once("turn", TURN) then
			come:Sound("ratchet", 0.8)
		elseif come:Once("hat", HAT) then
			come:Sound("bump")
		elseif come:Once("pop", POP) then
			come:Here("cheer", "laugh", 1)
			come:Sound("pop")
			come:Sound("cheer", 0.8)
			state.crumbs:Burst(24)
		elseif come:Once("done", POP + 0.4) then
			come:Sound("ding", 0.8)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
