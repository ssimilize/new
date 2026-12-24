--!native
--[[
	Washing Day: she flew through somebody's garden, and now the clothes-line comes along. Socks, a shirt, a towel, the pants with
	the hearts, and a small bat that was asleep and that nobody has asked either.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, min = math.sin, math.min
local CARD = { line = 0, tones = false }

local function cord(kit: any): any
	return Toon.thing(kit, "washing.cord", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.03, 0.5, 0.03, 0.5, -1.03, -0.5, -1.03 }, k.ink)
		card:Fill({ -0.18, 0.03, 0.18, 0.03, 0.18, -1.03, -0.18, -1.03 }, 0xFFFFFF)
		return card.shape
	end, CARD)
end

-- They hang from 0 downwards. kind: 1 a shirt, 2 a pair of socks, 3 pants, 4 a towel, 5 the bat
local function piece(kit: any, kind: number): any
	return Toon.thing(kit, "washing.piece" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local pegs = { -0.4, 0.4 }
		if kind == 1 then
			local shirt = {
				-0.4,
				0,
				-0.18,
				-0.02,
				0,
				-0.16,
				0.18,
				-0.02,
				0.4,
				0,
				1.0,
				-0.44,
				0.78,
				-0.82,
				0.52,
				-0.66,
				0.54,
				-1.62,
				-0.54,
				-1.62,
				-0.52,
				-0.66,
				-0.78,
				-0.82,
				-1.0,
				-0.44,
			}
			card:Rim(shirt, 0.09, k.ink)
			card:Fill(shirt, k.accent)
			card:Fill({ -0.53, -0.98, 0.53, -0.98, 0.53, -1.22, -0.53, -1.22 }, k.white)
			card:Line({ { -0.2, -0.04 }, { 0, -0.2 }, { 0.2, -0.04 } }, 0.09, k.white, 2)
			card:Line({ { -0.36, -0.7 }, { -0.4, -1.5 } }, { 0.02, 0.07 }, mix(k.accent, k.ink, 0.25), 1)
		elseif kind == 2 then
			for i, u in { -0.36, 0.36 } do
				local colour = if i == 1 then k.main else k.glow
				local sock = Toon.Brush.smooth({
					{ u - 0.2, 0 },
					{ u + 0.2, 0 },
					{ u + 0.2, -0.78 },
					{ u + 0.5, -1.02 },
					{ u + 0.46, -1.32 },
					{ u + 0.06, -1.34 },
					{ u - 0.2, -1.12 },
				}, true, 2)
				card:Rim(sock, 0.09, k.ink)
				card:Fill(sock, colour)
				card:Fill({ u - 0.2, -0.02, u + 0.2, -0.02, u + 0.2, -0.24, u - 0.2, -0.24 }, k.white)
				card:Fill(
					{ u - 0.2, -0.46, u + 0.2, -0.46, u + 0.2, -0.62, u - 0.2, -0.62 },
					mix(colour, k.white, 0.55)
				)
				card:Fill(Toon.oval(u + 0.36, -1.18, 0.12, 0.13), mix(colour, k.white, 0.55))
			end
		elseif kind == 3 then
			pegs = { -0.5, 0.5 }
			local pants =
				{ -0.72, 0, 0.72, 0, 0.92, -1.12, 0.12, -1.12, 0, -0.76, -0.12, -1.12, -0.92, -1.12 }
			card:Rim(pants, 0.09, k.ink)
			card:Fill(pants, 0xFFFFFF)
			card:Fill({ -0.72, 0, 0.72, 0, 0.76, -0.2, -0.76, -0.2 }, k.main)
			for i, p in
				{ { -0.46, -0.48 }, { 0.42, -0.44 }, { -0.02, -0.5 }, { -0.56, -0.86 }, { 0.54, -0.84 } }
			do
				local u, v, r = p[1], p[2], 0.13
				local heart = Toon.Brush.smooth({
					{ u, v + r * 0.5 },
					{ u + r * 0.7, v + r },
					{ u + r * 1.15, v + r * 0.3 },
					{ u, v - r * 1.1 },
					{ u - r * 1.15, v + r * 0.3 },
					{ u - r * 0.7, v + r },
				}, true, 2)
				card:Fill(heart, if i % 2 == 0 then k.main else 0xFF5C86)
			end
		elseif kind == 4 then
			pegs = { -0.5, 0.5 }
			local towel = { -0.7, 0, 0.7, 0, 0.7, -1.66, -0.7, -1.66 }
			card:Rim(towel, 0.09, k.ink)
			for i = 0, 5 do
				local v = -i * 1.66 / 6
				card:Fill(
					{ -0.7, v, 0.7, v, 0.7, v - 0.29, -0.7, v - 0.29 },
					if i % 2 == 0 then k.glow else k.white
				)
			end
			Pals.face(card, w, { y = -0.72, size = 0.72, mood = "happy", ink = k.ink })
		else
			-- It hangs by its feet, wrapped up in its wings, and wakes up as little as possible.
			pegs = { 0 }
			for side = -1, 1, 2 do
				card:Line({ { side * 0.14, 0.02 }, { side * 0.14, -0.3 } }, 0.12, k.ink, 1)
				local ear = { side * 0.14, -1.42, side * 0.52, -1.9, side * 0.6, -1.32 }
				card:Rim(ear, 0.08, k.ink)
				card:Fill(ear, 0x7E63C4)
			end
			local body = Toon.oval(0, -0.76, 0.56, 0.6)
			card:Rim(body, 0.09, k.ink)
			card:Fill(body, 0x7E63C4)
			local head = Toon.oval(0, -1.24, 0.54, 0.44)
			card:Rim(head, 0.08, k.ink)
			card:Fill(head, 0x9A80DC)
			-- Upside down.
			for side = -1, 1, 2 do
				card:Line(
					{ { side * 0.36, -1.24 }, { side * 0.22, -1.32 }, { side * 0.08, -1.24 } },
					0.06,
					k.ink,
					3
				)
				card:Fill(Toon.oval(side * 0.38, -1.12, 0.09, 0.06), 0xFF9CC0)
				local wing = Toon.Brush.smooth({
					{ side * 0.06, -0.24 },
					{ side * 0.62, -0.42 },
					{ side * 0.64, -0.86 },
					{ side * 0.3, -1.04 },
					{ side * 0.06, -0.86 },
				}, true, 3)
				card:Rim(wing, 0.05, k.ink)
				card:Fill(wing, 0x5F47A6)
			end
			card:Fill(Toon.oval(0, -1.04, 0.09, 0.07), k.ink)
		end
		for _, u in pegs do
			if kind ~= 5 then
				local peg = Pals.box(u - 0.08, -0.2, u + 0.08, 0.2, 0.05)
				card:Rim(peg, 0.06, k.ink)
				card:Fill(peg, 0xF2B66D)
			end
		end
		return card.shape
	end, CARD)
end

return {
	id = "washing",
	slot = "trail",
	name = "Washing Day",
	line = "You flew through a garden. The garden noticed.",
	set = "sixwings",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 18, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, cord = {}, pieces = {} }
		state.wake = Wake.new(kit, { every = 2.5, long = if kit.own then 19 else 15, flow = 12, from = 2.4 })
		for i = 1, 10 do
			state.cord[i] = cord(kit)
		end
		for i, kind in if kit.own then { 1, 3, 2, 4, 5 } else { 1, 3, 4, 5 } do
			state.pieces[i] = piece(kit, kind)
			Toon.rest()
		end
		state.spot = kit:Point()
		state.bubbles = kit:Spray(state.spot, {
			sprite = "bubble",
			n = 18,
			rate = 10,
			life = { 0.8, 1.5 },
			speed = { 1, 3 },
			size = { { 0, 0.1 }, { 0.3, 0.5 }, { 0.95, 0.6 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xD8F3FF },
			from = "ball",
			gravity = -2,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local count = #state.pieces
		local gap = if wake.near > 0.5 then 2.1 else 2.75
		local last = 1.6 + gap * (count - 1)
		local function sway(s: number): number
			return 0.14 * scale * sin(s * 0.9 / scale - t * 4)
		end
		wake:Band(state.cord, { wide = 0.17, to = min(wake.long, (last + 1.2) * scale), side = sway })
		for i, one in state.pieces do
			local s = 1.6 + gap * (i - 1)
			local size = wake:Seat(s)
			if size == 0 then
				one:Hide()
				continue
			end
			-- The wind of her flight blows it back, and lets go, and blows.
			local swing = 0.3 * sin(t * 5.2 - i * 0.9) + 0.12 * sin(t * 11 - i)
			local own = wake:Upright(s * scale, sway(s * scale), 0) * CFrame.Angles(0, 0, swing)
			local tall = 1 + 0.05 * Ease.hop((t * 1.6 + i * 0.3) % 1)
			one:Put(
				own * CFrame.new(0, 0, if wake.near > 0.5 then -0.06 * i else -0.1 - 0.04 * i),
				V(1.12, 1.12 * tall, 0.3) * size
			)
		end
		kit:Put(state.spot, wake:At(min(wake.long, last * scale) * 0.6))
		state.bubbles:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
