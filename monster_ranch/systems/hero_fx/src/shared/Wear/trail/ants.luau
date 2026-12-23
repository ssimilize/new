--!native
--[[
	Picnic Thieves: they have the cake, they have the sandwich, they have the cherry, and they are leaving by air. The last one
	carries the whole melon and does not want help.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs = math.sin, math.abs
local CARD = { line = 0, tones = false }

-- The table-cloth they ran over; it came along as well.
local function cloth(kit: any): any
	return Toon.thing(kit, "ants.cloth", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		card:Fill({ -0.45, 0.02, 0.45, 0.02, 0.45, -1.02, -0.45, -1.02 }, 0xFFFFFF)
		for i = 0, 3 do
			for j = 0, 3 do
				local u, v = -0.45 + i * 0.225, -j / 4
				local colour = if (i + j) % 2 == 0
					then k.accent
					elseif i % 2 == 0 then w.Colour.mix(k.accent, k.white, 0.55)
					else nil
				if colour then
					card:Fill(
						{ u, v + 0.005, u + 0.225, v + 0.005, u + 0.225, v - 0.25, u, v - 0.25 },
						colour
					)
				end
			end
		end
		return card.shape
	end, CARD)
end

-- step 1 / 2; it looks at us and holds its load over its head. Its feet at -1.
local function ant(kit: any, step: number, mood: string, strong: boolean): any
	return Toon.thing(kit, "ants.ant" .. step .. mood .. (if strong then "s" else ""), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = 0x7A3B34
		local lift = if step == 1 then 0.12 else -0.12
		for i = 0, 1 do
			for side = -1, 1, 2 do
				local up = lift * side * (if i == 0 then 1 else -1)
				card:Line({
					{ side * 0.26, -0.5 },
					{ side * (0.62 + 0.14 * i), -0.46 - 0.12 * i + up },
					{ side * (0.62 + 0.16 * i), -0.98 + math.max(up, 0) },
				}, 0.12, k.ink, 1)
			end
		end
		for side = -1, 1, 2 do
			card:Line({ { side * 0.3, -0.3 }, { side * 0.86, 0.1 }, { side * 0.66, 0.86 } }, 0.13, k.ink, 2)
			card:Line({ { side * 0.2, 0.56 }, { side * 0.3, 0.8 }, { side * 0.5, 0.82 } }, 0.07, k.ink, 2)
		end
		local belly = Toon.oval(0, -0.52, 0.42, 0.38)
		card:Rim(belly, 0.08, k.ink)
		card:Fill(belly, coat)
		card:Fill(Toon.oval(-0.12, -0.42, 0.14, 0.09, 0.4), 0xB4645A)
		local head = Toon.oval(0, 0.16, 0.6, 0.5)
		card:Rim(head, 0.08, k.ink)
		card:Fill(head, 0x98483F)
		card:Fill(Toon.oval(-0.28, 0.42, 0.16, 0.08, 0.5), 0xC97A6E)
		Pals.face(card, w, { y = 0.16, size = 0.7, mood = mood, ink = k.ink })
		if strong then
			card:Line({ { -0.56, 0.44 }, { 0, 0.58 }, { 0.56, 0.44 } }, 0.17, k.ink, 3)
			card:Line({ { -0.56, 0.44 }, { 0, 0.58 }, { 0.56, 0.44 } }, 0.09, k.glow, 3)
		end
		return card.shape
	end, CARD)
end

-- Its lower side at 0: 1 cake, 2 sandwich, 3 cherry, 4 cheese, 5 the melon
local function load(kit: any, kind: number): any
	return Toon.thing(kit, "ants.load" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if kind == 1 then
			local cake = Pals.box(-0.86, 0, 0.86, 0.86, 0.12)
			card:Fill(Toon.oval(0, 1.2, 0.27, 0.27), k.ink)
			card:Rim(cake, 0.09, k.ink)
			card:Fill(cake, 0xF6C98A)
			card:Fill({ -0.86, 0.34, 0.86, 0.34, 0.86, 0.46, -0.86, 0.46 }, 0xE8536E)
			local cream = Toon.Brush.smooth({
				{ -0.9, 0.9 },
				{ 0.9, 0.9 },
				{ 0.88, 0.56 },
				{ 0.6, 0.7 },
				{ 0.36, 0.5 },
				{ 0.08, 0.7 },
				{ -0.22, 0.52 },
				{ -0.5, 0.7 },
				{ -0.86, 0.54 },
			}, true, 3)
			card:Rim(cream, 0.05, k.ink)
			card:Fill(cream, 0xFFF6EE)
			card:Fill(Toon.oval(0, 1.2, 0.19, 0.19), 0xE8384F)
			card:Fill(Toon.oval(-0.06, 1.27, 0.06, 0.05), 0xFFFFFF)
		elseif kind == 2 then
			for i, row in
				{
					{ 0, 0.26, 0xF0B868 },
					{ 0.24, 0.42, 0x79CF58 },
					{ 0.38, 0.54, 0xFF7B6B },
					{ 0.5, 0.64, 0xFFE07A },
					{ 0.62, 0.98, 0xF0B868 },
				}
			do
				local wide = if i % 2 == 0 then 1.0 else 0.92
				local box = Pals.box(-wide, row[1], wide, row[2], 0.1)
				card:Rim(box, 0.07, k.ink)
				card:Fill(box, row[3])
			end
			card:Fill(Pals.box(-0.8, 0.76, 0.8, 0.9, 0.06), 0xFFD79A)
		elseif kind == 3 then
			card:Line({ { 0.05, 0.9 }, { 0.12, 1.3 }, { 0.42, 1.52 } }, 0.13, k.ink, 3)
			card:Fill(Toon.oval(0, 0.5, 0.58, 0.55), k.ink)
			card:Fill(Toon.oval(0, 0.5, 0.48, 0.45), 0xE8384F)
			card:Fill(Toon.oval(-0.18, 0.68, 0.13, 0.08, 0.6), 0xFFFFFF)
			local leaf = Toon.oval(0.62, 1.4, 0.26, 0.13, 0.4)
			card:Rim(leaf, 0.06, k.ink)
			card:Fill(leaf, 0x5FC458)
		elseif kind == 4 then
			local cheese = { -0.9, 0, 0.9, 0, 0.9, 0.5, -0.5, 1.06, -0.9, 0.62 }
			card:Rim(cheese, 0.09, k.ink)
			card:Fill(cheese, 0xFFC933)
			card:Fill({ -0.9, 0.62, -0.5, 1.06, 0.9, 0.5 }, 0xFFE27A)
			for _, p in { { -0.5, 0.3, 0.14 }, { 0.05, 0.2, 0.1 }, { 0.5, 0.3, 0.13 } } do
				card:Fill(Toon.oval(p[1], p[2], p[3], p[3]), 0xD98E1C)
			end
		else
			local melon = Toon.oval(0, 0.92, 1.3, 1.0)
			card:Rim(melon, 0.1, k.ink)
			card:Fill(melon, 0x3FA24F)
			for i = -2, 2 do
				local u = i * 0.5
				card:Line(
					{ { u * 0.4, 1.86 }, { u, 0.92 }, { u * 0.4, -0.02 } },
					{ 0.05, 0.2, 0.05 },
					0x237238,
					4
				)
			end
			card:Fill(Toon.oval(-0.6, 1.46, 0.3, 0.13, 0.55), 0xA9E59A)
		end
		return card.shape
	end, CARD)
end

return {
	id = "ants",
	slot = "trail",
	name = "Picnic Thieves",
	line = "They have the cake, and they are leaving by air.",
	tier = 3,
	channels = { "accent", "glow" },
	budget = { particles = 16, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, cloth = {}, ants = {}, loads = {} }
		state.wake = Wake.new(kit, { every = 2.3, long = if kit.own then 20 else 15, flow = 9, from = 2 })
		for i = 1, if kit.own then 11 else 8 do
			state.cloth[i] = cloth(kit)
		end
		for i, kind in if kit.own then { 1, 3, 2, 4, 5 } else { 1, 3, 5 } do
			local mood = if kind == 5 then "grr" elseif kind == 3 then "happy" else "smile"
			state.ants[i] = Toon.flip(kit, { ant(kit, 1, mood, kind == 5), ant(kit, 2, mood, kind == 5) })
			state.loads[i] = load(kit, kind)
			Toon.rest()
		end
		state.spot = kit:Point()
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 16,
			rate = 11,
			life = { 0.5, 0.9 },
			speed = { 1, 4 },
			size = { { 0, 0.26 }, { 0.8, 0.26 }, { 1, 0 } },
			colour = { 0xF6C98A, 0xFFF6EE, 0xE8536E },
			from = "ball",
			gravity = 14,
			spin = { -180, 180 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		wake:Band(state.cloth, { wide = 1.5 })
		local count = #state.ants
		local gap = if wake.near > 0.5 then 2.4 else 2.75
		for i, one in state.ants do
			local last = i == count
			local s = 1.6 + gap * (i - 1) + (if last then 0.4 else 0)
			local size = wake:Seat(s)
			if size == 0 then
				one:Hide()
				state.loads[i]:Hide()
				continue
			end
			local late = i * 1.3
			local hop = abs(sin(t * 9 - late))
			local own = wake:Upright(
				s * scale,
				(if last then 0.2 else 0.08) * scale * sin(t * 3 - late),
				(0.2 + 0.12 * hop) * scale
			) * CFrame.new(0, 0, if wake.near > 0.5 then -0.1 * i else -0.1 - 0.05 * i)
			one:Show(
				if sin(t * 18 - late * 2) > 0 then 1 else 2,
				own,
				V(0.86, 0.86 * (0.94 + 0.08 * hop), 0.3) * size
			)
			-- What they carry comes down a little later than they do.
			local tilt = (if last then 0.2 else 0.12) * sin(t * 4.5 - late)
			state.loads[i]:Put(
				own
					* CFrame.new(0, (0.66 + 0.1 * abs(sin(t * 9 - late - 0.6))) * scale, -0.04)
					* CFrame.Angles(0, 0, tilt),
				V(0.8, 0.8 * (1 - 0.06 * hop), 0.3) * size
			)
			if i == 1 then
				kit:Put(state.spot, own * CFrame.new(0, 0.7 * scale, 0))
			end
		end
		state.crumbs:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
