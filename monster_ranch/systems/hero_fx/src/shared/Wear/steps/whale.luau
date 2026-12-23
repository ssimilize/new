--!native
--[[
	Deep Puddle: it is only a puddle, one would think. Out of it jumps a whale, all of it, looks round, and is gone again. The
	puddle dries up as if nothing had been in it.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, min, max, pi, clamp, exp =
	math.sin, math.cos, math.min, math.max, math.pi, math.clamp, math.exp
local CARD = { line = 0, tones = false }

local function puddle(kit: any, kind: number): any
	return Toon.thing(kit, "whale.puddle" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local function blob(r: number): any
			local points = {}
			for i = 0, 8 do
				local a = i / 9 * 2 * pi
				local q = r * (0.88 + 0.14 * sin(i * 2.4 + kind * 1.7))
				table.insert(points, { cos(a) * q, sin(a) * q })
			end
			return Toon.Brush.smooth(points, true, 3)
		end
		card:Fill(blob(1.12), k.ink)
		card:Fill(blob(1.02), 0x3F9FEA)
		card:Fill(blob(0.72), 0x2A78C8)
		card:Line({ { -0.62, 0.36 }, { -0.36, 0.62 }, { 0, 0.72 } }, { 0.03, 0.1, 0.03 }, 0xDDF4FF, 3)
		return card.shape
	end, CARD)
end

-- It jumps to the left and looks at us; its middle at 0
local function whale(kit: any, mood: string): any
	return Toon.thing(kit, "whale.whale" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local blue, pale = 0x6BA8F5, 0xF2F8FF
		local tail = Toon.Brush.smooth({
			{ 0.86, 0.1 },
			{ 1.24, 0.3 },
			{ 1.24, 0.78 },
			{ 1.52, 0.56 },
			{ 1.84, 0.7 },
			{ 1.66, 0.24 },
			{ 1.36, 0.0 },
			{ 0.9, -0.36 },
		}, true, 3)
		card:Rim(tail, 0.1, k.ink)
		card:Fill(tail, blue)
		local body = Toon.Brush.smooth({
			{ -1.06, 0.0 },
			{ -0.8, 0.66 },
			{ 0, 0.82 },
			{ 0.8, 0.46 },
			{ 1.12, 0.06 },
			{ 0.8, -0.42 },
			{ 0, -0.68 },
			{ -0.8, -0.56 },
		}, true, 3)
		card:Rim(body, 0.1, k.ink)
		card:Fill(body, blue)
		card:Fill(
			Toon.Brush.smooth({
				{ -1.0, -0.12 },
				{ -0.4, -0.16 },
				{ 0.3, -0.2 },
				{ 0.86, -0.22 },
				{ 0.6, -0.5 },
				{ 0, -0.64 },
				{ -0.76, -0.52 },
			}, true, 3),
			pale
		)
		for i = 0, 3 do
			card:Line({ { -0.6 + i * 0.34, -0.3 }, { -0.56 + i * 0.34, -0.54 } }, 0.05, 0xB7CDEB, 1)
		end
		local fin =
			Toon.Brush.smooth({ { 0.1, -0.2 }, { 0.54, -0.16 }, { 0.62, -0.72 }, { 0.3, -0.62 } }, true, 3)
		card:Rim(fin, 0.09, k.ink)
		card:Fill(fin, 0x4F8CE0)
		card:Fill(Toon.oval(-0.3, 0.6, 0.24, 0.08, 0.2), 0xB9D8FF)
		Pals.face(card, w, { x = -0.42, y = 0.16, size = 0.78, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "whale",
	slot = "steps",
	name = "Deep Puddle",
	line = "It looked like a puddle. The whale thought so too.",
	tier = 4,
	channels = {},
	budget = { particles = 36, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.0 })
		state.steps = steps
		state.puddles = steps:Make(function(i)
			return puddle(kit, i % 3 + 1)
		end)
		state.whales = steps:Make(function()
			return Toon.flip(kit, { whale(kit, "open"), whale(kit, "happy") })
		end)
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 36,
			life = { 0.35, 0.65 },
			speed = { 7, 12 },
			size = { { 0, 0.34 }, { 0.6, 0.4 }, { 1, 0 } },
			colour = { 0x6CC8FF, 0xFFFFFF, 0xBFE9FF },
			from = "up",
			gravity = 26,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.2, 0)))
			state.drops:Burst(6)
		end
		steps:Each(state.puddles, function(one, print)
			local a = print.age
			local splash = 0.12 * exp(-max(a - 1.02, 0) * 6) * sin(max(a - 1.02, 0) * 22)
			one:Put(
				steps:Flat(print, 0.01),
				V(1 + splash, 1 + splash, 0.05) * max(Steps.life(print, 0.16, 0.5), 0.01)
			)
			-- A bow out of the water and into it: nose first both times.
			local s = (a - 0.12) / 0.9
			if s > 0 and s < 1 then
				local high = 2.5 * Ease.hop(s) - 0.7
				local turn = -0.95 + 1.9 * Ease.soft(s)
				local near = clamp(min(s, 1 - s) * 7, 0.01, 1)
				state.whales[print.slot]:Show(
					if s < 0.5 then 1 else 2,
					steps:Up(print, 0, high, 0)
						* CFrame.new(0.5 * (1 - 2 * s) * -1, 0, 0)
						* CFrame.Angles(0, 0, turn),
					V(0.86, 0.86, 0.3) * near
				)
			else
				state.whales[print.slot]:Hide()
				if s >= 1 and not print.wet then
					print.wet = true
					kit:Put(state.spot, CFrame.new(print.place + V(0, 0.2, 0)))
					state.drops:Burst(6)
				end
			end
		end)
		steps:Rest(state.whales)
	end,
}
