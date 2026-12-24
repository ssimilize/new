--!native
--[[
	X Marks the Sky: a treasure map unrolls behind her, with a dotted line, an island, a whale that is on no other map, and a
	question mark where nobody has been. A toy ship sails along the line. At the end is the cross, and it is always at the end.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Ship = require(Build.Ship)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, abs, max, min = math.sin, math.cos, math.abs, math.max, math.min
local CARD = { line = 0, tones = false }

-- One long: 0 .. -1, half a stud to each side.
local function paper(kit: any, kind: number): any
	return Toon.thing(kit, "map.paper" .. kind, function(w)
		local card = Toon.card(w)
		local ink, page, dark = 0x5A3420, 0xF8E2B0, 0xE4BE80
		local a, b = if kind == 0 then 0.5 else 0.47, if kind == 0 then 0.47 else 0.5
		card:Fill({ -a, 0.02, a, 0.02, b, -0.3, a, -0.62, b, -1.02, -b, -1.02, -a, -0.7, -b, -0.4 }, ink)
		card:Fill({
			-a + 0.04,
			0.02,
			a - 0.04,
			0.02,
			b - 0.04,
			-0.3,
			a - 0.04,
			-0.62,
			b - 0.04,
			-1.02,
			-b + 0.04,
			-1.02,
			-a + 0.04,
			-0.7,
			-b + 0.04,
			-0.4,
		}, dark)
		card:Fill({ -0.38, 0.02, 0.38, 0.02, 0.38, -1.02, -0.38, -1.02 }, page)
		-- The way: two strokes for every stud.
		card.step = 0.0004
		for i = 0, 1 do
			local v = -0.12 - 0.5 * i
			card:Fill({ -0.035, v, 0.035, v, 0.035, v - 0.27, -0.035, v - 0.27 }, 0xD8402E)
		end
		card.step = nil
		return card.shape
	end, CARD)
end

-- What is drawn on it, round the origin, one unit high: 1 an island, 2 a whale, 3 a question mark, 4 a compass, 5 the cross
local function sign(kit: any, kind: number): any
	return Toon.thing(kit, "map.sign" .. kind, function(w)
		local card = Toon.card(w)
		local ink = 0x5A3420
		local function rim(path: { number }, colour: number)
			card:Rim(path, 0.06, ink)
			card:Fill(path, colour)
		end
		if kind == 1 then
			rim(Toon.oval(0, -0.3, 0.56, 0.2), 0xFFE9A0)
			card:Line({ { -0.02, -0.26 }, { 0.06, 0.1 }, { 0.02, 0.32 } }, 0.17, ink, 3)
			card:Line({ { -0.02, -0.26 }, { 0.06, 0.1 }, { 0.02, 0.32 } }, 0.08, 0xB9733E, 3)
			for i = -2, 2 do
				local a = i * 0.72
				local tip = { 0.02 + 0.46 * sin(a), 0.36 + 0.3 * cos(a) - 0.1 * abs(i) }
				card:Line({ { 0.02, 0.34 }, tip }, 0.21, ink, 1)
			end
			for i = -2, 2 do
				local a = i * 0.72
				local tip = { 0.02 + 0.46 * sin(a), 0.36 + 0.3 * cos(a) - 0.1 * abs(i) }
				card:Line({ { 0.02, 0.34 }, tip }, 0.11, 0x5CC27A, 1)
			end
		elseif kind == 2 then
			local body = Toon.Brush.smooth({
				{ -0.6, 0 },
				{ -0.3, 0.3 },
				{ 0.2, 0.24 },
				{ 0.46, 0.0 },
				{ 0.62, 0.3 },
				{ 0.8, 0.34 },
				{ 0.64, -0.1 },
				{ 0.3, -0.3 },
				{ -0.4, -0.3 },
			}, true, 3)
			rim(body, 0x6FB4F0)
			card:Fill(Toon.oval(-0.24, -0.16, 0.26, 0.1), 0xE4F4FF)
			card:Line({ { -0.2, 0.32 }, { -0.24, 0.56 }, { -0.4, 0.6 } }, 0.07, 0x3D8BE8, 3)
			card:Line({ { -0.24, 0.52 }, { -0.08, 0.6 } }, 0.07, 0x3D8BE8, 1)
			Pals.face(card, w, { x = -0.3, y = 0.06, size = 0.24, mood = "smile", ink = ink })
		elseif kind == 3 then
			for i, wide in { 0.32, 0.18 } do
				local tone = if i == 1 then ink else 0xFFFFFF
				card:Line({
					{ -0.24, 0.24 },
					{ -0.12, 0.46 },
					{ 0.16, 0.42 },
					{ 0.22, 0.18 },
					{ 0, 0.0 },
					{ 0, -0.14 },
				}, wide, tone, 4)
				card:Fill(Toon.oval(0, -0.4, wide * 0.5, wide * 0.5), tone)
			end
		elseif kind == 4 then
			rim(Toon.oval(0, 0, 0.5, 0.5), 0xFFF6DC)
			card:Fill(Toon.Brush.star(0, 0, 0.46, 0.34, 4), 0xE4A83C)
			card:Fill({ 0, 0.42, 0.1, 0, -0.1, 0 }, 0xD8402E)
			card:Fill({ 0, -0.42, 0.1, 0, -0.1, 0 }, ink)
			card:Fill(Toon.oval(0, 0, 0.07, 0.07), 0xFFFFFF)
		else
			for i, wide in { 0.46, 0.28 } do
				local tone = if i == 1 then ink else 0xE8402E
				card:Line({ { -0.46, -0.44 }, { 0.46, 0.44 } }, wide, tone, 1)
				card:Line({ { -0.44, 0.46 }, { 0.44, -0.46 } }, wide, tone, 1)
			end
		end
		return card.shape
	end, CARD)
end

return {
	id = "map",
	slot = "trail",
	name = "X Marks the Sky",
	line = "The treasure is at the end of the map. The map is behind you and gets longer.",
	set = "crosswind",
	tier = 4,
	channels = { "main" },
	budget = { particles = 14, parts = 30, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, paper = {}, signs = {} }
		state.wake = Wake.new(kit, { every = 3.4, long = if kit.own then 20 else 16, flow = 11, from = 2 })
		for i = 1, if kit.own then 12 else 9 do
			state.paper[i] = paper(kit, i % 2)
		end
		for i = 1, if kit.own then 8 else 6 do
			state.signs[i] = sign(kit, i % 4 + 1)
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.cross = sign(kit, 5)
		state.ship = Toon.flip(kit, { Ship.boat(kit, 1), Ship.boat(kit, 1, true) })
		state.spot = kit:Point()
		state.gold = kit:Spray(state.spot, {
			sprite = "coin",
			n = 14,
			rate = 7,
			life = { 0.6, 1.1 },
			speed = { 2, 5 },
			size = { { 0, 0 }, { 0.15, 0.42 }, { 0.8, 0.36 }, { 1, 0 } },
			from = "up",
			gravity = 9,
			spin = { -160, 160 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		wake:Band(state.paper, { wide = 3.1 * scale })
		wake:Each(state.signs, function(one, mark, share)
			-- Left and right of the way, in turn, and upright so that one can read it.
			local side = if mark.id % 2 == 0 then 1 else -1
			local own = Toon.upright(kit, mark.place - mark.x * side * 0.76 * scale)
			local size = max(share, 0.01) * scale * 0.84 * (if mark.s > long - 2.6 * scale then 0.01 else 1)
			one:Put(
				own * CFrame.new(0, 0, -0.12) * CFrame.Angles(0, 0, 0.07 * sin(t * 4 + mark.id * 2)),
				V(size, size, 0.3)
			)
		end)
		if wake.shown == 0 or long < 5 * scale then
			state.cross:Hide()
			state.ship:Hide()
			state.gold:Rate(0)
			return
		end
		local grow = min((long - 5 * scale) / (3 * scale), 1) * scale
		local last = wake:Upright(long - 0.9 * scale)
		local beat = 1 + 0.1 * abs(sin(t * 5))
		state.cross:Put(
			last * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, 0.1 * sin(t * 3)),
			V(1.15, 1.15, 0.3) * max(grow, 0.02) * beat
		)
		kit:Put(state.spot, last * CFrame.new(0, 0, -0.3))
		state.gold:Rate(1)
		-- The ship goes there; nearly; and comes back to have another look.
		local s = (long * 0.5 + (long * 0.5 - 3 * scale) * sin(t * 0.8))
		local place = wake:Upright(s, 0, (0.34 + 0.12 * sin(t * 5)) * scale)
		-- (away from her is to the left or to the right, as the way lies)
		local away = -wake.way:Dot(-place.RightVector) * cos(t * 0.8)
		state.ship:Show(
			if away >= 0 then 1 else 2,
			place * CFrame.new(0, 0, -0.34) * CFrame.Angles(0, 0, 0.14 * sin(t * 5 + 1)),
			V(0.95, 0.95, 0.3) * max(grow, 0.02)
		)
	end,
}
