--!native
--[[
	Garden Party: a string of coloured lamps that light up one after the other, as if somebody ran along it. One lamp sleeps. A
	moth in love goes from one to the next and cannot decide.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, min, max, floor, pi = math.sin, math.cos, math.min, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

local function cord(kit: any): any
	return Toon.thing(kit, "lights.cord", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		card:Fill({ -0.2, 0.02, 0.16, 0.02, 0.16, -1.02, -0.2, -1.02 }, 0x3F8F5B)
		return card.shape
	end, CARD)
end

-- It hangs from 0. lit 0 dark, 1 light with a face, 2 asleep
local function lamp(kit: any, tone: number, lit: number): any
	return Toon.thing(kit, "lights.lamp" .. tone .. lit, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local colour = ({ k.glow, k.accent, 0x7BE0FF, k.main })[tone]
		if lit == 1 then
			-- Rays: a light that is drawn.
			for i = 0, 8 do
				local a = i / 9 * 2 * pi
				card:Line(
					{ { cos(a) * 0.98, -1.0 + sin(a) * 0.98 }, { cos(a) * 1.26, -1.0 + sin(a) * 1.26 } },
					{ 0.05, 0.13, 0.05 },
					mix(colour, 0xFFFFFF, 0.55),
					1
				)
			end
		end
		local glass = Toon.Brush.smooth({
			{ -0.3, -0.4 },
			{ -0.7, -0.9 },
			{ -0.5, -1.5 },
			{ 0, -1.7 },
			{ 0.5, -1.5 },
			{ 0.7, -0.9 },
			{ 0.3, -0.4 },
		}, true, 3)
		card:Rim(glass, 0.1, k.ink)
		card:Fill(
			glass,
			if lit == 1
				then mix(colour, 0xFFFFFF, 0.32)
				else mix(colour, k.ink, if lit == 2 then 0.38 else 0.3)
		)
		if lit == 1 then
			card:Fill(Toon.oval(0, -1.0, 0.44, 0.44), mix(colour, 0xFFFFFF, 0.72))
		end
		card:Fill(
			Toon.oval(-0.36, -0.86, 0.09, 0.2, 0.4),
			if lit == 1 then 0xFFFFFF else mix(colour, 0xFFFFFF, 0.4)
		)
		local cap = Pals.box(-0.32, -0.5, 0.32, 0.04, 0.08)
		card:Rim(cap, 0.09, k.ink)
		card:Fill(cap, 0x3F8F5B)
		card:Line({ { -0.3, -0.24 }, { 0.3, -0.24 } }, 0.07, k.ink, 1)
		Pals.face(card, w, {
			y = -1.0,
			size = 0.62,
			mood = if lit == 1 then "happy" elseif lit == 2 then "sleep" else "blink",
			ink = k.ink,
			cheek = if lit == 1 then nil else false,
		})
		return card.shape
	end, CARD)
end

local function moth(kit: any, beat: number): any
	return Toon.thing(kit, "lights.moth" .. beat, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for side = -1, 1, 2 do
			local high = if beat == 1 then 1 else 0.45
			for _, p in { { 0.62, 0.34, 0.6, 0.46, 0xE8D6C2 }, { 0.48, -0.34, 0.42, 0.34, 0xD0B49A } } do
				local wing = Toon.oval(side * p[1], p[2] * high, p[3], p[4] * high, side * 0.5)
				card:Rim(wing, 0.08, k.ink)
				card:Fill(wing, p[5])
			end
			card:Fill(Toon.oval(side * 0.7, 0.36 * high, 0.22, 0.2 * high), k.main)
			card:Line({ { side * 0.12, 0.5 }, { side * 0.26, 0.86 }, { side * 0.5, 0.92 } }, 0.08, k.ink, 3)
		end
		local body = Toon.oval(0, -0.14, 0.27, 0.56)
		card:Rim(body, 0.08, k.ink)
		card:Fill(body, 0xFFF3E2)
		local head = Toon.oval(0, 0.3, 0.42, 0.36)
		card:Rim(head, 0.08, k.ink)
		card:Fill(head, 0xFFF3E2)
		Pals.face(card, w, { y = 0.32, size = 0.46, mood = "happy", ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "lights",
	slot = "trail",
	name = "Garden Party",
	line = "The lamps are lit one by one. The moth would like to be introduced.",
	set = "lanternmoth",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 18, parts = 32, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, cord = {}, lamps = {} }
		state.wake = Wake.new(
			kit,
			{ every = 2.4, long = if kit.own then 20 else 15, flow = 8, from = 2.2, low = -0.2 }
		)
		for i = 1, 10 do
			state.cord[i] = cord(kit)
		end
		for i = 1, 9 do
			state.lamps[i] =
				Toon.flip(kit, { lamp(kit, i % 4 + 1, 0), lamp(kit, i % 4 + 1, if i == 5 then 2 else 1) })
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.moth = Toon.flip(kit, { moth(kit, 1), moth(kit, 2) })
		state.spot = kit:Point()
		state.hearts = kit:Spray(state.spot, {
			sprite = "heart",
			n = 8,
			rate = 4,
			life = { 0.8, 1.3 },
			speed = { 1, 2 },
			size = { { 0, 0 }, { 0.3, 0.42 }, { 1, 0 } },
			colour = { 0xFF7BA8, 0xFFFFFF },
			from = "up",
			gravity = -3,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		wake:Band(state.cord, { wide = 0.2 })
		-- The light runs down the string and out at the end; four lamps at a time.
		local best, place = -1, nil
		wake:Each(state.lamps, function(one, mark, share)
			local wave = sin(mark.s / scale * 0.62 - t * 3.4)
			local lit = wave > -0.15
			local own = Toon.upright(kit, mark.place)
				* CFrame.new(0, 0, -0.16 - (if wake.near > 0.5 then 0.02 * mark.s else 0))
				* CFrame.Angles(0, 0, 0.2 * sin(t * 3.3 + mark.id * 1.3))
			one:Show(
				if lit then 2 else 1,
				own,
				V(0.86, 0.86, 0.3) * max(share, 0.01) * scale * (1 + 0.08 * max(wave, 0))
			)
			if wave > best and mark.s > 1.4 * scale then
				best, place = wave, own * CFrame.new(0, -1.0 * scale, -0.2)
			end
		end)
		if place and wake.shown > 0 then
			-- It flies after the light and never quite gets there.
			local aim = place.Position
				+ V(0, 0.9 * scale * sin(t * 4.3), 0)
				+ place.XVector * 1.3 * scale * cos(t * 3.1)
			local rel = aim - wake.first.place
			state.at = if state.at then state.at + (rel - state.at) * min(dt * 4, 1) else rel
			local at = Toon.upright(kit, wake.first.place + state.at) * CFrame.new(0, 0, -0.45)
			state.moth:Show(
				floor(t * 14) % 2 + 1,
				at * CFrame.Angles(0, 0, 0.25 * sin(t * 5)),
				V(0.72, 0.72, 0.3) * scale * min(1, wake.shown)
			)
			kit:Put(state.spot, at)
			state.hearts:Rate(1)
		else
			state.moth:Hide()
			state.hearts:Rate(0)
		end
	end,
}
