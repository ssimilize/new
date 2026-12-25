--!native
--[[
	Some Assembly: a heap, a ball, another ball, a hat. The head comes down last and always lands the wrong way round; it has to
	turn itself. By then you are gone and it waves at nobody.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, max, pi, clamp = math.sin, math.max, math.pi, math.clamp
local CARD = { line = 0, tones = false }

local SNOW, BLUE = 0xFFFFFF, 0xCFE4F8

local function ball(kit: any, kind: number): any
	return Toon.thing(kit, "snowman.ball" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if kind == 2 then
			-- The upper one brings its arms along.
			for side = -1, 1, 2 do
				card:Line({ { side * 0.4, 0.1 }, { side * 0.98, 0.4 } }, 0.16, k.ink, 1)
				card:Line({ { side * 0.8, 0.31 }, { side * 0.86, 0.62 } }, 0.12, k.ink, 1)
				card:Line({ { side * 0.4, 0.1 }, { side * 0.98, 0.4 } }, 0.07, 0x9A6238, 1)
			end
		end
		local r = if kind == 1 then 0.78 else 0.58
		card:Fill(Toon.oval(0, 0, r + 0.1, r * 0.9 + 0.1), k.ink)
		card:Fill(Toon.oval(0, 0, r, r * 0.9), BLUE)
		card:Fill(Toon.oval(-0.05, 0.08, r * 0.86, r * 0.76), SNOW)
		for i = -1, if kind == 1 then 0 else 1 do
			card:Fill(Toon.oval(0, i * 0.26, 0.08, 0.08), k.ink)
		end
		if kind == 2 then
			-- A scarf on the top of it.
			local scarf = Pals.box(-0.48, 0.32, 0.48, 0.6, 0.12)
			card:Rim(scarf, 0.08, k.ink)
			card:Fill(scarf, k.main)
			local tail = { 0.2, 0.4, 0.5, 0.36, 0.62, -0.22, 0.32, -0.26 }
			card:Rim(tail, 0.07, k.ink)
			card:Fill(tail, k.main)
		end
		return card.shape
	end, CARD)
end

local function head(kit: any, mood: string): any
	return Toon.thing(kit, "snowman.head" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 0.62, 0.56), k.ink)
		card:Fill(Toon.oval(0, 0, 0.52, 0.46), BLUE)
		card:Fill(Toon.oval(-0.03, 0.05, 0.46, 0.4), SNOW)
		Pals.face(card, w, { y = 0.08, size = 0.5, mood = mood, ink = k.ink })
		local nose = { -0.06, 0.1, 0.08, -0.06, -0.5, -0.1 }
		card:Rim(nose, 0.06, k.ink)
		card:Fill(nose, 0xFF8A34)
		card:Fill(Pals.box(-0.6, 0.38, 0.6, 0.54, 0.07), k.ink)
		local hat = Pals.box(-0.38, 0.44, 0.38, 1.0, 0.1)
		card:Rim(hat, 0.08, k.ink)
		card:Fill(hat, 0x4A4470)
		card:Fill({ -0.38, 0.52, 0.38, 0.52, 0.38, 0.66, -0.38, 0.66 }, k.glow)
		return card.shape
	end, CARD)
end

return {
	id = "snowman",
	slot = "steps",
	name = "One More Head",
	line = "Heap, ball, ball, head. The head is always the last to know.",
	set = "cometunit",
	tier = 3,
	channels = { "main", "glow" },
	budget = { particles = 28, parts = 40, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.5 })
		state.steps = steps
		state.low = steps:Make(function()
			return ball(kit, 1)
		end)
		state.high = steps:Make(function()
			return ball(kit, 2)
		end)
		state.heads = steps:Make(function()
			return Toon.flip(kit, { head(kit, "oh"), head(kit, "happy") })
		end)
		state.spot = kit:Point()
		state.snow = kit:Spray(state.spot, {
			sprite = "puff",
			n = 28,
			life = { 0.35, 0.65 },
			speed = { 5, 9 },
			size = { { 0, 0.3 }, { 0.4, 0.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xDCEEFF },
			from = "ring",
			drag = 3,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.3, 0)))
			state.snow:Burst(6)
		end
		steps:Each(state.low, function(one, print)
			local a = print.age
			local foot = steps:Up(print, 0, 0, 0)
			-- At the end it melts, from below.
			local melt = 1 - Ease.soft(clamp(print.left / 0.4, 0, 1))
			local function fall(from: number, high: number): number
				local s = clamp((a - from) / 0.2, 0, 1)
				return high * (1 - s * s)
			end
			local rise = Ease.pop(a * 1.4, 1)
			local w1, h1 = Ease.squash(a - 0.32, 0.3)
			one:Put(
				foot * CFrame.new(0, 0.6 * rise * (1 - 0.8 * melt), 0),
				V(0.92 * w1 * (1 + 0.3 * melt), max(0.92 * h1 * rise * (1 - melt), 0.01), 0.3)
			)
			local w2, h2 = Ease.squash(a - 0.52, 0.3)
			local at2 = (1.42 + fall(0.12, 2.4)) * (1 - 0.85 * melt)
			state.high[print.slot]:Put(
				foot
					* CFrame.new(0, at2, -0.05)
					* CFrame.Angles(0, 0, if a > 1 then 0.09 * sin(t * 10) else 0),
				V(0.92 * w2, max(0.92 * h2 * (1 - melt), 0.01), 0.3) * clamp((a - 0.1) * 12, 0.01, 1)
			)
			local s = clamp((a - 0.72) / 0.3, 0, 1)
			local at3 = (2.2 + fall(0.32, 3) + 0.5 * Ease.hop(s)) * (1 - 0.85 * melt)
			state.heads[print.slot]:Show(
				if a < 0.95 then 1 else 2,
				foot
					* CFrame.new(0, at3, -0.1)
					* CFrame.Angles(
						0,
						0,
						pi * print.side * (1 - Ease.soft(s))
							+ (if a > 1 then 0.1 * sin(t * 7 + print.id) else 0)
					),
				V(0.92, max(0.92 * (1 - 0.6 * melt), 0.01), 0.3)
					* clamp((a - 0.3) * 12, 0.01, 1)
					* max(1 - melt, 0.01)
			)
		end)
		steps:Rest(state.high)
		steps:Rest(state.heads)
	end,
}
