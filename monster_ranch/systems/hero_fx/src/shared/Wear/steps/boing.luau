--!native
--[[
	Boing: mushrooms shoot up behind her heel, wobble like jelly, and in turn send up a smaller one that has not been told how
	one lands.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max, exp, cos = math.sin, math.clamp, math.max, math.exp, math.cos

local function shroom(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "boing." .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local colour = ({ k.main, k.accent, k.glow })[kind]
		local foot = Toon.Brush.smooth({
			{ -0.5, 0 },
			{ -0.46, 0.5 },
			{ -0.48, 0.9 },
			{ 0.48, 0.9 },
			{ 0.46, 0.5 },
			{ 0.5, 0 },
			{ 0, -0.08 },
		}, true, 3)
		card:Rim(foot, 0.09, k.ink)
		card:Fill(foot, 0xFFF1D6)
		card:Fill({ -0.46, 0.74, 0.46, 0.74, 0.48, 0.9, -0.48, 0.9 }, 0xE8CFA6)
		local hat = Toon.Brush.smooth({
			{ -0.92, 0.72 },
			{ -0.8, 1.22 },
			{ -0.4, 1.58 },
			{ 0, 1.68 },
			{ 0.4, 1.58 },
			{ 0.8, 1.22 },
			{ 0.92, 0.72 },
			{ 0, 0.62 },
		}, true, 3)
		card:Rim(hat, 0.1, k.ink)
		card:Fill(hat, colour)
		card:Fill(
			Toon.Brush.smooth({ { -0.8, 0.78 }, { 0, 0.68 }, { 0.8, 0.78 }, { 0, 0.88 } }, true, 3),
			mix(colour, k.ink, 0.25)
		)
		for _, p in { { -0.5, 1.26, 0.17 }, { 0.12, 1.46, 0.15 }, { 0.58, 1.12, 0.14 } } do
			card:Fill(Toon.oval(p[1], p[2], p[3], p[3] * 0.85), 0xFFFFFF)
		end
		Pals.face(card, w, { y = 0.38, size = 0.8, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "boing",
	slot = "steps",
	name = "Boing",
	line = "Mushrooms, freshly sprung.",
	tier = 1,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, big = {}, small = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.2 })
		for i = 1, state.steps.most do
			local kind = i % 3 + 1
			state.big[i] = Toon.flip(kit, { shroom(kit, kind, "oh"), shroom(kit, kind, "happy") })
			state.small[i] = shroom(kit, kind % 3 + 1, "open")
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.spores = kit:Spray(state.spot, {
			sprite = "puff",
			n = 26,
			life = { 0.4, 0.8 },
			speed = { 2, 5 },
			size = { { 0, 0.2 }, { 0.4, 0.4 }, { 1, 0 } },
			colour = { 0xFFF1D6, 0xFFFFFF, kit.colours.glow },
			from = "up",
			gravity = 3,
			drag = 2,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.4, 0)))
			state.spores:Burst(5)
		end
		steps:Each(state.big, function(one, print)
			local a = print.age
			local go = Ease.soft(clamp(print.left / 0.3, 0, 1))
			-- Up, far too long, too short, too long ... and a second time when the small one lands on it.
			local shake = exp(-a * 4) * cos(a * 21)
			local b = a - 0.92
			if b > 0 then
				shake += 0.8 * exp(-b * 5) * cos(b * 22 + 0.4)
			end
			local tall = (1 - 0.75 * shake) * go
			local wide = (1 + 0.4 * shake) * go * clamp(a / 0.05, 0, 1)
			local size = 0.86 + 0.2 * (print.id % 3) / 2
			local foot = steps:Up(print, print.side * -0.15, 0, 0)
				* CFrame.Angles(0, 0, 0.16 * exp(-a * 1.4) * sin(a * 13) * print.side)
			one:Show(
				if a < 0.3 or b > 0 and b < 0.25 then 1 else 2,
				foot,
				V(max(wide, 0.02), max(tall, 0.02), 0.3) * size
			)
			local small = state.small[print.slot]
			local s = clamp((a - 0.1) / 0.82, 0, 1)
			if s > 0 and s < 1 then
				small:Put(
					foot
						* CFrame.new(0, 1.5 * size * tall + 2.2 * Ease.hop(s), -0.1)
						* CFrame.new(0, 0.4, 0)
						* CFrame.Angles(0, 0, print.side * 2 * math.pi * s)
						* CFrame.new(0, -0.4, 0),
					0.48 * clamp(s * 6, 0, 1)
				)
			elseif s >= 1 then
				-- It stays up there and is proud.
				small:Put(
					foot * CFrame.new(0, 1.56 * size * tall, -0.1),
					V(max(wide, 0.02), max(tall, 0.02), 0.3) * 0.48
				)
			else
				small:Hide()
			end
		end)
		steps:Rest(state.small)
	end,
}
