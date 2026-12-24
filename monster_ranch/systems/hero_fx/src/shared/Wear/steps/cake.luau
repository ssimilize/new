--!native
--[[
	Make A Wish: one step, one small cake, one candle. The wind of her running blows it out, the cake is offended, and the candle
	lights itself again. It is one of those.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, max, pi, clamp, exp = math.sin, math.cos, math.max, math.pi, math.clamp, math.exp
local CARD = { line = 0, tones = false }

local function crumbs(kit: any): any
	return Toon.thing(kit, "cake.doily", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for i = 0, 11 do
			local a = i / 12 * 2 * pi
			card:Fill(Toon.oval(cos(a) * 0.8, sin(a) * 0.8, 0.28, 0.28), k.ink)
		end
		for i = 0, 11 do
			local a = i / 12 * 2 * pi
			card:Fill(Toon.oval(cos(a) * 0.8, sin(a) * 0.8, 0.2, 0.2), 0xFFFFFF)
		end
		card:Fill(Toon.oval(0, 0, 0.84, 0.84), 0xFFFFFF)
		card:Fill(Toon.oval(0, 0, 0.62, 0.62), w.Colour.mix(k.main, 0xFFFFFF, 0.7))
		return card.shape
	end, CARD)
end

-- Its foot at 0. lit: with the flame
local function cake(kit: any, kind: number, mood: string, lit: boolean): any
	return Toon.thing(kit, "cake.c" .. kind .. mood .. (if lit then 1 else 0), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local cream = ({ 0xFFB9D6, 0xFFF3DC, 0xB9E9D0 })[kind]
		card:Line({ { 0, 1.4 }, { 0, 2.0 } }, 0.3, k.ink, 1)
		card:Line({ { 0, 1.4 }, { 0, 2.0 } }, 0.17, 0xFFFFFF, 1)
		for i = 0, 1 do
			card:Line({ { -0.08, 1.6 + i * 0.22 }, { 0.08, 1.7 + i * 0.22 } }, 0.08, k.main, 1)
		end
		if lit then
			local flame = Toon.Brush.smooth(
				{ { 0, 2.1 }, { -0.26, 2.34 }, { -0.12, 2.6 }, { 0.02, 2.9 }, { 0.16, 2.6 }, { 0.26, 2.34 } },
				true,
				3
			)
			card:Rim(flame, 0.08, k.ink)
			card:Fill(flame, 0xFF9A34)
			card:Fill(Toon.oval(0, 2.36, 0.13, 0.17), 0xFFF0A8)
		else
			card:Line({ { 0, 2.04 }, { 0.03, 2.16 } }, 0.07, k.ink, 1)
		end
		local cup = { -0.6, 0.76, 0.6, 0.76, 0.44, 0, -0.44, 0 }
		card:Rim(cup, 0.1, k.ink)
		card:Fill(cup, Pals.bright(w, k.main))
		for i = -1, 1 do
			card:Line({ { i * 0.3, 0.72 }, { i * 0.17, 0.05 } }, 0.05, mix(k.main, k.ink, 0.3), 1)
		end
		local top = Toon.Brush.smooth({
			{ -0.82, 0.74 },
			{ -0.8, 1.04 },
			{ -0.5, 1.2 },
			{ -0.4, 1.46 },
			{ 0, 1.62 },
			{ 0.4, 1.46 },
			{ 0.5, 1.2 },
			{ 0.8, 1.04 },
			{ 0.82, 0.74 },
			{ 0.46, 0.62 },
			{ 0.2, 0.74 },
			{ -0.1, 0.6 },
			{ -0.42, 0.72 },
		}, true, 3)
		card:Rim(top, 0.1, k.ink)
		card:Fill(top, cream)
		card:Fill(Toon.oval(-0.34, 1.36, 0.14, 0.07, 0.6), 0xFFFFFF)
		for i, p in { { -0.62, 0.92 }, { 0.6, 0.96 }, { 0.34, 1.38 }, { -0.12, 1.5 } } do
			card:Line(
				{ { p[1] - 0.05, p[2] - 0.03 }, { p[1] + 0.05, p[2] + 0.04 } },
				0.07,
				({ k.main, k.accent, k.glow, 0x5FC458 })[i],
				1
			)
		end
		Pals.face(card, w, { y = 1.06, size = 0.6, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "cake",
	slot = "steps",
	name = "Make A Wish",
	line = "You blew out the candle. The candle disagrees.",
	set = "surge",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.4, few = 4 })
		state.steps = steps
		state.plates = steps:Make(function()
			return crumbs(kit)
		end)
		state.cakes = steps:Make(function(i)
			local kind = i % 3 + 1
			return Toon.flip(kit, {
				cake(kit, kind, "happy", true),
				cake(kit, kind, "sulk", false),
				cake(kit, kind, "smile", true),
			})
		end)
		state.spot = kit:Point()
		state.smoke = kit:Spray(state.spot, {
			sprite = "smoke",
			n = 12,
			life = { 0.6, 0.9 },
			speed = { 1, 2 },
			size = { { 0, 0.2 }, { 1, 0.7 } },
			see = { { 0, 0.2 }, { 1, 1 } },
			colour = { 0xE6E2F0, 0xFFFFFF },
			from = "up",
			gravity = -3,
		})
		state.light = kit:Spray(state.spot, {
			sprite = "star",
			n = 14,
			life = { 0.3, 0.5 },
			speed = { 3, 6 },
			size = { { 0, 0.42 }, { 1, 0 } },
			colour = { 0xFFD84A, 0xFFFFFF },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.plates, function(one, print)
			local a = print.age
			one:Put(steps:Flat(print, 0.01), V(0.84, 0.84, 0.05) * max(Steps.life(print, 0.12, 0.25), 0.01))
			local up = Ease.pop(a - 0.04, 1.1) * Ease.soft(clamp((print.left - 0.05) / 0.28, 0, 1))
			local out, again = a > 0.42, a > 1.0
			local foot = steps:Up(print, 0, 0, 0)
			local lean = if a > 0.3 and not again then 0.16 * exp(-(a - 0.3) * 4) * print.side else 0
			if out and not print.out then
				print.out = true
				kit:Put(state.spot, foot * CFrame.new(0, 2.0, -0.1))
				state.smoke:Burst(2)
			elseif again and not print.again then
				print.again = true
				kit:Put(state.spot, foot * CFrame.new(0, 2.1, -0.1))
				state.light:Burst(4)
			end
			local wide, tall = Ease.squash(a - 1.0, 0.25)
			state.cakes[print.slot]:Show(
				if again then 3 elseif out then 2 else 1,
				foot * CFrame.Angles(0, 0, lean + (if again then 0.07 * sin(t * 7 + print.id) else 0)),
				V(0.88 * wide, max(0.88 * tall * up, 0.01), 0.3) * clamp(up * 4, 0.01, 1)
			)
		end)
		steps:Rest(state.cakes)
	end,
}
