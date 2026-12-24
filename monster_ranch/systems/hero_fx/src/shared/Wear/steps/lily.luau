--!native
--[[
	Stepping Stones: a leaf lies on the water wherever she puts her foot, and somebody was asleep on it. The frog goes up, the frog
	comes down, and beside the leaf, of course.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, max, pi, clamp = math.sin, math.cos, math.max, math.pi, math.clamp
local CARD = { line = 0, tones = false }

local function leaf(kit: any, kind: number): any
	return Toon.thing(kit, "lily.leaf" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 1.24, 1.24), 0x9FDDFB)
		card:Fill(Toon.oval(0, 0, 1.12, 1.12), 0x5CB8F2)
		local path = { 0, 0 }
		for i = 0, 14 do
			local a = 0.3 + i / 14 * (2 * pi - 0.6)
			table.insert(path, sin(a) * 0.92)
			table.insert(path, -cos(a) * 0.92)
		end
		card:Rim(path, 0.09, k.ink)
		card:Fill(path, 0x4DB85A)
		for i = 0, 4 do
			local a = 0.7 + i * 1.22
			card:Line({ { 0, 0 }, { sin(a) * 0.74, -cos(a) * 0.74 } }, { 0.09, 0.03 }, 0x8BDD74, 1)
		end
		if kind == 1 then
			-- A flower on the edge.
			for i = 0, 5 do
				local a = i / 6 * 2 * pi
				card:Fill(Toon.oval(0.5 + cos(a) * 0.24, 0.42 + sin(a) * 0.24, 0.21, 0.15, a), k.ink)
			end
			for i = 0, 5 do
				local a = i / 6 * 2 * pi
				card:Fill(
					Toon.oval(0.5 + cos(a) * 0.23, 0.42 + sin(a) * 0.23, 0.16, 0.1, a),
					w.Colour.mix(k.accent, 0xFFFFFF, 0.45)
				)
			end
			card:Fill(Toon.oval(0.5, 0.42, 0.13, 0.13), k.glow)
		end
		return card.shape
	end, CARD)
end

-- Feet at -0.7. 1 asleep, 2 in the air, 3 out of the water to its nose
local function frog(kit: any, step: number): any
	return Toon.thing(kit, "lily.frog" .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local green, pale, dark = 0x7FD968, 0xE4F7C8, 0x4FAE48
		if step == 3 then
			card:Fill(Toon.oval(0, -0.34, 1.02, 0.3), 0xDDF4FF)
			card:Fill(Toon.oval(0, -0.36, 0.86, 0.22), 0x5CB8F2)
			Pals.head(card, w, { kind = "frog", y = 0.1, size = 0.66, mood = "sulk", ink = k.ink })
			card:Fill(
				Toon.Brush.smooth({
					{ -0.8, -0.3 },
					{ -0.4, -0.2 },
					{ 0, -0.3 },
					{ 0.4, -0.2 },
					{ 0.8, -0.3 },
					{ 0.6, -0.56 },
					{ -0.6, -0.56 },
				}, true, 3),
				0x5CB8F2
			)
			return card.shape
		end
		for side = -1, 1, 2 do
			if step == 1 then
				local leg = Toon.oval(side * 0.56, -0.5, 0.36, 0.24)
				card:Rim(leg, 0.08, k.ink)
				card:Fill(leg, dark)
			else
				local leg = {
					{ side * 0.4, -0.4 },
					{ side * 0.86, -0.62 },
					{ side * 0.7, -1.06 },
					{ side * 1.0, -1.14 },
				}
				card:Line(leg, 0.3, k.ink, 2)
				card:Line(leg, 0.16, dark, 2)
				local hand = { { side * 0.44, -0.04 }, { side * 0.86, 0.2 }, { side * 0.98, 0.56 } }
				card:Line(hand, 0.28, k.ink, 2)
				card:Line(hand, 0.14, green, 2)
			end
		end
		local body = Pals.box(-0.52, -0.66, 0.52, 0.12, 0.36)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, green)
		card:Fill(Toon.oval(0, -0.34, 0.32, 0.26), pale)
		Pals.head(
			card,
			w,
			{ kind = "frog", y = 0.36, size = 0.64, mood = if step == 1 then "sleep" else "oh", ink = k.ink }
		)
		return card.shape
	end, CARD)
end

return {
	id = "lily",
	slot = "steps",
	name = "Stepping Stones",
	line = "Every leaf had somebody asleep on it. Had.",
	set = "foxlantern",
	tier = 3,
	channels = { "accent", "glow" },
	budget = { particles = 28, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.3 })
		state.steps = steps
		state.leaves = steps:Make(function(i)
			return leaf(kit, i % 2 + 1)
		end)
		state.frogs = steps:Make(function()
			return Toon.flip(kit, { frog(kit, 1), frog(kit, 2), frog(kit, 3) })
		end)
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 28,
			life = { 0.35, 0.6 },
			speed = { 6, 10 },
			size = { { 0, 0.32 }, { 0.6, 0.36 }, { 1, 0 } },
			colour = { 0x6CC8FF, 0xFFFFFF, 0xBFE9FF },
			from = "up",
			gravity = 24,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.leaves, function(one, print)
			local size = Steps.life(print, 0.12, 0.35)
			local a = print.age
			one:Put(
				steps:Flat(print, 0.01) * CFrame.Angles(0, 0, print.id * 2.4 + 0.1 * sin(t * 2 + print.id)),
				V(1.02, 1.02, 0.05) * max(size, 0.01)
			)
			-- Up as soon as she treads on it, two turns, and into the water on the other side.
			local s = clamp((a - 0.03) / 0.62, 0, 1)
			local out = -print.side * 1.35 * s
			local wet = a - 0.66
			if wet < 0 then
				state.frogs[print.slot]:Show(
					if a < 0.05 then 1 else 2,
					steps:Up(print, out, 0.66 + 2.0 * Ease.hop(s) - 0.5 * Ease.into(s), 0)
						* CFrame.Angles(0, 0, print.side * 2 * pi * Ease.soft(s)),
					V(0.88, 0.88, 0.3) * max(clamp(a * 14, 0, 1), 0.01)
				)
			else
				if not print.wet then
					print.wet = true
					kit:Put(state.spot, steps:Up(print, out, 0.2, 0))
					state.drops:Burst(7)
				end
				local up = Ease.pop(wet - 0.12, 0.8) * Ease.soft(clamp((print.left - 0.05) / 0.3, 0, 1))
				state.frogs[print.slot]:Show(
					3,
					steps:Up(print, out, 0.32 + 0.05 * sin(t * 4 + print.id), 0),
					V(0.86, 0.86 * max(up, 0.01), 0.3) * clamp(up * 3, 0.01, 1)
				)
			end
		end)
		steps:Rest(state.frogs)
	end,
}
