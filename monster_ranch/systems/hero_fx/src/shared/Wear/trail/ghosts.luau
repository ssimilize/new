--!native
--[[
	Day Trip: the smallest class of the haunted school is out today. Everybody holds on to the rope, everybody has a hat, and the
	last one wears its sheet the wrong way round and is having a very interesting day in the dark.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos = math.sin, math.cos
local CARD = { line = 0, tones = false }

local function rope(kit: any): any
	return Toon.thing(kit, "ghosts.rope", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.03, 0.5, 0.03, 0.5, -1.03, -0.5, -1.03 }, k.ink)
		card:Fill({ -0.24, 0.03, 0.24, 0.03, 0.24, -1.03, -0.24, -1.03 }, k.accent)
		for i = 0, 3 do
			local v = -(i + 0.5) / 4
			card:Fill({ -0.24, v + 0.09, 0.24, v - 0.01, 0.24, v - 0.09, -0.24, v + 0.01 }, k.soft)
		end
		return card.shape
	end, CARD)
end

-- hat: 1 a cap, 2 a bobble hat, 3 a party hat, 4 none: this is the one with the sheet the wrong way round
local function ghost(kit: any, hat: number, wave: number, mood: string): any
	return Toon.thing(kit, "ghosts.g" .. hat .. wave .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local sheet, shade = 0xFBF8FF, 0xD9D0F2
		local points = { { 0, 1.02 }, { 0.5, 0.86 }, { 0.72, 0.36 }, { 0.76, -0.3 } }
		for i = 0, 6 do
			local u = 0.86 - i * 1.72 / 6
			table.insert(points, { u, (if (i + wave) % 2 == 0 then -1.02 else -0.76) + 0.05 * wave })
		end
		for _, p in { { -0.76, -0.3 }, { -0.72, 0.36 }, { -0.5, 0.86 } } do
			table.insert(points, p)
		end
		local body = Toon.Brush.smooth(points, true, 3)
		local arm = { { 0.5, -0.02 }, { 0.92, 0.08 }, { 1.0, 0.3 } }
		card:Line(arm, 0.46, k.ink, 3)
		card:Rim(body, 0.09, k.ink)
		card:Line(arm, 0.29, sheet, 3)
		card:Fill(body, sheet)
		-- Folds, and where the cheeks are.
		for i = -1, 1 do
			card:Line({ { i * 0.36, -0.36 }, { i * 0.44, -0.8 } }, { 0.03, 0.13 }, shade, 1)
		end
		if hat == 4 then
			-- Its eyes are on the other side. What one sees is the label.
			card:Fill(Pals.box(-0.2, 0.3, 0.2, 0.62, 0.05), k.ink)
			card:Fill(Pals.box(-0.15, 0.35, 0.15, 0.57, 0.03), k.accent)
			card:Line({ { -0.08, 0.46 }, { 0.08, 0.46 } }, 0.05, 0xFFFFFF, 1)
			card:Line({ { -0.5, 0.1 }, { 0, -0.02 }, { 0.5, 0.1 } }, 0.045, shade, 3)
			-- It asks itself something.
			card:Line(
				{ { 0.5, 1.22 }, { 0.62, 1.42 }, { 0.84, 1.36 }, { 0.8, 1.14 }, { 0.68, 1.04 } },
				0.2,
				k.ink,
				3
			)
			card:Fill(Toon.oval(0.66, 0.82, 0.11, 0.11), k.ink)
			card:Line(
				{ { 0.5, 1.22 }, { 0.62, 1.42 }, { 0.84, 1.36 }, { 0.8, 1.14 }, { 0.68, 1.04 } },
				0.09,
				k.glow,
				3
			)
			card:Fill(Toon.oval(0.66, 0.82, 0.055, 0.055), k.glow)
		else
			Pals.face(card, w, { y = 0.34, size = 0.8, mood = mood, ink = k.ink })
		end
		if hat == 1 then
			local cap = Toon.Brush.smooth(
				{ { -0.56, 0.72 }, { -0.42, 1.12 }, { 0, 1.24 }, { 0.42, 1.12 }, { 0.56, 0.72 }, { 0, 0.82 } },
				true,
				3
			)
			card:Rim(cap, 0.08, k.ink)
			card:Fill(cap, k.main)
			local peak = Toon.oval(-0.42, 0.72, 0.42, 0.13, 0.15)
			card:Rim(peak, 0.07, k.ink)
			card:Fill(peak, k.deep)
		elseif hat == 2 then
			card:Fill(Toon.oval(0, 1.38, 0.24, 0.24), k.ink)
			local cap = Toon.Brush.smooth(
				{ { -0.56, 0.76 }, { -0.42, 1.16 }, { 0, 1.3 }, { 0.42, 1.16 }, { 0.56, 0.76 } },
				true,
				3
			)
			card:Rim(cap, 0.08, k.ink)
			card:Fill(cap, k.accent)
			card:Fill(Toon.oval(0, 1.38, 0.16, 0.16), 0xFFFFFF)
			local band = Pals.box(-0.62, 0.64, 0.62, 0.9, 0.12)
			card:Rim(band, 0.07, k.ink)
			card:Fill(band, k.soft)
		elseif hat == 3 then
			local cone = { -0.36, 0.86, 0, 1.66, 0.36, 0.86 }
			card:Rim(cone, 0.08, k.ink)
			card:Fill(cone, k.glow)
			card:Fill({ -0.25, 1.1, -0.17, 1.28, 0.25, 1.1, 0.33, 0.93 }, mix(k.main, 0xFFFFFF, 0.1))
			card:Fill(Toon.oval(0, 1.68, 0.15, 0.15), k.ink)
			card:Fill(Toon.oval(0, 1.68, 0.1, 0.1), 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

return {
	id = "ghosts",
	slot = "trail",
	name = "Day Trip",
	line = "Hold on to the rope, everybody. Everybody! Who has the wrong side in front?",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 14, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, rope = {}, ghosts = {} }
		state.wake = Wake.new(kit, { every = 2.4, long = if kit.own then 19 else 15, flow = 12, from = 2 })
		for i = 1, 10 do
			state.rope[i] = rope(kit)
		end
		for i, hat in if kit.own then { 1, 2, 3, 2, 4 } else { 1, 3, 4 } do
			local calm, loud =
				if i == 2 then "sleep" else "smile",
				if i == 1 then "open" elseif i == 2 then "sleep" else "happy"
			state.ghosts[i] = Toon.flip(kit, { ghost(kit, hat, 0, calm), ghost(kit, hat, 1, loud) })
			Toon.rest()
		end
		state.spot = kit:Point()
		state.shine = kit:Spray(state.spot, {
			sprite = "spark",
			n = 14,
			rate = 8,
			life = { 0.6, 1.1 },
			speed = { 1, 3 },
			size = { { 0, 0 }, { 0.3, 0.4 }, { 1, 0 } },
			colour = { 0xE9DEFF, 0xFFFFFF, kit.colours.glow },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local count = #state.ghosts
		local gap = if wake.near > 0.5 then 2.0 else 2.7
		local last = 1.7 + gap * (count - 1)
		wake:Band(state.rope, {
			wide = 0.3,
			to = math.min(wake.long, (last + 0.6) * scale),
			side = function(s)
				return 0.16 * scale * sin(s * 1.3 / scale - t * 5)
			end,
		})
		for i, one in state.ghosts do
			local s = 1.7 + gap * (i - 1)
			local size = wake:Seat(s)
			if size == 0 then
				one:Hide()
				continue
			end
			local late = i * 0.9
			local lost = i == count
			local own = wake:Upright(
				s * scale,
				(if lost then 0.5 else 0.12) * scale * cos(t * 2.2 - late),
				(0.28 * sin(t * 4.4 - late) - 0.35) * scale
			) * CFrame.Angles(0, 0, (if lost then 0.28 else 0.12) * sin(t * 2.2 - late))
			one:Show(
				if sin(t * 6 - late) > 0 then 1 else 2,
				own * CFrame.new(0, 0, if wake.near > 0.5 then -0.06 * i else -0.12 - 0.03 * i),
				V(1.05 - 0.04 * sin(t * 4.4 - late), 1.05 + 0.06 * sin(t * 4.4 - late), 0.3) * size
			)
			if lost then
				kit:Put(state.spot, own)
			end
		end
		state.shine:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
