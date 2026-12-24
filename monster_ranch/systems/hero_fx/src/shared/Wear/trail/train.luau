--!native
--[[
	Last Train: rails lay themselves through the sky behind her, and on them comes a small train that is late, as always. In its
	wagons sit a duck, a bear and somebody who sleeps and has missed the stop.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max = math.sin, math.abs, math.min, math.max
local CARD = { line = 0, tones = false }

local function rails(kit: any): any
	return Toon.thing(kit, "train.rails", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for i = 0, 2 do
			local v = -(i + 0.5) / 3
			card:Fill({ -0.5, v + 0.085, 0.5, v + 0.085, 0.5, v - 0.085, -0.5, v - 0.085 }, k.ink)
			card:Fill(
				{ -0.46, v + 0.05, 0.46, v + 0.05, 0.46, v - 0.05, -0.46, v - 0.05 },
				if i == 1 then 0xB9733E else 0xA05F32
			)
		end
		for side = -1, 1, 2 do
			local u = side * 0.29
			card:Fill({ u - 0.075, 0.02, u + 0.075, 0.02, u + 0.075, -1.02, u - 0.075, -1.02 }, k.ink)
			card:Fill({ u - 0.04, 0.02, u + 0.04, 0.02, u + 0.04, -1.02, u - 0.04, -1.02 }, 0xE6ECF6)
		end
		return card.shape
	end, CARD)
end

-- Seen from above, it drives to +v. One unit to each side.
local function engine(kit: any): any
	return Toon.thing(kit, "train.engine", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local nose = { -0.8, 0.86, 0, 1.5, 0.8, 0.86 }
		card:Rim(nose, 0.1, k.ink)
		card:Fill(nose, k.glow)
		card:Fill({ -0.4, 0.9, 0, 1.28, 0.4, 0.9 }, w.Colour.mix(k.glow, 0xC86A1E, 0.4))
		local boiler = Pals.box(-0.74, -0.9, 0.74, 1.05, 0.5)
		card:Rim(boiler, 0.1, k.ink)
		card:Fill(boiler, k.main)
		card:Fill(Pals.box(-0.5, -0.8, -0.24, 0.85, 0.12), k.pale)
		local cab = Pals.box(-1, -1.5, 1, -0.5, 0.22)
		card:Rim(cab, 0.1, k.ink)
		card:Fill(cab, k.accent)
		card:Fill(Pals.box(-0.86, -1.38, 0.86, -0.92, 0.16), k.soft)
		-- The chimney, from above.
		card:Fill(Toon.oval(0, 0.72, 0.36, 0.36), k.ink)
		card:Fill(Toon.oval(0, 0.72, 0.27, 0.27), k.glow)
		card:Fill(Toon.oval(0, 0.72, 0.17, 0.17), k.ink)
		return card.shape
	end, CARD)
end

local function wagon(kit: any, kind: number): any
	return Toon.thing(kit, "train.wagon" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = if kind == 1 then k.glow else k.accent
		card:Fill({ -0.1, 1.5, 0.1, 1.5, 0.1, 0.9, -0.1, 0.9 }, k.ink)
		local box = Pals.box(-0.95, -1, 0.95, 1, 0.2)
		card:Rim(box, 0.1, k.ink)
		card:Fill(box, colour)
		card:Fill(Pals.box(-0.74, -0.8, 0.74, 0.8, 0.12), k.ink)
		card:Fill(Pals.box(-0.68, -0.8, 0.68, 0.7, 0.1), w.Colour.mix(colour, k.ink, 0.55))
		return card.shape
	end, CARD)
end

-- Who sits in it, down to the belly.
local function rider(kit: any, kind: string, mood: string): any
	return Toon.thing(kit, "train." .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = ({ duck = 0xFFD94A, bear = 0xB9794A, cat = 0xFFB45E })[kind]
		local body = Pals.box(-0.52, -0.5, 0.52, 0.45, 0.3)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Line({ { -0.5, 0.2 }, { 0, 0.1 }, { 0.5, 0.2 } }, 0.24, k.main, 3)
		Pals.head(card, w, { kind = kind, y = 0.78, size = 0.72, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "train",
	slot = "trail",
	name = "Last Train",
	line = "It runs on rails that are not there yet, and it is late.",
	set = "tinyterror",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, rails = {}, wagons = {}, riders = {} }
		state.wake = Wake.new(kit, { every = 2, long = if kit.own then 20 else 15, flow = 14, from = 2.2 })
		for i = 1, if kit.own then 12 else 9 do
			state.rails[i] = rails(kit)
		end
		state.engine = engine(kit)
		Toon.rest()
		state.face = Pals.moods(kit, "train.face", { "grr", "oh" })
		for i, kind in if kit.own then { "duck", "bear", "cat" } else { "duck", "cat" } do
			state.wagons[i] = wagon(kit, i % 2 + 1)
			local calm = if kind == "cat" then "sleep" else "smile"
			state.riders[i] = Toon.flip(
				kit,
				{ rider(kit, kind, calm), rider(kit, kind, if kind == "cat" then "sleep" else "happy") }
			)
			Toon.rest()
		end
		state.spot = kit:Point()
		state.smoke = kit:Spray(state.spot, {
			sprite = "puff",
			n = 26,
			rate = 15,
			life = { 0.6, 1.1 },
			speed = { 2, 4 },
			size = { { 0, 0.4 }, { 0.4, 1.0 }, { 1, 0.2 } },
			see = { { 0, 0 }, { 0.6, 0.15 }, { 1, 1 } },
			colour = { 0xFFFFFF, 0xF2E8FF },
			from = "up",
			gravity = -2,
			drag = 1.5,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		wake:Band(state.rails, { wide = 2.3 })
		-- It is a train: it bumps over every joint.
		local function car(s: number, late: number): CFrame
			return wake:At(s * scale)
				* CFrame.Angles(0, 0, 0.045 * sin(t * 16 - late))
				* CFrame.new(0, 0, -0.12 - 0.05 * abs(sin(t * 16 - late)))
		end
		local room = long / scale
		local function there(s: number): number
			return min(1, max(0, room - s - 0.4) / 1.2) * scale
		end
		local big = there(2)
		if big < 0.03 or wake.shown == 0 then
			state.engine:Hide()
			state.face:Hide()
			state.smoke:Rate(0)
		else
			local own = car(2.1, 0)
			state.engine:Put(own, V(1, 1 + 0.04 * sin(t * 32), 0.3) * big)
			state.face:Show(
				if t % 3 < 2.2 then "grr" else "oh",
				Toon.upright(kit, (own * CFrame.new(0, 0.02 * scale, 0)).Position) * CFrame.new(0, 0, -0.16),
				V(0.98, 0.98, 0.3) * big
			)
			kit:Put(state.spot, CFrame.new((own * CFrame.new(0, 0.72 * scale, -0.3)).Position))
			state.smoke:Rate(1)
		end
		for i, wagon_ in state.wagons do
			local s = 2.1 + 2.55 * i
			local size = there(s)
			if size < 0.03 or wake.shown == 0 then
				wagon_:Hide()
				state.riders[i]:Hide()
			else
				local own = car(s, i * 1.1)
				wagon_:Put(own, V(1, 1, 0.3) * size)
				local up = if i == 3 then 0 else abs(sin(t * 8 - i))
				state.riders[i]:Show(
					if (t + i * 0.7) % 2 < 1.2 then 1 else 2,
					Toon.upright(kit, own.Position + V(0, (0.05 + 0.16 * up) * scale, 0))
						* CFrame.Angles(
							0,
							0,
							(if i == 3 then 0.35 else 0.1) * sin(t * (if i == 3 then 2 else 8) + i)
						)
						* CFrame.new(0, 0, -0.2),
					V(1.05, 1.05, 0.3) * size
				)
			end
		end
	end,
}
