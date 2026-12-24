--!native
--[[
	Catchy Tune: a sheet of music unrolls behind her, and the notes on it cannot sit still. They hop to the beat, sing when it is
	their turn, and the big round one sings the loudest and always at the wrong moment.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, floor = math.sin, math.floor
local CARD = { line = 0, tones = false }

local function sheet(kit: any, bar: boolean): any
	return Toon.thing(kit, "tune.sheet" .. (if bar then 1 else 2), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		card:Fill({ -0.46, 0.02, 0.46, 0.02, 0.46, -1.02, -0.46, -1.02 }, 0xFFF6E0)
		card:Fill({ -0.46, 0.02, -0.38, 0.02, -0.38, -1.02, -0.46, -1.02 }, k.accent)
		card:Fill({ 0.38, 0.02, 0.46, 0.02, 0.46, -1.02, 0.38, -1.02 }, k.accent)
		for i = -2, 2 do
			local u = i * 0.135
			card:Fill(
				{ u - 0.012, 0.02, u + 0.012, 0.02, u + 0.012, -1.02, u - 0.012, -1.02 },
				w.Colour.mix(k.ink, 0xFFF6E0, 0.25)
			)
		end
		if bar then
			card:Fill({ -0.27, -0.47, 0.27, -0.47, 0.27, -0.52, -0.27, -0.52 }, k.ink)
		end
		return card.shape
	end, CARD)
end

-- The sheet is still rolled up there.
local function roll(kit: any): any
	return Toon.thing(kit, "tune.roll", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = Pals.box(-0.56, -0.13, 0.56, 0.13, 0.12)
		card:Rim(path, 0.035, k.ink)
		card:Fill(path, 0xFFF6E0)
		card:Fill(Pals.box(-0.56, -0.13, 0.56, -0.02, 0.05), 0xE9D9B4)
		for side = -1, 1, 2 do
			card:Fill(Pals.box(side * 0.5 - 0.09, -0.16, side * 0.5 + 0.09, 0.16, 0.08), k.ink)
			card:Fill(Pals.box(side * 0.5 - 0.06, -0.13, side * 0.5 + 0.06, 0.13, 0.06), k.accent)
		end
		return card.shape
	end, CARD)
end

-- kind 1 a short one, 2 with a flag, 3 two that hold hands, 4 the big round one. Its foot at 0.
local function note(kit: any, kind: number, sings: boolean): any
	return Toon.thing(kit, "tune.note" .. kind .. (if sings then "a" else "b"), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ k.main, k.glow, k.accent, 0x63C7F2 })[kind]
		local mood = if sings then "open" elseif kind == 4 then "sleep" else "smile"
		local mix = w.Colour.mix
		local function head(u: number, v: number, r: number, stem: number, flag: boolean?)
			if stem > 0 then
				card:Line({ { u + r * 0.86, v }, { u + r * 0.86, v + stem } }, 0.24, k.ink, 1)
			end
			if flag then
				local path = Toon.Brush.smooth({
					{ u + r * 0.8, v + stem + 0.05 },
					{ u + r * 1.5, v + stem - 0.35 },
					{ u + r * 1.75, v + stem - 0.9 },
					{ u + r * 1.2, v + stem - 0.55 },
					{ u + r * 0.8, v + stem - 0.5 },
				}, true, 3)
				card:Rim(path, 0.07, k.ink)
				card:Fill(path, colour)
			end
			local path = Toon.oval(u, v, r, r * 0.84, 0.25)
			card:Rim(path, 0.09, k.ink)
			card:Fill(path, colour)
			card:Fill(
				Toon.oval(u - r * 0.4, v + r * 0.42, r * 0.26, r * 0.13, 0.5),
				mix(colour, 0xFFFFFF, 0.6)
			)
			if stem > 0 then
				card:Line({ { u + r * 0.86, v + 0.1 }, { u + r * 0.86, v + stem - 0.05 } }, 0.11, colour, 1)
			end
			Pals.face(card, w, { x = u, y = v + r * 0.06, size = r * 0.95, mood = mood, ink = k.ink })
		end
		if kind == 1 then
			head(0, 0.55, 0.62, 1.5)
		elseif kind == 2 then
			head(0, 0.55, 0.6, 1.6, true)
		elseif kind == 3 then
			local bar = { -0.24, 2.1, 1.22, 2.36, 1.22, 1.98, -0.24, 1.72 }
			card:Rim(bar, 0.08, k.ink)
			head(-0.66, 0.5, 0.5, 1.4)
			head(0.66, 0.6, 0.5, 1.5)
			card:Fill(bar, colour)
		else
			head(0, 0.75, 0.9, 0)
			for side = -1, 1, 2 do
				card:Line(
					{ { side * 0.3, 0.05 }, { side * 0.36, -0.14 }, { side * 0.52, -0.14 } },
					0.1,
					k.ink,
					2
				)
			end
		end
		return card.shape
	end, CARD)
end

return {
	id = "tune",
	slot = "trail",
	name = "Catchy Tune",
	line = "It is stuck in the sky now. Sorry about that.",
	set = "encore",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 16, parts = 32, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, sheet = {}, notes = {} }
		state.wake = Wake.new(kit, { every = 2.5, long = if kit.own then 20 else 15, flow = 13, from = 2 })
		for i = 1, if kit.own then 9 else 8 do
			state.sheet[i] = sheet(kit, i % 2 == 0)
		end
		for i, kind in if kit.own then { 1, 3, 2, 4, 1, 2, 3, 2, 4 } else { 1, 3, 2, 4, 1, 3, 2, 1 } do
			state.notes[i] = Toon.flip(kit, { note(kit, kind, false), note(kit, kind, true) })
			state.notes[i].kind = kind
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.rolls = { roll(kit), roll(kit) }
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 16,
			life = { 0.4, 0.8 },
			speed = { 2, 5 },
			size = { { 0, 0 }, { 0.25, 0.5 }, { 1, 0 } },
			colour = { kit.colours.glow, kit.colours.accent, 0xFFFFFF },
			from = "ball",
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		wake:Band(state.sheet, { wide = 2.6 })
		wake:End(state.rolls[1], 0, 2.6, 0.12)
		wake:End(state.rolls[2], wake.long, 2.6, 0.12)
		local beat = t * 2.4
		local now = floor(beat)
		local part = beat - now
		wake:Each(state.notes, function(one, mark, share)
			local wrong = one.kind == 4
			local mine = (mark.id + now) % 3 == 0
			-- (the round one comes half a beat too late)
			local p = if wrong then (part + 0.5) % 1 else part
			local up = if mine or wrong then Ease.hop(math.min(p * 1.5, 1)) * 0.85 else 0
			local wide, tall = 1, 1
			if up == 0 then
				wide, tall = Ease.squash((p - (if mine or wrong then 0.66 else 0)) * 0.42, 0.3)
			else
				tall = 1.08
			end
			local own = wake:Upright(
				mark.s,
				(0.55 * (Wake.hash(mark.id, 2) - 0.5)) * scale,
				(up - 0.55) * scale
			) * CFrame.Angles(0, 0, 0.12 * sin(beat * math.pi + mark.id))
			one:Show(
				if up > 0.05 then 2 else 1,
				own * CFrame.new(0, 0, -0.25),
				V(0.95 * wide, 0.95 * tall, 0.3) * share * scale
			)
			if mine and one.sang ~= now and mark.s > 1.5 * scale and state.rang ~= now then
				one.sang, state.rang = now, now
				kit:Put(state.spot, own * CFrame.new(0, 1.2 * scale, -0.4))
				state.stars:Burst(4)
			end
		end)
	end,
}
