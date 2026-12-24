--!native
--[[
	Ping: a toaster lands, pushes its own lever and is very sure of itself. Ping: a slice of bread. That was not it. It pushes
	once more, with all it has, and shakes; ping, and out she flies, over the bread's head, and lands on both feet.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Toast = require(Build.Toast)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, exp, abs, min, max, pi = math.sin, math.exp, math.abs, math.min, math.max, math.pi
local at, into, pop = Ease.at, Ease.into, Ease.pop

local DOWN, PUSH, ONE, FLOP, AGAIN, TWO, LAND, GONE = 0.3, 0.52, 0.92, 1.36, 1.5, 2.06, 2.62, 3.12
local X, Z, SIZE = -4.8, 0.9, 0.8
local SMILE, OHH, GRR, SLEEP = 1, 2, 3, 4

return {
	id = "toasted",
	slot = "entrance",
	name = "Ping",
	line = "The toaster is very sure of itself. Out comes a slice of bread. Then you.",
	set = "toasted",
	tier = 3,
	seconds = 3.5,
	channels = { "main" },
	budget = { particles = 44, parts = 16, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.toaster = Toon.flip(kit, {
			Toast.toaster(kit, "smile"),
			Toast.toaster(kit, "oh"),
			Toast.toaster(kit, "grr"),
			Toast.toaster(kit, "sleep"),
		})
		Toon.rest()
		state.lever = Toast.lever(kit)
		state.slice = Toon.flip(
			kit,
			{ Toast.slice(kit, 2, "oh", 0), Toast.slice(kit, 2, "open", 1), Toast.slice(kit, 2, "happy", 2) }
		)
		state.shade, state.other, state.under = Toon.shade(kit), Toon.shade(kit), Toon.shade(kit)
		state.spot, state.floor = kit:Point(), kit:Point()
		state.crumb = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 24,
			life = { 0.6, 1.1 },
			speed = { 5, 12 },
			size = { { 0, 0.1 }, { 0.2, 0.4 }, { 0.8, 0.34 }, { 1, 0 } },
			colour = { 0xFFD27A, 0xC8752C, 0xFFF0C0 },
			from = "up",
			gravity = 16,
			spin = { -240, 240 },
		})
		state.puff = kit:Spray(state.floor, {
			sprite = "puff",
			n = 14,
			life = { 0.3, 0.6 },
			speed = { 3, 7 },
			size = { { 0, 0.2 }, { 0.4, 0.9 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFF0DC },
			from = "ring",
			drag = 2.5,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero
		local gone = 1 - into(at(t, GONE, GONE + 0.26))

		-- ─── The toaster ───
		local which, y, x, roll, low = SMILE, 0, X, 0, 0
		local w, h = 1, 1
		if t < DOWN then
			y = 11 * (1 - into(at(t, 0.04, DOWN)))
		elseif t < PUSH + 0.16 then
			w, h = Ease.squash(t - DOWN, 0.28)
			low = into(at(t, PUSH, PUSH + 0.1))
		elseif t < ONE then
			which, low = SLEEP, 1
			w, h = 1 + 0.02 * sin(t * 50), 1 - 0.02 * sin(t * 50)
		elseif t < AGAIN then
			low = 0
			which = if t < ONE + 0.3 then SMILE else OHH
			w, h = Ease.squash(t - ONE, 0.22)
		elseif t < TWO then
			-- Now with everything.
			local e = at(t, AGAIN, TWO)
			which, low = GRR, into(at(t, AGAIN, AGAIN + 0.08))
			y = 0.35 * e * abs(sin(t * 34))
			roll = 0.09 * e * sin(t * 29)
			w, h = 1 + 0.05 * e * sin(t * 77), 1 - 0.05 * e * sin(t * 77)
		else
			which = SMILE
			w, h = Ease.squash(t - TWO, 0.4)
			roll = 0.1 * exp(-(t - TWO) * 5) * sin((t - TWO) * 22)
		end
		local size = SIZE * gone
		if size > 0.03 then
			local own = come:At(x, y + 0.03, Z) * CFrame.Angles(0, 0, roll)
			state.toaster:Show(which, own, V(size * w, size * h, 0.3))
			state.lever:Put(
				own * CFrame.new(-3.33 * size * w, (3.75 - 2.0 * low) * size * h, -0.35),
				V(size, size, 0.3)
			)
			state.shade:Put(come:Flat(X, Z), V(4.2 * size, 1, 1.1 * size) * (1 - 0.05 * y))
		else
			state.toaster:Hide()
			state.lever:Hide()
			state.shade:Hide()
		end

		-- ─── Bread ───
		if t > ONE and gone > 0.03 then
			local e = at(t, ONE, FLOP)
			local bx, by = X + (2.9 - X) * e, 2.4 + 0.1 + 5.4 * sin(e * pi * 0.86) - 2.5 * e
			local bw, bh, turn, face = 1, 1, -2 * pi * e, 1
			if t > FLOP then
				by, turn, face = 0.05, 0, if t > LAND then 3 else 2
				bw, bh = Ease.squash(t - FLOP, 0.4)
				if t > LAND then
					by += 0.4 * abs(sin((t - LAND) * 12))
				elseif t > TWO then
					-- It looks after her.
					turn = 0.16 * sin(at(t, TWO, LAND) * pi)
				end
			end
			local s = 1.15 * min(pop(t - ONE, 0.2), 1) * gone
			state.slice:Show(
				face,
				come:At(bx, max(by, 0.05), 0.4) * CFrame.Angles(0, 0, turn),
				V(s * bw, s * bh, 0.3)
			)
			state.other:Put(come:Flat(bx, 0.4), V(1.2, 1, 0.5) * gone * (if t > FLOP then 1 else 0.5))
		else
			state.slice:Hide()
			state.other:Hide()
		end

		-- ─── She ───
		if t >= TWO and t < LAND then
			local e = at(t, TWO, LAND)
			come:She(X * (1 - e), 1.6 * (1 - e) + 4.2 * sin(e * pi))
			state.under:Put(come:Flat(X * (1 - e), 0), V(1.0, 1, 0.7))
		elseif t >= LAND then
			if hero.Shift then
				come:Home()
			end
			state.under:Put(come:Flat(0, 0), V(1.5, 1, 1))
		else
			state.under:Hide()
		end

		kit:Put(state.spot, if t < LAND - 0.1 then come:At(X, 4.4, 0.6) else come:At(0, 0.6, 0.6))
		kit:Put(state.floor, if t < LAND - 0.1 then come:At(X, 0.2, 1.2) else come:At(0, 0.2, 0.6))
		if come:Once("down", DOWN) then
			come:Sound("clank")
			state.puff:Burst(8)
		elseif come:Once("push", PUSH) then
			come:Sound("ratchet")
		elseif come:Once("one", ONE) then
			come:Sound("ding")
			state.crumb:Burst(6)
		elseif come:Once("flop", FLOP) then
			come:Sound("bump", 0.7)
			come:Sound("nope", 0.5)
		elseif come:Once("again", AGAIN) then
			come:Sound("ratchet")
			come:Sound("sizzle")
		elseif come:Once("two", TWO) then
			come:Here("cheer", "laugh", 1.2)
			come:Sound("ding")
			come:Sound("whoosh")
			state.crumb:Burst(12)
		elseif come:Once("land", LAND) then
			come:Here("royal", "smile", 1)
			come:Sound("land")
			come:Sound("fanfare", 0.6)
			state.puff:Burst(6)
			state.crumb:Burst(8)
		elseif come:Once("gone", GONE) then
			come:Sound("poof", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
