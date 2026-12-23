--!native
--[[
	Look Out: a whistle, a shadow that grows on the ground, and a mouse that looks up and opens a very small umbrella. Down comes
	an anvil as big as a car - and goes flat, and shoots up again, and she with it. It was made of foam. It hops off, still
	pleased, and the mouse sinks down on its umbrella.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, clamp, max, pi = math.sin, math.cos, math.exp, math.clamp, math.max, math.pi
local at, soft, into, hop = Ease.at, Ease.soft, Ease.into, Ease.hop
local CARD = { line = 0, tones = false }

local FALL, LAND, SPRING, DOWN, LEAVE = 0.62, 0.92, 1.12, 1.95, 1.35

-- Its foot at 0. soft: one sees the holes, and that it has got a face
local function anvil(kit: any, foam: boolean): any
	return Toon.thing(kit, "anvil." .. (if foam then "foam" else "iron"), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local iron = if foam then 0x7E8AA8 else 0x5D6A88
		local dark, pale = mix(iron, k.ink, 0.4), mix(iron, 0xFFFFFF, 0.42)
		local body = Toon.Brush.smooth({
			{ -2.1, 0 },
			{ -2.0, 0.62 },
			{ -1.2, 0.9 },
			{ -0.95, 1.5 },
			{ -1.15, 2.1 },
			{ -2.0, 2.4 },
			{ -2.2, 3.5 },
			{ 0, 3.62 },
			{ 2.2, 3.55 },
			{ 3.9, 3.3 },
			{ 2.4, 2.4 },
			{ 1.2, 2.1 },
			{ 0.95, 1.5 },
			{ 1.2, 0.9 },
			{ 2.0, 0.62 },
			{ 2.1, 0 },
			{ 0, -0.06 },
		}, true, 3)
		card:Rim(body, 0.17, k.ink)
		card:Fill(body, iron)
		card:Fill(
			Toon.Brush.smooth(
				{ { -1.9, 0.04 }, { -1.8, 0.42 }, { 0, 0.62 }, { 1.8, 0.42 }, { 1.9, 0.04 }, { 0, 0 } },
				true,
				3
			),
			dark
		)
		card:Fill(
			Toon.Brush.smooth({
				{ -2.02, 3.06 },
				{ -1.98, 3.36 },
				{ 0, 3.44 },
				{ 2.2, 3.36 },
				{ 3.3, 3.2 },
				{ 2.2, 3.08 },
				{ 0, 3.12 },
			}, true, 3),
			pale
		)
		if foam then
			for _, p in
				{
					{ -1.6, 2.72, 0.17 },
					{ -0.7, 2.5, 0.12 },
					{ 1.62, 2.62, 0.19 },
					{ 2.4, 2.92, 0.13 },
					{ 0.78, 0.5, 0.15 },
					{ -1.2, 0.42, 0.16 },
					{ 0.36, 1.1, 0.11 },
				}
			do
				card:Fill(Toon.oval(p[1], p[2], p[3], p[3] * 0.85), dark)
			end
			Pals.face(card, w, { y = 1.98, size = 1.35, mood = "happy", ink = k.ink })
		else
			-- What it says on it: very, very heavy.
			for i = -1, 1 do
				card:Fill(Toon.oval(0.62 * i, 2.62, 0.2, 0.26), pale)
				card:Fill(Toon.oval(0.62 * i, 2.62, 0.1, 0.15), iron)
			end
			card:Line({ { -1.0, 2.24 }, { 1.0, 2.24 } }, 0.12, pale, 1)
			card:Line({ { -1.72, 3.24 }, { -0.6, 3.3 } }, 0.12, 0xFFFFFF, 1)
		end
		return card.shape
	end, CARD)
end

-- 1 looks up, 2 with the umbrella, 3 the same and glad. Its feet at 0.
local function mouse(kit: any, kind: number): any
	return Toon.thing(kit, "anvil.mouse" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = 0xB4B8CC
		card:Line({ { 0.3, 0.2 }, { 0.74, 0.1 }, { 0.92, 0.44 } }, 0.16, k.ink, 3)
		card:Line({ { 0.3, 0.2 }, { 0.74, 0.1 }, { 0.92, 0.44 } }, 0.07, 0xFF9CB4, 3)
		if kind > 1 then
			card:Line({ { -0.62, 0.5 }, { -0.62, 2.5 } }, 0.16, k.ink, 1)
			card:Line({ { -0.62, 0.5 }, { -0.62, 2.5 } }, 0.06, 0xD98A4A, 1)
			local top = Toon.Brush.smooth({
				{ -1.86, 1.98 },
				{ -1.5, 2.56 },
				{ -0.62, 2.86 },
				{ 0.26, 2.56 },
				{ 0.62, 1.98 },
				{ 0.2, 2.1 },
				{ -0.2, 1.98 },
				{ -0.62, 2.1 },
				{ -1.04, 1.98 },
				{ -1.46, 2.1 },
			}, true, 3)
			card:Rim(top, 0.1, k.ink)
			card:Fill(top, k.main)
			card:Fill(
				Toon.Brush.smooth({
					{ -1.04, 2.04 },
					{ -0.92, 2.6 },
					{ -0.62, 2.84 },
					{ -0.32, 2.6 },
					{ -0.2, 2.04 },
					{ -0.62, 2.14 },
				}, true, 3),
				k.glow
			)
		end
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.24, 0.04, 0.24, 0.13), k.ink)
			card:Fill(Toon.oval(side * 0.24, 0.05, 0.17, 0.08), 0xFF9CB4)
		end
		local body = Pals.box(-0.42, 0.02, 0.42, 0.84, 0.32)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, 0.36, 0.24, 0.26), 0xE6E9F4)
		if kind > 1 then
			card:Line({ { -0.34, 0.56 }, { -0.62, 0.72 } }, 0.26, k.ink, 1)
			card:Line({ { -0.34, 0.56 }, { -0.62, 0.72 } }, 0.13, coat, 1)
		end
		Pals.head(
			card,
			w,
			{ kind = "mouse", y = 1.16, size = 0.62, mood = if kind == 3 then "happy" else "oh", ink = k.ink }
		)
		return card.shape
	end, CARD)
end

return {
	id = "anvil",
	slot = "entrance",
	name = "Look Out",
	line = "Something very heavy falls from the sky. It is made of foam.",
	tier = 3,
	seconds = 3.2,
	channels = { "main", "accent", "glow" },
	budget = { particles = 40, parts = 12, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.shade = Toon.shade(kit)
		state.anvil = Toon.flip(kit, { anvil(kit, false), anvil(kit, true) })
		Toon.rest()
		state.mouse = Toon.flip(kit, { mouse(kit, 1), mouse(kit, 2), mouse(kit, 3) })
		state.spot = kit:Point()
		state.spot.Size = V(4, 0.4, 1)
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 24,
			life = { 0.5, 0.9 },
			speed = { 6, 13 },
			size = { { 0, 0.5 }, { 0.3, 1.3 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xF1E6D4 },
			from = "ring",
			drag = 3,
		})
		state.bits = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 16,
			life = { 0.5, 0.9 },
			speed = { 7, 13 },
			size = { { 0, 0.4 }, { 0.8, 0.4 }, { 1, 0 } },
			colour = { 0x7E8AA8, 0xA9B3CC },
			from = "up",
			gravity = 20,
			spin = { -200, 200 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero

		-- The shadow knows it first.
		local dark = if t < LAND then into(at(t, 0, LAND)) * 0.9 + 0.1 else 1 - at(t, LEAVE, LEAVE + 0.3)
		if dark > 0.02 and t < LEAVE + 0.3 then
			state.shade:Put(CFrame.new(come.ground + V(0, 0.03, 0)), V(3.1, 1, 1.7) * max(dark, 0.02))
		else
			state.shade:Hide()
		end

		-- The anvil.
		if t < FALL then
			state.anvil:Hide()
		elseif t < LAND then
			local s = at(t, FALL, LAND)
			state.anvil:Show(
				1,
				come:At(0, 15 * (1 - s * s), 0.8) * CFrame.Angles(0, 0, 0.05 * sin(t * 40)),
				V(0.94, 1.1, 0.3)
			)
		else
			-- Flat, and up. Then it hops away: three hops, each a little smaller.
			local a = t - LAND
			local tall = 1 - 0.86 * exp(-a * 4.2) * cos(max(a - 0.08, 0) * 15)
			local x, y, turn, size = 0, 0, 0, 1
			local b = (t - LEAVE) / 0.42
			if b > 0 then
				local n = math.floor(b)
				local s = b - n
				x = 3.1 * (n + s)
				y = 2.3 * hop(s) * (0.8 ^ n)
				turn = -0.16 * sin(s * pi)
				tall = if s < 0.18
					then 1 - 0.5 * sin(s / 0.18 * pi)
					else 1 + 0.16 * sin((s - 0.18) / 0.82 * pi)
				size = 1 - into(at(b, 2.2, 3.4))
			end
			local wide = clamp(1 + (1 - tall) * 0.55, 0.7, 1.7)
			if size > 0.03 then
				state.anvil:Show(
					2,
					come:At(x, y, 0.8) * CFrame.Angles(0, 0, turn),
					V(wide, max(tall, 0.08), 0.3) * size
				)
			else
				state.anvil:Hide()
			end
		end

		-- The mouse.
		local m = t - LAND
		if t < 3 then
			local up, turn = 0, 0
			if m > 0 then
				-- The blow throws it up; the umbrella brings it down slowly.
				local rise, sink = at(m, 0, 0.3), at(m, 0.3, 1.6)
				up = 4.4 * Ease.out(rise) * (1 - soft(sink))
				turn = 0.24 * sin(m * 6) * (1 - sink)
			end
			local jump = if t < 0.4 then 0.3 * hop(at(t, 0.22, 0.4)) else 0
			local go = 1 - into(at(t, 2.7, 3))
			state.mouse:Show(
				if t < 0.42 then 1 elseif m < 0.35 then 2 else 3,
				come:At(-3.4, up + jump, 0.6) * CFrame.Angles(0, 0, turn),
				V(1, 1 + 0.16 * exp(-max(t - 0.42, 0) * 9) * cos(t * 24) * (if t > 0.42 then 1 else 0), 0.3)
					* max(Ease.pop(t, 0.9) * go, 0.01)
			)
		else
			state.mouse:Hide()
		end

		-- She: out of the top, over, and down beside nobody.
		if t >= SPRING and t < DOWN then
			local s = at(t, SPRING, DOWN)
			local up = 1.2 * (1 - s) + 5.4 * hop(clamp(s * 0.94 + 0.06, 0, 1))
			come:She(0, up, CFrame.Angles(-2 * pi * soft(clamp(s * 1.15, 0, 1)), 0, 0))
		elseif t >= DOWN and hero.Shift then
			come:Home()
		end

		kit:Put(state.spot, come:At(0, 0.3, 0.2))
		if come:Once("whistle", 0.05) then
			come:Sound("fall")
		elseif come:Once("umbrella", 0.42) then
			come:Sound("pop", 0.7)
		elseif come:Once("land", LAND) then
			state.dust:Burst(18)
			state.bits:Burst(12)
			come:Sound("thud")
			come:Sound("squeak")
		elseif come:Once("spring", SPRING) then
			come:Here("tuck", "surprised", 0.7)
			come:Sound("jump")
		elseif come:Once("hop", LEAVE + 0.02) then
			come:Sound("squeak", 0.7)
		elseif come:Once("down", DOWN) then
			hero:Pose("land")
			state.dust:Burst(6)
			come:Sound("bounce")
		elseif come:Once("glad", DOWN + 0.35) then
			hero:Pose("cheer")
			hero:Face("laugh", 1)
			come:Sound("giggle")
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
