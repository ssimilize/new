--!native
--[[
	Fresh Coat: a wide brush paints the sky in three colours, and it takes its work seriously. The paint is wet, it runs. A bird
	comes to sit down on it, wants to fly on, and cannot.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max = math.sin, math.abs, math.min, math.max
local CARD = { line = 0, tones = false }

local function tones(w: any, c: any): (any, { number })
	local k = Pals.colours(w, c)
	return k, { k.accent, k.glow, k.main }
end

local function stroke(kit: any, kind: number): any
	return Toon.thing(kit, "coat.stroke" .. kind, function(w, c)
		local card = Toon.card(w)
		local k, colours = tones(w, c)
		local mix = w.Colour.mix
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		for i, colour in colours do
			local a = -0.465 + (i - 1) * 0.31
			card:Fill({ a, 0.02, a + 0.31, 0.02, a + 0.31, -1.02, a, -1.02 }, colour)
			-- Wet: a long gleam, and the marks of the hairs.
			local u = a + 0.09
			card:Line(
				{ { u, -0.12 - 0.1 * Wake.hash(i, kind) }, { u, -0.55 - 0.3 * Wake.hash(i, kind + 3) } },
				{ 0.03, 0.045, 0.02 },
				mix(colour, 0xFFFFFF, 0.6),
				1
			)
			for n = 1, 2 do
				local v = -Wake.hash(i * 3 + n, kind + 7)
				local x = a + 0.17 + 0.08 * n - 0.03
				card:Line(
					{ { x, v }, { x, math.max(v - 0.4, -1) } },
					{ 0.012, 0.02, 0.008 },
					mix(colour, k.ink, 0.35),
					1
				)
			end
		end
		return card.shape
	end, CARD)
end

-- The end: every hair stopped at another place.
local function fringe(kit: any): any
	return Toon.thing(kit, "coat.fringe", function(w, c)
		local card = Toon.card(w)
		local k, colours = tones(w, c)
		local function comb(a: number, b: number, more: number, colour: number, seed: number)
			local path = { b, 0.03, a, 0.03 }
			for i = 0, 6 do
				local u = a + (b - a) * i / 6
				table.insert(path, u)
				table.insert(path, -(if i % 2 == 0 then 0.08 else 0.2 + 0.3 * Wake.hash(i, seed)) - more)
			end
			card:Fill(path, colour)
		end
		for i in colours do
			local a = -0.465 + (i - 1) * 0.31
			comb(a - 0.035, a + 0.345, 0.05, k.ink, i)
		end
		for i, colour in colours do
			local a = -0.465 + (i - 1) * 0.31
			comb(a, a + 0.31, 0, colour, i)
		end
		return card.shape
	end, CARD)
end

local function brush(kit: any): any
	return Toon.thing(kit, "coat.brush", function(w, c)
		local card = Toon.card(w)
		local k, colours = tones(w, c)
		local mix = w.Colour.mix
		local handle = Toon.Brush.smooth({
			{ -0.2, 0.9 },
			{ -0.16, 1.5 },
			{ -0.24, 2.1 },
			{ 0, 2.4 },
			{ 0.24, 2.1 },
			{ 0.16, 1.5 },
			{ 0.2, 0.9 },
		}, true, 3)
		card:Rim(handle, 0.09, k.ink)
		card:Fill(handle, 0xD98A4A)
		card:Fill(Toon.oval(0, 2.08, 0.09, 0.09), k.ink)
		local hairs = {
			-1.15,
			0.2,
			1.15,
			0.2,
			1.24,
			-0.5,
			0.8,
			-0.38,
			0.4,
			-0.56,
			0,
			-0.4,
			-0.4,
			-0.56,
			-0.8,
			-0.38,
			-1.24,
			-0.5,
		}
		card:Rim(hairs, 0.1, k.ink)
		card:Fill(hairs, 0xF2D9A8)
		for i, colour in colours do
			local a = -1.2 + (i - 1) * 0.8
			card:Fill({ a + 0.04, -0.05, a + 0.76, -0.05, a + 0.8, -0.44, a + 0.4, -0.5, a, -0.44 }, colour)
		end
		local band = Pals.box(-1.2, 0.1, 1.2, 1.0, 0.16)
		card:Rim(band, 0.09, k.ink)
		card:Fill(band, 0xDCE3F0)
		card:Fill(Pals.box(-1.2, 0.1, 1.2, 0.26, 0.06), mix(0xDCE3F0, k.ink, 0.3))
		Pals.face(card, w, { y = 0.62, size = 0.72, mood = "smile", ink = k.ink })
		return card.shape
	end, CARD)
end

local function drip(kit: any, which: number): any
	return Toon.thing(kit, "coat.drip" .. which, function(w, c)
		local card = Toon.card(w)
		local k, colours = tones(w, c)
		local path = Toon.Brush.smooth({
			{ -0.09, 0.05 },
			{ -0.07, -0.55 },
			{ -0.16, -0.82 },
			{ 0, -1 },
			{ 0.16, -0.82 },
			{ 0.07, -0.55 },
			{ 0.09, 0.05 },
		}, true, 3)
		card:Rim(path, 0.05, k.ink)
		card:Fill(path, colours[which])
		card:Fill(Toon.oval(-0.06, -0.8, 0.03, 0.06), 0xFFFFFF)
		return card.shape
	end, CARD)
end

-- 1 it looks down at its feet, 2 it flaps
local function bird(kit: any, pose: number): any
	return Toon.thing(kit, "coat.bird" .. pose, function(w, c)
		local card = Toon.card(w)
		local k = tones(w, c)
		local coat = 0x7FC4F4
		for side = -1, 1, 2 do
			card:Line({ { side * 0.2, 0.36 }, { side * 0.2, 0 }, { side * 0.36, -0.04 } }, 0.1, 0xFF8A34, 1)
			local wing = if pose == 1
				then Toon.Brush.smooth(
					{ { side * 0.5, 0.95 }, { side * 0.86, 0.6 }, { side * 0.62, 0.36 } },
					true,
					3
				)
				else Toon.Brush.smooth({
					{ side * 0.5, 1.0 },
					{ side * 1.05, 1.62 },
					{ side * 1.24, 1.2 },
					{ side * 0.95, 0.85 },
					{ side * 0.55, 0.7 },
				}, true, 3)
			card:Rim(wing, 0.08, k.ink)
			card:Fill(wing, w.Colour.mix(coat, k.ink, 0.25))
		end
		Pals.head(card, w, { kind = "chick", coat = coat, y = 0.88, size = 0.7, mood = "oh", ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "coat",
	slot = "trail",
	name = "Fresh Coat",
	line = "Three colours, one stroke. Please do not sit on the sky.",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 20, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, strokes = {}, drips = {}, birds = {} }
		state.wake = Wake.new(kit, { every = 2.3, long = if kit.own then 20 else 15, flow = 14, from = 2.7 })
		for i = 1, if kit.own then 10 else 8 do
			state.strokes[i] = stroke(kit, i % 3 + 1)
		end
		for i = 1, if kit.own then 7 else 5 do
			state.drips[i] = drip(kit, i % 3 + 1)
		end
		Toon.rest()
		state.brush, state.fringe = brush(kit), fringe(kit)
		for i = 1, if kit.own then 2 else 1 do
			state.birds[i] = Toon.flip(kit, { bird(kit, 1), bird(kit, 2) })
		end
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 20,
			rate = 14,
			life = { 0.5, 0.9 },
			speed = { 2, 5 },
			size = { { 0, 0.34 }, { 0.6, 0.4 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.glow, kit.colours.main },
			from = "ball",
			gravity = 18,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local long = max(wake.long - 1 * scale, 0)
		wake:Band(state.strokes, { wide = 2.5, to = long })
		wake:End(state.fringe, long, 2.5)
		local size = min(1, wake.long / 2) * scale
		if size > 0.03 then
			local own = wake:At(-0.35 * scale)
				* CFrame.new(-0.12 * scale * sin(t * 9), 0, -0.25)
				* CFrame.Angles(0, 0, 0.14 * sin(t * 9 + 1.4))
			state.brush:Put(own, V(1.05, 1.05 * (1 + 0.04 * sin(t * 18)), 0.3) * size)
			kit:Put(state.spot, own)
			state.drops:Rate(1)
		else
			state.brush:Hide()
			state.drops:Rate(0)
		end
		-- It runs down, wherever down is.
		wake:Each(state.drips, function(one, mark, share)
			local h = Wake.hash(mark.id, 4)
			if mark.s > long - 0.6 * scale then
				one:Hide()
				return
			end
			local down = 0.5 + 1.5 * (0.4 + h) * Ease.out(min(mark.age / 1.3, 1))
			local flat = abs(mark.y.Y) -- on a steep way the paint runs along it
			local own = Toon.upright(kit, mark.place - mark.x * (0.8 * (h - 0.5) * 2 * flat) * scale)
				* CFrame.new(0, -(1.2 * (1 - flat) - 0.1) * scale, -0.1)
			one:Put(own, V(1, down, 0.3) * share * scale * 1.1)
		end)
		for i, one in state.birds do
			local found = nil
			for _, mark in wake.marks do
				if mark.id % 7 == (i * 3) % 7 and mark.s > 1.6 * scale and mark.s < long - 1 * scale then
					found = mark
					break
				end
			end
			if found then
				-- It comes from above, stands, pulls, and pulls.
				local s = found.s / scale
				local land = Ease.at(s, 1.6, 3.2)
				local pull = if s > 4.6 then abs(sin(t * 12)) else 0
				local own = Toon.upright(kit, found.place)
					* CFrame.new(0, (3.2 * (1 - Ease.out(land)) - 0.1) * scale, -0.3)
				local grow = min(1, land * 3)
					* (1 - Ease.into(Ease.at(found.s, long - 3.5 * scale, long - 1 * scale)))
				one:Show(
					if land < 1 or pull > 0.35 then 2 else 1,
					own * CFrame.Angles(0, 0, 0.12 * sin(t * 12) * (if pull > 0 then 1 else 0)),
					V(1, 1 + 0.2 * pull, 0.3) * grow * scale * 1.25
				)
			else
				one:Hide()
			end
		end
	end,
}
