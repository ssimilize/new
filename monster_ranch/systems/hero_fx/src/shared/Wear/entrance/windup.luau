--!native
--[[
	Third Time Lucky: a heap of tin toys, and from the sky comes the claw of a machine. It gets hold of the bear and loses it.
	It closes on nothing at all. It takes a deep breath, dives right through the heap, and brings up the main prize.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
local Toys = require(Build.Toys)
require(Build.Moves)

local V = Vector3.new
local sin, exp, abs, min, max, pi = math.sin, math.exp, math.abs, math.min, math.max, math.pi
local at, soft, into, out3 = Ease.at, Ease.soft, Ease.into, Ease.out

local GRAB, LOST, SECOND, DIVE, GOT, OVER, DROP, LAND, GONE =
	0.42, 0.86, 1.24, 1.72, 1.98, 2.5, 2.62, 2.84, 3.2
local HIGH = 12
local HOLD = 2.95 -- from the claw's joint to what it holds
local HEAP = -2.6
local ASIDE = { -1.0, -1.1, 5.3 } -- where they fly to when it dives: she lands between them

return {
	id = "windup",
	slot = "entrance",
	name = "Third Time Lucky",
	line = "A claw machine wants a toy. It misses twice, then it wins you.",
	set = "windup",
	tier = 3,
	seconds = 3.6,
	channels = { "main" },
	budget = { particles = 44, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), heap = {}, shades = {} }
		for i, kind in { "bear", "duck", "cat" } do
			state.heap[i] = Toon.flip(kit, {
				Toys.band(kit, kind, 1, "open"),
				Toys.band(kit, kind, 2, "oh"),
				Toys.band(kit, kind, 1, "happy"),
				Toys.band(kit, kind, 2, "happy"),
			})
			state.shades[i] = Toon.shade(kit)
			Toon.rest()
		end
		state.claw = Toon.flip(kit, { Toys.claw(kit, 1), Toys.claw(kit, 2) })
		state.cable = Toys.cable(kit)
		state.under = Toon.shade(kit)
		state.spot = kit:Point()
		state.puff = kit:Spray(state.spot, {
			sprite = "puff",
			n = 14,
			life = { 0.35, 0.6 },
			speed = { 3, 7 },
			size = { { 0, 0.2 }, { 0.4, 0.8 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xE8F4FF },
			from = "ring",
			drag = 2.5,
		})
		state.paper = kit:Spray(state.spot, {
			sprite = "paper",
			n = 28,
			life = { 0.8, 1.4 },
			speed = { 6, 13 },
			size = { { 0, 0.1 }, { 0.2, 0.42 }, { 0.8, 0.36 }, { 1, 0 } },
			colour = { 0xF0484E, 0x35C4CC, 0xFFC23A, 0xFFFFFF },
			from = "up",
			gravity = 12,
			drag = 1,
			spin = { -240, 240 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero
		local gone = 1 - into(at(t, GONE, GONE + 0.3))

		-- ─── The claw: where its joint is ───
		local x, y, shut, roll = HEAP, HIGH, false, 0
		if t < LOST then
			local down, up = out3(at(t, 0.08, GRAB - 0.06)), soft(at(t, GRAB + 0.1, LOST))
			y = HIGH - (HIGH - 4.7) * down + 2.6 * up
			x = HEAP - 0.9
			shut = t > GRAB
			-- It holds the bear by one ear.
			roll = 0.12 * up * sin(t * 26)
		elseif t < SECOND then
			local e = at(t, LOST + 0.08, SECOND - 0.06)
			y = 7.3 - 2.9 * soft(e)
			x = HEAP - 0.9 + 1.5 * soft(e)
			roll = 0.1 * exp(-(t - LOST) * 5) * sin((t - LOST) * 30)
		elseif t < DIVE then
			-- Nothing. It looks.
			local e = at(t, SECOND + 0.12, DIVE - 0.05)
			y = 4.4 + 3.6 * soft(e)
			x = HEAP + 0.6 - 0.6 * soft(e)
			shut = t < DIVE - 0.12
			roll = if t > DIVE - 0.26 then 0.08 * sin(t * 62) else 0
		elseif t < GOT then
			y = 8 - 6.6 * into(at(t, DIVE, GOT - 0.06))
			x = HEAP
		else
			local up, across = out3(at(t, GOT, OVER)), soft(at(t, GOT + 0.16, OVER))
			y = 1.4 + 7.2 * up
			x = HEAP * (1 - across)
			shut = t < DROP
			roll = 0.16 * sin((t - GOT) * 9) * (1 - 0.6 * across)
			if t > DROP then
				y = 8.6 + 9 * into(at(t, DROP + 0.1, GONE))
				roll = 0
			end
		end
		local joint = come:At(x, y, if t > GOT then 1 else 0.2)
		if t < GONE and y < 17 then
			state.claw:Show(if shut then 2 else 1, joint * CFrame.Angles(0, 0, roll), V(1, 1, 0.3))
			-- Its cable goes up out of the picture.
			state.cable:Put(Toon.along(kit, joint.Position, joint.Position - V(0, 12, 0)), V(1, 12, 0.3))
		else
			state.claw:Hide()
			state.cable:Hide()
		end

		-- ─── The heap ───
		for i, one in state.heap do
			local hx, hy, hz, which, turn =
				HEAP + ({ -1.05, 1.0, 0.05 })[i], 0.03, ({ 0.5, 0.45, 0.9 })[i], 1, ({ 0.1, -0.1, 0 })[i]
			if i == 1 and t > GRAB + 0.02 and t < LOST + 0.3 then
				local hang = t < LOST - 0.1
				which = 2
				if hang then
					hx, hy, turn = x + 0.1, y - HOLD - 1.75, roll * 2.2 + 0.2
				else
					-- And down again.
					local e = at(t, LOST - 0.1, LOST + 0.14)
					hy = 0.03 + 2.6 * (1 - e * e)
					turn = 0.4 * (1 - e)
				end
			elseif t > DIVE + 0.12 and t < GOT + 0.4 then
				-- Aside, somebody is in a hurry.
				local e = sin(min(at(t, DIVE + 0.12, GOT + 0.4), 1) * pi)
				which = 2
				hx += ASIDE[i] * soft(at(t, DIVE + 0.12, GOT))
				hy += 1.4 * e
				turn += ({ -1, 1, 0.6 })[i] * 1.2 * e
			elseif t >= GOT + 0.4 then
				hx += ASIDE[i]
				if t > LAND then
					which = 3 + math.floor(t * 7) % 2
					hy += 0.25 * abs(sin(t * 11 + i))
				end
			end
			local grow = min(Ease.pop(t - 0.03 * i, 0.3), 1.12) * gone
			if grow > 0.03 then
				one:Show(
					which,
					come:At(hx, hy, hz) * CFrame.Angles(0, 0, turn),
					V(0.95 * grow, 0.95 * grow, 0.3)
				)
				state.shades[i]:Put(come:Flat(hx, hz), V(0.8, 1, 0.45) * grow * max(1 - 0.25 * hy, 0.2))
			else
				one:Hide()
				state.shades[i]:Hide()
			end
		end

		-- ─── The main prize ───
		if t >= GOT and t < DROP then
			come:She(x, max(y - HOLD - 3.95, -5))
		elseif t >= DROP and t < LAND then
			local e = at(t, DROP, LAND)
			come:She(0, (8.6 - HOLD - 3.95) * (1 - e * e))
		elseif t >= LAND and hero.Shift then
			come:Home()
		end
		state.under:Put(come:Flat(if t < DROP then x else 0, 0), V(1.5, 1, 1) * (if t > GOT then 1 else 0.01))
		kit:Put(state.spot, come:At(if t > DROP then 0 else HEAP, 0.2, 0.3))

		if come:Once("start", 0.05) then
			come:Sound("chain")
		elseif come:Once("grab", GRAB) then
			come:Sound("clank")
			come:Sound("squeak", 0.6)
		elseif come:Once("lost", LOST - 0.1) then
			come:Sound("miss")
		elseif come:Once("bump", LOST + 0.14) then
			come:Sound("bump", 0.7)
		elseif come:Once("none", SECOND) then
			come:Sound("clank")
			come:Sound("nope", 0.7)
		elseif come:Once("dive", DIVE) then
			come:Sound("whoosh")
		elseif come:Once("got", GOT) then
			come:Here("dangle", "surprised", 2)
			come:Sound("clank")
			come:Sound("ratchet")
			state.puff:Burst(8)
		elseif come:Once("over", OVER) then
			come:Sound("ding")
		elseif come:Once("drop", DROP) then
			come:Sound("toggle")
		elseif come:Once("land", LAND) then
			come:Here("cheer", "laugh", 1)
			come:Sound("fanfare")
			state.puff:Burst(6)
			state.paper:Burst(28)
		elseif come:Once("gone", GONE) then
			come:Sound("poof", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
