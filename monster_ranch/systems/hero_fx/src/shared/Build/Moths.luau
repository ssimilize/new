--!native
--[[
	Moths: paper lanterns, moths of the same paper, a wooden sword and a night that is only painted (set lanternmoth).

		Moths.wings(kit, coat 1..3) -> thing  both wings of a small moth from above, one unit to each side; beat = scale of X
		Moths.body(kit) -> thing              its body and feelers, for thing:On of the wings
		Moths.lantern(kit, mood) -> thing     a round paper lantern: hangs from the origin, 1.05 to each side, 2.6 high
		                                      "sleep" "wake" "wink" (it has a small face) "out" "peek" (dark) "shade" (somebody
		                                      sits in it) "plain"
		Moths.petal(kit) -> thing             a strip of its paper, its foot at the origin, 2.3 long
		Moths.sword(kit) -> thing             a wooden sword, its handle at the origin, it points up, 3.6 long
		Moths.great(kit, lower?, left?) -> thing      a wing as large as a sail: root at the origin, 10 long, paper on wooden ribs
		Moths.eye(kit, state) -> thing        the eye spot on it: "open" "half" "shut" "dark"; one unit to its edge
		Moths.EYE, Moths.LOW                  where the spot sits on the upper and on the lower wing (u, v, size)
		Moths.half(kit, upper?) -> thing      the painted night, cut along one line through the origin: 46 wide, 30 high
		Moths.SLANT                           how steep the cut is (radians)
		Moths.disc(kit) -> thing              a round piece of it on a hoop, one unit to its edge
		Moths.line(kit) -> thing              the cut itself, one unit to each side, thin at both ends
		Moths.grass(kit, coat) -> thing       silver grass, foot at the origin, 5 to each side, 2.4 high; coat "night" "gold"
		Moths.lid(kit) -> thing               half of an eye that closes: its edge at the origin, all above it is dark
		Moths.cloud(kit) -> thing             a curled cloud of paper, 3 to each side
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, floor, rad = math.sin, math.cos, math.floor, math.rad
local Brush = Toon.Brush
local oval = Toon.oval
local CARD = { line = 0, tones = false }

local Moths = { SLANT = rad(17), EYE = { 7.4, 3.55, 1.15 }, LOW = { 5.3, -3.0, 0.9 } }

function Moths.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.accent, 0x120A24, 0.72),
		wood = c.accent,
		rib = mix(c.accent, 0xE8A048, 0.45),
		tan = mix(c.accent, 0xE8B070, 0.5),
		paper = c.glow,
		pale = mix(c.glow, 0xFFFFFF, 0.62),
		amber = mix(c.glow, 0xF08A2C, 0.45),
		ember = mix(c.glow, 0xD9541E, 0.7),
		cream = c.second,
		night = c.main,
		deep = mix(c.main, 0x0B0A22, 0.5),
		dusk = mix(c.main, 0x7F8CC4, 0.35),
		mist = mix(c.main, 0xB8C4E8, 0.55),
	}
end

local function hash(i: number, n: number): number
	local x = sin(i * 91.7 + n * 213.3) * 9143.31
	return x - floor(x)
end

-- ─── Wings ───────────────────────────────────────────────────────────────────────────

-- One long, from the root at 0. To the right.
local UPPER = {
	{ 0.0, -0.05 },
	{ 0.03, 0.07 },
	{ 0.24, 0.27 },
	{ 0.55, 0.48 },
	{ 0.84, 0.57 },
	{ 0.99, 0.51 },
	{ 1.0, 0.36 },
	{ 0.87, 0.17 },
	{ 0.62, 0.03 },
	{ 0.32, -0.06 },
	{ 0.1, -0.09 },
}
local LOWER = {
	{ 0.0, 0.04 },
	{ 0.24, 0.03 },
	{ 0.5, -0.01 },
	{ 0.72, -0.13 },
	{ 0.79, -0.33 },
	{ 0.68, -0.52 },
	{ 0.46, -0.55 },
	{ 0.25, -0.4 },
	{ 0.08, -0.17 },
}

local function wing(points: { Any }, size: number, steps: number): { number }
	local own = {}
	for i, p in points do
		own[i] = { p[1] * size, p[2] * size }
	end
	return Brush.smooth(own, true, steps)
end

-- A path towards a point in it.
local function shrink(path: { number }, u: number, v: number, s: number): { number }
	local own = table.create(#path)
	for i = 1, #path, 2 do
		own[i], own[i + 1] = u + (path[i] - u) * s, v + (path[i + 1] - v) * s
	end
	return own
end

local function flip(path: { number }): { number }
	local own = {}
	for i = #path - 1, 1, -2 do
		table.insert(own, -path[i])
		table.insert(own, path[i + 1])
	end
	return own
end

-- The paper, the light behind it, the ribs. way 1 right, -1 left.
local function screen(
	card: Any,
	k: Any,
	path: { number },
	size: number,
	mu: number,
	mv: number,
	way: number,
	fine: boolean
)
	local function own(p: { number }): { number }
		return if way > 0 then p else flip(p)
	end
	local rim = if fine then 0.045 else 0.085
	card:Fill(own(Toon.grow(path, size * rim)), k.ink)
	card:Fill(own(Toon.grow(path, size * rim * 0.55)), k.wood)
	card:Fill(own(path), k.amber)
	card:Fill(own(shrink(path, mu * size, mv * size, 0.86)), k.paper)
	card:Fill(own(shrink(path, mu * size, mv * size, 0.5)), k.pale)
	-- Ribs from the root to the edge.
	local n = #path / 2
	local ends = {}
	for i = 1, n do
		local u, v = path[i * 2 - 1], path[i * 2]
		if u > size * 0.42 then
			table.insert(ends, { u, v })
		end
	end
	local many = if fine then 7 else 4
	for i = 1, many do
		local e = ends[math.clamp(floor((i - 0.5) / many * #ends) + 1, 1, #ends)]
		local bend = 0.03 * size * (i - (many + 1) / 2) / many
		card:Line({
			{ way * e[1] * 0.06, e[2] * 0.06 },
			{ way * e[1] * 0.5, e[2] * 0.5 + bend },
			{ way * e[1] * 0.97, e[2] * 0.97 },
		}, if fine then { 0.012 * size, 0.008 * size, 0.006 * size } else { 0.035, 0.028, 0.02 }, k.rib, 4)
	end
end

function Moths.wings(kit: Any, coat: number): Any
	return Toon.thing(kit, "moths.wings" .. coat, function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		if coat == 2 then
			k.amber, k.paper, k.pale = k.mist, k.cream, 0xFFFFFF
		elseif coat == 3 then
			k.amber, k.paper, k.pale = k.ember, k.amber, k.paper
		end
		for _, way in { 1, -1 } do
			screen(card, k, wing(LOWER, 1.02, 2), 1, 0.45, -0.24, way, false)
			card:Fill(oval(way * 0.53, -0.29, 0.13, 0.13), k.ink)
			card:Fill(oval(way * 0.53, -0.29, 0.06, 0.06), k.pale)
			screen(card, k, wing(UPPER, 1.1, 2), 1, 0.6, 0.27, way, false)
			card:Fill(oval(way * 0.82, 0.38, 0.17, 0.17), k.ink)
			card:Fill(oval(way * 0.82, 0.38, 0.085, 0.085), k.pale)
		end
		return card.shape
	end, CARD)
end

function Moths.body(kit: Any): Any
	return Toon.thing(kit, "moths.body", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		for _, way in { 1, -1 } do
			card:Line(
				{ { way * 0.06, 0.32 }, { way * 0.17, 0.52 }, { way * 0.36, 0.6 } },
				{ 0.05, 0.035, 0.06 },
				k.ink,
				3
			)
		end
		card:Fill(oval(0, -0.13, 0.17, 0.42), k.ink)
		card:Fill(oval(0, -0.13, 0.11, 0.35), k.tan)
		for i = 0, 2 do
			card:Fill({
				-0.11,
				-0.2 - i * 0.12,
				0.11,
				-0.2 - i * 0.12,
				0.1,
				-0.25 - i * 0.12,
				-0.1,
				-0.25 - i * 0.12,
			}, k.wood)
		end
		card:Fill(oval(0, 0.26, 0.24, 0.22), k.ink)
		card:Fill(oval(0, 0.26, 0.185, 0.165), k.cream)
		for _, way in { 1, -1 } do
			card:Fill(oval(way * 0.085, 0.27, 0.045, 0.065), k.ink)
		end
		return card.shape
	end, CARD)
end

-- ─── The lantern ─────────────────────────────────────────────────────────────────────

function Moths.lantern(kit: Any, mood: string): Any
	return Toon.thing(kit, "moths.lantern" .. mood, function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local y = -1.42
		if mood == "out" or mood == "peek" then
			-- Its light is out.
			local mix = w.Colour.mix
			k.ember, k.amber = mix(k.night, k.wood, 0.4), mix(k.night, k.mist, 0.22)
			k.paper, k.pale = mix(k.night, k.mist, 0.38), mix(k.night, k.mist, 0.5)
			k.rib, k.tan = mix(k.night, k.ink, 0.5), mix(k.wood, k.night, 0.4)
		end
		local function round(rx: number, ry: number, at: number?): { number }
			return Brush.oval(0, at or y, rx, ry)
		end
		-- The handle, the wooden rings.
		card:Line(
			{ { -0.3, -0.36 }, { -0.24, -0.06 }, { 0, 0.02 }, { 0.24, -0.06 }, { 0.3, -0.36 } },
			{ 0.09, 0.09, 0.09 },
			k.ink,
			3
		)
		card:Fill(round(1.13, 1.06), k.ink)
		card:Fill(round(1.05, 0.98), k.ember)
		card:Fill(round(0.98, 0.9), k.amber)
		card:Fill(round(0.84, 0.77), k.paper)
		card:Fill(round(0.55, 0.5), k.pale)
		-- Hoops of bamboo: they bend with the paper.
		for i = -2, 2 do
			local v = i * 0.34
			local wide = 1.0 * math.sqrt(1 - (v / 1.05) ^ 2)
			card:Line(
				{ { -wide, y + v + 0.05 }, { 0, y + v - 0.06 - 0.02 * i }, { wide, y + v + 0.05 } },
				{ 0.028, 0.02, 0.028 },
				k.rib,
				4
			)
		end
		for _, own in { { -0.42, 0.62 }, { -2.42, 0.58 } } do
			card:Fill(
				Brush.smooth({
					{ -own[2], own[1] + 0.13 },
					{ own[2], own[1] + 0.13 },
					{ own[2], own[1] - 0.13 },
					{ -own[2], own[1] - 0.13 },
				}, true, 2),
				k.ink
			)
			card:Fill({
				-own[2] + 0.02,
				own[1] - 0.02,
				own[2] - 0.02,
				own[1] - 0.02,
				own[2] - 0.02,
				own[1] + 0.06,
				-own[2] + 0.02,
				own[1] + 0.06,
			}, k.tan)
		end
		if mood ~= "shade" and mood ~= "plain" then
			for _, way in { 1, -1 } do
				local shut = mood == "sleep"
					or mood == "out"
					or ((mood == "wink" or mood == "peek") and way > 0)
				if shut then
					card:Line(
						{ { way * 0.24, y - 0.02 }, { way * 0.38, y - 0.13 }, { way * 0.54, y - 0.02 } },
						{ 0.055, 0.075, 0.055 },
						k.ink,
						3
					)
				else
					card:Fill(oval(way * 0.39, y - 0.02, 0.1, 0.15), k.ink)
					card:Fill(oval(way * 0.39 - 0.03, y + 0.05, 0.035, 0.045), 0xFFFFFF)
				end
				card:Fill(oval(way * 0.62, y - 0.22, 0.11, 0.065), k.ember)
			end
			card:Line(
				{ { -0.08, y - 0.17 }, { 0, y - 0.22 }, { 0.08, y - 0.17 } },
				{ 0.035, 0.045, 0.035 },
				k.ink,
				3
			)
		elseif mood == "shade" then
			-- Somebody sits in it, with shut wings.
			local own = k.rib
			for _, way in { 1, -1 } do
				card:Fill(
					Brush.smooth({
						{ way * 0.1, -1.62 },
						{ way * 0.62, -1.42 },
						{ way * 0.6, -1.78 },
						{ way * 0.2, -1.95 },
					}, true, 3),
					own
				)
			end
			card:Fill(
				Brush.smooth({
					{ -0.62, -2.26 },
					{ 0.62, -2.26 },
					{ 0.6, -2.06 },
					{ 0.34, -1.96 },
					{ 0.27, -1.5 },
					{ -0.27, -1.5 },
					{ -0.34, -1.96 },
					{ -0.6, -2.06 },
				}, true, 3),
				own
			)
			card:Fill(oval(0, -1.27, 0.43, 0.39), own)
			for i = 0, 4 do
				local a = 0.35 + i * 0.61
				local u, v = 0.36 * cos(a), -1.22 + 0.34 * sin(a)
				card:Fill({
					u - 0.13 * sin(a),
					v + 0.13 * cos(a),
					u + 0.13 * sin(a),
					v - 0.13 * cos(a),
					u + 0.24 * cos(a),
					v + 0.2 * sin(a),
				}, own)
			end
			card:Line({ { 0.02, -0.92 }, { 0.12, -0.7 }, { 0.32, -0.72 } }, { 0.06, 0.05, 0.02 }, own, 3)
		end
		-- The tassel.
		card:Line({ { 0, -2.5 }, { 0, -2.72 } }, 0.05, k.ink)
		return card.shape
	end, CARD)
end

function Moths.petal(kit: Any): Any
	return Toon.thing(kit, "moths.petal", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local path = Brush.smooth({
			{ 0, 0 },
			{ 0.26, 0.45 },
			{ 0.46, 1.15 },
			{ 0.33, 1.85 },
			{ 0, 2.3 },
			{ -0.33, 1.85 },
			{ -0.46, 1.15 },
			{ -0.26, 0.45 },
		}, true, 3)
		card:Rim(path, 0.075, k.ink)
		card:Fill(path, k.amber)
		card:Fill(shrink(path, 0, 1.25, 0.84), k.paper)
		card:Fill(shrink(path, 0, 1.35, 0.5), k.pale)
		for i = 0, 3 do
			local v = 0.5 + i * 0.42
			local wide = 0.42 * math.sqrt(math.max(1 - ((v - 1.15) / 1.12) ^ 2, 0.05))
			card:Line(
				{ { -wide, v + 0.06 }, { 0, v - 0.03 }, { wide, v + 0.06 } },
				{ 0.03, 0.022, 0.03 },
				k.rib,
				3
			)
		end
		return card.shape
	end, CARD)
end

function Moths.sword(kit: Any): Any
	return Toon.thing(kit, "moths.sword", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local path = Brush.smooth({
			{ -0.13, -0.55 },
			{ 0.13, -0.55 },
			{ 0.12, 0.6 },
			{ 0.2, 1.8 },
			{ 0.36, 2.9 },
			{ 0.42, 3.12 },
			{ 0.2, 2.95 },
			{ 0.0, 1.9 },
			{ -0.12, 0.6 },
		}, true, 3)
		card:Rim(path, 0.07, k.ink)
		card:Fill(path, k.tan)
		card:Line({ { -0.06, 0.6 }, { 0.05, 1.8 }, { 0.26, 2.85 } }, { 0.07, 0.09, 0.03 }, k.pale)
		for i = 0, 3 do
			card:Fill({
				-0.17,
				-0.42 + i * 0.25,
				0.17,
				-0.34 + i * 0.25,
				0.17,
				-0.2 + i * 0.25,
				-0.17,
				-0.28 + i * 0.25,
			}, if i % 2 == 0 then k.cream else k.wood)
		end
		return card.shape
	end, CARD)
end

-- ─── The great ones ──────────────────────────────────────────────────────────────────

function Moths.great(kit: Any, lower: boolean?, left: boolean?): Any
	return Toon.thing(kit, "moths.great" .. tostring(lower == true) .. tostring(left == true), function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local way = if left then -1 else 1
		local path = wing(if lower then LOWER else UPPER, 10, 4)
		local mu, mv = if lower then 0.46 else 0.62, if lower then -0.26 else 0.28
		screen(card, k, path, 10, mu, mv, way, true)
		-- Bands across the ribs, as on a lantern: the same outline, smaller and smaller.
		for _, s in { 0.42, 0.62, 0.8 } do
			local list = {}
			for i = 1, #path, 2 do
				if path[i] > 10 * (if lower then 0.3 else 0.34) then
					table.insert(list, { way * path[i] * s, path[i + 1] * s })
				end
			end
			card:Line(list, { 0.06, 0.09, 0.06 }, k.rib, 1)
		end
		return card.shape
	end, CARD)
end

function Moths.eye(kit: Any, state: string): Any
	return Toon.thing(kit, "moths.eye" .. state, function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local function round(r: number, ry: number?): { number }
			return Brush.oval(0, 0, r, ry or r)
		end
		if state == "dark" then
			card:Fill(round(1), k.wood)
			card:Fill(round(0.52), k.amber)
			return card.shape
		end
		card:Fill(round(1), k.ink)
		if state == "shut" then
			card:Line({ { -0.62, 0.05 }, { 0, -0.24 }, { 0.62, 0.05 } }, { 0.09, 0.15, 0.09 }, k.paper, 4)
			return card.shape
		end
		local tall = if state == "half" then 0.34 else 0.74
		card:Fill(round(0.74, tall), k.amber)
		card:Fill(round(0.62, tall * 0.84), k.paper)
		card:Fill(round(0.34, math.min(0.42, tall * 0.92)), k.ink)
		card:Fill(oval(-0.16, tall * 0.34, 0.13, math.min(0.13, tall * 0.4)), 0xFFFFFF)
		return card.shape
	end, CARD)
end

-- ─── The painted night ───────────────────────────────────────────────────────────────

-- All drawings are cut along the line: what lies above it goes to the upper sheet, the rest to the lower one.
local function cut(path: { number }, upper: boolean): { number }?
	local slope = math.tan(Moths.SLANT)
	local own = {}
	local n = #path / 2
	local function side(u: number, v: number): number
		return (v - slope * u) * (if upper then 1 else -1)
	end
	for i = 1, n do
		local j = i % n + 1
		local au, av, bu, bv = path[i * 2 - 1], path[i * 2], path[j * 2 - 1], path[j * 2]
		local a, b = side(au, av), side(bu, bv)
		if a >= 0 then
			table.insert(own, au)
			table.insert(own, av)
		end
		if (a >= 0) ~= (b >= 0) then
			local s = a / (a - b)
			table.insert(own, au + (bu - au) * s)
			table.insert(own, av + (bv - av) * s)
		end
	end
	return if #own >= 6 then own else nil
end

function Moths.half(kit: Any, upper: boolean?): Any
	return Toon.thing(kit, "moths.half" .. tostring(upper == true), function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local mix = w.Colour.mix
		local up = upper == true
		local slope = math.tan(Moths.SLANT)
		-- What the paper is: white, one sees it at the cut.
		local lip = {}
		for i = 0, 60 do
			local u = -23 + i * 46 / 60
			table.insert(lip, { u, slope * u + (if up then -1 else 1) * (0.1 + 0.28 * hash(i, 5)) })
		end
		local torn = {}
		for _, p in lip do
			table.insert(torn, p[1])
			table.insert(torn, p[2])
		end
		for _, p in if up then { { 23, 12 }, { -23, 12 } } else { { 23, -8 }, { -23, -8 } } do
			table.insert(torn, p[1])
			table.insert(torn, p[2])
		end
		card:Fill(torn, 0xFFF9EA)
		local function draw(path: { number }, colour: any)
			local own = cut(path, up)
			if own then
				card:Fill(own, colour)
			end
		end
		-- The sky in bands, each with a soft wavy edge.
		local tones = { k.deep, mix(k.deep, k.night, 0.5), k.night, mix(k.night, k.dusk, 0.5), k.dusk }
		for i, tone in tones do
			local top = 15 - (i - 1) * 4.1
			local path = { -23, -15, 23, -15 }
			for n = 0, 24 do
				local u = 23 - n * 46 / 24
				table.insert(path, u)
				table.insert(
					path,
					if i == 1 then 15 else top + 0.5 * sin(u * 0.42 + i * 2) + 0.25 * sin(u * 0.9 + i)
				)
			end
			draw(path, tone)
		end
		for i = 1, 34 do
			local u, v = (hash(i, 1) - 0.5) * 44, 1 + 13 * hash(i, 2)
			draw(Brush.star(u, v, 0.12 + 0.2 * hash(i, 3), 0.32, 4), 0xF4F0FF)
		end
		-- Curled clouds.
		for _, at in
			{ { -13, 6.2, 1.5 }, { 11.5, 8.3, 1.25 }, { 2.5, 11, 0.9 }, { 17, 3.4, 1.1 }, { -4.5, 3.6, 0.8 } }
		do
			local s = at[3]
			for n, lobe in { { -2.2, 0, 1.0 }, { -0.8, 0.5, 1.35 }, { 0.9, 0.3, 1.2 }, { 2.3, -0.1, 0.85 } } do
				draw(
					Brush.oval(
						at[1] + lobe[1] * s,
						at[2] + lobe[2] * s,
						lobe[3] * s,
						lobe[3] * 0.82 * s,
						0,
						3
					),
					if n % 2 == 0 then k.mist else mix(k.mist, k.dusk, 0.3)
				)
			end
			draw({
				at[1] - 3.4 * s,
				at[2] - 0.75 * s,
				at[1] + 3.4 * s,
				at[2] - 0.75 * s,
				at[1] + 2.6 * s,
				at[2] - 0.2 * s,
				at[1] - 2.8 * s,
				at[2] - 0.2 * s,
			}, mix(k.mist, 0xFFFFFF, 0.25))
		end
		-- Hills, one behind the other, and the meadow.
		for i, own in
			{
				{ -3.2, 2.0, k.mist, 0.17 },
				{ -5.0, 1.5, k.dusk, 0.24 },
				{ -7.0, 1.0, k.night, 0.31 },
				{ -8.8, 0.7, k.deep, 0.5 },
			}
		do
			local path = { -23, -15, 23, -15 }
			for n = 0, 40 do
				local u = 23 - n * 46 / 40
				table.insert(path, u)
				table.insert(
					path,
					own[1] + own[2] * sin(u * own[4] + i * 1.9) + 0.4 * own[2] * sin(u * own[4] * 2.3 + i)
				)
			end
			draw(path, own[3])
		end
		return card.shape
	end, CARD)
end

-- A round piece of that night on a hoop of wood, one unit to its edge: she stands before it.
function Moths.disc(kit: Any): Any
	return Toon.thing(kit, "moths.disc", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		card:Fill(Brush.oval(0, 0, 1.06, 1.06), k.ink)
		card:Fill(Brush.oval(0, 0, 1.0, 1.0), k.tan)
		card:Fill(Brush.oval(0, 0, 0.9, 0.9), k.ink)
		card:Fill(Brush.oval(0, 0, 0.87, 0.87), k.night)
		card:Fill(Brush.oval(0, 0, 0.66, 0.66), w.Colour.mix(k.night, k.deep, 0.5))
		for i = 1, 16 do
			local a, r = i * 2.4, 0.5 + 0.33 * hash(i, 4)
			card:Fill(Brush.star(r * cos(a), r * sin(a), 0.03 + 0.05 * hash(i, 9), 0.32, 4), 0xFFF6D8)
		end
		return card.shape
	end, CARD)
end

function Moths.line(kit: Any): Any
	return Toon.thing(kit, "moths.line", function(w)
		local card = Toon.card(w)
		card:Fill({ -1, 0, 0, -0.011, 1, 0, 0, 0.011 }, 0xFFFFFF)
		return card.shape
	end, CARD)
end

function Moths.grass(kit: Any, coat: string): Any
	return Toon.thing(kit, "moths.grass" .. coat, function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local mix = w.Colour.mix
		local blade = if coat == "gold" then mix(k.amber, k.wood, 0.45) else mix(k.deep, k.night, 0.35)
		local ear = if coat == "gold" then k.pale else k.mist
		card.step = 0.004
		for i = 0, 38 do
			local u = -5 + i * 10 / 38 + 0.2 * hash(i, 1)
			local tall = 0.7 + 1.1 * hash(i, 2)
			local lean = 0.25 + 0.5 * hash(i, 3)
			card:Line(
				{ { u, -0.1 }, { u + lean * 0.35, tall * 0.6 }, { u + lean, tall } },
				{ 0.13, 0.09, 0.015 },
				if i % 3 == 0 then mix(blade, ear, 0.18) else blade,
				3
			)
		end
		for i = 0, 10 do
			local u = -4.8 + i * 0.92 + 0.3 * hash(i, 6)
			local tall = 1.5 + 0.8 * hash(i, 7)
			local lean = 0.5 + 0.35 * hash(i, 8)
			card:Line(
				{ { u, 0 }, { u + lean * 0.3, tall * 0.65 }, { u + lean, tall } },
				{ 0.06, 0.05, 0.03 },
				blade,
				3
			)
			card:Line({
				{ u + lean * 0.62, tall * 0.88 },
				{ u + lean * 1.05, tall * 1.02 },
				{ u + lean * 1.75, tall * 0.95 },
			}, { 0.05, 0.2, 0.03 }, ear, 4)
		end
		return card.shape
	end, CARD)
end

function Moths.lid(kit: Any): Any
	return Toon.thing(kit, "moths.lid", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local path, edge = { 3.4, 3.4, -3.4, 3.4 }, {}
		for i = 0, 20 do
			local u = -3.4 + i * 0.34
			local v = -0.34 * (u / 2) ^ 2
			table.insert(path, u)
			table.insert(path, v)
			table.insert(edge, { u, v + 0.02 })
		end
		card:Fill(path, k.deep)
		card:Line(edge, { 0.05, 0.1, 0.05 }, k.amber, 1)
		card:Line(
			(function()
				local list = {}
				for i, p in edge do
					list[i] = { p[1], p[2] + 0.13 }
				end
				return list
			end)(),
			{ 0.01, 0.03, 0.01 },
			k.rib,
			1
		)
		return card.shape
	end, CARD)
end

function Moths.cloud(kit: Any): Any
	return Toon.thing(kit, "moths.cloud", function(w, c)
		local card, k = Toon.card(w), Moths.colours(w, c)
		local lobes = { { -1.9, 0, 0.85 }, { -0.7, 0.45, 1.15 }, { 0.8, 0.3, 1.05 }, { 2.0, -0.05, 0.75 } }
		for _, p in lobes do
			card:Fill(Brush.oval(p[1], p[2], p[3] + 0.09, p[3] * 0.85 + 0.09), k.ink)
		end
		card:Fill({ -2.9, -0.7, 2.9, -0.7, 2.6, -0.1, -2.6, -0.1 }, k.ink)
		for _, p in lobes do
			card:Fill(Brush.oval(p[1], p[2], p[3], p[3] * 0.85), k.pale)
		end
		card:Fill({ -2.75, -0.62, 2.75, -0.62, 2.5, -0.1, -2.5, -0.1 }, k.paper)
		for _, p in { lobes[2], lobes[3] } do
			local list = {}
			for i = 0, 8 do
				local a = 0.4 + i * 0.62
				local r = p[3] * 0.62 * (1 - i / 10)
				list[i + 1] = { p[1] + r * cos(a), p[2] + r * 0.85 * sin(a) }
			end
			card:Line(list, { 0.07, 0.09, 0.03 }, k.amber, 2)
		end
		return card.shape
	end, CARD)
end

return Moths
