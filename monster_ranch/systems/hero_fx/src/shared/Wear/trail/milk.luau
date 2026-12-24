--!native
--[[
	The Milky Way: it is milk. It runs behind her through the sky in waves, stars swim in it, and on round biscuits stand mice in
	space suits and surf. The last one has fallen in and is not sorry at all.
]]
local Build = script.Parent.Parent.Parent.Build
local Cheese = require(Build.Cheese)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, max = math.sin, math.max
local CARD = { line = 0, tones = false }

-- One long: 0 .. -1, half a stud to each side; its edge is a wave that fits its neighbours.
local function milk(kit: any, kind: number): any
	return Toon.thing(kit, "milk.way" .. kind, function(w)
		local card = Toon.card(w)
		local function wave(half: number): { number }
			local path, n = {}, 6
			for i = 0, n do
				local v = 0.02 - 1.04 * i / n
				table.insert(path, half + 0.05 * sin(i / n * 6.2832))
				table.insert(path, v)
			end
			for i = n, 0, -1 do
				table.insert(path, -half + 0.05 * sin(i / n * 6.2832 + 1.6))
				table.insert(path, 0.02 - 1.04 * i / n)
			end
			return path
		end
		card:Fill(wave(0.46), 0x4A4A8A)
		card:Fill(wave(0.41), 0xBFD4FA)
		card:Fill(wave(0.33), 0xFFFFFF)
		card.step = 0.0004
		if kind == 0 then
			card:Fill(Toon.Brush.star(-0.14, -0.3, 0.1, 0.42, 4), 0xFFD24A)
			card:Fill(Toon.oval(0.16, -0.72, 0.05, 0.05), 0xBFD4FA)
			card:Fill(Toon.oval(0.05, -0.55, 0.03, 0.03), 0xBFD4FA)
		else
			card:Fill(Toon.Brush.star(0.18, -0.64, 0.08, 0.42, 4), 0xC8A8FF)
			card:Line({ { -0.22, -0.2 }, { -0.12, -0.5 }, { -0.22, -0.8 } }, 0.04, 0xDCE8FF, 3)
		end
		card.step = nil
		return card.shape
	end, CARD)
end

local function biscuit(kit: any): any
	return Toon.thing(kit, "milk.biscuit", function(w)
		local card = Toon.card(w)
		card:Fill(Toon.oval(0, -0.05, 0.86, 0.38), 0x5A3420)
		card:Fill(Toon.oval(0, -0.1, 0.78, 0.28), 0xB9733E)
		card:Fill(Toon.oval(0, 0, 0.78, 0.29), 0xE8A85A)
		for _, p in
			{
				{ -0.44, 0.04 },
				{ 0.42, 0.08 },
				{ 0.5, -0.1 },
				{ -0.36, -0.14 },
				{ 0.06, 0.17 },
				{ 0.08, -0.18 },
			}
		do
			card:Fill(Toon.oval(p[1], p[2], 0.09, 0.055), 0x6A3A22)
		end
		return card.shape
	end, CARD)
end

-- Only the head is still to be seen, and two arms that wave.
local function swimmer(kit: any, step: number): any
	return Toon.thing(kit, "milk.swimmer" .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for side = -1, 1, 2 do
			local up = if (step == 1) == (side > 0) then 0.9 else 0.4
			card:Line({ { side * 0.5, -0.1 }, { side * 0.9, up } }, 0.28, k.ink, 1)
			card:Line({ { side * 0.5, -0.1 }, { side * 0.9, up } }, 0.16, 0xFFFFFF, 1)
			card:Fill(Toon.oval(side * 0.92, up + 0.04, 0.17, 0.17), k.ink)
			card:Fill(Toon.oval(side * 0.92, up + 0.04, 0.12, 0.12), 0xFF9A3C)
		end
		Pals.head(card, w, { kind = "mouse", y = 0.3, size = 0.56, mood = "happy", ink = k.ink })
		-- He has had some.
		card:Fill(Toon.oval(0, 0.04, 0.26, 0.07), 0xFFFFFF)
		card:Fill(Toon.oval(0, -0.16, 0.86, 0.17), 0xBFD4FA)
		card:Fill(Toon.oval(0, -0.18, 0.74, 0.12), 0xFFFFFF)
		return card.shape
	end, CARD)
end

return {
	id = "milk",
	slot = "trail",
	name = "The Milky Way",
	line = "It is milk. The mice have waited for this a long time, and have brought biscuits.",
	set = "firstcheese",
	tier = 5,
	channels = { "main" },
	budget = { particles = 26, parts = 32, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, milk = {}, boards = {}, mice = {} }
		state.wake = Wake.new(kit, { every = 1.8, long = if kit.own then 20 else 15, flow = 13, from = 1.8 })
		for i = 1, if kit.own then 14 else 10 do
			state.milk[i] = milk(kit, i % 2)
		end
		for i = 1, if kit.own then 3 else 2 do
			state.boards[i] = biscuit(kit)
			state.mice[i] = Toon.flip(
				kit,
				{ Cheese.mate(kit, "happy", 1), Cheese.mate(kit, "happy", 2), Cheese.mate(kit, "happy", 0) }
			)
			Toon.rest()
		end
		state.last = Toon.flip(kit, { swimmer(kit, 1), swimmer(kit, 2) })
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 16,
			rate = 14,
			life = { 0.4, 0.8 },
			speed = { 3, 6 },
			size = { { 0, 0.3 }, { 0.7, 0.24 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xCFE0FF },
			from = "up",
			gravity = 14,
		})
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 10,
			rate = 6,
			life = { 0.7, 1.3 },
			speed = { 1, 3 },
			size = { { 0, 0 }, { 0.3, 0.36 }, { 1, 0 } },
			colour = { 0xFFE27A, 0xC8A8FF },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local behind = wake.near > 0.5
		-- It has waves, and whoever is on it goes with them.
		local function wave(s: number): number
			return 0.42 * scale * sin(s / scale * 0.7 + t * 3.2) * math.min(s / (3 * scale), 1)
		end
		wake:Band(state.milk, {
			wide = 1.9 * scale,
			side = function(s)
				return wave(s)
			end,
		})
		for i, board in state.boards do
			local s = 1.4 + i * (if behind then 2.3 else 4.0)
			local size = wake:Seat(s)
			if size == 0 then
				board:Hide()
				state.mice[i]:Hide()
				continue
			end
			local own = wake:At(s * scale)
			local place = own.Position - own.XVector * wave(s * scale)
			local lean = 0.26 * sin(t * 3.2 + s * 0.7 + 1.4)
			-- One of them can do something.
			local trick = if i == 2 then t % 3 else 0
			local up = if trick > 2 then 1.5 * sin((trick - 2) * 3.1416) else 0
			local at = Toon.upright(kit, place + V(0, (0.1 + up) * scale, 0))
				* CFrame.new(0, 0, -0.2 - 0.05 * i)
			at *= CFrame.Angles(0, 0, if trick > 2 then (trick - 2) * 6.2832 else lean)
			board:Put(at * CFrame.new(0, 0, 0.02), V(1, 1, 0.3) * size)
			state.mice[i]:Show(
				if trick > 2 then 3 else 1 + math.floor(t * 4 + i) % 2,
				at * CFrame.new(0, 0.04 * size, -0.04) * CFrame.Angles(0, 0, -lean * 0.5),
				V(0.72, 0.72, 0.3) * size
			)
		end
		local s = if behind then 9.4 else 16.6
		local size = if kit.own then wake:Seat(s) else 0
		if size > 0 then
			local own = wake:At(s * scale)
			state.last:Show(
				1 + math.floor(t * 5) % 2,
				Toon.upright(kit, own.Position - own.XVector * wave(s * scale))
					* CFrame.new(0, 0, -0.4)
					* CFrame.Angles(0, 0, 0.1 * sin(t * 4)),
				V(0.8, 0.8, 0.3) * size
			)
		else
			state.last:Hide()
		end
		if wake.shown > 0 then
			local own = wake:At(max(wake.long * 0.5 * (1 + sin(t * 2.1)), 0.5))
			kit:Put(state.spot, own * CFrame.new(0, 0, -0.3))
			state.drops:Rate(1)
			state.stars:Rate(1)
		else
			state.drops:Rate(0)
			state.stars:Rate(0)
		end
	end,
}
