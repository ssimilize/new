--!native
--[[
	Five More Minutes: she walks on pillows, and pillows sleep. Trodden on, one goes flat, loses a few feathers, opens an eye,
	finds that it was only her, and goes on snoring.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max, exp, cos = math.sin, math.clamp, math.max, math.exp, math.cos

-- Its lower side at 0. kind 1 stripes, 2 dots, 3 hearts
local function pillow(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "pillow." .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local colour = ({ k.accent, k.main, k.glow })[kind]
		local shape = Toon.Brush.smooth({
			{ -1.12, -0.04 },
			{ -0.98, 0.5 },
			{ -1.14, 1.06 },
			{ -0.5, 0.98 },
			{ 0, 1.04 },
			{ 0.5, 0.98 },
			{ 1.14, 1.06 },
			{ 0.98, 0.5 },
			{ 1.12, -0.04 },
			{ 0.5, 0.04 },
			{ 0, -0.02 },
			{ -0.5, 0.04 },
		}, true, 3)
		card:Rim(shape, 0.1, k.ink)
		card:Fill(shape, mix(colour, k.white, 0.35))
		if kind == 1 then
			for i = -2, 2 do
				card:Line({ { i * 0.38, 0.92 }, { i * 0.36, 0.1 } }, 0.12, colour, 1)
			end
		else
			for _, p in { { -0.72, 0.78 }, { 0.72, 0.78 }, { -0.74, 0.22 }, { 0.74, 0.22 }, { 0, 0.88 } } do
				card:Fill(Toon.oval(p[1], p[2], 0.11, 0.11), if kind == 2 then colour else k.white)
			end
		end
		card:Fill(Toon.oval(0, 0.46, 0.56, 0.36), mix(colour, k.white, 0.72))
		for side = -1, 1, 2 do
			for v = 0, 1 do
				card:Fill(Toon.oval(side * 1.16, v * 1.06, 0.16, 0.16), k.ink)
				card:Fill(Toon.oval(side * 1.16, v * 1.06, 0.1, 0.1), k.glow)
			end
		end
		Pals.face(card, w, { y = 0.48, size = 0.86, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function snore(kit: any): any
	return Toon.thing(kit, "pillow.z", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local line = { { -0.36, 0.4 }, { 0.36, 0.4 }, { -0.36, -0.4 }, { 0.36, -0.4 } }
		for i = 1, 3 do
			card:Line({ line[i], line[i + 1] }, 0.4, k.ink, 1)
		end
		for i = 1, 3 do
			card:Line({ line[i], line[i + 1] }, 0.19, 0xFFFFFF, 1)
		end
		return card.shape
	end, CARD)
end

return {
	id = "pillow",
	slot = "steps",
	name = "Five More Minutes",
	line = "Soft underfoot. Please do not wake it properly.",
	set = "shadowking",
	tier = 2,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 36, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, pillows = {}, snores = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.4 })
		for i = 1, state.steps.most do
			local kind = i % 3 + 1
			state.pillows[i] = Toon.flip(
				kit,
				{ pillow(kit, kind, "oh"), pillow(kit, kind, "sulk"), pillow(kit, kind, "sleep") }
			)
			state.snores[i] = snore(kit)
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.feathers = kit:Spray(state.spot, {
			sprite = "feather",
			n = 26,
			life = { 0.9, 1.5 },
			speed = { 5, 9 },
			size = { { 0, 0 }, { 0.3, 0.46 }, { 0.8, 0.42 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFF1D6 },
			from = "ball",
			gravity = 4,
			drag = 2.5,
			spin = { -140, 140 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.5, 0)))
			state.feathers:Burst(4)
		end
		steps:Each(state.pillows, function(one, print)
			local a = print.age
			local go = Ease.soft(clamp(print.left / 0.35, 0, 1))
			local flat = exp(-a * 5.5) * cos(a * 17)
			local asleep = a > 0.95
			local breath = if asleep then 0.07 * sin((a - 0.95) * 5) else 0
			local wide = (1 + 0.35 * flat - breath * 0.4) * clamp(a / 0.05, 0.02, 1) * go
			local tall = (1 - 0.8 * flat + breath) * go
			local foot = steps:Up(print, print.side * -0.1, 0, 0)
				* CFrame.Angles(0, 0, 0.08 * (print.id % 3 - 1))
			one:Show(
				if a < 0.45 then 1 elseif not asleep then 2 else 3,
				foot,
				V(max(wide, 0.02), max(tall, 0.02), 0.3) * 0.86
			)
			local z = state.snores[print.slot]
			local s = (a - 1.05) / 0.9
			if s > 0 and s < 1 then
				z:Put(
					foot
						* CFrame.new(-0.7 - 0.4 * s, 0.95 + 1.1 * s, -0.1)
						* CFrame.Angles(0, 0, 0.3 * sin(s * 7)),
					V(1, 1, 0.3) * (0.2 + 0.42 * s) * clamp((1 - s) * 4, 0, 1)
				)
			else
				z:Hide()
			end
		end)
		steps:Rest(state.snores)
	end,
}
