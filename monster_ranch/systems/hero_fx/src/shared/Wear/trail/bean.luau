--!native
--[[
	Growth Spurt: somebody dropped a bean, and it grew after her. Leaves roll out to the left and the right, flowers open and are
	glad, and up the stalk goes a snail that says it was here first.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, min, max = math.sin, math.min, math.max
local CARD = { line = 0, tones = false }
local DARK, GREEN, LIGHT = 0x1E5B3A, 0x4DBB52, 0x8FE06A

local function stalk(kit: any): any
	return Toon.thing(kit, "bean.stalk", function(w)
		local card = Toon.card(w)
		local function strip(a: number, b: number, colour: number)
			card:Fill({ a, 0.03, b, 0.03, b, -1.03, a, -1.03 }, colour)
		end
		strip(-0.5, 0.5, 0x1B3A33)
		strip(-0.34, 0.34, GREEN)
		strip(-0.2, -0.04, LIGHT)
		-- It has turned round itself.
		card:Line({ { 0.34, -0.1 }, { 0.05, -0.3 }, { -0.34, -0.42 } }, 0.07, DARK, 3)
		card:Line({ { 0.34, -0.62 }, { 0.05, -0.82 }, { -0.34, -0.94 } }, 0.07, DARK, 3)
		return card.shape
	end, CARD)
end

-- It grows out of 0 to +v.
local function leaf(kit: any, kind: number): any
	return Toon.thing(kit, "bean.leaf" .. kind, function(w)
		local card = Toon.card(w)
		local path = Toon.Brush.smooth({
			{ 0, 0 },
			{ 0.42, 0.24 },
			{ 0.56, 0.72 },
			{ 0.3, 1.18 },
			{ 0, 1.52 },
			{ -0.3, 1.18 },
			{ -0.56, 0.72 },
			{ -0.42, 0.24 },
		}, true, 3)
		card:Rim(path, 0.09, 0x1B3A33)
		card:Fill(path, if kind == 1 then GREEN else 0x6BCB55)
		card:Fill(Toon.oval(-0.24, 0.78, 0.15, 0.38, 0.1), LIGHT)
		card:Line({ { 0, 0.02 }, { 0, 1.2 } }, { 0.08, 0.03 }, DARK, 1)
		for i = 1, 3 do
			local v = 0.2 + i * 0.24
			for side = -1, 1, 2 do
				card:Line({ { 0, v }, { side * 0.3, v + 0.2 } }, { 0.045, 0.015 }, DARK, 1)
			end
		end
		return card.shape
	end, CARD)
end

local function flower(card: any, w: any, c: any, mood: string)
	local k = Pals.colours(w, c)
	for pass = 1, 2 do
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2 + 0.26
			local petal = Toon.oval(math.cos(a) * 0.6, math.sin(a) * 0.6, 0.38, 0.34, a)
			if pass == 1 then
				card:Rim(petal, 0.09, k.ink)
			else
				card:Fill(petal, if i % 2 == 0 then k.accent else w.Colour.mix(k.accent, k.white, 0.35))
			end
		end
	end
	card:Fill(Toon.oval(0, 0, 0.58, 0.56), k.ink)
	card:Fill(Toon.oval(0, 0, 0.5, 0.48), 0xFFE27A)
	Pals.face(card, w, { y = 0.02, size = 0.56, mood = mood, ink = k.ink })
end

local function snail(kit: any, long: number): any
	return Toon.thing(kit, "bean.snail" .. long, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local skin = 0xFFD9A0
		local reach = 0.12 * (long - 1)
		-- It looks at us; the house is behind it.
		local house = Toon.oval(0.1, 0.5, 0.74, 0.72)
		card:Rim(house, 0.09, k.ink)
		card:Fill(house, k.main)
		card:Line({
			{ 0.62, 0.36 },
			{ 0.42, 0.92 },
			{ -0.12, 0.92 },
			{ -0.22, 0.52 },
			{ 0.12, 0.36 },
			{ 0.26, 0.6 },
		}, 0.1, k.pale, 4)
		for side = -1, 1, 2 do
			local tip = { -0.3 + side * 0.3, 0.72 + reach }
			card:Line({ { -0.3 + side * 0.16, 0.2 }, tip }, 0.2, k.ink, 1)
			card:Fill(Toon.oval(tip[1], tip[2], 0.17, 0.17), k.ink)
			card:Line({ { -0.3 + side * 0.16, 0.2 }, tip }, 0.09, skin, 1)
			card:Fill(Toon.oval(tip[1], tip[2], 0.1, 0.1), skin)
		end
		local foot = Pals.box(-0.92 - reach, -0.5, 0.92 + reach, -0.12, 0.18)
		card:Rim(foot, 0.09, k.ink)
		local head = Toon.oval(-0.3, -0.04, 0.5, 0.44)
		card:Rim(head, 0.09, k.ink)
		card:Fill(foot, skin)
		card:Fill(head, skin)
		Pals.face(card, w, { x = -0.3, y = 0, size = 0.56, mood = "grr", ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "bean",
	slot = "trail",
	name = "Growth Spurt",
	line = "One bean, one second, and no gardener.",
	tier = 4,
	channels = { "main", "accent" },
	budget = { particles = 18, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, stalk = {}, leaves = {}, flowers = {} }
		state.wake = Wake.new(kit, { every = 1.9, long = if kit.own then 20 else 15, flow = 13, from = 2.2 })
		for i = 1, if kit.own then 12 else 9 do
			state.stalk[i] = stalk(kit)
		end
		for i = 1, if kit.own then 12 else 9 do
			state.leaves[i] = leaf(kit, i % 2 + 1)
		end
		Toon.rest()
		for i = 1, if kit.own then 3 else 2 do
			state.flowers[i] = Pals.moods(kit, "bean.flower", { "happy", "smile" }, flower)
			Toon.rest()
		end
		state.snail = Toon.flip(kit, { snail(kit, 1), snail(kit, 2) })
		state.spot = kit:Point()
		state.petals = kit:Spray(state.spot, {
			sprite = "petal",
			n = 18,
			rate = 9,
			life = { 0.8, 1.4 },
			speed = { 1, 4 },
			size = { { 0, 0 }, { 0.2, 0.42 }, { 0.8, 0.4 }, { 1, 0 } },
			colour = { kit.colours.accent, 0xFFFFFF, LIGHT },
			from = "ball",
			gravity = 4,
			spin = { -120, 120 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		local function curl(s: number): number
			return 0.3 * scale * sin(s * 1.05 / scale - t * 1.6)
		end
		wake:Band(state.stalk, {
			-- Thin where it is young, thick at the foot.
			wide = function(s)
				return 0.34 + 0.55 * min(s / (9 * scale), 1)
			end,
			side = curl,
		})
		wake:Each(state.leaves, function(one, mark, share)
			local side = if mark.id % 2 == 0 then 1 else -1
			local open = Ease.pop(mark.age / 0.45, 0.7)
			local own = wake:At(mark.s)
				* CFrame.new(-(curl(mark.s) + side * 0.18 * scale), 0, -0.04 - 0.02 * (mark.id % 3))
				* CFrame.Angles(0, 0, side * -(0.5 + 0.75 * open + 0.12 * sin(t * 5 + mark.id)))
			one:Put(own, V(0.95 * open, 0.95 * open, 0.3) * share * scale)
		end)
		local used = 0
		for _, mark in wake.marks do
			if mark.id % 4 == 2 and used < #state.flowers and mark.s < long and mark.s > 0.8 * scale then
				used += 1
				local one = state.flowers[mark.id // 4 % #state.flowers + 1]
				local open = Ease.pop((mark.age - 0.2) / 0.5, 0.9) * min(1, (long - mark.s) / (2 * scale))
				one:Show(
					if (t + mark.id) % 1.8 < 1 then "happy" else "smile",
					Toon.upright(kit, mark.place - mark.x * curl(mark.s))
						* CFrame.new(0, 0, -0.2)
						* CFrame.Angles(0, 0, 0.18 * sin(t * 4 + mark.id)),
					V(0.92, 0.92, 0.3) * max(open, 0.01) * scale
				)
				one.seen = t
			end
		end
		for _, one in state.flowers do
			if one.seen ~= t then
				one:Hide()
			end
		end
		-- The snail is always at the same place, which means that it is just as fast as she.
		local at = 3.1 + 0.4 * sin(t * 0.9)
		local size = wake:Seat(at)
		if size > 0 then
			state.snail:Show(
				math.floor(t * 5) % 2 + 1,
				Toon.upright(kit, (wake:At(at * scale) * CFrame.new(-curl(at * scale), 0, 0)).Position)
					* CFrame.new(0, 0.42 * scale, -0.3),
				V(1, 1, 0.3) * size
			)
		else
			state.snail:Hide()
		end
		kit:Put(state.spot, wake:At(long * 0.5))
		state.petals:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
