--!native
--[[
	Soft Landing: she comes down under a parachute, waves, lands on both feet as in the manual. Then the parachute lands too, on
	her. A cloth with two ears looks for the way out, to the left, to the right, until a mouse pulls.
]]
local Build = script.Parent.Parent.Parent.Build
local Cheese = require(Build.Cheese)
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, abs, floor, pi = math.sin, math.abs, math.floor, math.pi
local at, into, out3, soft = Ease.at, Ease.into, Ease.out, Ease.soft

local LAND, DROP, COVER, LEFT, RIGHT, MIDDLE, PULL, GONE = 0.86, 1.12, 1.36, 1.8, 2.36, 2.66, 2.86, 3.3
local SIZE = 1.55

return {
	id = "firstcheese",
	slot = "entrance",
	name = "Soft Landing",
	line = "A perfect landing. Then the parachute lands too, on top of you.",
	set = "firstcheese",
	tier = 3,
	seconds = 3.6,
	channels = { "main" },
	budget = { particles = 30, parts = 14, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.chute = Cheese.chute(kit)
		Toon.rest()
		state.lump = Toon.flip(kit, { Cheese.lump(kit, 1), Cheese.lump(kit, 2) })
		Toon.rest()
		state.mate = Toon.flip(kit, {
			Cheese.mate(kit, "open", 1),
			Cheese.mate(kit, "oh", 2),
			Cheese.mate(kit, "happy", 1),
			Cheese.mate(kit, "happy", 2),
		})
		state.shade, state.small = Toon.shade(kit), Toon.shade(kit)
		state.floor = kit:Point()
		state.puff = kit:Spray(state.floor, {
			sprite = "puff",
			n = 14,
			life = { 0.35, 0.7 },
			speed = { 3, 7 },
			size = { { 0, 0.2 }, { 0.4, 0.9 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFF0C8 },
			from = "ring",
			drag = 2.5,
		})
		state.stars = kit:Spray(state.floor, {
			sprite = "star",
			n = 14,
			life = { 0.6, 1.1 },
			speed = { 4, 9 },
			size = { { 0, 0 }, { 0.2, 0.42 }, { 0.8, 0.34 }, { 1, 0 } },
			colour = { 0xFFE58A, 0xFF9A4A, 0xFFFFFF },
			from = "up",
			gravity = 5,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		if come:Once("come", 0) then
			come:Here("dangle", "happy", 1)
			come:Sound("parachute", 0.8)
		end

		-- ─── She, under the cloth and then in it ───
		local down = at(t, 0, LAND)
		local swing = 0.24 * sin(t * 5.2) * (1 - down * 0.7)
		if t < LAND then
			local up = 9.5 * (1 - down) ^ 1.25
			come:She(-3.2 * swing, up, CFrame.Angles(0, 0, swing * 0.6))
			state.chute:Put(
				come:At(-3.2 * swing, up + 3.7, -0.3) * CFrame.Angles(0, 0, -swing * 0.7),
				V(1.25, 1.25, 0.3)
			)
			state.shade:Put(come:Flat(0, 0), V(1.6, 1, 0.8) * (1 - up * 0.07))
		elseif t < COVER then
			-- It comes down as if it had time.
			local e = into(at(t, DROP - 0.12, COVER))
			local sway = 0.12 * sin(t * 9)
			state.chute:Put(
				come:At(sway, 3.7 - 5.6 * e, 1.7) * CFrame.Angles(0, 0, sway),
				V(1.25 + 0.1 * e, 1.25 * (1 - 0.14 * e), 0.3)
			)
			state.shade:Put(come:Flat(0, 0), V(1.7, 1, 0.9))
		elseif t < PULL then
			-- Where was the door?
			local x, step, lean = 0, 1, 0
			if t > COVER + 0.12 then
				step = 1 + floor(t * 13) % 2
			end
			if t < LEFT then
				local e = soft(at(t, COVER + 0.14, LEFT - 0.04))
				x, lean = -2.7 * e, -0.1 * sin(e * pi)
			elseif t < RIGHT then
				local e = soft(at(t, LEFT + 0.04, RIGHT - 0.06))
				x, lean = -2.7 + 4.4 * e, 0.12 * sin(e * pi)
			else
				local e = soft(at(t, RIGHT + 0.04, MIDDLE))
				x, lean = 1.7 * (1 - e), -0.08 * sin(e * pi)
			end
			local w, h = Ease.squash(t - COVER, 0.2)
			local hop = 0.22
				* abs(sin(t * 20))
				* (if step > 0 and t > COVER + 0.14 and t < MIDDLE then 1 else 0)
			-- A pull is a stretch first.
			local much = at(t, MIDDLE + 0.04, PULL)
			state.lump:Show(
				step,
				come:At(x, hop, 0.7) * CFrame.Angles(0, 0, lean + 0.1 * much),
				V(SIZE * w * (1 + 0.14 * much), SIZE * h * (1 - 0.05 * much), 0.3)
			)
			state.chute:Hide()
			state.shade:Put(come:Flat(x, 0), V(3.2, 1, 1.2))
		else
			state.lump:Hide()
			-- Off it goes, with the one who pulled.
			local e = at(t, PULL, GONE)
			if e < 1 then
				state.chute:Put(
					come:At(1.5 + 7 * e, 1.0 + 3.5 * out3(e), 0.6) * CFrame.Angles(0, 0, 0.9 + 1.2 * e),
					V(1.2, 1.0, 0.3) * (1 - into(e))
				)
			else
				state.chute:Hide()
			end
			state.shade:Put(come:Flat(0, 0), V(1.5, 1, 0.9))
		end

		-- ─── The mouse with the idea ───
		if t > LAND and t < GONE + 0.24 then
			local size = 0.95 * math.min(Ease.pop(t - LAND, 0.3), 1.1) * (1 - into(at(t, GONE, GONE + 0.22)))
			local x, up, which, roll = 4.6, 0, 1, 0
			if t > COVER and t < MIDDLE then
				which = if t > RIGHT - 0.3 and t < RIGHT + 0.1 then 2 else 1
				up = if which == 2 then 0.7 * abs(sin((t - RIGHT + 0.3) * 7.8)) else 0
			elseif t >= MIDDLE - 0.16 and t < PULL then
				local e = at(t, MIDDLE - 0.16, MIDDLE + 0.04)
				x, which = 4.6 - 1.2 * e + 0.5 * at(t, MIDDLE + 0.04, PULL), 2
				roll = 0.24 * at(t, MIDDLE + 0.04, PULL)
			elseif t >= PULL then
				x = 3.9 + 0.7 * out3(at(t, PULL, PULL + 0.2))
				which = 3 + floor(t * 9) % 2
				up = 0.5 * abs(sin((t - PULL) * 11))
			end
			if size > 0.03 then
				state.mate:Show(
					which,
					come:At(x, up + 0.03, 0.9) * CFrame.Angles(0, 0, roll),
					V(size, size, 0.3)
				)
				state.small:Put(come:Flat(x, 0.9), V(0.62, 1, 0.34) * size)
			else
				state.mate:Hide()
				state.small:Hide()
			end
		else
			state.mate:Hide()
			state.small:Hide()
		end

		kit:Put(state.floor, come:At(0, if t < PULL - 0.1 then 0.2 else 2.6, 0.6))
		if come:Once("land", LAND) then
			come:Home()
			come:Here("royal", "smug", 0.6)
			come:Sound("land")
			state.puff:Burst(7)
		elseif come:Once("over", COVER) then
			kit.hero:Show(0)
			come:Sound("flap")
			come:Sound("deflate", 0.6)
			state.puff:Burst(7)
		elseif come:Once("where", COVER + 0.2) or come:Once("other", LEFT + 0.05) then
			come:Sound("rustle")
		elseif come:Once("jump", RIGHT - 0.28) then
			come:Sound("squeak", 0.7)
		elseif come:Once("pull", PULL) then
			come:Here("caught", "surprised", 0.35)
			come:Sound("whoosh")
			come:Sound("pop")
			state.stars:Burst(14)
		elseif come:Once("there", PULL + 0.32) then
			come:Here("cheer", "laugh", 1)
			come:Sound("fanfare", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
