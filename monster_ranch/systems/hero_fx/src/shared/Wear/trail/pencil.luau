--!native
--[[
	Pencil and Rubber: a pencil hurries after her and draws one long line through the sky, with loops, hearts and stars in it,
	and it is very happy with that. Behind it comes a rubber, which is not. It has been doing this all day.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos = math.sin, math.cos
local Brush = Toon.Brush
local CARD = { line = 0, tones = false }

-- One stretch of the line: it begins and ends in the middle, straight. u to the right, v from 0 down to -1.
local WAYS: { { { number } } } = {
	{ -- a loop to the right
		{ 0, 0 },
		{ 0.02, -0.2 },
		{ -0.1, -0.52 },
		{ 0.08, -0.82 },
		{ 0.42, -0.78 },
		{ 0.5, -0.5 },
		{ 0.3, -0.27 },
		{ 0.02, -0.42 },
		{ -0.05, -0.75 },
		{ 0, -1 },
	},
	{ -- a wave
		{ 0, 0 },
		{ 0.12, -0.12 },
		{ 0.3, -0.27 },
		{ 0.12, -0.42 },
		{ -0.22, -0.56 },
		{ -0.28, -0.74 },
		{ -0.08, -0.9 },
		{ 0, -1 },
	},
	{ -- a loop to the left
		{ 0, 0 },
		{ -0.02, -0.2 },
		{ 0.1, -0.52 },
		{ -0.08, -0.82 },
		{ -0.42, -0.78 },
		{ -0.5, -0.5 },
		{ -0.3, -0.27 },
		{ -0.02, -0.42 },
		{ 0.05, -0.75 },
		{ 0, -1 },
	},
}

local function stretch(kit: any, kind: number, hue: number): any
	return Toon.thing(kit, "pencil.line" .. kind .. "." .. hue, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local tones = { k.main, k.accent, k.glow, 0xFF7FB0 }
		local colour = mix(tones[hue], 0xFFFFFF, 0.1)
		if kind <= 3 then
			card:Line(WAYS[kind], 0.17, k.ink, 4)
			card:Line(WAYS[kind], 0.085, colour, 4)
		else
			-- A heart or a star hangs in the line, filled in with colour.
			local path = if kind == 4
				then Brush.smooth({
					{ 0, -0.86 },
					{ -0.4, -0.5 },
					{ -0.42, -0.24 },
					{ -0.2, -0.14 },
					{ 0, -0.3 },
					{ 0.2, -0.14 },
					{ 0.42, -0.24 },
					{ 0.4, -0.5 },
				}, true, 3)
				else Brush.star(0, -0.5, 0.46, 0.5, 5)
			for pass = 1, 2 do
				local wide, tone = if pass == 1 then 0.17 else 0.085, if pass == 1 then k.ink else colour
				card:Line({ { 0, 0 }, { 0, -0.2 } }, wide, tone, 1)
				card:Line({ { 0, -0.8 }, { 0, -1 } }, wide, tone, 1)
			end
			card:Rim(path, 0.055, k.ink)
			card:Fill(path, colour)
			card:Fill(Toon.grow(path, -0.07), mix(colour, 0xFFFFFF, 0.45))
		end
		return card.shape
	end, CARD)
end

-- The tip is at 0, the pencil stands above it.
local function pencil(kit: any): any
	return Toon.thing(kit, "pencil.pencil", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local all = { 0, 0, 0.3, 0.52, 0.3, 1.86, 0.2, 2.02, -0.2, 2.02, -0.3, 1.86, -0.3, 0.52 }
		card:Rim(all, 0.07, k.ink)
		card:Fill({ 0, 0, 0.3, 0.52, -0.3, 0.52 }, 0xFFE2B8)
		card:Fill({ 0, 0, 0.115, 0.2, -0.115, 0.2 }, k.ink)
		card:Fill({
			-0.3,
			0.52,
			-0.2,
			0.44,
			-0.1,
			0.54,
			0,
			0.44,
			0.1,
			0.54,
			0.2,
			0.44,
			0.3,
			0.52,
			0.3,
			1.6,
			-0.3,
			1.6,
		}, k.glow)
		card:Fill({ 0.12, 0.52, 0.2, 0.44, 0.3, 0.52, 0.3, 1.6, 0.12, 1.6 }, mix(k.glow, 0xC86A1E, 0.4))
		card:Fill({ -0.3, 1.52, 0.3, 1.52, 0.3, 1.7, -0.3, 1.7 }, 0xE4E8F2)
		card:Fill({ -0.3, 1.58, 0.3, 1.58, 0.3, 1.62, -0.3, 1.62 }, 0x9AA2B8)
		card:Fill({ -0.3, 1.7, 0.3, 1.7, 0.3, 1.86, 0.2, 2.02, -0.2, 2.02, -0.3, 1.86 }, 0xFF8FB0)
		Pals.face(card, w, { x = 0, y = 1.18, size = 0.34, mood = "happy", ink = k.ink })
		-- Two small arms, out of joy.
		for side = -1, 1, 2 do
			card:Line({ { side * 0.3, 0.92 }, { side * 0.5, 1.0 }, { side * 0.6, 1.2 } }, 0.07, k.ink, 3)
		end
		return card.shape
	end, CARD)
end

local function rubber(kit: any, mood: string): any
	return Toon.thing(kit, "pencil.rubber." .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local function block(u: number, v: number, ru: number, rv: number): { number }
			return Brush.oval(u, v, ru, rv, 0, 4)
		end
		card:Rim(block(0, 0.62, 0.72, 0.62), 0.07, k.ink)
		card:Fill(block(0, 0.62, 0.72, 0.62), 0xFFB3C7)
		card:Fill(block(0, 0.24, 0.7, 0.24), 0xE8809E)
		-- Its paper sleeve.
		card:Fill({ -0.72, 0.74, 0.72, 0.74, 0.7, 1.16, 0.5, 1.23, -0.5, 1.23, -0.7, 1.16 }, k.main)
		card:Fill({ -0.72, 0.74, 0.72, 0.74, 0.72, 0.82, -0.72, 0.82 }, mix(k.main, 0xFFFFFF, 0.6))
		card:Fill({ -0.72, 1.0, 0.72, 1.0, 0.71, 1.06, -0.71, 1.06 }, mix(k.main, 0xFFFFFF, 0.6))
		Pals.face(card, w, { x = 0, y = 0.52, size = 0.56, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "pencil",
	slot = "trail",
	name = "Pencil and Rubber",
	line = "One draws on the sky behind you. The other one tidies up.",
	set = "paperwind",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 16, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		state.wake = Wake.new(kit, { every = 2.5, long = if kit.own then 21 else 17, flow = 15, from = 1.9 })
		state.line = {}
		-- (in an order that has a heart or a star now and then)
		for i, kind in
			if kit.own then { 1, 2, 4, 3, 1, 2, 5, 3, 1, 2, 4, 3 } else { 1, 2, 4, 3, 1, 2, 5, 3, 1 }
		do
			state.line[i] = stretch(kit, kind, (i - 1) % 4 + 1)
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.pencil = pencil(kit)
		state.rubber = Toon.flip(kit, { rubber(kit, "grr"), rubber(kit, "sulk") })
		state.spot = kit:Point()
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 26,
			rate = 24,
			life = { 0.35, 0.8 },
			speed = { 2, 6 },
			size = { { 0, 0.3 }, { 0.6, 0.36 }, { 1, 0 } },
			colour = { 0xE8809E, 0xC85A80 },
			from = "ball",
			gravity = 12,
			spin = { -200, 200 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		-- The rubber has a hard time: it nearly gets there, and falls back.
		local gap = 0.9 + 0.07 * sin(t * 1.3)
		local to = wake.long * gap
		wake:Band(state.line, {
			wide = function(_, _, share)
				return 2.3 * share
			end,
			to = to,
		})
		if wake.shown == 0 then
			state.pencil:Hide()
			state.rubber:Hide()
			state.crumbs:Rate(0)
			return
		end
		local grown = math.min(1, wake.long / 3) * scale
		local own = wake:At(0) * CFrame.Angles(0, 0, 1.0 + 0.36 * sin(t * 13)) * CFrame.new(0, 0, -0.5)
		state.pencil:Put(own, V(1.45, 1.45 * (1 + 0.05 * sin(t * 26)), 0.3) * grown)
		local rub = sin(t * 17)
		local spot = wake:Upright(to, 0.42 * scale * rub, -0.25 * scale)
		local late = math.min(1, math.max(0, wake.long / scale - 5) / 3) * scale
		if late > 0.03 then
			state.rubber:Show(
				if t % 2.6 < 1.9 then 1 else 2,
				spot * CFrame.Angles(0, 0, 0.2 * cos(t * 17)) * CFrame.new(0, 0, -0.2),
				V(1.6 * (1 + 0.08 * cos(t * 34)), 1.6 * (1 - 0.08 * cos(t * 34)), 0.3) * late
			)
			kit:Put(state.spot, spot)
		else
			state.rubber:Hide()
		end
		state.crumbs:Rate(if late > 0.5 then 1 else 0)
	end,
}
