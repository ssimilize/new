--!native
--[[
	Lost And Found: every step opens a manhole, and in it lives an octopus who has something of yours. One boot, one umbrella, one
	fish that is not yours. It would like a receipt.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, max, pi, clamp = math.sin, math.max, math.pi, math.clamp
local CARD = { line = 0, tones = false }

local SKIN, DEEP, PALE = 0xB98AF0, 0x8A5BC8, 0xE2CCFF

local function hole(kit: any): any
	return Toon.thing(kit, "octopus.hole", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 1.0, 1.0), k.ink)
		card:Fill(Toon.oval(0, 0, 0.9, 0.9), k.metal)
		card:Fill(Toon.oval(0, 0, 0.72, 0.72), k.ink)
		card:Fill(Toon.oval(0, -0.08, 0.6, 0.56), 0x3E3560)
		return card.shape
	end, CARD)
end

local function lid(kit: any): any
	return Toon.thing(kit, "octopus.lid", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 0.86, 0.86), k.ink)
		card:Fill(Toon.oval(0, 0, 0.76, 0.76), k.metal)
		card:Fill(Toon.oval(0, 0, 0.6, 0.6), w.Colour.mix(k.metal, k.ink, 0.25))
		for i = -1, 1 do
			card:Line({ { i * 0.3, -0.36 }, { i * 0.3, 0.36 } }, 0.1, k.ink, 1)
		end
		return card.shape
	end, CARD)
end

-- Its middle at 0; it looks out down to -0.8. What it holds: 1 a boot, 2 an umbrella, 3 a fish
local function octopus(kit: any, kind: number, step: number): any
	return Toon.thing(kit, "octopus.o" .. kind .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local function arm(points: any)
			card:Line(points, { 0.42, 0.36, 0.2 }, k.ink, 4)
			card:Line(points, { 0.27, 0.21, 0.08 }, SKIN, 4)
		end
		local y = if step == 1 then 0.86 else 1.02
		if kind == 1 then
			local boot = Toon.Brush.smooth({
				{ 0.7, y + 0.6 },
				{ 1.12, y + 0.6 },
				{ 1.1, y + 0.06 },
				{ 1.5, y - 0.06 },
				{ 1.52, y - 0.28 },
				{ 0.7, y - 0.28 },
			}, true, 2)
			card:Rim(boot, 0.09, k.ink)
			card:Fill(boot, k.main)
			card:Fill({ 0.7, y + 0.44, 1.12, y + 0.44, 1.12, y + 0.62, 0.7, y + 0.62 }, k.glow)
		elseif kind == 2 then
			card:Line({ { 0.98, y - 0.5 }, { 0.98, y + 0.5 } }, 0.15, k.ink, 1)
			local top = Toon.Brush.smooth({
				{ 0.3, y + 0.32 },
				{ 0.6, y + 0.78 },
				{ 0.98, y + 0.94 },
				{ 1.36, y + 0.78 },
				{ 1.66, y + 0.32 },
				{ 1.3, y + 0.42 },
				{ 0.98, y + 0.32 },
				{ 0.66, y + 0.42 },
			}, true, 3)
			card:Rim(top, 0.09, k.ink)
			card:Fill(top, k.main)
		else
			local tail = { 1.3, y, 1.66, y + 0.3, 1.66, y - 0.3 }
			card:Rim(tail, 0.09, k.ink)
			card:Fill(tail, 0x4DB2F5)
			local fish = Toon.oval(0.98, y, 0.46, 0.3)
			card:Rim(fish, 0.09, k.ink)
			card:Fill(fish, 0x7BD0FF)
			card:Fill(Toon.oval(0.74, y + 0.06, 0.07, 0.08), k.ink)
		end
		arm({ { 0.4, -0.5 }, { 0.9, -0.34 }, { 0.72, 0.3 }, { 0.94, y - 0.14 } })
		arm({ { -0.4, -0.5 }, { -0.92, -0.42 }, { -1.02, 0.0 }, { -0.8, if step == 1 then 0.34 else 0.1 } })
		arm({ { -0.2, -0.56 }, { -0.5, -0.8 }, { -0.9, -0.76 } })
		arm({ { 0.2, -0.56 }, { 0.5, -0.8 }, { 0.9, -0.72 } })
		local head = Toon.Brush.smooth({
			{ -0.58, -0.44 },
			{ -0.76, 0.24 },
			{ -0.44, 0.78 },
			{ 0, 0.92 },
			{ 0.44, 0.78 },
			{ 0.76, 0.24 },
			{ 0.58, -0.44 },
			{ 0, -0.62 },
		}, true, 3)
		card:Rim(head, 0.1, k.ink)
		card:Fill(head, SKIN)
		card:Fill(Toon.oval(-0.34, 0.58, 0.16, 0.1, 0.6), PALE)
		for _, p in { { 0.38, 0.6, 0.09 }, { 0.54, 0.38, 0.06 }, { 0.2, 0.74, 0.05 } } do
			card:Fill(Toon.oval(p[1], p[2], p[3], p[3]), DEEP)
		end
		Pals.face(
			card,
			w,
			{ y = 0.06, size = 0.78, mood = if step == 1 then "smile" else "happy", ink = k.ink }
		)
		return card.shape
	end, CARD)
end

return {
	id = "octopus",
	slot = "steps",
	name = "Lost And Found",
	line = "It has your boot, your umbrella, and a fish. Is this your fish?",
	set = "crosswind",
	tier = 4,
	channels = { "main", "glow" },
	budget = { particles = 24, parts = 36, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.3, few = 4 })
		state.steps = steps
		state.holes = steps:Make(function()
			return hole(kit)
		end)
		state.lids = steps:Make(function()
			return lid(kit)
		end)
		state.pals = steps:Make(function(i)
			return Toon.flip(kit, { octopus(kit, i % 3 + 1, 1), octopus(kit, i % 3 + 1, 2) })
		end)
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 24,
			life = { 0.35, 0.6 },
			speed = { 6, 10 },
			size = { { 0, 0.3 }, { 0.6, 0.34 }, { 1, 0 } },
			colour = { 0x6CC8FF, 0xFFFFFF },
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
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.3, 0)))
			state.drops:Burst(5)
		end
		steps:Each(state.holes, function(one, print)
			local size = max(Steps.life(print, 0.14, 0.3), 0.01)
			one:Put(steps:Flat(print, 0.01), V(0.92, 0.92, 0.05) * size)
			-- The lid flies up, turns over and lies down beside it; at the end it comes back.
			local a = print.age
			local s = clamp((a - 0.04) / 0.5, 0, 1)
			local home = Ease.soft(clamp((0.32 - print.left) / 0.2, 0, 1))
			local away = print.side * 1.25 * Ease.out(s) * (1 - home)
			state.lids[print.slot]:Put(
				steps:Flat(print, 0.03 + 1.5 * Ease.hop(s))
					* CFrame.new(-away, 0, 0)
					* CFrame.Angles(0, 2 * pi * s, 0),
				V(0.92, 0.92, 0.05) * size
			)
			local b = a - 0.16
			local up = Ease.pop(b, 0.9) * Ease.soft(clamp((print.left - 0.34) / 0.2, 0, 1))
			state.pals[print.slot]:Show(
				if sin(t * 9 + print.id) > 0 then 1 else 2,
				steps:Up(print, 0, -0.9 + 1.55 * up, 0) * CFrame.Angles(0, 0, 0.1 * sin(t * 6 + print.id)),
				V(0.86, 0.86, 0.3) * max(clamp(up * 3, 0, 1), 0.01)
			)
		end)
		steps:Rest(state.lids)
		steps:Rest(state.pals)
	end,
}
