--!native
--[[
	No Bread: a pigeon does not have to fly to follow somebody, it walks, nodding. She has lost a few crumbs. They have
	told the others. The last one has a whole slice round its neck and says that it has got nothing.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, abs, max, floor, pi = math.sin, math.cos, math.abs, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

-- To the left and to us; its feet at -0.95. step 1, 2; peck: head down
local function pigeon(kit: any, step: number, extra: number): any
	return Toon.thing(kit, "pigeons.bird" .. step .. extra, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local grey, dark, pale = 0x9AA3C2, 0x6B7396, 0xC6CCE2
		for i = -1, 1, 2 do
			local u = 0.14 + i * (if step == 1 then 0.26 else 0.06)
			card:Line({ { 0.14 + i * 0.12, -0.5 }, { u, -0.86 }, { u - 0.18, -0.9 } }, 0.14, k.ink, 1)
			card:Line({ { 0.14 + i * 0.12, -0.5 }, { u, -0.86 }, { u - 0.18, -0.9 } }, 0.06, 0xFF8A6B, 1)
		end
		local tail =
			Toon.Brush.smooth({ { 0.5, 0.06 }, { 1.2, 0.02 }, { 1.24, -0.24 }, { 0.5, -0.42 } }, true, 2)
		card:Rim(tail, 0.09, k.ink)
		card:Fill(tail, dark)
		local body = Toon.oval(0.16, -0.18, 0.7, 0.5, -0.12)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, grey)
		local wing = Toon.Brush.smooth(
			{ { -0.14, 0.02 }, { 0.3, 0.14 }, { 0.86, -0.06 }, { 0.4, -0.38 }, { 0, -0.34 } },
			true,
			3
		)
		card:Fill(wing, pale)
		card:Line({ { 0.12, -0.22 }, { 0.6, -0.14 } }, 0.07, dark, 1)
		card:Line({ { 0.16, -0.06 }, { 0.66, 0.0 } }, 0.07, dark, 1)
		-- The neck: it goes before the rest.
		local x, y = if step == 1 then -0.62 else -0.42, if step == 1 then 0.5 else 0.56
		card:Line({ { -0.24, -0.1 }, { x + 0.04, y - 0.1 } }, { 0.66, 0.52 }, k.ink, 1)
		card:Line({ { -0.24, -0.1 }, { x + 0.04, y - 0.1 } }, { 0.5, 0.36 }, 0x5FBFA8, 1)
		if extra == 1 then
			-- The slice, with a hole, round the neck.
			local toast = Pals.box(x - 0.5, y - 0.62, x + 0.66, y + 0.2, 0.18)
			card:Rim(toast, 0.09, k.ink)
			card:Fill(toast, 0xC8823E)
			card:Fill(Pals.box(x - 0.39, y - 0.52, x + 0.55, y + 0.1, 0.12), 0xFFE4B0)
		end
		card:Fill(Toon.oval(x, y + 0.12, 0.5, 0.45), k.ink)
		card:Fill(Toon.oval(x, y + 0.12, 0.41, 0.36), grey)
		local beak = { x - 0.18, y + 0.04, x + 0.18, y + 0.04, x, y - 0.2 }
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(x + side * 0.2, y + 0.2, 0.15, 0.16), 0xFF9A4A)
			card:Fill(Toon.oval(x + side * 0.2, y + 0.2, 0.08, 0.1), k.ink)
			card:Fill(Toon.oval(x + side * 0.2 - 0.03, y + 0.24, 0.03, 0.03), 0xFFFFFF)
		end
		card:Rim(beak, 0.06, k.ink)
		card:Fill(beak, 0xFFD36B)
		if extra == 2 then
			-- The head of the gang: a hat.
			card:Fill(Pals.box(x - 0.52, y + 0.42, x + 0.52, y + 0.56, 0.06), k.ink)
			local hat = Pals.box(x - 0.34, y + 0.46, x + 0.34, y + 0.92, 0.12)
			card:Rim(hat, 0.07, k.ink)
			card:Fill(hat, k.main)
			card:Fill(
				{ x - 0.34, y + 0.54, x + 0.34, y + 0.54, x + 0.34, y + 0.66, x - 0.34, y + 0.66 },
				k.glow
			)
		end
		return card.shape
	end, CARD)
end

local function crumb(kit: any, kind: number): any
	return Toon.thing(kit, "pigeons.crumb" .. kind, function(w)
		local card = Toon.card(w)
		local shape = Toon.Brush.smooth(
			{ { -0.9, 0.2 }, { -0.3, 0.8 }, { 0.6, 0.62 }, { 0.92, -0.1 }, { 0.3, -0.8 }, { -0.6, -0.6 } },
			true,
			1
		)
		card:Rim(shape, 0.24, 0x5A3218)
		card:Fill(shape, if kind == 1 then 0xFFE4B0 else 0xE0A050)
		card:Fill(Toon.oval(-0.2, 0.24, 0.3, 0.2, 0.5), if kind == 1 then 0xFFFFFF else 0xFFD592)
		return card.shape
	end, CARD)
end

return {
	id = "pigeons",
	slot = "trail",
	name = "No Bread",
	line = "You dropped one crumb. They have told the others.",
	set = "laurel",
	tier = 3,
	channels = { "main", "glow" },
	budget = { particles = 12, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, birds = {}, crumbs = {} }
		state.wake = Wake.new(kit, { every = 0.95, long = if kit.own then 20 else 15, flow = 9, from = 1.9 })
		local extras = if kit.own then { 2, 0, 0, 0, 1 } else { 2, 0, 1 }
		for i, extra in extras do
			state.birds[i] = Toon.flip(kit, { pigeon(kit, 1, extra), pigeon(kit, 2, extra) })
			Toon.rest()
		end
		for i = 1, 14 do
			state.crumbs[i] = crumb(kit, i % 2 + 1)
		end
		state.spot = kit:Point()
		state.feathers = kit:Spray(state.spot, {
			sprite = "feather",
			n = 12,
			rate = 5,
			life = { 1, 1.7 },
			speed = { 1, 3 },
			size = { { 0, 0 }, { 0.1, 0.5 }, { 0.8, 0.5 }, { 1, 0 } },
			colour = { 0xC6CCE2, 0x9AA3C2 },
			from = "ball",
			gravity = 3,
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local eaten = (if wake.near > 0.5 then 2.6 else 5) * scale
		wake:Each(state.crumbs, function(one, mark, share)
			-- What the first ones have passed is gone.
			if mark.s > eaten + 2.6 * scale * Wake.hash(mark.id, 3) then
				one:Hide()
				return
			end
			local side = (Wake.hash(mark.id, 1) - 0.5) * 1.5 * scale
			one:Put(
				wake:At(mark.s) * CFrame.new(side, 0, -0.05) * CFrame.Angles(0, 0, mark.id * 1.7 + t * 2),
				V(0.26, 0.26, 0.3) * max(share, 0.01) * scale
			)
		end)
		wake:Queue(state.birds, { first = 2.3, gap = 2.9, close = 1.95 }, function(one, i, own, size)
			-- A pigeon goes, and its head follows with a jerk; now and then it picks something up.
			local late = i * 1.37
			local walk = t * 5.2 - late
			local peck = max(0, sin(t * 1.9 - late * 2.1) - 0.72) / 0.28
			local side = (if i % 2 == 0 then 0.42 else -0.3) + 0.12 * sin(t * 1.3 + late)
			one:Show(
				floor(walk) % 2 + 1,
				own
					* CFrame.new(-side * scale, 0.1 * abs(sin(walk * pi)) * scale, 0)
					* CFrame.Angles(0, 0, 0.06 * sin(walk * pi) + 0.75 * peck),
				V(1, 1 - 0.05 * abs(cos(walk * pi)), 0.3) * size
			)
			if i == 1 then
				kit:Put(state.spot, own)
			end
		end)
		state.feathers:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
