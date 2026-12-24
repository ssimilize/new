--!native
--[[
	Some Air, Please: a flat piece of foil sails down and lies there. A dog, twisted from a balloon himself, hops on the pump: an arm
	stands up. Again: a leg. Again: all of her, and she already pulls at the hose. Once more, because it was fun: she is round, she
	squeaks, she lifts off. Then the two weights come down with a clunk, and she stays.
]]
local Build = script.Parent.Parent.Parent.Build
local Balloon = require(Build.Balloon)
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, max, min = math.sin, math.exp, math.max, math.min
local at, soft, into, out3, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.hop, Ease.pop

local LIE, ONE, TWO, THREE, MORE, CLUNK, LEAVE = 0.34, 0.72, 1.14, 1.56, 2.0, 2.66, 3.4
local PUSH = { ONE, TWO, THREE, MORE }

return {
	id = "dontletgo",
	slot = "entrance",
	name = "Some Air, Please",
	line = "A dog pumps you up. An arm, a leg, the head, and then a little too much.",
	set = "dontletgo",
	tier = 3,
	seconds = 3.8,
	channels = { "main", "second", "accent", "metal", "hair", "glow" },
	budget = { particles = 26, parts = 14, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.sheet, state.arm, state.leg = Balloon.sheet(kit), Balloon.arm(kit), Balloon.leg(kit)
		Toon.rest()
		state.doll = Balloon.doll(kit)
		Toon.rest()
		state.dog, state.pump = Balloon.dog(kit, true), Balloon.pump(kit)
		state.hose = Balloon.rope(kit)
		state.weights = { Balloon.weight(kit), Balloon.weight(kit) }
		state.strings = { Balloon.rope(kit), Balloon.rope(kit) }
		state.shade, state.under = Toon.shade(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.air = kit:Spray(state.spot, {
			sprite = "puff",
			n = 20,
			life = { 0.4, 0.8 },
			speed = { 5, 11 },
			size = { { 0, 0.2 }, { 0.3, 0.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.metal },
			drag = 2.4,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local here = t >= CLUNK

		-- ─── What lies there, and what stands up from it ───
		if t < THREE + 0.06 then
			local e = min(t / LIE, 1)
			local sway = (1 - e) * 1.6 * sin(t * 17)
			local lift = 7 * (1 - e) ^ 1.6
			-- With every push something runs through it.
			local wave = 0
			for i = 1, 3 do
				if t > PUSH[i] then
					wave = max(wave, exp(-(t - PUSH[i]) * 9))
				end
			end
			state.sheet:Put(
				come:Flat(sway, 0.3) * CFrame.new(0, lift, 0) * CFrame.Angles(0.2 * sway, 0, 0.16 * sway),
				V(0.86 + 0.05 * wave, 1, 1.0 + 0.16 * wave)
			)
		else
			state.sheet:Hide()
		end
		for i, thing in { state.arm, state.leg } do
			local s = t - PUSH[i]
			if s > 0 and t < THREE + 0.04 then
				local much = pop(s, 0.8)
				thing:Put(
					come:At(if i == 1 then -1.1 else 2.1, 0.05, if i == 1 then 0.9 else 0.7)
						* CFrame.Angles(
							0,
							0,
							0.34 * exp(-s * 2.4) * sin(s * 17) + (if i == 1 then 0.12 else -0.1)
						),
					V(min(much, 1.1), much, 0.3)
				)
			else
				thing:Hide()
			end
		end
		local up = 0
		if t >= THREE and not here then
			local s = t - THREE
			local w, h = min(0.7 + 0.3 * pop(s, 0.9), 1.05), max(pop(s, 0.8), 0.1)
			-- Somebody had to try it once more.
			local much = pop(t - MORE, 0.7)
			w += 0.42 * much + 0.03 * sin(t * 60) * at(t, MORE, MORE + 0.1)
			h += 0.1 * much
			up = 2.0 * soft(at(t, MORE + 0.06, CLUNK - 0.12)) * (1 - into(at(t, CLUNK - 0.12, CLUNK)))
			state.doll:Put(
				come:At(0, 0.03 + up, 0.4)
					* CFrame.Angles(0, 0, 0.08 * sin(t * 9) * (1 - at(t, CLUNK - 0.12, CLUNK))),
				V(w, h, 0.3)
			)
		else
			state.doll:Hide()
		end
		if here then
			local e = t - CLUNK
			if e < 0.9 then
				come:She(0, 0.7 * hop(at(e, 0.1, 0.44)) + 0.06 * exp(-e * 6) * sin(e * 30))
			else
				come:Home()
			end
		end
		local wide = if t < THREE then 2.4 * min(t / LIE, 1) else 1.9 - 0.4 * up
		state.shade:Put(come:Flat(0, 0), V(wide, 1, wide * 0.42) * (1 - at(t, LEAVE, LEAVE + 0.3)))

		-- ─── The weights ───
		for i, weight in state.weights do
			local side = if i == 1 then -1 else 1
			local s = t - (CLUNK - 0.2)
			if s > 0 and t < LEAVE + 0.3 then
				local y = 9 * (1 - min(s / 0.2, 1) ^ 2)
				local w, h = Ease.squash(s - 0.2, 0.4)
				local size = 0.95 * (1 - into(at(t, LEAVE, LEAVE + 0.3)))
				local x = side * 1.9
				weight:Put(come:At(x, y + 0.02, 1.1), V(w, h, 0.3) * size)
				local from = come:At(side * 0.5, max(0.3, if here then 0.4 else up + 0.4), 0.9).Position
				local to = come:At(x, y + 0.95 * size, 1.05).Position
				state.strings[i]:Put(Toon.along(kit, from, to), V(0.7, (to - from).Magnitude, 0.3))
			else
				weight:Hide()
				state.strings[i]:Hide()
			end
		end

		-- ─── The dog on his pump ───
		local comes, gone = out3(at(t, 0.1, 0.5)), into(at(t, LEAVE, LEAVE + 0.36))
		local x = 4.7 + 5 * (1 - comes)
		if gone < 1 and comes > 0 then
			local press, jump = 1, 0
			for i, when in PUSH do
				local s = t - when
				local air = if i == 4 then 0.3 else 0.24
				if s > -air and s <= 0 then
					jump = (if i == 4 then 2.3 else 1.2) * hop(1 + s / air)
				elseif s > 0 and s < 0.4 then
					press = 1 - 0.62 * exp(-s * 9)
				end
			end
			if t > CLUNK then
				jump = 0.8 * math.abs(sin((t - CLUNK) * 9)) * (1 - at(t, LEAVE - 0.1, LEAVE))
			end
			local size = 1 - gone
			state.pump:Put(come:At(x, 0.03, 0.5), V(size, press * size, 0.3))
			local w, h = 1, 1
			if press < 0.95 then
				w, h = 2 - (0.5 + 0.5 * press), 0.5 + 0.5 * press
			end
			state.dog:Put(
				come:At(x, 0.05 + press + jump, 0.7) * CFrame.Angles(0, 0, 0.12 * sin(t * 13) * min(jump, 1)),
				V(w, h, 0.3) * size
			)
			state.under:Put(come:Flat(x, 0.5), V(1.7, 1, 0.7) * size)
			local a, b = come:At(x - 1.1, 0.16, 0.45).Position, come:At(1.4, 0.16 + up * 0.6, 0.45).Position
			if t < CLUNK - 0.12 then
				state.hose:Put(Toon.along(kit, a, b), V(1.5, (a - b).Magnitude, 0.3))
			else
				state.hose:Hide()
			end
		else
			state.pump:Hide()
			state.dog:Hide()
			state.hose:Hide()
			state.under:Hide()
		end

		kit:Put(state.spot, come:At(0, if here then 0.4 else 1.6, 0.9))
		if come:Once("falls", 0.02) then
			come:Sound("rustle")
		elseif come:Once("one", ONE) then
			come:Sound("breath")
			come:Sound("squeak", 0.7)
		elseif come:Once("two", TWO) then
			come:Sound("breath")
			come:Sound("squeak", 0.8)
		elseif come:Once("three", THREE) then
			come:Sound("breath")
			come:Sound("grow")
		elseif come:Once("more", MORE) then
			come:Sound("breath")
			come:Sound("creak")
		elseif come:Once("clunk", CLUNK) then
			come:Here("cheer", "laugh", 1)
			come:Sound("clunk")
			come:Sound("cheer", 0.8)
			state.air:Burst(20)
		elseif come:Once("done", CLUNK + 0.4) then
			come:Sound("ding", 0.8)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
