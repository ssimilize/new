--!native
--[[
	One Spray: a bottle of perfume, as tall as she is, is set down. Pff: a small pink cloud. Pff: a larger one, and in it there
	are eyes. Then it takes a deep breath. After that there is only cloud; and out of it steps the queen. The bottle coughs.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Gems = require(Build.Gems)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, min, max = math.sin, math.cos, math.exp, math.min, math.max
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local DOWN, ONE, TWO, BREATH, BLOW, HERE, COUGH, GONE = 0.3, 0.62, 1.0, 1.32, 1.82, 2.12, 2.62, 3.05
local CALM, PRESS, BIG, OH = 1, 2, 3, 4
local X = -3.6

local function eyes(kit: any): any
	return Toon.thing(kit, "gemqueen.eyes", function(w, c)
		local card = Toon.card(w)
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.42, 0, 0.2, 0.3), Toon.ink(c))
			card:Fill(Toon.oval(side * 0.42 - 0.06, 0.12, 0.07, 0.09), 0xFFFFFF)
			for i = 0, 1 do
				card:Line(
					{ { side * (0.55 + 0.05 * i), 0.18 }, { side * (0.76 + 0.08 * i), 0.4 - 0.12 * i } },
					0.07,
					Toon.ink(c),
					1
				)
			end
		end
		return card.shape
	end, { line = 0, tones = false })
end

return {
	id = "gemqueen",
	slot = "entrance",
	name = "One Spray",
	line = "It only takes one spray of perfume. The bottle did not get that note.",
	set = "gemqueen",
	tier = 3,
	seconds = 3.4,
	channels = { "main" },
	budget = { particles = 48, parts = 22, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), mist = {} }
		state.bottle = Toon.flip(kit, {
			Gems.bottle(kit, "calm"),
			Gems.bottle(kit, "press"),
			Gems.bottle(kit, "big"),
			Gems.bottle(kit, "oh"),
		})
		Toon.rest()
		for i = 1, 9 do
			state.mist[i] = Gems.mist(kit)
		end
		state.eyes = eyes(kit)
		state.shade, state.under = Toon.shade(kit), Toon.shade(kit)
		state.nose, state.spot = kit:Point(), kit:Point()
		state.jet = kit:Spray(state.nose, {
			sprite = "puff",
			n = 24,
			life = { 0.3, 0.6 },
			speed = { 5, 11 },
			size = { { 0, 0.2 }, { 0.5, 0.9 }, { 1, 0 } },
			colour = { 0xFFC4EC, 0xFFFFFF, 0xFF9ADB },
			from = "ball",
			drag = 3,
		})
		state.star = kit:Spray(state.spot, {
			sprite = "star",
			n = 24,
			life = { 0.7, 1.3 },
			speed = { 4, 11 },
			size = { { 0, 0 }, { 0.25, 0.8 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFE9A0, 0xFFB4E4, 0xCBEFFF },
			from = "ball",
			gravity = 3,
			drag = 1.4,
			glow = 0.4,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero

		-- ─── The bottle ───
		local gone = 1 - into(at(t, GONE, GONE + 0.24))
		local fall = 1 - Ease.into(at(t, 0.05, DOWN))
		local w, h = Ease.squash(max(t - DOWN, 0), if t > DOWN then 0.3 else 0)
		local which, turn = CALM, 0
		for _, when in { ONE, TWO } do
			if t > when - 0.1 and t < when + 0.14 then
				which = PRESS
				h *= 0.94
				w *= 1.05
			end
		end
		if t > BREATH and t < BLOW then
			local s = at(t, BREATH, BLOW)
			which = BIG
			turn = 0.24 * soft(s) + 0.05 * sin(t * 60) * s
			w *= 1 + 0.1 * s
			h *= 1 + 0.08 * s
		elseif t >= BLOW and t < BLOW + 0.4 then
			which = PRESS
			turn = -0.3 * exp(-(t - BLOW) * 6)
		elseif t > BLOW then
			which = if t < COUGH - 0.12 then CALM else OH
			if t > COUGH then
				turn = -0.18 * exp(-(t - COUGH) * 7) * cos((t - COUGH) * 26)
			end
		end
		local size = 1.12 * gone
		if size > 0.02 then
			state.bottle:Show(
				which,
				come:At(X, 0.03 + 9 * fall, 0.4) * CFrame.Angles(0, 0, turn),
				V(size * w, size * h, 0.3)
			)
			state.shade:Put(come:Flat(X, 0.4), V(1.9, 1, 0.8) * gone * (1 - 0.6 * fall))
		else
			state.bottle:Hide()
			state.shade:Hide()
		end
		kit:Put(state.nose, come:At(X + 1.3, 4.2, 0.5))

		-- ─── The cloud ───
		local big = 0
		if t > ONE then
			big = 0.95 * out3(at(t, ONE, ONE + 0.3))
		end
		if t > TWO then
			big += 0.75 * out3(at(t, TWO, TWO + 0.3))
		end
		if t > BLOW then
			big += 2.1 * out3(at(t, BLOW, BLOW + 0.25))
		end
		local clear = into(at(t, HERE + 0.02, HERE + 0.6))
		for i, mist in state.mist do
			local a = i * 2.4 + t * 0.35
			local far = 0.62
				* big
				* (if i == 1 then 0 else 0.55 + 0.45 * ((i * 0.37) % 1))
				* (1 + 1.9 * clear)
			local way = Ease.out(at(t, ONE, ONE + 0.35))
			-- It comes out of the nozzle.
			local x = (X + 1.6) * (1 - way) + far * cos(a) * 1.1
			local y = 4.1 * (1 - way) + 2.7 * way + far * sin(a) * 0.95 + 1.2 * clear
			local s = big * (0.8 + 0.12 * sin(t * 4 + i * 2)) * (1 - clear) * (if i == 1 then 1.2 else 0.85)
			local late = if i > 3 and t < TWO then 0 elseif i > 6 and t < BLOW then 0 else 1
			if s * late > 0.04 then
				mist:Put(
					come:At(x, max(y, 0.5), 1.2 - 0.25 * i) * CFrame.Angles(0, 0, 0.2 * sin(t * 2 + i)),
					V(s, s, 0.3)
				)
			else
				mist:Hide()
			end
		end
		-- Somebody is in there already.
		if t > TWO + 0.2 and t < BLOW + 0.1 then
			local blink = if t % 0.42 < 0.07 then 0.12 else 1
			local s = 0.95 * min(pop(t - TWO - 0.2, 0.3), 1.2)
			state.eyes:Put(come:At(0.2 * sin(t * 7), 2.9, 2.6), V(s, s * blink, 0.3))
		else
			state.eyes:Hide()
		end

		-- ─── She ───
		if t >= HERE and t < HERE + 0.34 then
			come:She(0, 0.5 * (1 - at(t, HERE, HERE + 0.34)), nil)
		elseif t >= HERE + 0.34 and hero.Shift then
			come:Home()
		end
		state.under:Put(come:Flat(0, 0), V(1.5, 1, 1) * (if t > HERE then 1 else 0.01))
		kit:Put(state.spot, come:At(0, 2.8, 0.4))

		if come:Once("down", DOWN) then
			come:Sound("clink")
		elseif come:Once("one", ONE) then
			come:Sound("poof", 0.6)
			state.jet:Burst(6)
		elseif come:Once("two", TWO) then
			come:Sound("poof", 0.8)
			state.jet:Burst(8)
		elseif come:Once("breath", BREATH) then
			come:Sound("breath")
			come:Sound("squeak", 0.6)
		elseif come:Once("blow", BLOW) then
			come:Sound("gust")
			come:Sound("sneeze", 0.8)
			state.jet:Burst(24)
		elseif come:Once("here", HERE) then
			come:Here("royal", "smirk", 1)
			come:Sound("star")
			come:Sound("fanfare", 0.5)
			state.star:Burst(24)
		elseif come:Once("cough", COUGH) then
			come:Sound("burp", 0.6)
			state.jet:Burst(5)
			hero:Face("tease", 0.7)
		elseif come:Once("gone", GONE) then
			come:Sound("plink", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
