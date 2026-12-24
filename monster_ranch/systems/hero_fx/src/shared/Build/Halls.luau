--!native
--[[
	Halls: yellow rooms without an end, their doors and their furniture (set yellowrooms).

		Halls.arch(kit, on) -> thing        a wall with an opening, stands on the origin: 20 to each side, 22 high; the opening
		                                    4.4 to each side, 9.6 high, its lamp above. Several of them behind each other = a corridor
		Halls.sign(kit, side) -> thing      this way out: hangs from the origin, 1.7 to each side; a duck runs to the right (-1: left)
		Halls.shadow(kit) -> thing          on a wall, stands on the origin, 9 high. It is not what it looks like
		Halls.chair(kit, mood) -> thing     an office chair, stands on the origin, 4.6 high; its face is on the seat, one stands on
		                                    it at 2.1
		Halls.rider(kit) -> thing           a very small one with a duck in a swimming ring, 2.6 high
		Halls.door(kit, tone 1..6, state) -> thing      with frame, stands on the origin, 1.5 to each side, 4.6 high.
		                                    state "shut" "ajar" "light" "dark" (open: what is behind it)
		Halls.peep(kit, kind, mood) -> thing            somebody looks round an edge; the middle of the head at the origin, 0.9 round
		Halls.wing(kit, side) -> thing      three doors as one wing, from the origin to the right (-1: left), 5.4 long
		Halls.gate(kit) -> thing            the big one: stands on the origin, both leaves open, 1.7 to each side, 2.5 high
		Halls.leaf(kit, side) -> thing      half of a door before the picture: its inner edge at the origin, 1.95 wide, 2.3 high
		Halls.speed(kit) -> thing           lines that come out of the middle, one unit round
		Halls.room(kit, 1..3) -> thing      Room: 1 the rooms with light, 2 without, 3 the sky of all doors
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor = math.sin, math.cos, math.pi, math.floor
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Halls = {}

local K = {
	ink = 0x33220F,
	wall = 0xF6D65A,
	pale = 0xFFEB9A,
	print = 0xE4B93C,
	deep = 0xC8982C,
	carpet = 0xC9A24A,
	board = 0xFFF4D0,
	teal = 0x2FA9A4,
	tealdeep = 0x1E7C80,
	teallight = 0x74D8CC,
	steel = 0x6E7690,
	white = 0xFFFFFF,
	gold = 0xFFC247,
	light = 0xFFFBE0,
}
Halls.TONES = { 0xFF6A5E, 0x4FA6F0, 0x62C66E, 0xFF8CBC, 0x9A7CF0, 0xFFA63C }

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 37.7 + n * 59.3) * 7919.7
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "halls." .. key, function(w)
		local card = Toon.card(w)
		fn(card, w, w.Colour.mix)
		return card.shape
	end, CARD)
end
local function rim(card: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.09, K.ink)
	card:Fill(path, colour)
end

-- ─── The rooms ───────────────────────────────────────────────────────────────────────

function Halls.arch(kit: Any, on: boolean): Any
	return make(kit, "arch" .. tostring(on), function(card, _w, mix)
		local function tone(c: number): number
			return if on then c else mix(c, 0x241A38, 0.72)
		end
		local W, H, U, V = 20, 22, 4.4, 9.6
		card:Fill(box(-W, 0, -U, H), tone(K.wall))
		card:Fill(box(U, 0, W, H), tone(K.wall))
		card:Fill(box(-U, V, U, H), tone(K.wall))
		-- What the lamp reaches.
		if on then
			card:Fill({ -2.4, 11.4, 2.4, 11.4, 5.2, V, -5.2, V }, K.pale)
			card:Fill({ -U, V, -5.2, V, -8.4, 0, -U, 0 }, K.pale)
			card:Fill({ U, V, 5.2, V, 8.4, 0, U, 0 }, K.pale)
		end
		-- Wallpaper.
		for i = -9, 9 do
			local u = i * 2.1
			for row = 0, 8 do
				local v = 1.8 + row * 2.3 + (if i % 2 == 0 then 1.15 else 0)
				if v > 20 or (math.abs(u) < U + 0.7 and v < V + 0.7) or (math.abs(u) < 2.9 and v < 13) then
					continue
				end
				card:Fill({ u, v - 0.62, u + 0.36, v, u, v + 0.62, u - 0.36, v }, tone(K.print))
				card:Fill({ u, v - 0.3, u + 0.16, v, u, v + 0.3, u - 0.16, v }, tone(K.pale))
			end
		end
		for side = -1, 1, 2 do
			card:Fill(box(math.min(side * U, side * W), 0, math.max(side * U, side * W), 0.9), tone(K.board))
			card:Fill(
				box(math.min(side * U, side * W), 0.9, math.max(side * U, side * W), 1.08),
				tone(K.deep)
			)
			-- The edge of the wall: it is as thick as an arm.
			card:Fill(
				box(math.min(side * U, side * (U - 0.42)), 0, math.max(side * U, side * (U - 0.42)), V),
				tone(K.deep)
			)
			card:Fill(
				box(math.min(side * U, side * (U - 0.1)), 0, math.max(side * U, side * (U - 0.1)), V),
				tone(K.ink)
			)
		end
		card:Fill(box(-U, V - 0.36, U, V), tone(0xAE7F22))
		card:Fill(box(-U, V - 0.08, U, V + 0.05), tone(K.ink))
		-- The lamp hums.
		rim(card, Pals.box(-2.1, 10.5, 2.1, 11.5, 0.16), if on then K.board else 0x4A4258, 0.12)
		card:Fill(Pals.box(-1.85, 10.68, 1.85, 11.02, 0.12), if on then K.white else 0x2E283C)
		card:Fill(Pals.box(-1.85, 11.1, 1.85, 11.36, 0.1), if on then K.white else 0x2E283C)
	end)
end

function Halls.sign(kit: Any, side: number): Any
	return make(kit, "sign" .. side, function(card)
		for s = -1, 1, 2 do
			card:Line({ { s * 1.1, 0 }, { s * 1.1, -0.7 } }, 0.1, K.ink, 1)
		end
		rim(card, Pals.box(-1.7, -2.0, 1.7, -0.6, 0.16), 0x2E9E58, 0.12)
		card:Fill(Pals.box(-1.58, -1.9, 1.58, -0.72, 0.1), 0x3FC070)
		-- A duck that has to go.
		local u = -0.6 * side
		card:Fill(oval(u, -1.36, 0.42, 0.27, 0.2 * side), K.white)
		card:Fill(oval(u + 0.32 * side, -1.04, 0.2, 0.19), K.white)
		card:Fill({ u + 0.46 * side, -1.12, u + 0.74 * side, -1.05, u + 0.46 * side, -0.95 }, K.white)
		card:Line({ { u - 0.1 * side, -1.55 }, { u - 0.42 * side, -1.8 } }, 0.1, K.white, 1)
		card:Line({ { u + 0.12 * side, -1.55 }, { u + 0.4 * side, -1.78 } }, 0.1, K.white, 1)
		-- And where to.
		local a = 0.3 * side
		card:Fill(box(math.min(a, a + 0.7 * side), -1.42, math.max(a, a + 0.7 * side), -1.2), K.white)
		card:Fill({ a + 0.6 * side, -1.68, a + 1.1 * side, -1.31, a + 0.6 * side, -0.94 }, K.white)
	end)
end

function Halls.shadow(kit: Any): Any
	return make(kit, "shadow", function(card)
		-- Light from round the corner, and somebody in it.
		card:Fill(oval(0, 5, 6.4, 5.6), 0x9A7A30)
		card:Fill(oval(0, 5, 5.4, 4.8), 0xC29C3C)
		local dark = 0x22162E
		-- Horns and head.
		card:Fill(
			soft({
				{ -1.9, 4.6 },
				{ -2.2, 6.4 },
				{ -2.9, 8.9 },
				{ -1.6, 7.6 },
				{ 0, 7.3 },
				{ 1.6, 7.6 },
				{ 2.9, 8.9 },
				{ 2.2, 6.4 },
				{ 1.9, 4.6 },
				{ 0, 4.2 },
			}, 4),
			dark
		)
		card:Fill(
			soft({ { -0.8, 4.8 }, { -1.1, 3.4 }, { -0.6, 1.4 }, { 0.6, 1.4 }, { 1.1, 3.4 }, { 0.8, 4.8 } }, 4),
			dark
		)
		for side = -1, 1, 2 do
			-- Arms with claws.
			card:Line(
				{ { side * 1.2, 4.4 }, { side * 3.4, 5.4 }, { side * 4.5, 3.6 } },
				{ 0.8, 0.6, 0.5 },
				dark,
				5
			)
			for i = -1, 1 do
				card:Line({ { side * 4.4, 3.8 }, { side * (4.5 + i * 0.6), 2.3 } }, { 0.4, 0.04 }, dark, 2)
			end
			-- Too many legs.
			for i = 0, 2 do
				local u = side * (0.4 + i * 1.5)
				card:Line(
					{ { 0, 1.7 }, { u, 1.3 - 0.1 * i }, { u * 1.25, 0.1 } },
					{ 0.6, 0.45, 0.2 },
					dark,
					4
				)
				card:Fill(oval(u * 1.25, 0.2, 0.4, 0.24), dark)
			end
		end
		-- Eyes, one would swear.
		for side = -1, 1, 2 do
			card:Fill({ side * 0.35, 5.9, side * 1.35, 6.5, side * 1.1, 5.7 }, 0xC29C3C)
		end
	end)
end

-- ─── The furniture ───────────────────────────────────────────────────────────────────

local function chair(card: Any, w: Any, mood: string, s: number)
	-- Five feet, five wheels.
	for i, u in { -1.15, -0.62, 0, 0.62, 1.15 } do
		local v = 0.3 + (if i == 3 then -0.06 elseif i % 2 == 0 then -0.02 else 0.1)
		card:Line({ { 0, 0.86 }, { u, v + 0.12 } }, 0.3, K.ink, 1)
		card:Line({ { 0, 0.86 }, { u, v + 0.12 } }, 0.15, K.steel, 1)
		card:Fill(oval(u, v - 0.08, 0.21, 0.21), K.ink)
		card:Fill(oval(u, v - 0.08, 0.1, 0.1), 0xB8C0D8)
	end
	card:Fill(box(-0.2, 0.7, 0.2, 1.3), K.ink)
	card:Fill(box(-0.11, 0.7, 0.11, 1.3), 0xB8C0D8)
	-- Its back.
	card:Line({ { 0, 1.8 }, { 0, 2.8 } }, 0.42, K.ink, 1)
	card:Line({ { 0, 1.8 }, { 0, 2.8 } }, 0.24, K.steel, 1)
	local back = soft({
		{ -1.0, 2.6 },
		{ 0, 2.48 },
		{ 1.0, 2.6 },
		{ 1.12, 3.5 },
		{ 0.98, 4.3 },
		{ 0, 4.5 },
		{ -0.98, 4.3 },
		{ -1.12, 3.5 },
	}, 4)
	rim(card, back, K.teal, 0.11)
	card:Fill(
		soft({
			{ -0.8, 2.78 },
			{ 0, 2.7 },
			{ 0.8, 2.78 },
			{ 0.9, 3.5 },
			{ 0.78, 4.12 },
			{ 0, 4.28 },
			{ -0.78, 4.12 },
			{ -0.9, 3.5 },
		}, 4),
		K.teallight
	)
	card:Fill(
		soft({
			{ -0.7, 2.86 },
			{ 0.1, 2.74 },
			{ 0.82, 2.84 },
			{ 0.88, 3.5 },
			{ 0.76, 4.08 },
			{ 0.1, 4.16 },
			{ -0.6, 4.02 },
			{ -0.76, 3.4 },
		}, 4),
		0x4FC2B8
	)
	for _, p in { { -0.36, 3.7 }, { 0.36, 3.7 }, { 0, 3.2 } } do
		card:Fill(oval(p[1], p[2], 0.09, 0.09), K.tealdeep)
	end
	-- Arms.
	for side = -1, 1, 2 do
		card:Line({ { side * 1.2, 1.8 }, { side * 1.55, 2.2 }, { side * 1.5, 2.75 } }, 0.28, K.ink, 3)
		card:Line({ { side * 1.2, 1.8 }, { side * 1.55, 2.2 }, { side * 1.5, 2.75 } }, 0.13, K.steel, 3)
		rim(card, Pals.box(side * 1.5 - 0.34, 2.7, side * 1.5 + 0.34, 3.0, 0.14), K.tealdeep, 0.08)
	end
	-- The seat is its face.
	rim(card, Pals.box(-1.4, 1.14, 1.4, 2.14, 0.42), K.teal, 0.11)
	card:Fill(Pals.box(-1.28, 1.7, 1.28, 2.06, 0.18), K.teallight)
	Pals.face(card, w, { x = 0, y = 1.64, size = 0.92 * s, mood = mood, ink = K.ink })
end

function Halls.chair(kit: Any, mood: string): Any
	return make(kit, "chair" .. mood, function(card, w)
		chair(card, w, mood, 1)
	end)
end

function Halls.rider(kit: Any): Any
	return make(kit, "rider", function(card, w)
		for i, u in { -0.6, -0.3, 0, 0.3, 0.6 } do
			card:Line({ { 0, 0.45 }, { u, 0.16 } }, 0.18, K.ink, 1)
			card:Fill(oval(u, 0.12 + 0.03 * (i % 2), 0.12, 0.12), K.ink)
			card:Fill(oval(u, 0.12 + 0.03 * (i % 2), 0.06, 0.06), 0xB8C0D8)
		end
		rim(card, Pals.box(-0.56, 0.95, 0.56, 1.8, 0.2), K.teallight, 0.07)
		rim(card, Pals.box(-0.72, 0.46, 0.72, 0.82, 0.16), K.teal, 0.07)
		-- A duck, its ring, no hands on the wheel.
		card:Fill(oval(0, 1.12, 0.5, 0.42), K.ink)
		card:Fill(oval(0, 1.12, 0.43, 0.35), 0xFFD94A)
		card:Fill(oval(0, 0.98, 0.76, 0.27), K.ink)
		for i = 0, 6 do
			card:Fill(
				oval(-0.54 + 0.18 * i, 0.98 - 0.02 * (3 - math.abs(i - 3)), 0.13, 0.17),
				if i % 2 == 0 then 0xFF6A5E else K.white
			)
		end
		Pals.head(
			card,
			w,
			{ kind = "duck", x = 0, y = 1.92, size = 0.52, mood = "happy", coat = 0xFFD94A, ink = K.ink }
		)
	end)
end

-- ─── Doors ───────────────────────────────────────────────────────────────────────────

-- A leaf seen flat: panels, a knob at the side `knob`.
local function leaf(
	card: Any,
	mix: Any,
	u0: number,
	v0: number,
	u1: number,
	v1: number,
	tone: number,
	knob: number
)
	rim(card, box(u0, v0, u1, v1), tone, 0.08)
	local wide, high = u1 - u0, v1 - v0
	card:Fill(
		box(u0 + wide * 0.04, v0 + high * 0.02, u0 + wide * 0.1, v1 - high * 0.02),
		mix(tone, K.white, 0.4)
	)
	for _, p in { { 0.12, 0.44 }, { 0.54, 0.9 } } do
		local a, b = v0 + high * p[1], v0 + high * p[2]
		card:Fill(box(u0 + wide * 0.2, a, u1 - wide * 0.2, b), mix(tone, K.ink, 0.35))
		card:Fill(box(u0 + wide * 0.24, a, u1 - wide * 0.2, b - high * 0.03), mix(tone, K.white, 0.22))
	end
	local ku = if knob > 0 then u1 - wide * 0.1 else u0 + wide * 0.1
	card:Fill(oval(ku, v0 + high * 0.48, 0.17, 0.17), K.ink)
	card:Fill(oval(ku, v0 + high * 0.48, 0.11, 0.11), K.gold)
	card:Fill(oval(ku - 0.03, v0 + high * 0.48 + 0.04, 0.04, 0.04), K.white)
end

function Halls.door(kit: Any, tone: number, state: string): Any
	return make(kit, "door" .. tone .. state, function(card, _w, mix)
		local own = Halls.TONES[tone]
		rim(card, box(-1.5, 0, 1.5, 4.6), K.board, 0.1)
		card:Fill(box(-1.4, 0, -1.24, 4.5), K.white)
		if state == "shut" then
			leaf(card, mix, -1.16, 0.04, 1.16, 4.28, own, 1)
			return
		end
		local dark = state == "dark"
		card:Fill(box(-1.2, 0.02, 1.2, 4.32), K.ink)
		card:Fill(box(-1.12, 0.06, 1.12, 4.24), if dark then 0x2A1C4A else 0xFFE88A)
		if dark then
			card:Fill(oval(0.1, 1.9, 0.8, 1.7), 0x3A2A66)
		else
			card:Fill(oval(0.1, 2.0, 0.85, 1.95), K.light)
			card:Fill(Brush.star(0.3, 3.3, 0.3, 0.25, 4), K.white)
			card:Fill(Brush.star(-0.25, 1.2, 0.2, 0.25, 4), K.white)
		end
		if state == "ajar" then
			local path = { -1.16, 0.04, 0.5, -0.12, 0.5, 4.44, -1.16, 4.28 }
			card:Rim(path, 0.08, K.ink)
			card:Fill(path, own)
			card:Fill({ -0.9, 0.5, 0.26, 0.42, 0.26, 1.9, -0.9, 1.9 }, mix(own, K.ink, 0.3))
			card:Fill({ -0.9, 2.3, 0.26, 2.3, 0.26, 4.0, -0.9, 3.9 }, mix(own, K.ink, 0.3))
			card:Fill(oval(0.3, 2.1, 0.15, 0.15), K.ink)
			card:Fill(oval(0.3, 2.1, 0.1, 0.1), K.gold)
		else
			-- The leaf stands out to the left, one sees its edge.
			local path = { -1.16, 0.04, -1.86, -0.26, -1.86, 4.62, -1.16, 4.28 }
			card:Rim(path, 0.08, K.ink)
			card:Fill(path, own)
			card:Fill({ -1.74, -0.1, -1.86, -0.26, -1.86, 4.62, -1.74, 4.5 }, mix(own, K.white, 0.45))
			card:Fill(oval(-1.66, 2.1, 0.09, 0.14), K.gold)
		end
	end)
end

function Halls.peep(kit: Any, kind: string, mood: string): Any
	return make(kit, "peep" .. kind .. mood, function(card, w)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.5, -0.86, 0.2, 0.16), K.ink)
			card:Fill(oval(side * 0.5, -0.86, 0.13, 0.1), if kind == "duck" then 0xFFD94A else 0xF0E4D8)
		end
		Pals.head(card, w, {
			kind = kind,
			x = 0,
			y = 0,
			size = 0.86,
			mood = mood,
			coat = if kind == "duck" then 0xFFD94A else nil,
			ink = K.ink,
		})
	end)
end

function Halls.wing(kit: Any, side: number): Any
	return make(kit, "wing" .. side, function(card, _w, mix)
		for i, row in { { 1.08, 5.4, 0xFF8CBC }, { 0.58, 4.9, 0xFFC23A }, { 0.1, 4.2, 0x3FC0D8 } } do
			local a, long, tone = row[1], row[2], row[3]
			local ux, uy = side * cos(a), sin(a)
			local nx, ny = -side * sin(a), cos(a)
			local function quad(a0: number, a1: number, h0: number, h1: number): { number }
				return {
					ux * a0 + nx * h0,
					uy * a0 + ny * h0,
					ux * a1 + nx * h0,
					uy * a1 + ny * h0,
					ux * a1 + nx * h1,
					uy * a1 + ny * h1,
					ux * a0 + nx * h1,
					uy * a0 + ny * h1,
				}
			end
			card:Fill(quad(0, 1.1, -0.2, 0.2), K.ink)
			card:Fill(quad(0, 1.1, -0.1, 0.1), K.gold)
			card:Fill(quad(0.8, long + 0.1, -0.96, 0.96), K.ink)
			card:Fill(quad(0.9, long, -0.86, 0.86), tone)
			card:Fill(quad(0.98, long - 0.08, 0.66, 0.78), mix(tone, K.white, 0.55))
			local half = 0.98 + (long - 0.98) * 0.42
			for _, p in { { 1.16, half }, { half + 0.36, long - 0.3 } } do
				card:Fill(quad(p[1], p[2], -0.56, 0.5), mix(tone, K.ink, 0.35))
				card:Fill(quad(p[1] + 0.09, p[2], -0.56, 0.41), mix(tone, K.white, 0.25))
			end
			local k = half + 0.18
			card:Fill(oval(ux * k - nx * 0.66, uy * k - ny * 0.66, 0.2, 0.2), K.ink)
			card:Fill(
				oval(ux * k - nx * 0.66, uy * k - ny * 0.66, 0.13, 0.13),
				if i == 2 then K.white else K.gold
			)
		end
	end)
end

function Halls.gate(kit: Any): Any
	return make(kit, "gate", function(card, _w, mix)
		for side = -1, 1, 2 do
			-- A leaf that opens towards us.
			local path = { side * 0.98, 0.02, side * 1.72, -0.16, side * 1.72, 2.6, side * 0.98, 2.3 }
			card:Rim(path, 0.05, K.ink)
			card:Fill(path, 0xFF8CBC)
			for _, p in { { 0.2, 1.05 }, { 1.3, 2.1 } } do
				card:Fill({
					side * 1.12,
					p[1] - 0.03,
					side * 1.58,
					p[1] - 0.12,
					side * 1.58,
					p[2] + 0.12,
					side * 1.12,
					p[2],
				}, mix(0xFF8CBC, K.ink, 0.3))
				card:Fill({
					side * 1.16,
					p[1],
					side * 1.58,
					p[1] - 0.08,
					side * 1.58,
					p[2] + 0.12,
					side * 1.16,
					p[2],
				}, 0xFFB4D4)
			end
			card:Fill(oval(side * 1.64, 1.16, 0.06, 0.08), K.gold)
		end
		local frame = soft({
			{ -1.1, 0 },
			{ 1.1, 0 },
			{ 1.1, 1.6 },
			{ 1.0, 2.2 },
			{ 0.6, 2.62 },
			{ 0, 2.76 },
			{ -0.6, 2.62 },
			{ -1.0, 2.2 },
			{ -1.1, 1.6 },
		}, 3)
		rim(card, frame, K.gold, 0.06)
		local inner = soft({
			{ -0.94, 0.02 },
			{ 0.94, 0.02 },
			{ 0.94, 1.6 },
			{ 0.84, 2.12 },
			{ 0.5, 2.46 },
			{ 0, 2.58 },
			{ -0.5, 2.46 },
			{ -0.84, 2.12 },
			{ -0.94, 1.6 },
		}, 3)
		card:Rim(inner, 0.04, K.ink)
		card:Fill(inner, 0xFFE88A)
		card:Fill(oval(0, 1.2, 0.78, 1.15), 0xFFF4B8)
		card:Fill(oval(0, 1.2, 0.56, 0.9), K.light)
		card:Fill(oval(0, 1.2, 0.34, 0.62), K.white)
	end)
end

function Halls.leaf(kit: Any, side: number): Any
	return make(kit, "leaf" .. side, function(card)
		local function at(u: number): number
			return side * u
		end
		local function quad(u0: number, v0: number, u1: number, v1: number): { number }
			return box(math.min(at(u0), at(u1)), v0, math.max(at(u0), at(u1)), v1)
		end
		card:Fill(quad(0, -1.15, 1.95, 1.15), K.ink)
		card:Fill(quad(0.03, -1.15, 1.95, 1.15), K.teal)
		card:Fill(quad(0.03, -1.15, 0.1, 1.15), K.teallight)
		card:Fill(quad(0.03, -0.92, 1.95, -0.62), K.gold)
		card:Fill(quad(0.03, -0.66, 1.95, -0.62), K.ink)
		card:Fill(quad(0.03, -0.92, 1.95, -0.88), K.ink)
		-- A window; the light behind it is on.
		card:Fill(oval(at(0.86), 0.36, 0.45, 0.45), K.ink)
		card:Fill(oval(at(0.86), 0.36, 0.41, 0.41), K.gold)
		card:Fill(oval(at(0.86), 0.36, 0.33, 0.33), K.ink)
		card:Fill(oval(at(0.86), 0.36, 0.3, 0.3), 0xFFEFA0)
		card:Fill(
			{ at(0.86) - 0.16, 0.2, at(0.86) - 0.04, 0.12, at(0.86) + 0.14, 0.52, at(0.86) + 0.02, 0.58 },
			K.white
		)
		-- The handle.
		card:Fill(Pals.box(math.min(at(0.18), at(0.3)), -0.38, math.max(at(0.18), at(0.3)), 0.2, 0.05), K.ink)
		card:Fill(
			Pals.box(math.min(at(0.2), at(0.28)), -0.35, math.max(at(0.2), at(0.28)), 0.17, 0.035),
			K.board
		)
	end)
end

function Halls.speed(kit: Any): Any
	return make(kit, "speed", function(card)
		for i = 1, 18 do
			local a = i / 18 * 2 * pi + 0.2 * hash(i, 1)
			local r = 0.52 + 0.16 * hash(i, 2)
			local wide = 0.012 + 0.016 * hash(i, 3)
			local ca, sa = cos(a), sin(a)
			card:Fill({
				r * ca,
				r * sa,
				1.15 * ca - wide * sa,
				1.15 * sa + wide * ca,
				1.15 * ca + wide * sa,
				1.15 * sa - wide * ca,
			}, if i % 3 == 0 then K.white else K.light)
		end
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Halls.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "halls.room" .. kind, function(w)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = if kind == 3 then 44 else 62, sides = 40 })
		if kind < 3 then
			local dark = kind == 2
			local function tone(c: number): number
				return if dark then mix(c, 0x1C1430, 0.8) else c
			end
			room:Wall({
				{ -2, tone(K.deep) },
				{ 0, tone(K.deep) },
				{ 0, tone(K.pale) },
				{ 9, tone(K.wall) },
				{ 9, tone(K.board) },
				{ 40, tone(0xF0DFA0) },
				{ 90, tone(0xD8C080) },
			})
			room:Floor({
				{ 0, tone(0xE2C070) },
				{ 12, tone(K.carpet) },
				{ 30, tone(0xB08A38) },
				{ 62.4, tone(K.deep) },
			})
		else
			local rows: { any } = { { -84, 0xFF9A6A }, { -24, 0xFFB878 }, { -4, 0xFFE0A0 } }
			for up = 2, 84, 6 do
				local s = up / 84
				table.insert(rows, {
					up,
					if s < 0.45
						then mix(0xFFE8B0, 0x8FDCE8, s / 0.45)
						else mix(0x8FDCE8, 0x3A8CD8, (s - 0.45) / 0.55),
				})
			end
			table.insert(rows, { 90, 0x3A8CD8 })
			room:Wall(rows)
			for i = 0, 12 do
				local a = 180 + (i - 6) * 15
				room:Beam({ 180 + (i - 6) * 4, 20 }, { a, 84 }, 1.5, 8, 0xFFF8D0, 0xA8E4EC, 0.2)
			end
			for i = 0, 15 do
				local turn, up = 92 + i * 11.6, -6 + 9 * hash(i, 1)
				local s = 2.4 + 2.4 * hash(i, 2)
				for _, p in
					{
						{ 0, 0, 1 },
						{ -1.1, -0.2, 0.75 },
						{ 1.1, -0.2, 0.8 },
						{ -0.5, 0.6, 0.7 },
						{ 0.6, 0.55, 0.7 },
					}
				do
					room:Draw(
						oval(p[1] * s, p[2] * s, p[3] * s, p[3] * s * 0.8),
						turn,
						up,
						0xFFFFFF,
						0.6 + 0.01 * i
					)
				end
				room:Draw(oval(0, -s * 0.8, s * 1.7, s * 0.7), turn, up, 0xFFF0DC, 0.61 + 0.01 * i)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

return Halls
