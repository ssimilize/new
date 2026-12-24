--!native
--[[
	Nitrate: old film, for the set "Take Two". Black, white and silver, and one warm lamp. Whatever is drawn here stands, and
	stands somewhere else: twelve pictures a second (Nitrate.tick).

		Nitrate.tick(t) -> t                  the time as the pictures have it
		Nitrate.cat(kit) -> flip              the cat of the film, looks to the right, its feet at 0, 1.5 high: 1 .. 4 it runs, 5 it
		                                      sits, 6 it looks at us, 7 all its hair on end. Nitrate.cat(kit, true): only 1 .. 4,
		                                      to the left
		Nitrate.spot(kit) -> thing            the round light on the ground, 1 stud to its edge
		Nitrate.scratch(kit) .hair(kit)       what lies on every old film: a line 1 high, a curl about 1 wide
		Nitrate.leader(kit) -> flip           the picture before the film, 8 wide and 6.4 high, its foot at 0: three, two, one, torn
		Nitrate.sweep(kit) -> flip            the shade of its hand: 1 .. 8 eighths of a turn; origin in the middle, 2.35 to its edge
		Nitrate.one(kit) -> flip              the figure 1 that fell out: awake, dizzy; its foot at 0, 2.6 high
		Nitrate.wheel(kit) -> thing           a disc with twelve cats, each a step farther: turned by one twelfth a picture they run
		Nitrate.lamp(kit) -> thing            the lamp: warm, 1 stud
		Nitrate.front(kit) .back(kit)         the front of a house, 11 wide, 13 high, its foot at 0, a window at Nitrate.WINDOW; and
		                                      what one sees of it from behind
		Nitrate.piano(kit) -> flip            clean, with cream on it, 5 wide, its foot at 0
		Nitrate.pie(kit) -> thing             a cream pie that flies to the right
		Nitrate.train(kit) -> flip            a locomotive from the front, 6 wide, its foot at 0: grim, glad
		Nitrate.iris(kit) -> thing            for Reel:Over: black with a round hole, Nitrate.HOLE to its edge, 3 to its own
		Nitrate.slip(kit) -> thing            for Reel:Over: the bar between two pictures, with holes at both ends
		Nitrate.stage(kit) .lit(kit)          rooms: the set of the film, and the same with the lamp on
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)
local Brush = Toon.Brush

type Any = any
type Path = { number }
type Points = { { number } }
local sin, cos, abs, pi = math.sin, math.cos, math.abs, math.pi
local oval, box = Toon.oval, Pals.box

local Nitrate = { WINDOW = { 0, 6.6, 1.75, 2.15 }, HOLE = 0.12 }
local FLAT = { line = 0, tones = false }

function Nitrate.tick(t: number): number
	return math.floor(t * 12) / 12
end

local function tones(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = c.main,
		white = c.second,
		grey = c.accent,
		pale = mix(c.metal, c.second, 0.35),
		silver = c.metal,
		dim = mix(c.main, c.accent, 0.42),
		satin = mix(c.main, c.accent, 0.16),
		lamp = c.glow,
		mix = mix,
	}
end
local function flat(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "nitrate." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c), w)
		return card.shape
	end, FLAT)
end

-- ─── The cat ─────────────────────────────────────────────────────────────────────────

local function moved(points: Points, x: number, y: number, s: number, turn: number): Points
	local own, co, si = {}, cos(turn), sin(turn)
	for i, p in points do
		own[i] = { x + (p[1] * co - p[2] * si) * s, y + (p[1] * si + p[2] * co) * s }
	end
	return own
end
local function pathOf(points: Points): Path
	local path: Path = {}
	for _, p in points do
		table.insert(path, p[1])
		table.insert(path, p[2])
	end
	return path
end

-- The spring: back, legs in front, legs behind, tail, where its head is.
local RUN = {
	{
		back = { { -0.75, 0.62 }, { 0, 0.72 }, { 0.7, 0.72 } },
		legs = {
			{ { 0.6, 0.6 }, { 1.0, 0.4 }, { 1.34, 0.34 } },
			{ { -0.66, 0.56 }, { -1.0, 0.36 }, { -1.36, 0.2 } },
		},
		tail = { { -0.78, 0.68 }, { -1.15, 0.92 }, { -1.55, 0.86 } },
		head = { 1.02, 0.94 },
	},
	{
		back = { { -0.64, 0.6 }, { 0, 0.76 }, { 0.62, 0.66 } },
		legs = {
			{ { 0.56, 0.56 }, { 0.74, 0.28 }, { 0.86, 0.02 } },
			{ { -0.58, 0.54 }, { -0.7, 0.3 }, { -0.96, 0.12 } },
		},
		tail = { { -0.68, 0.66 }, { -1.0, 1.02 }, { -1.36, 1.16 } },
		head = { 0.94, 0.9 },
	},
	{
		back = { { -0.46, 0.58 }, { 0, 0.92 }, { 0.46, 0.62 } },
		legs = {
			{ { 0.42, 0.52 }, { 0.3, 0.26 }, { 0.06, 0.02 } },
			{ { -0.42, 0.52 }, { -0.24, 0.24 }, { 0.2, 0.06 } },
		},
		tail = { { -0.5, 0.64 }, { -0.76, 1.1 }, { -0.66, 1.5 } },
		head = { 0.8, 0.94 },
	},
	{
		back = { { -0.6, 0.54 }, { 0, 0.78 }, { 0.6, 0.8 } },
		legs = {
			{ { 0.54, 0.66 }, { 0.86, 0.56 }, { 1.04, 0.38 } },
			{ { -0.54, 0.5 }, { -0.62, 0.22 }, { -0.78, 0.02 } },
		},
		tail = { { -0.64, 0.6 }, { -1.02, 0.86 }, { -1.36, 0.72 } },
		head = { 0.94, 1.06 },
	},
}

-- halo: a white line round it, for wherever it is dark. rough = few corners (twelve of them on a disc).
local function cat(
	card: Any,
	k: Any,
	n: number,
	x: number,
	y: number,
	s: number,
	turn: number,
	halo: number,
	rough: boolean?
)
	local o = RUN[n]
	local many = if rough then 2 else 4
	local function all(more: number, colour: number)
		card:Line(
			moved(o.tail, x, y, s, turn),
			{ (0.13 + more) * s, (0.12 + more) * s, (0.07 + more) * s },
			colour,
			many
		)
		for _, leg in o.legs do
			card:Line(
				moved(leg, x, y, s, turn),
				{ (0.22 + more) * s, (0.17 + more) * s, (0.13 + more) * s },
				colour,
				many
			)
		end
		card:Line(
			moved(o.back, x, y, s, turn),
			{ (0.4 + more) * s, (0.46 + more) * s, (0.4 + more) * s },
			colour,
			many
		)
		local hx, hy = o.head[1], o.head[2]
		card:Fill(
			pathOf(moved({
				{ hx + 0.1 + more * 0.3, hy - 0.26 - more * 0.5 },
				{ hx + 0.34 + more * 0.5, hy - 0.06 },
				{ hx + 0.3 + more * 0.5, hy + 0.2 },
				{ hx + 0.26 + more * 0.5, hy + 0.5 + more * 0.6 },
				{ hx + 0.06, hy + 0.27 + more * 0.5 },
				{ hx - 0.1, hy + 0.27 + more * 0.5 },
				{ hx - 0.25 - more * 0.5, hy + 0.48 + more * 0.6 },
				{ hx - 0.32 - more * 0.5, hy + 0.1 },
				{ hx - 0.24 - more * 0.5, hy - 0.16 },
			}, x, y, s, turn)),
			colour
		)
	end
	if halo > 0 then
		all(halo, k.white)
	end
	all(0, k.ink)
	local eye = moved(
		{ { o.head[1] + 0.14, o.head[2] + 0.07 }, { o.head[1] + 0.17, o.head[2] + 0.07 } },
		x,
		y,
		s,
		turn
	)
	card:Fill(oval(eye[1][1], eye[1][2], 0.1 * s, 0.12 * s), k.white)
	if not rough then
		card:Fill(oval(eye[2][1], eye[2][2], 0.045 * s, 0.07 * s), k.ink)
	end
end

function Nitrate.cat(kit: Any, left: boolean?): Any
	local list = {}
	for n = 1, 4 do
		list[n] = Toon.thing(kit, "nitrate.cat" .. n .. (if left then "left" else ""), function(w, c)
			local card = Toon.card(w, left)
			card.step = 0.008
			cat(card, tones(w, c), n, 0, 0, 1, 0, 0.12)
			return card.shape
		end, FLAT)
	end
	if left then
		return Toon.flip(kit, list)
	end
	for n = 5, 7 do
		list[n] = flat(kit, "cat" .. n, function(card, k)
			card.step = 0.008
			local wild = n == 7
			local path = Brush.smooth({
				{ -0.44, 0 },
				{ 0.4, 0 },
				{ 0.42, 0.34 },
				{ 0.26, 0.8 },
				{ -0.22, 0.8 },
				{ -0.5, 0.34 },
			}, true, 3)
			local head: Path = {
				0.36,
				0.72,
				0.46,
				1.0,
				0.4,
				1.5,
				0.18,
				1.28,
				-0.16,
				1.28,
				-0.38,
				1.5,
				-0.44,
				1.0,
				-0.34,
				0.72,
				0,
				0.62,
			}
			if wild then
				-- Every hair of it.
				path, head = {}, {}
				for i = 0, 27 do
					local a = i / 28 * 2 * pi
					local r = if i % 2 == 0 then 1 else 0.76
					table.insert(path, cos(a) * 0.6 * r)
					table.insert(path, 0.42 + sin(a) * 0.46 * r)
					table.insert(head, cos(a) * 0.6 * r)
					table.insert(head, 1.04 + sin(a) * (if i > 3 and i < 11 then 0.62 else 0.46) * r)
				end
			end
			local tail = if wild
				then { { -0.4, 0.2 }, { -0.8, 0.5 }, { -0.8, 1.5 } }
				elseif n == 5 then { { -0.4, 0.14 }, { -0.86, 0.12 }, { -1.06, 0.44 } }
				else { { -0.4, 0.14 }, { -0.9, 0.1 }, { -1.2, 0.2 } }
			local thick = if wild then 0.2 else 0.05
			card:Line(tail, { 0.36, 0.34 + thick, 0.3 }, k.white, 4)
			card:Rim(path, 0.1, k.white)
			card:Rim(head, 0.1, k.white)
			card:Line(tail, { 0.16, 0.14 + thick, 0.1 }, k.ink, 4)
			card:Fill(path, k.ink)
			card:Fill(head, k.ink)
			-- White gloves in front, a tie: it is in the film business.
			card:Fill(oval(-0.14, 0.08, 0.13, 0.1), k.white)
			card:Fill(oval(0.18, 0.08, 0.13, 0.1), k.white)
			local look = if n == 5 then 0.07 else 0
			for side = -1, 1, 2 do
				local big = if wild then 0.19 else 0.15
				card:Fill(oval(side * 0.19, 1.02, big, big * 1.15), k.white)
				card:Fill(
					oval(side * 0.19 + look, 1.03, if wild then 0.05 else 0.075, if wild then 0.06 else 0.1),
					k.ink
				)
			end
			card:Fill({ -0.05, 0.86, 0.05, 0.86, 0, 0.8 }, k.silver)
			card:Fill({ 0, 0.65, -0.24, 0.76, -0.24, 0.52 }, k.white)
			card:Fill({ 0, 0.65, 0.24, 0.52, 0.24, 0.76 }, k.white)
			card:Fill(oval(0, 0.64, 0.07, 0.07), k.silver)
		end)
	end
	return Toon.flip(kit, list)
end

function Nitrate.wheel(kit: Any): Any
	return flat(kit, "wheel", function(card, k)
		card.step = 0.004
		card:Fill(oval(0, 0, 1.03, 1.03), k.ink)
		card:Fill(oval(0, 0, 1, 1), k.white)
		card:Ring(oval(0, 0, 0.955, 0.955), 0.09, k.ink)
		for i = 0, 23 do
			local a = i / 24 * 2 * pi
			card:Fill(oval(cos(a) * 0.953, sin(a) * 0.953, 0.022, 0.022), k.white)
		end
		for i = 0, 11 do
			-- One twelfth farther round, one step farther in its run.
			local a = pi / 2 - i / 12 * 2 * pi
			cat(card, k, i % 4 + 1, cos(a) * 0.66, sin(a) * 0.66, 0.15, a - pi / 2, 0, true)
		end
		card:Fill(oval(0, 0, 0.5, 0.5), k.ink)
		card:Fill(oval(0, 0, 0.465, 0.465), k.lamp)
		card:Fill(oval(0, 0, 0.34, 0.34), k.mix(k.lamp, 0xFFFFFF, 0.6))
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			card:Line({ { cos(a) * 0.1, sin(a) * 0.1 }, { cos(a) * 0.48, sin(a) * 0.48 } }, 0.045, k.ink, 1)
		end
		card:Fill(oval(0, 0, 0.12, 0.12), k.ink)
		card:Fill(oval(0, 0, 0.07, 0.07), k.silver)
	end)
end

-- ─── What lies on every old film ─────────────────────────────────────────────────────

function Nitrate.spot(kit: Any): Any
	local thing = Toon.thing(kit, "nitrate.spot", function(w, c)
		local card, k = Toon.card(w), tones(w, c)
		card.step = 0.004
		card:Fill(oval(0, 0, 1, 1), k.mix(k.white, k.lamp, 0.5))
		card:Fill(oval(0, 0, 0.93, 0.93), 0xFFFFFF)
		return card.shape:Turn(90, 0, 0)
	end, FLAT)
	thing.part.Transparency = 0.34
	return thing
end

function Nitrate.scratch(kit: Any): Any
	return flat(kit, "scratch", function(card, k)
		card:Line(
			{ { 0, 0 }, { 0.02, 0.4 }, { -0.01, 0.62 }, { 0.01, 1 } },
			{ 0.012, 0.03, 0.018, 0.026, 0.008 },
			k.white,
			2
		)
	end)
end

function Nitrate.hair(kit: Any): Any
	return flat(kit, "hair", function(card, k)
		local curl =
			{ { -0.5, -0.1 }, { -0.1, 0.24 }, { 0.26, 0.1 }, { 0.1, -0.16 }, { -0.06, 0.06 }, { 0.5, 0.3 } }
		card:Line(curl, { 0.05, 0.12, 0.12, 0.05 }, k.white, 4)
		card:Line(curl, { 0.02, 0.055, 0.055, 0.02 }, k.ink, 4)
	end)
end

local FIGURES: { { Points } } = {
	{
		{ { 0, 0.9 }, { 0.02, 1.2 }, { 0, -1.2 } },
		{ { 0, 1.2 }, { -0.3, 0.95 }, { -0.62, 0.82 } },
		{ { -0.66, -1.2 }, { 0.66, -1.2 } },
	},
	{
		{
			{ -0.74, 0.62 },
			{ -0.4, 1.18 },
			{ 0.3, 1.2 },
			{ 0.66, 0.66 },
			{ 0.4, 0.06 },
			{ -0.7, -1.16 },
			{ 0.84, -1.16 },
		},
	},
	{
		{ { -0.7, 0.9 }, { -0.1, 1.24 }, { 0.56, 0.98 }, { 0.5, 0.34 }, { -0.12, 0.1 } },
		{ { -0.12, 0.1 }, { 0.62, -0.1 }, { 0.7, -0.8 }, { 0, -1.24 }, { -0.76, -0.92 } },
	},
}
local function figure(card: Any, n: number, x: number, y: number, s: number, wide: number, colour: number)
	for _, line in FIGURES[n] do
		card:Line(moved(line, x, y, s, 0), wide * s, colour, if #line == 2 then 1 else 4)
	end
end

local TORN: Path = {
	-1.5,
	-2.5,
	-0.8,
	-2.05,
	-0.1,
	-2.6,
	0.6,
	-2.1,
	1.5,
	-2.5,
	1.5,
	-1.5,
	2.15,
	-1.1,
	1.6,
	-0.3,
	2.3,
	0.5,
	1.7,
	1.0,
	1.8,
	1.9,
	0.9,
	1.8,
	0.4,
	2.5,
	-0.2,
	1.9,
	-1.0,
	2.3,
	-1.2,
	1.5,
	-2.1,
	1.3,
	-1.6,
	0.4,
	-2.2,
	-0.3,
	-1.5,
	-0.9,
	-1.9,
	-1.7,
}
function Nitrate.leader(kit: Any): Any
	local list = {}
	for i = 1, 4 do
		list[i] = flat(kit, "leader" .. i, function(card, k)
			local paper = k.white
			card:Fill(box(-4.12, -0.02, 4.12, 6.42, 0.3), k.white)
			card:Fill(box(-4, 0.1, 4, 6.3, 0.24), k.ink)
			for side = -1, 1, 2 do
				for n = 0, 7 do
					local y = 0.56 + n * 0.755
					card:Fill(box(side * 3.62 - 0.17, y - 0.2, side * 3.62 + 0.17, y + 0.2, 0.07), k.white)
				end
			end
			card:Fill(box(-3.2, 0.42, 3.2, 5.98, 0.1), paper)
			card:Line({ { -3.2, 3.2 }, { 3.2, 3.2 } }, 0.05, k.dim, 1)
			card:Line({ { 0, 0.42 }, { 0, 5.98 } }, 0.05, k.dim, 1)
			if i < 4 then
				card:Up(0.1) -- (the shade of the hand goes in between)
				card:Ring(oval(0, 3.2, 2.4, 2.4), 0.09, k.ink)
				card:Ring(oval(0, 3.2, 2.05, 2.05), 0.06, k.ink)
				figure(card, 4 - i, 0, 3.2, 1.15, 0.52, k.ink)
			else
				-- She was here.
				card:Ring(oval(0, 3.2, 2.4, 2.4), 0.09, k.ink)
				local hole = pathOf({})
				for n = 1, #TORN, 2 do
					hole[n], hole[n + 1] = TORN[n] * 1.06, TORN[n + 1] * 1.06 + 3.2
				end
				card:Rim(hole, 0.09, k.ink)
				card:Fill(hole, k.pale)
				for n = 1, #hole do
					hole[n] = if n % 2 == 1 then hole[n] * 0.86 else 3.2 + (hole[n] - 3.2) * 0.86
				end
				card:Fill(hole, k.ink)
			end
		end)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

function Nitrate.sweep(kit: Any): Any
	local list = {}
	for i = 1, 8 do
		list[i] = flat(kit, "sweep" .. i, function(card, k)
			local path: Path = { 0, 0 }
			for n = 0, i * 3 do
				local a = pi / 2 - n / 24 * 2 * pi
				table.insert(path, cos(a) * 2.35)
				table.insert(path, sin(a) * 2.35)
			end
			card:Fill(path, k.silver)
			local a = pi / 2 - i / 8 * 2 * pi
			card:Line({ { 0, 0 }, { cos(a) * 2.35, sin(a) * 2.35 } }, 0.09, k.ink, 1)
		end)
	end
	return Toon.flip(kit, list)
end

function Nitrate.one(kit: Any): Any
	local list = {}
	for i, mood in { "oh", "wink" } do
		list[i] = flat(kit, "one" .. mood, function(card, k, w)
			figure(card, 1, 0, 1.45, 1, 0.78, k.white)
			figure(card, 1, 0, 1.45, 1, 0.56, k.ink)
			Pals.face(card, w, { x = 0, y = 2.0, size = 0.3, mood = mood, ink = k.white, cheek = false })
		end)
	end
	return Toon.flip(kit, list)
end

function Nitrate.lamp(kit: Any): Any
	return flat(kit, "lamp", function(card, k)
		for i = 0, 11 do
			local a = i / 12 * 2 * pi
			local long = if i % 2 == 0 then 1 else 0.7
			local u, v = cos(a), sin(a)
			card:Fill({
				u * 0.4 - v * 0.09,
				v * 0.4 + u * 0.09,
				u * 0.4 + v * 0.09,
				v * 0.4 - u * 0.09,
				u * long,
				v * long,
			}, k.lamp)
		end
		card:Fill(oval(0, 0, 0.46, 0.46), k.lamp)
		card:Fill(oval(0, 0, 0.34, 0.34), 0xFFFFFF)
	end)
end

-- ─── The film ────────────────────────────────────────────────────────────────────────

-- A wall with a window in it: four boards round a hole.
local function boards(card: Any, wide: number, high: number, colour: number, more: number)
	local x, y, ru, rv = table.unpack(Nitrate.WINDOW)
	ru, rv = ru - more, rv - more
	card:Fill(
		{ -wide - more, -more, x - ru, -more, x - ru, high + more, -wide - more, high + more },
		colour,
		true
	)
	card:Fill(
		{ x + ru, -more, wide + more, -more, wide + more, high + more, x + ru, high + more },
		colour,
		true
	)
	card:Fill({ x - ru, -more, x + ru, -more, x + ru, y - rv, x - ru, y - rv }, colour, true)
	card:Fill({ x - ru, y + rv, x + ru, y + rv, x + ru, high + more, x - ru, high + more }, colour, true)
end

function Nitrate.front(kit: Any): Any
	return flat(kit, "front", function(card, k)
		boards(card, 5.5, 11, k.ink, 0.14)
		boards(card, 5.5, 11, k.pale, 0)
		for i = 1, 12 do
			local y = i * 0.86
			if y > 4.2 and y < 9 then
				card:Line({ { -5.5, y }, { -2.1, y } }, 0.05, k.grey, 1)
				card:Line({ { 2.1, y }, { 5.5, y } }, 0.05, k.grey, 1)
			else
				card:Line({ { -5.5, y }, { 5.5, y } }, 0.05, k.grey, 1)
			end
		end
		-- The roof, a door, two windows with curtains, and the one that matters.
		card:Fill({ -6.3, 10.86, 6.3, 10.86, 0, 14.3 }, k.ink)
		card:Fill({ -5.4, 11.1, 5.4, 11.1, 0, 14 }, k.dim)
		card:Fill(oval(0, 12.2, 0.75, 0.75), k.ink)
		card:Fill(oval(0, 12.2, 0.6, 0.6), k.white)
		card:Line({ { 0, 12.2 }, { 0, 12.62 } }, 0.09, k.ink, 1)
		card:Line({ { 0, 12.2 }, { 0.28, 12.1 } }, 0.09, k.ink, 1)
		card:Fill(box(-1.15, -0.1, 1.15, 3.3, 0.2), k.ink)
		card:Fill(box(-1.0, 0, 1.0, 3.15, 0.16), k.dim)
		card:Fill(oval(0.7, 1.5, 0.12, 0.12), k.silver)
		for side = -1, 1, 2 do
			card:Fill(box(side * 3.8 - 0.95, 5.2, side * 3.8 + 0.95, 8.2, 0.12), k.ink)
			card:Fill(box(side * 3.8 - 0.8, 5.35, side * 3.8 + 0.8, 8.05, 0.08), k.white)
			card:Fill(
				{ side * 3.8 - 0.8, 8.05, side * 3.8 + 0.8, 8.05, side * 3.8, 7.0, side * 3.8 - 0.8, 5.9 },
				k.silver
			)
			card:Fill(box(side * 3.7 - 1.1, 1.0, side * 3.7 + 1.1, 3.2, 0.12), k.ink)
			card:Fill(box(side * 3.7 - 0.95, 1.15, side * 3.7 + 0.95, 3.05, 0.08), k.white)
		end
		local x, y, ru, rv = table.unpack(Nitrate.WINDOW)
		card:Ring(box(x - ru - 0.1, y - rv - 0.1, x + ru + 0.1, y + rv + 0.1, 0.1), 0.3, k.ink)
		card:Ring(box(x - ru - 0.1, y - rv - 0.1, x + ru + 0.1, y + rv + 0.1, 0.1), 0.14, k.white)
	end)
end

function Nitrate.back(kit: Any): Any
	return flat(kit, "back", function(card, k)
		-- From behind it is four boards and a note.
		boards(card, 5.5, 11, k.ink, 0.14)
		boards(card, 5.5, 11, k.grey, 0)
		card:Fill({ -6.3, 10.86, 6.3, 10.86, 0, 14.3 }, k.ink)
		card:Fill({ -5.4, 11.1, 5.4, 11.1, 0, 14 }, k.grey)
		for _, line in
			{
				{ { -5.1, 0.4 }, { -5.1, 10.6 } },
				{ { 5.1, 0.4 }, { 5.1, 10.6 } },
				{ { -2.5, 0.4 }, { -2.5, 10.6 } },
				{ { 2.5, 0.4 }, { 2.5, 10.6 } },
				{ { -5.2, 10.2 }, { 5.2, 10.2 } },
				{ { -5.2, 0.9 }, { 5.2, 0.9 } },
				{ { -5.0, 1.0 }, { -2.6, 10 } },
				{ { 5.0, 1.0 }, { 2.6, 10 } },
			}
		do
			card:Line(line, 0.62, k.ink, 1)
			card:Line(line, 0.4, k.silver, 1)
		end
	end)
end

function Nitrate.piano(kit: Any): Any
	local list = {}
	for i = 1, 2 do
		list[i] = flat(kit, "piano" .. i, function(card, k, w)
			local body = box(-2.5, 0.35, 2.5, 4.3, 0.24)
			card:Rim(body, 0.12, k.white)
			card:Fill(body, k.ink)
			card:Fill(box(-2.7, 4.1, 2.7, 4.5, 0.12), k.white)
			card:Fill(box(-2.62, 4.16, 2.62, 4.44, 0.1), k.satin)
			-- One hard light along everything that is polished.
			card:Line({ { -2.2, 3.85 }, { -0.9, 3.85 } }, { 0.05, 0.14, 0.05 }, k.white, 2)
			card:Line({ { -2.25, 3.6 }, { -2.25, 2.6 } }, { 0.04, 0.1, 0.03 }, k.white, 2)
			for side = -1, 1, 2 do
				card:Fill(box(side * 2.1 - 0.2, 0, side * 2.1 + 0.2, 0.7, 0.1), k.white)
				card:Fill(box(side * 2.1 - 0.13, 0.05, side * 2.1 + 0.13, 0.7, 0.08), k.ink)
			end
			-- Its keys are its teeth.
			card:Fill(box(-2.75, 1.25, 2.75, 2.3, 0.2), k.grey)
			card:Fill(box(-2.6, 1.36, 2.6, 2.18, 0.14), k.white)
			for n = -5, 5 do
				local x = n * 0.45
				card:Line({ { x, 1.38 }, { x, 2.16 } }, 0.035, k.ink, 1)
				if n % 7 ~= 2 and n % 7 ~= 5 then
					card:Fill(box(x - 0.12, 1.66, x + 0.12, 2.2, 0.03), k.ink)
				end
			end
			for side = -1, 1, 2 do
				if i == 1 then
					card:Fill(oval(side * 0.8, 3.15, 0.44, 0.5), k.white)
					card:Fill(oval(side * 0.74, 3.02, 0.2, 0.24), k.ink)
				end
			end
			if i == 1 then
				card:Line({ { -1.45, 3.72 }, { -0.4, 3.52 } }, 0.16, k.silver, 1)
				card:Line({ { 1.45, 3.72 }, { 0.4, 3.52 } }, 0.16, k.silver, 1)
			else
				local splash: Points = {}
				for n = 0, 15 do
					local a = n / 16 * 2 * pi
					local r = if n % 2 == 0 then 1.9 else 1.25 + 0.2 * sin(n * 2.3)
					splash[n + 1] = { cos(a) * r, 3.0 + sin(a) * r * 0.72 }
				end
				local cream = Brush.smooth(splash, true, 3)
				card:Rim(cream, 0.09, k.ink)
				card:Fill(cream, k.white)
				card:Fill(oval(0.1, 2.9, 0.9, 0.5), k.pale)
				Pals.face(card, w, { x = 0, y = 3.05, size = 0.9, mood = "sulk", ink = k.ink, cheek = false })
			end
		end)
	end
	return Toon.flip(kit, list)
end

function Nitrate.pie(kit: Any): Any
	return flat(kit, "pie", function(card, k)
		local cream = Brush.smooth({
			{ -0.1, -0.95 },
			{ 0.4, -0.86 },
			{ 0.62, -0.4 },
			{ 0.86, 0 },
			{ 0.62, 0.42 },
			{ 0.4, 0.86 },
			{ -0.1, 0.95 },
		}, true, 3)
		card:Rim(cream, 0.09, k.ink)
		card:Fill(cream, k.white)
		card:Fill(oval(0.86, 0.02, 0.16, 0.16), k.ink)
		card:Fill(oval(0.84, 0.04, 0.09, 0.09), k.silver)
		card:Fill({ -0.04, -1.08, -0.34, -0.7, -0.34, 0.7, -0.04, 1.08 }, k.ink)
		card:Fill({ -0.08, -0.94, -0.26, -0.64, -0.26, 0.64, -0.08, 0.94 }, k.grey)
		for i = -1, 1 do
			card:Line({ { -0.7, i * 0.5 }, { -1.5 + 0.2 * abs(i), i * 0.5 } }, { 0.09, 0.02 }, k.white, 1)
		end
	end)
end

function Nitrate.train(kit: Any): Any
	local list = {}
	for i, mood in { "grim", "glad" } do
		list[i] = flat(kit, "train" .. mood, function(card, k)
			-- Chimney and lamp, the round front, and below it what it pushes cows aside with: a moustache.
			card:Fill({ -0.8, 6.0, 0.8, 6.0, 1.2, 8.2, -1.2, 8.2 }, k.white)
			card:Fill({ -0.68, 6.0, 0.68, 6.0, 1.06, 8.08, -1.06, 8.08 }, k.ink)
			card:Line({ { -0.62, 6.4 }, { -0.82, 7.8 } }, 0.12, k.silver, 1)
			card:Fill(oval(0, 3.9, 2.72, 2.72), k.white)
			card:Fill(oval(0, 3.9, 2.6, 2.6), k.ink)
			card:Fill(oval(0, 3.9, 2.28, 2.28), k.silver)
			card:Fill(oval(0, 3.9, 2.12, 2.12), k.satin)
			for n = 0, 11 do
				local a = n / 12 * 2 * pi
				card:Fill(oval(cos(a) * 2.44, 3.9 + sin(a) * 2.44, 0.08, 0.08), k.white)
			end
			card:Line({ { -1.7, 4.6 }, { -1.3, 5.2 }, { -0.7, 5.55 } }, { 0.05, 0.16, 0.05 }, k.white, 4)
			for side = -1, 1, 2 do
				if mood == "glad" then
					card:Line(
						{ { side * 0.86 - 0.42, 4.1 }, { side * 0.86, 4.55 }, { side * 0.86 + 0.42, 4.1 } },
						0.2,
						k.white,
						4
					)
				else
					card:Fill(oval(side * 0.86, 4.2, 0.5, 0.56), k.white)
					card:Fill(oval(side * 0.74, 4.1, 0.2, 0.25), k.ink)
					card:Line({ { side * 1.5, 5.05 }, { side * 0.36, 4.7 } }, 0.22, k.silver, 1)
				end
				card:Fill({ side * 0.1, 2.2, side * 3.3, 1.5, side * 3.5, 0.1, side * 0.1, 0.1 }, k.white)
				for n = 0, 3 do
					local x = 0.24 + n * 0.78
					card:Fill({
						side * x,
						2.02,
						side * (x + 0.56),
						1.94,
						side * (x + 0.72),
						0.24,
						side * (x + 0.06),
						0.24,
					}, k.ink)
				end
			end
			card:Fill(oval(0, 3.3, 0.5, 0.34), k.white)
			card:Fill(oval(0, 3.3, 0.4, 0.25), k.dim)
			card:Fill(oval(0, 6.1, 0.85, 0.85), k.white)
			card:Fill(oval(0, 6.1, 0.74, 0.74), k.ink)
			card:Fill(oval(0, 6.1, 0.6, 0.6), k.lamp)
			card:Fill(oval(0, 6.1, 0.36, 0.36), 0xFFFFFF)
		end)
	end
	return Toon.flip(kit, list)
end

function Nitrate.iris(kit: Any): Any
	return flat(kit, "iris", function(card, k)
		card.step = 0.001
		local function ring(r: number, far: number, colour: number)
			for i = 0, 35 do
				local a, b = i / 36 * 2 * pi, (i + 1) / 36 * 2 * pi
				card:Fill({
					cos(a) * r,
					sin(a) * r,
					cos(a) * far,
					sin(a) * far,
					cos(b) * far,
					sin(b) * far,
					cos(b) * r,
					sin(b) * r,
				}, colour, true)
			end
		end
		ring(Nitrate.HOLE, 3, k.ink)
		card:Up(0.002)
		ring(Nitrate.HOLE, Nitrate.HOLE * 1.05, k.lamp)
	end)
end

function Nitrate.slip(kit: Any): Any
	return flat(kit, "slip", function(card, k)
		card.step = 0.002
		card:Fill({ -2.2, -0.16, 2.2, -0.16, 2.2, 0.16, -2.2, 0.16 }, k.ink)
		for side = -1, 1, 2 do
			card:Fill({ side * 2.2, -1.2, side * 1.64, -1.2, side * 1.64, 1.2, side * 2.2, 1.2 }, k.ink)
			for n = -4, 4 do
				card:Fill(
					box(side * 1.75 - 0.06, n * 0.26 - 0.07, side * 1.75 + 0.06, n * 0.26 + 0.07, 0.02),
					k.white
				)
			end
		end
	end)
end

-- ─── Where it happens ────────────────────────────────────────────────────────────────

local HOUSES = {
	{ 132, 6, 17 },
	{ 145, 5, 12 },
	{ 157, 5.5, 20 },
	{ 170, 4.6, 14 },
	{ 191, 5, 16 },
	{ 203, 5.6, 21 },
	{ 216, 5, 13 },
	{ 229, 6, 18 },
}
local function room(kit: Any, lit: boolean): Any
	return Toon.thing(kit, "nitrate.room" .. (if lit then "lit" else ""), function(w, c)
		local k = tones(w, c)
		local mix = k.mix
		local function warm(colour: number, much: number): number
			return if lit then mix(colour, k.lamp, much) else colour
		end
		local own = Room.new(w, { far = 44 })
		own:Wall({
			{ -4, warm(k.pale, 0.8) },
			{ 0, warm(k.pale, 0.8) },
			{ 16, warm(k.silver, 0.6) },
			{ 34, warm(k.grey, 0.4) },
			{ 60, warm(k.dim, 0.2) },
			{ 90, k.ink },
		})
		own:Floor({
			{ 0, warm(0xFFFFFF, 0.25) },
			{ 9.8, warm(k.white, 0.5) },
			{ 10, warm(k.silver, 0.55) },
			{ 30, warm(k.grey, 0.45) },
			{ 44, warm(k.dim, 0.3) },
		})
		-- A street that is only fronts, and what holds them up looks out at the sides.
		for i, h in HOUSES do
			local x, y = h[2], h[3]
			local depth = 1 + (i % 3) * 0.6
			own:Draw(
				{ -x - 0.3, -0.2, x + 0.3, -0.2, x + 0.3, y + 0.3, -x - 0.3, y + 0.3 },
				h[1],
				0.2,
				k.ink,
				depth
			)
			own:Draw(
				{ -x, 0, x, 0, x, y, -x, y },
				h[1],
				0.2,
				warm(if i % 2 == 0 then k.grey else k.dim, 0.3),
				depth + 0.15
			)
			own:Draw(
				{ -x - 0.8, y - 0.2, x + 0.8, y - 0.2, x + 0.5, y + 1, -x - 0.5, y + 1 },
				h[1],
				0.2,
				k.ink,
				depth + 0.3
			)
			for row = 1, (y - 3) // 4 do
				for side = -1, 1 do
					local u, v = side * x * 0.6, row * 4 - 0.6
					own:Draw(
						{ u - 0.85, v, u + 0.85, v, u + 0.85, v + 2.1, u - 0.85, v + 2.1 },
						h[1],
						0.2,
						if (i + row + side) % 3 == 0
							then k.lamp
							elseif lit then mix(k.white, k.lamp, 0.5)
							else k.ink,
						depth + 0.3
					)
				end
			end
		end
		return own.shape
	end, Room.PLAIN)
end
function Nitrate.stage(kit: Any): Any
	return room(kit, false)
end
function Nitrate.lit(kit: Any): Any
	return room(kit, true)
end

return Nitrate
