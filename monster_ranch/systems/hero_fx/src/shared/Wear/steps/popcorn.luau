--!native
--[[
	Hot Pan: under her shoes the ground is just hot enough. A small, angry grain of corn trembles, trembles, and is suddenly
	white, large and in the very best of moods.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, max, pi, clamp = math.sin, math.max, math.pi, math.clamp
local CARD = { line = 0, tones = false }

-- 1 the grain, 2 and 3 what becomes of it
local function corn(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "popcorn.c" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if kind == 1 then
			local grain = Toon.Brush.smooth({
				{ 0, 0.72 },
				{ -0.42, 0.44 },
				{ -0.62, -0.14 },
				{ -0.36, -0.56 },
				{ 0, -0.62 },
				{ 0.36, -0.56 },
				{ 0.62, -0.14 },
				{ 0.42, 0.44 },
			}, true, 3)
			card:Rim(grain, 0.11, k.ink)
			card:Fill(grain, 0xFFC02E)
			card:Fill(
				Toon.Brush.smooth({ { 0, 0.68 }, { -0.28, 0.44 }, { 0, 0.32 }, { 0.28, 0.44 } }, true, 3),
				0xFFE9A8
			)
			Pals.face(card, w, { y = -0.06, size = 0.64, mood = mood, ink = k.ink })
			return card.shape
		end
		local balls = if kind == 2
			then {
				{ -0.52, 0.1, 0.52 },
				{ 0.5, 0.2, 0.5 },
				{ 0.02, 0.56, 0.52 },
				{ -0.3, -0.42, 0.42 },
				{ 0.36, -0.4, 0.46 },
			}
			else {
				{ -0.42, 0.42, 0.5 },
				{ 0.44, 0.44, 0.46 },
				{ 0.62, -0.18, 0.42 },
				{ -0.62, -0.2, 0.44 },
				{ 0, -0.46, 0.5 },
			}
		for _, b in balls do
			card:Fill(Toon.oval(b[1], b[2], b[3] + 0.1, b[3] + 0.1), k.ink)
		end
		for i, b in balls do
			card:Fill(Toon.oval(b[1], b[2], b[3], b[3]), 0xFFF9E8)
			card:Fill(
				Toon.oval(b[1] + 0.05, b[2] - b[3] * 0.62, b[3] * 0.6, b[3] * 0.24),
				if i % 2 == 0 then 0xFFE3A0 else 0xFFD070
			)
		end
		card:Fill(Toon.oval(0, 0.04, 0.6, 0.48), 0xFFF9E8)
		Pals.face(card, w, { y = 0.12, size = 0.74, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function pan(kit: any): any
	return Toon.thing(kit, "popcorn.pan", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 0.98, 0.98), k.ink)
		card:Fill(Toon.oval(0, 0, 0.86, 0.86), 0xFF8A3C)
		card:Fill(Toon.oval(0, 0, 0.6, 0.6), 0xFFB84A)
		card:Fill(Toon.oval(0, 0, 0.32, 0.32), 0xFFE58A)
		return card.shape
	end, CARD)
end

return {
	id = "popcorn",
	slot = "steps",
	name = "Hot Pan",
	line = "Angry, angry, angry, pop, happy.",
	set = "streamcat",
	tier = 2,
	channels = { "glow" },
	budget = { particles = 32, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.2 })
		state.steps = steps
		state.pans = steps:Make(function()
			return pan(kit)
		end)
		state.corn = steps:Make(function(i)
			return Toon.flip(
				kit,
				{ corn(kit, 1, "grr"), corn(kit, i % 2 + 2, "open"), corn(kit, i % 2 + 2, "happy") }
			)
		end)
		state.spot = kit:Point()
		state.small = kit:Spray(state.spot, {
			sprite = "puff",
			n = 32,
			life = { 0.5, 0.8 },
			speed = { 7, 12 },
			size = { { 0, 0.2 }, { 0.15, 0.5 }, { 0.85, 0.46 }, { 1, 0 } },
			colour = { 0xFFF9E8, 0xFFE3A0 },
			from = "up",
			gravity = 26,
			spin = { -300, 300 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.pans, function(one, print)
			local a = print.age
			local heat = Ease.soft(clamp(a / 0.1, 0, 1)) * Ease.soft(clamp((print.left - 0.9) / 0.6, 0, 1))
			one:Put(steps:Flat(print, 0.01), V(0.86, 0.86, 0.05) * max(heat, 0.01))
			local b = a - 0.3
			if b < 0 then
				local tremble = 0.09 * sin(t * 46) * clamp(a / 0.3, 0, 1)
				local fat = 1 + 0.25 * clamp(a / 0.3, 0, 1) ^ 3
				state.corn[print.slot]:Show(
					1,
					steps:Up(print, tremble, 0.52, 0) * CFrame.Angles(0, 0, tremble),
					V(0.7, 0.7, 0.3) * max(clamp(a * 14, 0, 1), 0.01) * fat
				)
				return
			end
			if not print.popped then
				print.popped = true
				kit:Put(state.spot, CFrame.new(print.place + V(0, 0.6, 0)))
				state.small:Burst(6)
			end
			-- Up, over, down, and one small jump more.
			local s, r = clamp(b / 0.5, 0, 1), clamp((b - 0.5) / 0.26, 0, 1)
			local wide, tall = Ease.squash(b - 0.76, 0.35)
			local go = Ease.soft(clamp(print.left / 0.3, 0, 1))
			state.corn[print.slot]:Show(
				if b < 0.5 then 2 else 3,
				steps:Up(print, print.side * 0.22 * s, 0.66 + 1.9 * Ease.hop(s) + 0.4 * Ease.hop(r), 0)
					* CFrame.Angles(0, 0, print.side * 2 * pi * s + 0.08 * sin(t * 5 + print.id)),
				V(wide, tall, 0.3) * 0.86 * max(Ease.pop(b * 1.6 + 0.12, 1) * go, 0.01)
			)
		end)
		steps:Rest(state.corn)
	end,
}
