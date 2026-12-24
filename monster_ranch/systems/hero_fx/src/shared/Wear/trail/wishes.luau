--!native
--[[
	Blow It Out: behind her lies a birthday cake that has no end, with icing and sugar pearls, and more candles than anybody has
	years. They are lit in front and very proud of it; further back the wind gets them, one after the other: puff. A wish each.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, max = math.sin, math.max
local CARD = { line = 0, tones = false }

-- One long: 0 .. -1. The cake seen from its side: icing above (u = +), sponge below.
local function slice(kit: any, kind: number): any
	return Toon.thing(kit, "wishes.slice" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local cream, sponge = 0xFFF6EA, 0xF6C98A
		card:Fill({ -0.62, 0.02, 0.56, 0.02, 0.56, -1.02, -0.62, -1.02 }, k.ink)
		card:Fill({ -0.52, 0.02, 0.46, 0.02, 0.46, -1.02, -0.52, -1.02 }, sponge)
		card:Fill({ -0.32, 0.02, -0.18, 0.02, -0.18, -1.02, -0.32, -1.02 }, k.main)
		-- The icing runs down in two drops.
		card:Fill({ 0.06, 0.02, 0.46, 0.02, 0.46, -1.02, 0.06, -1.02 }, cream)
		for i = 0, 1 do
			local v = -0.25 - 0.5 * i
			card:Fill(Toon.oval(if (i + kind) % 2 == 0 then -0.02 else 0.04, v, 0.2, 0.19), cream)
		end
		card:Fill({ 0.38, 0.02, 0.46, 0.02, 0.46, -1.02, 0.38, -1.02 }, 0xFFFFFF)
		card.step = 0.0004
		for i = 0, 3 do
			card:Fill(
				Toon.oval(0.16 + 0.12 * ((i + kind) % 2), -0.12 - 0.25 * i, 0.055, 0.055),
				({ k.glow, k.accent, k.main })[(i + kind) % 3 + 1]
			)
		end
		card.step = nil
		return card.shape
	end, CARD)
end

-- Stands on the origin, 1.2 high; lit or not.
local function candle(kit: any, kind: number, lit: boolean): any
	return Toon.thing(kit, "wishes.candle" .. kind .. tostring(lit), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local own = ({ k.main, k.accent, 0xFFF6EA })[kind]
		card:Line({ { 0, 0.96 }, { if lit then 0 else 0.07, 1.16 } }, 0.09, k.ink, 1)
		if lit then
			local flame = Toon.flame(0.1, 0.62, 0.42)
			local up = {}
			for i = 1, #flame, 2 do
				up[i], up[i + 1] = flame[i], flame[i + 1] + 1.08
			end
			card:Rim(up, 0.07, 0xE8641E)
			card:Fill(up, 0xFFD24A)
			card:Fill(Toon.oval(0, 1.26, 0.09, 0.13), 0xFFFBE0)
		else
			card:Line({ { 0.07, 1.2 }, { -0.08, 1.4 }, { 0.1, 1.56 }, { 0.0, 1.76 } }, 0.09, 0xD8D4E8, 4)
		end
		local body = Pals.box(-0.26, 0, 0.26, 0.98, 0.1)
		card:Rim(body, 0.08, k.ink)
		card:Fill(body, own)
		for i = 0, 2 do
			local v = 0.1 + 0.3 * i
			card:Fill(
				{ -0.26, v, 0.26, v + 0.14, 0.26, v + 0.24, -0.26, v + 0.1 },
				w.Colour.mix(own, 0xFFFFFF, if kind == 3 then 0 else 0.45)
			)
		end
		Pals.face(card, w, { y = 0.56, size = 0.28, mood = if lit then "happy" else "oh", ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "wishes",
	slot = "trail",
	name = "Blow It Out",
	line = "A birthday cake without an end. The wind gets the candles; the wishes count all the same.",
	set = "surge",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, cake = {}, candles = {} }
		state.wake = Wake.new(
			kit,
			{ every = 2.1, long = if kit.own then 20 else 15, flow = 12, from = 2.1, low = 0.5 }
		)
		for i = 1, if kit.own then 11 else 8 do
			state.cake[i] = slice(kit, i % 2)
		end
		for i = 1, if kit.own then 11 else 8 do
			local kind = i % 3 + 1
			state.candles[i] = Toon.flip(kit, { candle(kit, kind, true), candle(kit, kind, false) })
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 14,
			life = { 0.4, 0.8 },
			speed = { 1, 3 },
			size = { { 0, 0.2 }, { 0.5, 0.6 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xDCD6EA },
			from = "up",
		})
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 12,
			life = { 0.6, 1.1 },
			speed = { 2, 5 },
			size = { { 0, 0 }, { 0.2, 0.4 }, { 1, 0 } },
			colour = { 0xFFE27A, 0xFF9AC8, 0xFFFFFF },
			from = "up",
			gravity = -2,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		wake:Band(state.cake, { wide = 1.5 * scale })
		-- As far as this the wind has not got to yet.
		local edge = wake.long * 0.5
		wake:Each(state.candles, function(one, mark, share)
			local out = mark.s > edge
			if out and mark.lit then
				kit:Put(state.spot, CFrame.new(mark.place + V(0, 1.6 * scale, 0)))
				state.puffs:Burst(2)
				state.stars:Burst(1)
			end
			mark.lit = not out
			-- On the icing, whichever side of the way that is.
			local up = V(0, 0.36 * scale, 0)
			local size = max(share, 0.01) * scale * 0.95
			-- It shivers a little before its turn comes.
			local near = max(0, 1 - math.abs(mark.s - edge) / (2.4 * scale))
			one:Show(
				if out then 2 else 1,
				Toon.upright(kit, mark.place + up)
					* CFrame.new(0, 0, -0.18 - (if wake.near > 0.5 then 0.02 * mark.s else 0))
					* CFrame.Angles(0, 0, 0.09 * sin(t * 5 + mark.id) + 0.12 * near * sin(t * 40)),
				V(size, size * (1 + 0.05 * sin(t * 7 + mark.id * 2)), 0.3)
			)
		end)
	end,
}
