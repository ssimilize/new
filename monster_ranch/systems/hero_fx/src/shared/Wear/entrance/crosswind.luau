--!native
--[[
	X Marks You: a dashed line runs over the ground and ends in a cross. A spade digs there all by itself: a boot, a duck, and
	then something of wood. The chest comes up, shakes, opens: gold, light, and she is the treasure. The duck had been asleep.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, abs, min, max, pi = math.sin, math.cos, math.abs, math.min, math.max, math.pi
local at, soft, into, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.hop, Ease.pop
local CARD = { line = 0, tones = false }

local CROSS, DIG, STEP, CHEST, OPEN, DOWN, GONE = 0.56, 0.78, 0.32, 1.78, 2.22, 2.72, 3.1
local DASHES = 7

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end

local function flat(kit: any, key: string, fn: (any) -> ()): any
	return Toon.thing(kit, "crosswind." .. key, function(w)
		local card = Toon.card(w)
		fn(card)
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

local function spade(kit: any): any
	return Toon.thing(kit, "crosswind.spade", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local blade = Toon.Brush.smooth(
			{ { -0.5, 1.15 }, { -0.52, 0.5 }, { 0, -0.12 }, { 0.52, 0.5 }, { 0.5, 1.15 } },
			true,
			4
		)
		card:Fill(box(-0.17, 1.0, 0.17, 3.0), k.ink)
		card:Fill(box(-0.09, 1.0, 0.09, 3.0), 0xB8703E)
		card:Line({ { -0.42, 3.05 }, { 0.42, 3.05 } }, 0.42, k.ink, 1)
		card:Line({ { -0.38, 3.05 }, { 0.38, 3.05 } }, 0.24, k.main, 1)
		card:Rim(blade, 0.09, k.ink)
		card:Fill(blade, 0x9FB0C8)
		card:Fill({ -0.36, 1.05, -0.36, 0.5, -0.1, 0.22, -0.1, 1.05 }, 0xE4ECF8)
		-- It is proud of its work.
		Pals.face(card, w, { x = 0.02, y = 0.72, size = 0.42, mood = "happy", ink = k.ink })
		return card.shape
	end, CARD)
end

local function boot(kit: any): any
	return Toon.thing(kit, "crosswind.boot", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = Toon.Brush.smooth({
			{ -0.4, 0.9 },
			{ 0.25, 0.9 },
			{ 0.22, 0.1 },
			{ 0.7, -0.05 },
			{ 0.95, -0.4 },
			{ 0.9, -0.62 },
			{ -0.45, -0.62 },
			{ -0.4, 0 },
		}, true, 3)
		card:Rim(path, 0.1, k.ink)
		card:Fill(path, 0x7A5AA8)
		card:Fill(box(-0.42, -0.64, 0.9, -0.48), 0xE9B45C)
		card:Line({ { -0.4, 0.8 }, { 0.24, 0.8 } }, 0.2, 0xC3A6E0, 1)
		card:Fill(Toon.oval(0.66, -0.26, 0.15, 0.11), k.ink)
		card:Fill(Toon.oval(0.68, -0.27, 0.09, 0.06), 0xFFB08A)
		return card.shape
	end, CARD)
end

local function duck(kit: any, mood: string): any
	return Toon.thing(kit, "crosswind.duck" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local body = Toon.Brush.smooth({
			{ -0.95, 0.55 },
			{ -0.7, 0.05 },
			{ 0, -0.02 },
			{ 0.6, 0.12 },
			{ 0.72, 0.6 },
			{ 0.2, 0.7 },
			{ -0.4, 0.55 },
		}, true, 4)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, 0xFFD23C)
		card:Line({ { -0.4, 0.36 }, { -0.05, 0.2 }, { 0.2, 0.38 } }, { 0.05, 0.08, 0.05 }, 0xE09A1E, 3)
		Pals.head(card, w, { kind = "duck", x = 0.34, y = 1.0, size = 0.52, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function chest(kit: any, how: string): any
	return Toon.thing(kit, "crosswind.chest" .. how, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local wood, plank, gold = 0xB8703E, 0x8A4A30, c.metal or 0xFFC83C
		if how == "front" then
			local path = { -1.7, 0, 1.7, 0, 1.85, 1.35, -1.85, 1.35 }
			card:Rim(path, 0.12, k.ink)
			card:Fill(path, wood)
			card:Line({ { -1.75, 0.45 }, { 1.75, 0.45 } }, 0.07, plank, 1)
			card:Line({ { -1.8, 0.92 }, { 1.8, 0.92 } }, 0.07, plank, 1)
			for _, u in { -1.35, 1.35 } do
				card:Fill(box(u - 0.26, 0, u + 0.26, 1.35), k.ink)
				card:Fill(box(u - 0.18, 0, u + 0.18, 1.35), gold)
			end
			card:Fill(box(-1.85, 1.2, 1.85, 1.46), k.ink)
			card:Fill(box(-1.78, 1.26, 1.78, 1.4), gold)
			card:Fill(Toon.oval(0, 1.12, 0.4, 0.42), k.ink)
			card:Fill(Toon.oval(0, 1.12, 0.31, 0.33), gold)
			card:Fill(Toon.oval(0, 1.18, 0.09, 0.1), k.ink)
			card:Fill({ -0.05, 1.16, 0.05, 1.16, 0.09, 0.94, -0.09, 0.94 }, k.ink)
		elseif how == "lid" then
			local path = Toon.Brush.smooth({
				{ -1.9, 1.36 },
				{ -1.88, 1.8 },
				{ -1.3, 2.35 },
				{ 0, 2.5 },
				{ 1.3, 2.35 },
				{ 1.88, 1.8 },
				{ 1.9, 1.36 },
			}, false, 4)
			card:Rim(path, 0.12, k.ink)
			card:Fill(path, wood)
			card:Line({ { -1.8, 1.85 }, { 0, 2.02 }, { 1.8, 1.85 } }, 0.07, plank, 4)
			for _, u in { -1.35, 1.35 } do
				card:Fill(box(u - 0.26, 1.36, u + 0.26, 2.34), k.ink)
				card:Fill(box(u - 0.18, 1.36, u + 0.18, 2.3), gold)
			end
		else
			-- Open: the inside of the lid stands behind, and it is full.
			local path = Toon.Brush.smooth({
				{ -1.95, 1.2 },
				{ -2.0, 2.4 },
				{ -1.4, 3.1 },
				{ 0, 3.3 },
				{ 1.4, 3.1 },
				{ 2.0, 2.4 },
				{ 1.95, 1.2 },
			}, false, 4)
			card:Rim(path, 0.12, k.ink)
			card:Fill(path, gold)
			card:Fill(Toon.grow(path, -0.2), k.main)
			card:Fill(Toon.Brush.star(0, 2.35, 0.55, 0.5, 5), gold)
			for i = -5, 5 do
				local u, v = i * 0.33, 1.42 + 0.22 * cos(i * 0.5)
				card:Fill(Toon.oval(u, v, 0.27, 0.25), k.ink)
				card:Fill(Toon.oval(u, v, 0.2, 0.18), if i % 2 == 0 then 0xFFD84A else 0xFFB92E)
				card:Fill(Toon.oval(u - 0.05, v + 0.05, 0.08, 0.06), 0xFFF6C8)
			end
		end
		return card.shape
	end, CARD)
end

local function rays(kit: any): any
	return Toon.thing(kit, "crosswind.rays", function(w)
		local card = Toon.card(w)
		for i = -4, 4 do
			local a = pi / 2 + i * 0.3
			card:Fill({
				0.2 * i * 0.6,
				0,
				5.4 * cos(a - 0.075),
				5.4 * sin(a - 0.075),
				5.4 * cos(a + 0.075),
				5.4 * sin(a + 0.075),
			}, if i % 2 == 0 then 0xFFE98A else 0xFFF7CC)
		end
		return card.shape
	end, CARD)
end

return {
	id = "crosswind",
	slot = "entrance",
	name = "X Marks You",
	line = "A spade digs up a boot, a duck and a treasure. You are the treasure.",
	set = "crosswind",
	tier = 3,
	seconds = 3.4,
	channels = { "main", "metal" },
	budget = { particles = 44, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), dashes = {} }
		for i = 1, DASHES do
			state.dashes[i] = flat(kit, "dash", function(card)
				card:Fill({ -0.62, -0.2, 0.62, -0.2, 0.62, 0.2, -0.62, 0.2 }, 0x3A2030)
				card:Fill({ -0.52, -0.11, 0.52, -0.11, 0.52, 0.11, -0.52, 0.11 }, 0xFFF1CE)
			end)
		end
		state.cross = flat(kit, "cross", function(card)
			for pass = 1, 2 do
				local wide = if pass == 1 then 0.86 else 0.5
				local far = if pass == 1 then 1.42 else 1.26
				local tone = if pass == 1 then 0x3A2030 else 0xF0344A
				card:Line({ { -far, -far * 0.8 }, { far, far * 0.8 } }, { wide, wide * 0.8 }, tone, 1)
				card:Line({ { -far, far * 0.8 }, { far, -far * 0.8 } }, { wide * 0.8, wide }, tone, 1)
			end
		end)
		state.spade, state.boot = spade(kit), boot(kit)
		state.duck = Toon.flip(kit, { duck(kit, "sleep"), duck(kit, "oh"), duck(kit, "sulk") })
		Toon.rest()
		state.front, state.lid, state.open, state.rays =
			chest(kit, "front"), chest(kit, "lid"), chest(kit, "open"), rays(kit)
		state.hole, state.under = Toon.shade(kit), Toon.shade(kit)
		state.hole.part.Transparency = 0.15
		state.spot = kit:Point()
		state.spot.Size = V(2.4, 0.4, 0.8)
		state.earth = kit:Spray(state.spot, {
			sprite = "puff",
			n = 24,
			life = { 0.35, 0.7 },
			speed = { 6, 12 },
			size = { { 0, 0.3 }, { 0.3, 0.75 }, { 1, 0 } },
			colour = { 0xC98F58, 0x9A6238, 0xE9C08A },
			from = "up",
			spread = 50,
			gravity = 18,
			drag = 1,
		})
		state.gold = kit:Spray(state.spot, {
			sprite = "coin",
			n = 20,
			life = { 0.8, 1.4 },
			speed = { 9, 17 },
			size = { { 0, 0.4 }, { 0.8, 0.5 }, { 1, 0 } },
			colour = { 0xFFD23C, 0xFFE98A },
			from = "up",
			spread = 40,
			gravity = 26,
			spin = { -240, 240 },
			glow = 0.2,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero
		local gone = 1 - into(at(t, GONE - 0.1, GONE + 0.2))

		-- The line, and what it is about.
		for i, dash in state.dashes do
			local s = t - (i - 1) * 0.07
			local x = -10.5 + i * 1.25
			local z = 1.3 * sin(i * 0.95)
			local much = if s > 0 then min(pop(s, 0.3), 1.2) * gone else 0
			dash:Put(come:Flat(x, z, 0.55 * cos(i * 0.95)), V(much, 1, much))
			if come:Once("dash" .. i, (i - 1) * 0.07) and i % 2 == 1 then
				come:Sound("tick", 0.6)
			end
		end
		local mark = if t > CROSS and t < CHEST then min(pop(t - CROSS, 0.4), 1.3) else 0
		state.cross:Put(come:Flat(0, 0), V(mark, 1, mark))
		local open = if t > DIG then min((t - DIG) * 1.6, 1) * gone else 0
		state.hole:Put(CFrame.new(come:At(0, 0.06, 0).Position), V(2.1 * open, 1, 1.05 * open))

		-- The spade: three times, and the third time it says clonk.
		if t > DIG - 0.24 and t < CHEST + 0.3 then
			local n = max(t - DIG, 0) / STEP
			local s = n % 1
			local digs = t > DIG and t < DIG + 3 * STEP
			local dip = if digs then cos(s * 2 * pi) else 1
			local up = 0.4 + 0.75 * dip + (if t < DIG then 6 * (1 - Ease.out(at(t, DIG - 0.24, DIG))) else 0)
			local lean = if digs then 0.5 * sin(s * 2 * pi) else 0
			local x = 0.35
			if t > DIG + 3 * STEP then
				-- What was that? It jumps aside.
				local a = at(t, CHEST - 0.12, CHEST + 0.2)
				x += 3.6 * a
				up += 2.6 * hop(math.clamp(a, 0.001, 0.999)) - 0.6 * a
				lean = 0.5 * a
			end
			local much = 1.2 * (1 - into(at(t, CHEST + 0.12, CHEST + 0.3)))
			if much > 0.02 then
				state.spade:Put(come:At(x, up, 0.6) * CFrame.Angles(0, 0, lean), V(much, much, 0.3))
			else
				state.spade:Hide()
			end
		else
			state.spade:Hide()
		end

		-- What was in there first.
		local s1 = t - DIG - 0.5 * STEP
		if s1 > 0 and s1 < 0.95 then
			state.boot:Put(
				come:At(5.6 * s1, 1 + 10 * s1 - 12 * s1 * s1, 0.8) * CFrame.Angles(0, 0, 9 * s1),
				V(1.05, 1.05, 0.3) * (1 - into(at(s1, 0.75, 0.95)))
			)
		else
			state.boot:Hide()
		end
		local s2 = t - DIG - 1.5 * STEP
		if s2 > 0 and gone > 0.02 then
			local fly = min(s2 / 0.62, 1)
			local w2, t2 = Ease.squash(max(s2 - 0.62, 0), if fly < 1 then 0 else 0.35)
			state.duck:Show(
				if fly < 1 then 1 elseif t < OPEN + 0.25 then 2 else 3,
				come:At(-3.3 * fly, 0.06 + 4.4 * hop(math.clamp(fly, 0.001, 0.999)), 1.0)
					* CFrame.Angles(0, 0, -2 * pi * fly),
				V(1.2 * w2, 1.2 * t2, 0.3) * gone
			)
		else
			state.duck:Hide()
		end

		-- The chest.
		local s = t - CHEST
		if s > 0 then
			local up = -3.2 * (1 - min(pop(s, 0.42), 1.14)) - 3.4 * into(at(t, GONE - 0.12, GONE + 0.2))
			local shake = if t < OPEN then 0.09 * sin(s * 48) * at(s, 0.14, 0.4) else 0
			local w2, t2 = Ease.squash(max(t - OPEN, 0), if t > OPEN then 0.3 else 0)
			local size = V(1.05 * w2, 1.05 * t2, 0.3)
			local own = come:At(0, 0.03 + up, 0) * CFrame.Angles(0, 0, shake)
			state.front:Put(own * CFrame.new(0, 0, -1.0), size)
			if t < OPEN then
				state.lid:Put(own * CFrame.new(0, 0.1 * abs(sin(s * 30)) * at(s, 0.2, 0.42), -0.95), size)
				state.open:Hide()
			else
				state.lid:Hide()
				state.open:Put(own * CFrame.new(0, 0, 0.9), size)
			end
		else
			state.front:Hide()
			state.lid:Hide()
			state.open:Hide()
		end
		local shine = if t > OPEN then min(pop(t - OPEN, 0.4), 1.1) * (1 - soft(at(t, DOWN, GONE))) else 0
		if shine > 0.02 then
			state.rays:Put(
				come:At(0, 1.2, -1.3) * CFrame.Angles(0, 0, 0.12 * sin(t * 2)),
				V(shine, shine, 0.3)
			)
		else
			state.rays:Hide()
		end
		-- She.
		if t >= OPEN then
			local a = at(t, OPEN, DOWN)
			if a < 1 then
				come:She(0, 0.1 + 3.4 * hop(math.clamp(a * 0.86 + 0.13, 0.001, 0.999)) - 0.6 * (1 - a), nil)
			elseif t < GONE then
				come:She(0, 0.35 * (1 - at(t, GONE - 0.12, GONE)), nil)
			elseif hero.Shift then
				come:Home()
			end
		end
		state.under:Put(
			CFrame.new(come.ground + V(0, 0.028, 0)),
			V(1.5, 1, 1) * (if t > OPEN then 1 else 0.01)
		)
		kit:Put(state.spot, come:At(0, if t > OPEN then 1.6 else 0.3, 0.4))

		for i = 0, 2 do
			if come:Once("dig" .. i, DIG + (i + 0.5) * STEP) then
				state.earth:Burst(7)
				come:Sound(if i == 2 then "wood" else "rustle", 0.9)
				if i == 0 then
					come:Sound("flick", 0.7)
				elseif i == 1 then
					come:Sound("honk", 0.6)
				end
			end
		end
		if come:Once("cross", CROSS) then
			come:Sound("sticker", 0.8)
		elseif come:Once("chest", CHEST) then
			come:Sound("creak")
			come:Sound("bump", 0.8)
			state.earth:Burst(12)
		elseif come:Once("rattle", CHEST + 0.18) then
			come:Sound("wobble", 0.8)
		elseif come:Once("open", OPEN) then
			come:Here("cheer", "joy", 0.8)
			come:Sound("unlock")
			come:Sound("rare", 0.7)
			state.gold:Burst(20)
		elseif come:Once("down", DOWN) then
			hero:Pose("royal")
			hero:Face("smirk", 0.7)
			come:Sound("coin", 0.8)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
