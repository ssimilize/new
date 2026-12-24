--!native
--[[
	Nearly a Giraffe: somebody has learned to twist balloons, and has just begun. A dog. A giraffe, nearly. A swan that is a dog.
	The last one is only a long balloon and says that it is a snake.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, min = math.sin, math.min
local CARD = { line = 0, tones = false }

-- One long balloon: a line with a gleam. points as in card:Line, thick at every one of them
local function tube(card: any, w: any, k: any, colour: number, list: { any })
	for _, one in list do
		card:Line(one[1], one[2] + 0.17, k.ink, 3)
	end
	for _, one in list do
		card:Line(one[1], one[2], colour, 3)
	end
	for _, one in list do
		local a, b = one[1][1], one[1][#one[1]]
		local x, y = a[1] * 0.65 + b[1] * 0.35, a[2] * 0.65 + b[2] * 0.35
		card:Fill(
			Toon.oval(x - one[2] * 0.14, y + one[2] * 0.2, one[2] * 0.2, one[2] * 0.1, 0.4),
			w.Colour.mix(colour, 0xFFFFFF, 0.75)
		)
	end
end

local function animal(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "balloons.a" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ Pals.bright(w, k.main), Pals.bright(w, k.glow), 0xFFFFFF, 0x6FD36B })[kind]
		if kind == 4 then
			tube(card, w, k, colour, {
				{ { { 1.1, -0.5 }, { 0.7, -0.62 }, { 0.3, -0.3 }, { -0.16, -0.3 }, { -0.4, 0.1 } }, 0.42 },
			})
			-- Its knot, and its tongue.
			card:Fill({ 1.16, -0.5, 1.42, -0.32, 1.42, -0.68 }, k.ink)
			local head = Toon.oval(-0.5, 0.36, 0.52, 0.44)
			card:Rim(head, 0.09, k.ink)
			card:Fill(head, colour)
			card:Line({ { -0.5, -0.02 }, { -0.52, -0.22 }, { -0.62, -0.34 } }, 0.08, 0xFF5A6E, 2)
			Pals.face(card, w, { x = -0.5, y = 0.42, size = 0.56, mood = mood, ink = k.ink })
			return card.shape
		end
		local neck = if kind == 1 then 0.3 elseif kind == 2 then 1.0 else 0.56
		local x = if kind == 3 then -0.62 else -0.52
		local list = {
			{ { { 0.72, 0.0 }, { 0.98, 0.5 } }, 0.28 },
			{ { { 0.56, -0.2 }, { 0.62, -0.78 } }, 0.32 },
			{ { { 0.34, -0.2 }, { 0.32, -0.78 } }, 0.32 },
			{ { { -0.3, -0.2 }, { -0.28, -0.78 } }, 0.32 },
			{ { { -0.52, -0.2 }, { -0.58, -0.78 } }, 0.32 },
			{ { { -0.4, -0.06 }, { 0.52, -0.06 } }, 0.44 },
			{ { { -0.46, 0.0 }, { x, neck } }, 0.32 },
		}
		tube(card, w, k, colour, list)
		-- Two ears, and the head before them.
		for side = -1, 1, 2 do
			local ear = Toon.oval(x + side * 0.42, neck + 0.62, 0.18, 0.34, -side * 0.5)
			card:Rim(ear, 0.09, k.ink)
			card:Fill(ear, colour)
		end
		local head = Toon.oval(x, neck + 0.22, 0.5, 0.42)
		card:Rim(head, 0.09, k.ink)
		card:Fill(head, colour)
		card:Fill(Toon.oval(x - 0.26, neck + 0.46, 0.12, 0.06, 0.4), w.Colour.mix(colour, 0xFFFFFF, 0.8))
		if kind == 2 then
			for i, p in { { -0.36, 0.5 }, { -0.1, 0.02 }, { 0.3, -0.14 }, { -0.62, 0.24 } } do
				card:Fill(Toon.oval(p[1], p[2], 0.08 + 0.02 * (i % 2), 0.08), k.main)
			end
		elseif kind == 3 then
			-- A beak was asked for.
			local beak = { x - 0.2, neck + 0.12, x + 0.2, neck + 0.12, x, neck - 0.16 }
			card:Rim(beak, 0.07, k.ink)
			card:Fill(beak, 0xFF9A3E)
		end
		Pals.face(card, w, { x = x, y = neck + 0.28, size = 0.54, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function string(kit: any): any
	return Toon.thing(kit, "balloons.string", function(w)
		local card = Toon.card(w)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, 0x2A1B3D)
		card:Fill({ -0.16, 0.02, 0.2, 0.02, 0.2, -1.02, -0.16, -1.02 }, 0xFFFFFF)
		return card.shape
	end, CARD)
end

return {
	id = "balloons",
	slot = "trail",
	name = "Nearly a Giraffe",
	line = "Somebody learned to twist balloons this morning. The last one is a snake.",
	set = "hatched",
	tier = 3,
	channels = { "main", "glow" },
	budget = { particles = 14, parts = 22, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, strings = {}, animals = {} }
		state.wake = Wake.new(kit, { every = 2.4, long = if kit.own then 20 else 15, flow = 9, from = 2 })
		for i = 1, 10 do
			state.strings[i] = string(kit)
		end
		for i, kind in if kit.own then { 1, 2, 3, 4 } else { 1, 2, 4 } do
			state.animals[i] = Toon.flip(
				kit,
				{ animal(kit, kind, "smile"), animal(kit, kind, if kind == 3 then "shy" else "happy") }
			)
			Toon.rest()
		end
		state.spot = kit:Point()
		state.paper = kit:Spray(state.spot, {
			sprite = "paper",
			n = 14,
			rate = 8,
			life = { 0.9, 1.5 },
			speed = { 1, 4 },
			size = { { 0, 0 }, { 0.15, 0.36 }, { 0.8, 0.34 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.glow, kit.colours.accent, 0xFFFFFF },
			from = "ball",
			gravity = 5,
			spin = { -200, 200 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local behind = wake.near > 0.5
		local gap = if behind then 2.2 else 3.5
		local last = 2.4 + gap * (#state.animals - 1)
		wake:Band(state.strings, {
			wide = 0.13,
			to = min(wake.long, last * scale),
			side = function(s)
				return 0.2 * scale * sin(s * 0.8 / scale - t * 3)
			end,
		})
		wake:Queue(state.animals, { first = 2.4, gap = 3.5, close = 2.2 }, function(one, i, own, size)
			-- Rubber: it squeaks when it moves, wide and tall by turns.
			local late = i * 1.6
			local soft = 0.05 * sin(t * 8.5 - late)
			one:Show(
				if (t + late) % 2.7 < 1.3 then 2 else 1,
				own
					* CFrame.new(0, (0.28 * sin(t * 3.1 - late)) * scale, 0)
					* CFrame.Angles(0, 0, 0.2 * sin(t * 2.3 - late)),
				V(1.12 * (1 + soft), 1.12 * (1 - soft), 0.3) * size
			)
			if i == 2 then
				kit:Put(state.spot, own)
			end
		end)
		state.paper:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
