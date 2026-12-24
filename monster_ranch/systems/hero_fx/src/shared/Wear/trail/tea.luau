--!native
--[[
	Tea Time: she has knocked over a cup of tea, and it is a very large cup. A lump of sugar swims in it with its rubber ring, a
	biscuit surfs, a tea bag lies on its back and lets itself drift.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max, pi = math.sin, math.abs, math.min, math.max, math.pi
local CARD = { line = 0, tones = false }

local TEA, DARK, LIGHT = 0xD9822E, 0xA5521A, 0xFFC36B

local function river(kit: any, kind: number): any
	return Toon.thing(kit, "tea.river" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		card:Fill({ -0.46, 0.02, 0.46, 0.02, 0.46, -1.02, -0.46, -1.02 }, DARK)
		card:Fill({ -0.38, 0.02, 0.38, 0.02, 0.38, -1.02, -0.38, -1.02 }, TEA)
		for n = 1, 3 do
			local u = -0.3 + 0.6 * Wake.hash(n, kind)
			local v = -0.12 - 0.66 * Wake.hash(n, kind + 5)
			card:Line({ { u, v }, { u + 0.03, v - 0.09 }, { u, v - 0.2 } }, { 0.01, 0.045, 0.01 }, LIGHT, 3)
		end
		return card.shape
	end, CARD)
end

local function pool(kit: any): any
	return Toon.thing(kit, "tea.pool", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local function blob(r: number): any
			return Toon.Brush.smooth({
				{ r, 0.06 },
				{ r + 0.03, -0.2 },
				{ r * 0.7, -0.42 - (r - 0.4) },
				{ 0, -0.54 - (r - 0.4) },
				{ -r * 0.7, -0.4 - (r - 0.4) },
				{ -r - 0.03, -0.2 },
				{ -r, 0.06 },
			}, true, 3)
		end
		card:Fill(blob(0.5), k.ink)
		card:Fill(blob(0.46), DARK)
		card:Fill(blob(0.38), TEA)
		card:Line({ { -0.2, -0.24 }, { 0, -0.34 }, { 0.2, -0.24 } }, { 0.01, 0.045, 0.01 }, LIGHT, 3)
		return card.shape
	end, CARD)
end

-- On its side, its mouth to +v (up): what is in it runs out below. It looks at us.
local function cup(kit: any): any
	return Toon.thing(kit, "tea.cup", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Line({ { 0.8, 0.5 }, { 1.5, 0.44 }, { 1.4, -0.24 }, { 0.6, -0.36 } }, 0.42, k.ink, 4)
		card:Line({ { 0.8, 0.5 }, { 1.5, 0.44 }, { 1.4, -0.24 }, { 0.6, -0.36 } }, 0.22, 0xFFFFFF, 4)
		local bowl = Toon.Brush.smooth({
			{ -1.1, 0.8 },
			{ -0.98, -0.2 },
			{ -0.5, -0.86 },
			{ 0.5, -0.86 },
			{ 0.98, -0.2 },
			{ 1.1, 0.8 },
			{ 0, 0.92 },
		}, true, 3)
		card:Rim(bowl, 0.11, k.ink)
		card:Fill(bowl, 0xFFFFFF)
		card:Fill(Toon.oval(0, 0.8, 1.1, 0.3), k.ink)
		card:Fill(Toon.oval(0, 0.8, 1.0, 0.22), TEA)
		for i = -1, 1 do
			local u, v = i * 0.6, -0.5 + 0.1 * abs(i)
			card:Fill(Toon.oval(u, v, 0.15, 0.13), k.main)
			card:Fill(Toon.oval(u, v, 0.06, 0.06), k.glow)
		end
		Pals.face(card, w, { y = 0.12, size = 0.95, mood = "oh", ink = k.ink })
		return card.shape
	end, CARD)
end

-- 1 sugar with a ring, 2 a biscuit on a spoon, 3 the tea bag
local function guest(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "tea.guest" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if kind == 1 then
			local cube = Pals.box(-0.6, -0.5, 0.6, 0.72, 0.16)
			card:Rim(cube, 0.09, k.ink)
			card:Fill(cube, 0xFFFFFF)
			card:Fill(Pals.box(-0.5, 0.42, 0.5, 0.64, 0.08), 0xE8EEFA)
			Pals.face(card, w, { y = 0.22, size = 0.68, mood = mood, ink = k.ink })
			card:Fill(Toon.oval(0, -0.46, 1.0, 0.36), k.ink)
			card:Fill(Toon.oval(0, -0.46, 0.9, 0.27), 0xFFFFFF)
			for i = -2, 2 do
				if i % 2 == 0 then
					local u = i * 0.4
					card:Fill({
						u - 0.15,
						-0.2 - 0.02 * abs(i),
						u + 0.15,
						-0.2 - 0.02 * abs(i),
						u + 0.13,
						-0.7 + 0.06 * abs(i),
						u - 0.13,
						-0.7 + 0.06 * abs(i),
					}, k.main)
				end
			end
		elseif kind == 2 then
			card:Fill(Toon.oval(0, -0.74, 1.24, 0.24), k.ink)
			card:Fill(Toon.oval(0, -0.72, 1.14, 0.15), k.metal)
			card:Fill(Toon.oval(-0.4, -0.68, 0.4, 0.05), 0xFFFFFF)
			for side = -1, 1, 2 do
				card:Line({ { side * 0.5, 0.06 }, { side * 1.0, 0.24 } }, 0.2, k.ink, 1)
				card:Line({ { side * 0.24, -0.4 }, { side * 0.36, -0.68 } }, 0.2, k.ink, 1)
			end
			local cookie = Toon.oval(0, 0.06, 0.68, 0.64)
			card:Rim(cookie, 0.09, k.ink)
			card:Fill(cookie, 0xE8AE62)
			for _, p in
				{
					{ -0.42, 0.4 },
					{ 0.36, 0.48 },
					{ 0.5, -0.16 },
					{ -0.46, -0.24 },
					{ 0.04, -0.42 },
					{ -0.04, 0.52 },
				}
			do
				card:Fill(Toon.oval(p[1], p[2], 0.1, 0.08), 0x6B3A22)
			end
			Pals.face(card, w, { y = 0.12, size = 0.68, mood = mood, ink = k.ink })
		else
			card:Line({ { 0.3, 0.5 }, { 0.7, 0.9 }, { 1.1, 0.7 }, { 1.24, 0.96 } }, 0.07, k.ink, 3)
			local tag = Pals.box(1.02, 0.86, 1.56, 1.34, 0.08)
			card:Rim(tag, 0.07, k.ink)
			card:Fill(tag, k.accent)
			local bag = Toon.Brush.smooth({
				{ -0.44, 0.62 },
				{ 0.44, 0.62 },
				{ 0.72, 0.2 },
				{ 0.72, -0.6 },
				{ 0, -0.7 },
				{ -0.72, -0.6 },
				{ -0.72, 0.2 },
			}, true, 2)
			card:Rim(bag, 0.09, k.ink)
			card:Fill(bag, 0xFFF1D6)
			card:Fill(
				Toon.Brush.smooth({
					{ -0.62, -0.1 },
					{ 0, -0.24 },
					{ 0.62, -0.1 },
					{ 0.62, -0.52 },
					{ 0, -0.62 },
					{ -0.62, -0.52 },
				}, true, 2),
				0xC98A4A
			)
			Pals.face(card, w, { y = 0.22, size = 0.66, mood = mood, ink = k.ink })
		end
		return card.shape
	end, CARD)
end

return {
	id = "tea",
	slot = "trail",
	name = "Tea Time",
	line = "You knocked over the cup. The sugar has been waiting for this all week.",
	set = "toasted",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 20, parts = 22, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, river = {}, guests = {} }
		state.wake = Wake.new(kit, { every = 2.2, long = if kit.own then 20 else 15, flow = 12, from = 2.7 })
		for i = 1, 11 do
			state.river[i] = river(kit, i % 3 + 1)
		end
		state.cup, state.pool = cup(kit), pool(kit)
		Toon.rest()
		for i, kind in if kit.own then { 1, 2, 3 } else { 1, 2 } do
			state.guests[i] = if kind == 3
				then Toon.flip(kit, { guest(kit, 3, "sleep") })
				else Toon.flip(kit, { guest(kit, kind, "smile"), guest(kit, kind, "happy") })
			Toon.rest()
		end
		state.spot = kit:Point()
		state.steam = kit:Spray(state.spot, {
			sprite = "smoke",
			n = 20,
			rate = 10,
			life = { 0.9, 1.5 },
			speed = { 1, 2.5 },
			size = { { 0, 0.3 }, { 0.5, 1.0 }, { 1, 1.4 } },
			see = { { 0, 0.4 }, { 0.5, 0.6 }, { 1, 1 } },
			colour = { 0xFFFFFF, 0xFFF4E6 },
			from = "up",
			gravity = -3,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local function bend(s: number): number
			return 0.16 * scale * sin(s * 0.5 / scale - t * 2.2)
		end
		local last = max(wake.long - 0.9 * scale, 0)
		wake:Band(state.river, {
			wide = 2.4,
			side = bend,
			to = last,
		})
		if last > 1 * scale then
			wake:End(state.pool, last, 2.4, 0.03)
		else
			state.pool:Hide()
		end
		wake:Queue(state.guests, { first = 3.2, gap = 3.6, close = 2.4 }, function(one, i, own, size, s)
			local late = i * 1.7
			local ride = own * CFrame.new(-bend(s * scale), (0.3 + 0.16 * sin(t * 4.4 - late)) * scale, 0)
			one:Show(
				if i < 3 and (t + late) % 2.4 < 1.1 then 2 else 1,
				ride * CFrame.Angles(0, 0, (if i == 3 then 0.24 else 0.13) * sin(t * 2.7 - late)),
				V(1.16, 1.16, 0.3) * size
			)
		end)
		local size = min(1, wake.long / (4 * scale)) * scale
		if wake.shown > 0 and size > 0.05 then
			local own = wake:Upright(0.15 * scale)
			-- It is held upside down by nobody, and swings.
			state.cup:Put(
				own * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, pi * 0.86 + 0.12 * sin(t * 6)),
				V(0.86, 0.86, 0.3) * size
			)
			kit:Put(state.spot, wake:At(3 * scale))
			state.steam:Rate(1)
		else
			state.cup:Hide()
			state.steam:Rate(0)
		end
	end,
}
