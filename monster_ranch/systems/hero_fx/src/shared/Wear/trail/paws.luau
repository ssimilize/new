--!native
--[[
	It Was Not Me: a cat walks after her through the sky with one paw in a pot of paint, whistles, and looks as if nothing had
	happened. Behind it there is a row of prints from here to the horizon.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max, floor, pi = math.sin, math.abs, math.min, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

local function print(kit: any, kind: number): any
	return Toon.thing(kit, "paws.print" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ k.main, k.accent, k.glow })[kind]
		local shapes = {
			Toon.Brush.smooth({
				{ 0, 0.02 },
				{ 0.42, -0.18 },
				{ 0.5, -0.6 },
				{ 0.2, -0.78 },
				{ 0, -0.66 },
				{ -0.2, -0.78 },
				{ -0.5, -0.6 },
				{ -0.42, -0.18 },
			}, true, 3),
		}
		for i, p in { { -0.62, 0.1 }, { -0.24, 0.5 }, { 0.24, 0.5 }, { 0.62, 0.1 } } do
			shapes[i + 1] = Toon.oval(p[1], p[2], 0.2, 0.27, -p[1] * 0.5)
		end
		-- A drop that did not want to stay.
		shapes[6] = Toon.oval(0.78, -0.72, 0.11, 0.11)
		for _, shape in shapes do
			card:Rim(shape, 0.1, k.ink)
		end
		for _, shape in shapes do
			card:Fill(shape, colour)
		end
		card:Fill(Toon.oval(-0.22, -0.3, 0.1, 0.07, 0.5), w.Colour.mix(colour, 0xFFFFFF, 0.7))
		return card.shape
	end, CARD)
end

-- It walks towards us; its feet at -1. step 1 the pot is up, 2 the pot is down
local function cat(kit: any, step: number, mood: string): any
	return Toon.thing(kit, "paws.cat" .. step .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat, dark = 0x9AA0B8, 0x6E7490
		local tail = { { 0.3, -0.3 }, { 0.92, -0.2 }, { 0.94, 0.5 }, { 1.24, 0.84 } }
		card:Line(tail, 0.32, k.ink, 4)
		card:Line(tail, 0.18, dark, 4)
		card:Fill(Toon.oval(1.2, 0.8, 0.13, 0.15), k.main)
		local left = if step == 1 then -0.98 else -0.78
		card:Line({ { 0.28, -0.4 }, { 0.32, left } }, 0.4, k.ink, 1)
		card:Line({ { 0.28, -0.4 }, { 0.32, left } }, 0.25, coat, 1)
		card:Fill(Toon.oval(0.32, left + 0.02, 0.19, 0.12), 0xFFFFFF)
		-- The pot.
		local y = if step == 1 then -0.62 else -0.82
		card:Line({ { -0.3, -0.36 }, { -0.36, y } }, 0.4, k.ink, 1)
		card:Line({ { -0.3, -0.36 }, { -0.36, y } }, 0.25, coat, 1)
		local pot = { -0.74, y + 0.18, 0.02, y + 0.18, -0.04, y - 0.3, -0.68, y - 0.3 }
		card:Rim(pot, 0.09, k.ink)
		card:Fill(pot, k.metal)
		local run = Toon.Brush.smooth({
			{ -0.76, y + 0.24 },
			{ 0.04, y + 0.24 },
			{ 0.0, y + 0.04 },
			{ -0.2, y + 0.1 },
			{ -0.36, y - 0.14 },
			{ -0.5, y + 0.08 },
			{ -0.72, y + 0.02 },
		}, true, 3)
		card:Rim(run, 0.05, k.ink)
		card:Fill(run, k.main)
		local body = Pals.box(-0.5, -0.66, 0.5, 0.3, 0.4)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, -0.24, 0.3, 0.32), 0xF3F4FA)
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.5, -0.12, 0.17, 0.3, side * 0.3), k.ink)
			card:Fill(Toon.oval(side * 0.5, -0.12, 0.1, 0.22, side * 0.3), coat)
		end
		Pals.head(card, w, { kind = "cat", y = 0.62, size = 0.76, mood = mood, coat = coat, ink = k.ink })
		-- And a dab on its nose, which gives it away.
		card:Fill(Toon.oval(0.36, 0.98, 0.17, 0.12, 0.4), k.main)
		return card.shape
	end, CARD)
end

return {
	id = "paws",
	slot = "trail",
	name = "It Was Not Me",
	line = "Somebody has walked through the paint. Nobody has seen anything, says the cat.",
	set = "shadowking",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 16, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, prints = {} }
		state.wake = Wake.new(kit, { every = 1.15, long = if kit.own then 20 else 15, flow = 9, from = 2 })
		for i = 1, if kit.own then 21 else 15 do
			state.prints[i] = print(kit, i % 3 + 1)
			if i % 8 == 0 then
				Toon.rest()
			end
		end
		state.cat = Toon.flip(
			kit,
			{ cat(kit, 1, "smile"), cat(kit, 2, "smile"), cat(kit, 1, "oh"), cat(kit, 2, "oh") }
		)
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 16,
			rate = 9,
			life = { 0.5, 0.8 },
			speed = { 2, 5 },
			size = { { 0, 0.32 }, { 0.7, 0.3 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.accent },
			from = "ball",
			gravity = 16,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local cat_ = 1.9
		wake:Each(state.prints, function(one, mark, share)
			local since = mark.s - (cat_ - 0.2) * scale
			if since < 0 then
				one:Hide()
				return
			end
			-- Pressed on where the cat has just been.
			local fresh = Ease.pop(since / (1.6 * scale), 0.8)
			local side = if mark.id % 2 == 0 then 1 else -1
			one:Put(
				wake:At(mark.s)
					* CFrame.new(-side * 0.55 * scale, 0, -0.04)
					* CFrame.Angles(0, 0, side * -0.16),
				V(0.66, 0.66, 0.3) * max(min(share, 1) * fresh, 0.01) * scale
			)
		end)
		local size = wake:Seat(cat_)
		if size > 0 then
			local walk = t * 5.4
			local step = floor(walk) % 2 + 1
			-- Every few seconds somebody looks at it.
			local caught = t % 4.2 > 3.1
			local own = wake:Upright(
				cat_ * scale,
				0.14 * sin(walk * pi / 2) * scale,
				0.1 * abs(sin(walk * pi)) * scale
			) * CFrame.new(0, 0, -0.24) * CFrame.Angles(0, 0, 0.09 * sin(walk * pi / 2))
			state.cat:Show(
				if caught then step + 2 else step,
				own,
				V(1.08, 1.08 * (1 + 0.04 * sin(walk * pi)), 0.3) * size
			)
			kit:Put(state.spot, own * CFrame.new(0.4 * scale, -0.8 * scale, 0))
			state.drops:Rate(1)
		else
			state.cat:Hide()
			state.drops:Rate(0)
		end
	end,
}
