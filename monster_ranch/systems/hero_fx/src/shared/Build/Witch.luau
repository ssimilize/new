--!native
--[[
	Witch: a book that reads itself aloud, a moon that can be caught, and a crooked roof (set moonwitch).

		Witch.book(kit, page 0..3) -> thing   seen from before and a little above, its lower edge at the origin, 1.25 to each side,
		                                      1.15 high. 0 = shut, standing; 1..3 = open, each with other scribbles
		Witch.page(kit) -> thing              one page of it, hinge at the origin, 1.1 long: turn it with the scale of X (1 .. -1)
		Witch.scribble(kit, kind 1..4) -> thing       a letter of no alphabet, half a unit to each side
		Witch.actor(kit, kind) -> thing       what is told: "ship" "whale" "mushroom" "comet"; one unit to each side, looks right
		Witch.frog(kit, mood) -> thing        with a hat that is too large; sits on the origin, 1 to each side, 3 high:
		                                      "calm" "croak" "blink" "side"
		Witch.moon(kit) -> thing              a crescent, one unit to its edge, open to the right
		Witch.face(kit, mood) -> thing        its face: "sleep" "oh" "sulk" "look" "happy" "bliss"
		Witch.putMoon(moon, face, i, cframe, size, turn)       both together; turn (radians) = open to the right 0, up pi / 2;
		                                      the face stays upright
		Witch.star(kit, kind 1..3) -> thing   a soft star, one unit to its points: 1 awake, 2 asleep, 3 plain
		Witch.string(kit) -> thing            thin, one long, from the origin to -Y (Toon.along)
		Witch.rod(kit) -> thing               a fishing rod with a bell, handle at the origin, it goes 4 up
		Witch.roof(kit) -> thing              the top of a crooked house: she stands on the origin; 7 to each side, 8 down
		Witch.sign(kit, kind 1..5) -> thing   a picture of stars: cat, whale, ship, rabbit, frog; one unit to each side
		Witch.gap(kit) -> thing               where the moon was: a dashed line and a nail
		Witch.hat(kit) -> thing               the inside of a hat over the whole picture: its rim at the origin, all above it is dark
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, floor, pi = math.sin, math.cos, math.floor, math.pi
local V = Vector3.new
local Brush = Toon.Brush
local oval = Toon.oval
local CARD = { line = 0, tones = false }

local Witch = {}

function Witch.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.main, 0x140A28, 0.72),
		main = c.main,
		deep = mix(c.main, 0x140A34, 0.45),
		violet = c.accent,
		lilac = mix(c.accent, 0xFFFFFF, 0.4),
		silver = c.metal,
		grey = mix(c.metal, c.main, 0.38),
		cream = c.second,
		sand = mix(c.second, c.accent, 0.22),
		moon = c.glow,
		honey = mix(c.glow, 0xF2A32C, 0.45),
		pale = mix(c.glow, 0xFFFFFF, 0.6),
		star = mix(c.glow, 0xFFC21C, 0.75),
		rust = mix(c.glow, 0xD9701E, 0.8),
		pink = 0xFF8FC0,
		green = 0x8EDB7C,
		moss = 0x4FA565,
	}
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end

local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 3)
end

local function shift(path: { number }, u: number, v: number): { number }
	local own = table.create(#path)
	for i = 1, #path, 2 do
		own[i], own[i + 1] = path[i] + u, path[i + 1] + v
	end
	return own
end

-- ─── The book ────────────────────────────────────────────────────────────────────────

local function scribbles(card: Any, k: Any, page: number)
	-- Lines that look like writing and a small picture.
	for side = -1, 1, 2 do
		for i = 0, 3 do
			if not (side == 1 and page == 1 and i < 2) and not (side == -1 and page == 2 and i > 1) then
				local v = 0.86 - i * 0.17
				local from, to = side * 0.2, side * (0.95 - 0.12 * ((i + page) % 3))
				card:Line(
					{ { from, v - 0.02 }, { (from + to) / 2, v + 0.03 }, { to, v } },
					{ 0.035, 0.05, 0.035 },
					k.violet,
					3
				)
			end
		end
	end
	if page == 1 then
		card:Fill(Brush.star(0.6, 0.76, 0.2, 0.5, 5), k.star)
	elseif page == 2 then
		card:Fill(oval(-0.58, 0.42, 0.2, 0.14), k.moss)
		card:Fill(oval(-0.68, 0.55, 0.07, 0.07), k.moss)
		card:Fill(oval(-0.48, 0.55, 0.07, 0.07), k.moss)
	else
		card:Fill(oval(0.7, 0.34, 0.13, 0.13), k.pink)
	end
end

function Witch.book(kit: Any, page: number): Any
	return Toon.thing(kit, "witch.book" .. page, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		if page == 0 then
			local cover = soft({ { -0.62, 0.02 }, { 0.62, 0.02 }, { 0.64, 1.5 }, { -0.64, 1.5 } }, 1)
			card:Rim(cover, 0.09, k.ink)
			card:Fill(cover, k.silver)
			card:Fill(box(-0.62, 0.04, -0.44, 1.48), k.grey)
			card:Ring({ -0.32, 0.18, 0.5, 0.18, 0.5, 1.34, -0.32, 1.34 }, 0.05, k.grey)
			card:Fill(oval(0.09, 0.78, 0.34, 0.34), k.moon)
			card:Fill(oval(0.22, 0.84, 0.28, 0.28), k.silver)
			card:Fill(box(0.5, 0.62, 0.72, 0.9), k.ink)
			card:Fill(box(0.53, 0.66, 0.69, 0.86), k.honey)
			return card.shape
		end
		-- The cover, the pages in a soft fold.
		local cover = { -1.27, 0.06, 0, -0.08, 1.27, 0.06, 1.2, 1.1, 0, 0.98, -1.2, 1.1 }
		card:Rim(cover, 0.09, k.ink)
		card:Fill(cover, k.silver)
		for side = -1, 1, 2 do
			local thick =
				{ 0, 0.02, side * 0.6, 0.16, side * 1.18, 0.1, side * 1.18, 0.22, side * 0.6, 0.28, 0, 0.14 }
			if side < 0 then
				thick = {
					0,
					0.02,
					0,
					0.14,
					side * 0.6,
					0.28,
					side * 1.18,
					0.22,
					side * 1.18,
					0.1,
					side * 0.6,
					0.16,
				}
			end
			card:Fill(thick, k.sand)
			local sheet = {
				{ 0, 0.14 },
				{ side * 0.6, 0.28 },
				{ side * 1.18, 0.22 },
				{ side * 1.1, 1.12 },
				{ side * 0.55, 1.18 },
				{ 0, 1.04 },
			}
			if side < 0 then
				sheet = { sheet[1], sheet[6], sheet[5], sheet[4], sheet[3], sheet[2] }
			end
			local path = {}
			for _, p in sheet do
				table.insert(path, p[1])
				table.insert(path, p[2])
			end
			card:Fill(path, if side < 0 then k.cream else 0xFFFFFF)
		end
		card:Line({ { 0, 0.05 }, { 0, 1.03 } }, 0.05, k.grey)
		scribbles(card, k, page)
		return card.shape
	end, CARD)
end

function Witch.page(kit: Any): Any
	return Toon.thing(kit, "witch.page", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local path = { 0, 0.12, 0.6, 0.28, 1.15, 0.24, 1.08, 1.14, 0.55, 1.2, 0, 1.03 }
		card:Rim(path, 0.05, k.ink)
		card:Fill(path, k.cream)
		for i = 0, 3 do
			card:Line(
				{ { 0.2, 0.86 - i * 0.16 }, { 0.6, 0.92 - i * 0.16 }, { 0.95, 0.9 - i * 0.16 } },
				0.04,
				k.lilac,
				2
			)
		end
		return card.shape
	end, CARD)
end

function Witch.scribble(kit: Any, kind: number): Any
	return Toon.thing(kit, "witch.scribble" .. kind, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local rows = ({
			-- a snail's house
			{
				{
					{ 0.3, -0.34 },
					{ -0.3, -0.26 },
					{ -0.36, 0.2 },
					{ 0.04, 0.36 },
					{ 0.28, 0.08 },
					{ 0.06, -0.08 },
					{ -0.06, 0.08 },
				},
			},
			-- a moon over a hill
			{
				{ { -0.36, 0.1 }, { -0.12, 0.36 }, { 0.2, 0.32 } },
				{ { -0.36, -0.3 }, { 0.0, -0.04 }, { 0.36, -0.3 } },
			},
			-- a wave with a mast
			{
				{ { -0.4, -0.12 }, { -0.16, -0.32 }, { 0.12, -0.12 }, { 0.38, -0.3 } },
				{ { 0.02, -0.14 }, { 0.02, 0.36 }, { 0.3, 0.16 } },
			},
			{ { { 0.0, 0.4 }, { 0.0, -0.36 } }, { { -0.34, 0.14 }, { 0.0, -0.02 }, { 0.34, 0.16 } } },
		})[kind]
		for _, line in rows do
			card:Line(line, { 0.24, 0.27, 0.24 }, k.ink, 4)
		end
		for _, line in rows do
			card:Line(line, { 0.1, 0.13, 0.1 }, if kind % 2 == 0 then k.star else k.lilac, 4)
		end
		return card.shape
	end, CARD)
end

-- ─── Who is in it ────────────────────────────────────────────────────────────────────

local function eyes(card: Any, k: Any, u: number, v: number, wide: number, size: number, look: string)
	for side = -1, 1, 2 do
		local x = u + side * wide
		if look == "shut" then
			card:Line(
				{ { x - size, v }, { x, v - size * 0.8 }, { x + size, v } },
				{ size * 0.45, size * 0.6, size * 0.45 },
				k.ink,
				3
			)
		elseif look == "glad" then
			card:Line(
				{ { x - size, v - size * 0.4 }, { x, v + size * 0.5 }, { x + size, v - size * 0.4 } },
				{ size * 0.45, size * 0.6, size * 0.45 },
				k.ink,
				3
			)
		else
			card:Fill(oval(x, v, size * 0.72, size), k.ink)
			card:Fill(oval(x - size * 0.2, v + size * 0.36, size * 0.27, size * 0.32), 0xFFFFFF)
		end
	end
end

function Witch.actor(kit: Any, kind: string): Any
	return Toon.thing(kit, "witch.actor" .. kind, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		if kind == "ship" then
			local hull =
				soft({ { -0.75, -0.2 }, { 0.9, -0.12 }, { 0.6, -0.6 }, { 0.2, -0.72 }, { -0.4, -0.7 } }, 3)
			card:Fill(box(-0.06, -0.3, 0.06, 0.95), k.ink)
			local sail = soft({ { 0.02, 0.9 }, { 0.62, 0.4 }, { 0.72, -0.02 }, { 0.02, -0.04 } }, 2)
			local other = soft({ { -0.08, 0.72 }, { -0.12, -0.04 }, { -0.58, -0.04 }, { -0.44, 0.34 } }, 2)
			for _, own in { sail, other } do
				card:Rim(own, 0.08, k.ink)
				card:Fill(own, k.cream)
			end
			card:Fill(oval(0.3, 0.26, 0.15, 0.15), k.moon)
			card:Fill(oval(0.36, 0.29, 0.12, 0.12), k.cream)
			card:Rim(hull, 0.08, k.ink)
			card:Fill(hull, k.violet)
			card:Line({ { -0.66, -0.3 }, { 0.0, -0.33 }, { 0.78, -0.24 } }, 0.07, k.lilac, 2)
			card:Fill({ 0.0, 0.92, 0.0, 1.14, -0.34, 1.02 }, k.pink)
		elseif kind == "whale" then
			local body = soft({
				{ 0.95, 0.05 },
				{ 0.7, 0.42 },
				{ 0.15, 0.5 },
				{ -0.4, 0.28 },
				{ -0.72, 0.3 },
				{ -1.0, 0.62 },
				{ -1.12, 0.3 },
				{ -0.86, 0.02 },
				{ -0.45, -0.3 },
				{ 0.2, -0.46 },
				{ 0.8, -0.3 },
			}, 3)
			card:Rim(body, 0.08, k.ink)
			card:Fill(body, k.main)
			card:Fill(
				soft({ { 0.9, -0.08 }, { 0.3, -0.16 }, { -0.3, -0.22 }, { 0.2, -0.42 }, { 0.76, -0.28 } }, 3),
				k.lilac
			)
			eyes(card, k, 0.62, 0.12, 0.0, 0.11, "open")
			card:Line({ { 0.3, 0.56 }, { 0.26, 0.86 }, { 0.02, 0.92 } }, { 0.06, 0.09, 0.05 }, 0xFFFFFF, 3)
			card:Line({ { 0.34, 0.56 }, { 0.42, 0.88 }, { 0.66, 0.9 } }, { 0.06, 0.09, 0.05 }, 0xFFFFFF, 3)
			for i = 0, 3 do
				card:Fill(Brush.star(-0.5 + i * 0.26, 0.1 + 0.12 * (i % 2), 0.06, 0.4, 4), k.moon)
			end
		elseif kind == "mushroom" then
			local stem = soft({ { -0.3, -0.72 }, { 0.3, -0.72 }, { 0.26, 0.0 }, { -0.26, 0.0 } }, 3)
			local cap = soft(
				{ { -0.86, -0.06 }, { -0.7, 0.5 }, { 0, 0.82 }, { 0.7, 0.5 }, { 0.86, -0.06 }, { 0, -0.16 } },
				3
			)
			card:Fill(oval(-0.24, -0.78, 0.2, 0.12), k.ink)
			card:Fill(oval(0.24, -0.78, 0.2, 0.12), k.ink)
			card:Rim(stem, 0.08, k.ink)
			card:Fill(stem, k.cream)
			card:Rim(cap, 0.08, k.ink)
			card:Fill(cap, k.pink)
			for _, p in { { -0.42, 0.32, 0.15 }, { 0.12, 0.52, 0.19 }, { 0.52, 0.18, 0.12 } } do
				card:Fill(oval(p[1], p[2], p[3], p[3] * 0.85), 0xFFFFFF)
			end
			eyes(card, k, 0.03, -0.34, 0.12, 0.08, "open")
		else
			for i, tone in { k.violet, k.pink, k.moon } do
				local v = 0.24 - (i - 1) * 0.24
				card:Line(
					{ { -1.0, v * 1.5 }, { -0.4, v * 1.1 }, { 0.3, v * 0.7 } },
					{ 0.05, 0.24, 0.3 },
					tone,
					3
				)
			end
			card:Fill(Brush.star(0.45, 0, 0.62, 0.52, 5, 0.3), k.ink)
			card:Fill(Brush.star(0.45, 0, 0.5, 0.54, 5, 0.3), k.star)
			eyes(card, k, 0.47, 0.03, 0.12, 0.07, "glad")
		end
		return card.shape
	end, CARD)
end

function Witch.frog(kit: Any, mood: string): Any
	return Toon.thing(kit, "witch.frog" .. mood, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local croak = mood == "croak"
		-- Legs, body, belly.
		for side = -1, 1, 2 do
			local leg = soft(
				if side > 0
					then { { 0.45, 0.02 }, { 1.05, 0.02 }, { 1.08, 0.5 }, { 0.8, 0.74 }, { 0.45, 0.5 } }
					else {
						{ -0.45, 0.02 },
						{ -0.45, 0.5 },
						{ -0.8, 0.74 },
						{ -1.08, 0.5 },
						{ -1.05, 0.02 },
					},
				3
			)
			card:Rim(leg, 0.08, k.ink)
			card:Fill(leg, k.moss)
		end
		local body = soft({
			{ -0.72, 0.03 },
			{ 0.72, 0.03 },
			{ 0.8, 0.6 },
			{ 0.72, 1.2 },
			{ 0, 1.42 },
			{ -0.72, 1.2 },
			{ -0.8, 0.6 },
		}, 3)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, k.green)
		card:Fill(oval(0, 0.4, 0.5, if croak then 0.42 else 0.36), k.cream)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.3, 0.08, 0.2, 0.1), k.ink)
			card:Fill(oval(side * 0.3, 0.1, 0.14, 0.06), k.green)
			-- Eyes on top, under the brim.
			card:Fill(oval(side * 0.42, 1.32, 0.35, 0.34), k.ink)
			card:Fill(oval(side * 0.42, 1.32, 0.27, 0.26), k.green)
			if mood == "blink" then
				card:Line(
					{ { side * 0.42 - 0.17, 1.33 }, { side * 0.42, 1.24 }, { side * 0.42 + 0.17, 1.33 } },
					{ 0.05, 0.08, 0.05 },
					k.ink,
					3
				)
			else
				local x = side * 0.42 + (if mood == "side" then 0.07 else 0)
				card:Fill(oval(side * 0.42, 1.32, 0.2, 0.19), 0xFFFFFF)
				card:Fill(oval(x, 1.31, 0.11, 0.13), k.ink)
				card:Fill(oval(x - 0.04, 1.36, 0.035, 0.04), 0xFFFFFF)
			end
			card:Fill(oval(side * 0.62, 0.92, 0.12, 0.075), k.pink)
		end
		if croak then
			card:Fill(oval(0, 0.88, 0.3, 0.2), k.ink)
			card:Fill(oval(0, 0.82, 0.2, 0.1), k.pink)
		else
			card:Line({ { -0.34, 0.96 }, { 0, 0.84 }, { 0.34, 0.96 } }, { 0.05, 0.07, 0.05 }, k.ink, 4)
		end
		-- The hat.
		local cone = soft({
			{ -0.72, 1.62 },
			{ 0.68, 1.66 },
			{ 0.42, 2.3 },
			{ 0.3, 2.72 },
			{ 0.62, 2.98 },
			{ 0.98, 2.72 },
			{ 0.92, 3.08 },
			{ 0.5, 3.26 },
			{ 0.0, 2.98 },
			{ -0.3, 2.4 },
		}, 3)
		local brim = soft({
			{ -1.35, 1.42 },
			{ -0.7, 1.72 },
			{ 0, 1.8 },
			{ 0.7, 1.74 },
			{ 1.4, 1.5 },
			{ 0.75, 1.5 },
			{ 0, 1.56 },
			{ -0.75, 1.48 },
		}, 3)
		card:Rim(cone, 0.09, k.ink)
		card:Fill(cone, k.main)
		card:Line({ { -0.1, 2.5 }, { 0.1, 2.85 }, { 0.45, 3.06 } }, { 0.05, 0.12, 0.04 }, k.violet, 3)
		card:Fill({ -0.68, 1.7, 0.66, 1.74, 0.56, 1.98, -0.56, 1.95 }, k.violet)
		card:Rim(brim, 0.09, k.ink)
		card:Fill(brim, k.main)
		card:Line(
			{ { -1.2, 1.5 }, { -0.6, 1.69 }, { 0, 1.75 }, { 0.6, 1.7 }, { 1.2, 1.56 } },
			{ 0.03, 0.06, 0.06, 0.06, 0.03 },
			k.violet,
			3
		)
		card:Fill(oval(0.02, 1.88, 0.22, 0.22), k.ink)
		card:Fill(oval(0.02, 1.88, 0.16, 0.16), k.silver)
		card:Fill(oval(0.09, 1.92, 0.13, 0.13), k.violet)
		return card.shape
	end, CARD)
end

-- ─── The moon ────────────────────────────────────────────────────────────────────────

local OFF, IN = 0.42, 0.78
local function crescent(grow: number, many: number): { number }
	local R, r = 1 + grow, IN - grow
	local open = math.acos((R * R + OFF * OFF - r * r) / (2 * R * OFF))
	local inner = pi - math.acos((r * r + OFF * OFF - R * R) / (2 * r * OFF))
	local path = {}
	for i = 0, many do
		local a = open + (2 * pi - 2 * open) * i / many
		table.insert(path, R * cos(a))
		table.insert(path, R * sin(a))
	end
	-- Back along the inner side, from the lower tip to the upper one.
	for i = 1, many - 1 do
		local a = (2 * pi - inner) - (2 * pi - 2 * inner) * i / many
		table.insert(path, OFF + r * cos(a))
		table.insert(path, r * sin(a))
	end
	return path
end

function Witch.moon(kit: Any): Any
	return Toon.thing(kit, "witch.moon", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		card:Fill(crescent(0.05, 40), k.ink)
		card:Fill(crescent(0, 40), k.honey)
		local light = crescent(-0.035, 36)
		card:Fill(shift(light, 0.025, 0.02), k.moon)
		card:Fill(shift(crescent(-0.13, 30), 0.05, 0.04), w.Colour.mix(k.moon, k.pale, 0.55))
		for _, p in
			{
				{ -0.62, 0.55, 0.07 },
				{ -0.42, 0.74, 0.045 },
				{ -0.44, -0.62, 0.06 },
				{ -0.16, -0.84, 0.04 },
				{ -0.84, -0.3, 0.045 },
			}
		do
			card:Fill(oval(p[1], p[2], p[3], p[3]), k.honey)
		end
		return card.shape
	end, CARD)
end

function Witch.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "witch.face" .. mood, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local wide, size = 0.15, 0.085
		if mood == "sleep" or mood == "bliss" then
			eyes(card, k, 0, 0.06, wide, size * 0.95, "shut")
		elseif mood == "happy" then
			eyes(card, k, 0, 0.06, wide, size, "glad")
		else
			eyes(card, k, 0, 0.06, wide, if mood == "oh" then size * 1.25 else size * 1.1, "open")
		end
		if mood == "sulk" then
			-- Heavy lids.
			for side = -1, 1, 2 do
				card:Fill(box(side * wide - 0.11, 0.08, side * wide + 0.11, 0.19), k.moon)
				card:Line({ { side * wide - 0.1, 0.075 }, { side * wide + 0.1, 0.075 } }, 0.028, k.ink, 1)
			end
			card:Line({ { -0.07, -0.15 }, { 0, -0.11 }, { 0.07, -0.15 } }, { 0.025, 0.035, 0.025 }, k.ink, 3)
		elseif mood == "oh" then
			card:Fill(oval(0, -0.15, 0.055, 0.075), k.ink)
		elseif mood == "happy" then
			card:Fill(
				soft({ { -0.12, -0.08 }, { 0, -0.1 }, { 0.12, -0.08 }, { 0.07, -0.2 }, { -0.07, -0.2 } }, 3),
				k.ink
			)
			card:Fill(oval(0, -0.175, 0.05, 0.025), k.pink)
		else
			card:Line({ { -0.07, -0.1 }, { 0, -0.14 }, { 0.07, -0.1 } }, { 0.025, 0.035, 0.025 }, k.ink, 3)
		end
		-- The nose, the cheeks.
		card:Fill(oval(0.0, -0.02, 0.045, 0.035), k.honey)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.255, -0.05, 0.06, 0.036), if mood == "sulk" then k.honey else k.pink)
		end
		return card.shape
	end, CARD)
end

function Witch.putMoon(
	moon: Any,
	face: Any,
	mood: number,
	own: CFrame,
	size: number,
	turn: number,
	wide: number?
)
	if size < 0.05 then
		moon:Hide()
		face:Hide()
		return
	end
	-- Right in the drawing is -X.
	local cf = own * CFrame.Angles(0, 0, -turn)
	local scale = V(size, size, size * 0.12 + 0.2)
	moon:Put(cf, scale)
	local a = turn + pi
	local far = 0.655 * size
	local big = size * (wide or 1)
	face:Show(mood, moon:On(own * CFrame.new(-cos(a) * far, sin(a) * far, 0), scale), V(big, big, 0.3))
end

function Witch.star(kit: Any, kind: number): Any
	return Toon.thing(kit, "witch.star" .. kind, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local function path(r: number): { number }
			local points = {}
			for i = 0, 9 do
				local a = pi / 2 + i * pi / 5
				local own = if i % 2 == 0 then r else r * 0.56
				points[i + 1] = { own * cos(a), own * sin(a) }
			end
			return soft(points, 3)
		end
		card:Fill(path(1.13), k.ink)
		card:Fill(path(0.98), k.rust)
		card:Fill(shift(path(0.9), -0.02, 0.05), k.star)
		card:Fill(shift(path(0.5), -0.05, 0.12), k.moon)
		if kind < 3 then
			eyes(card, k, 0, 0.02, 0.2, 0.12, if kind == 1 then "open" else "shut")
			card:Line({ { -0.09, -0.2 }, { 0, -0.26 }, { 0.09, -0.2 } }, { 0.035, 0.05, 0.035 }, k.ink, 3)
		end
		return card.shape
	end, CARD)
end

function Witch.string(kit: Any): Any
	return Toon.thing(kit, "witch.string", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		card:Fill({ -0.045, 0, 0.045, 0, 0.045, -1, -0.045, -1 }, k.pale)
		return card.shape
	end, CARD)
end

function Witch.rod(kit: Any): Any
	return Toon.thing(kit, "witch.rod", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		card:Line(
			{ { 0, -0.5 }, { 0.02, 1.4 }, { 0.1, 2.9 }, { 0.22, 4.0 } },
			{ 0.2, 0.17, 0.13, 0.09 },
			k.ink,
			4
		)
		card:Line(
			{ { 0, -0.45 }, { 0.02, 1.4 }, { 0.1, 2.9 }, { 0.22, 3.95 } },
			{ 0.1, 0.09, 0.06, 0.04 },
			k.honey,
			4
		)
		card:Fill(box(-0.12, -0.45, 0.12, 0.35), k.ink)
		card:Fill(box(-0.07, -0.4, 0.07, 0.3), k.violet)
		card:Fill(oval(0.2, 3.72, 0.17, 0.17), k.ink)
		card:Fill(oval(0.2, 3.72, 0.11, 0.11), k.star)
		return card.shape
	end, CARD)
end

-- ─── The roof ────────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 47.7 + n * 129.1) * 7741.9
	return x - floor(x)
end

function Witch.roof(kit: Any): Any
	return Toon.thing(kit, "witch.roof", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local mix = w.Colour.mix
		card.step = 0.006
		-- A chimney on the right.
		local chimney = { 3.5, -3.4, 5.1, -4.4, 5.35, 1.5, 3.75, 1.6 }
		card:Rim(chimney, 0.12, k.ink)
		card:Fill(chimney, k.grey)
		for i = 0, 5 do
			for n = 0, 1 do
				local u, v = 3.72 + n * 0.74 + 0.2 * (i % 2) + i * 0.03, 1.0 - i * 0.62
				card:Fill(box(u, v, u + 0.58, v + 0.4), mix(k.grey, k.silver, 0.25 + 0.4 * hash(i, n)))
			end
		end
		local cap = { 3.5, 1.5, 5.6, 1.4, 5.6, 1.85, 3.5, 1.95 }
		card:Rim(cap, 0.12, k.ink)
		card:Fill(cap, k.silver)
		-- The roof: a soft hill of tiles, its ridge is where she stands.
		local top = {
			{ -7.4, -5.4 },
			{ -5.6, -3.2 },
			{ -3.6, -1.15 },
			{ -1.6, -0.12 },
			{ 0, 0.02 },
			{ 1.6, -0.1 },
			{ 3.4, -0.95 },
			{ 5.4, -2.7 },
			{ 7.4, -5.2 },
		}
		local path = { 7.4, -9, -7.4, -9 }
		local ridge = Brush.smooth(top, false, 4)
		for i = 1, #ridge do
			table.insert(path, ridge[i])
		end
		card:Rim(path, 0.14, k.ink)
		card:Fill(path, k.deep)
		local function height(u: number): number
			for i = 1, #ridge - 3, 2 do
				if u >= ridge[i] and u <= ridge[i + 2] then
					local s = (u - ridge[i]) / math.max(ridge[i + 2] - ridge[i], 1e-3)
					return ridge[i + 1] + (ridge[i + 3] - ridge[i + 1]) * s
				end
			end
			return -9
		end
		-- A row lies at one height: hundreds of them, one on the other, would stand far out of the roof.
		card.step = 0
		for row = 11, 0, -1 do
			for pass = 1, 2 do
				for i = -12, 12 do
					local u = i * 0.62 + (if row % 2 == 0 then 0.31 else 0)
					local v = height(u) - 0.1 - row * 0.52
					if math.abs(u) < 6.9 and v > -8.4 then
						local s, low, tip = 0.3, 0.36, 0.53
						local tone = k.ink
						if pass == 2 then
							s, low, tip = 0.26, 0.33, 0.47
							tone = mix(
								k.main,
								if hash(i, row) > 0.5 then k.violet else k.deep,
								0.35 * hash(i + 30, row)
							)
						end
						card:Fill({
							u - s,
							v,
							u - s,
							v - low,
							u - s * 0.55,
							v - tip,
							u + s * 0.55,
							v - tip,
							u + s,
							v - low,
							u + s,
							v,
						}, tone)
					end
				end
				card:Up(0.008)
			end
		end
		card.step = 0.006
		-- A round window, somebody is still up.
		card:Fill(oval(-2.9, -3.5, 1.02, 1.02), k.ink)
		card:Fill(oval(-2.9, -3.5, 0.9, 0.9), k.lilac)
		card:Fill(oval(-2.9, -3.5, 0.74, 0.74), k.star)
		card:Fill(oval(-3.0, -3.4, 0.46, 0.46), k.pale)
		card:Fill(box(-2.96, -4.3, -2.84, -2.7), k.ink)
		card:Fill(box(-3.7, -3.56, -2.1, -3.44), k.ink)
		return card.shape
	end, CARD)
end

-- ─── The sky ─────────────────────────────────────────────────────────────────────────

-- Points, and which of them are joined.
local SIGNS = {
	{ -- cat, sitting
		{
			{ -0.5, 0.95 },
			{ -0.3, 0.55 },
			{ 0.12, 0.55 },
			{ 0.32, 0.95 },
			{ 0.4, 0.3 },
			{ 0.05, 0.0 },
			{ 0.45, -0.5 },
			{ 0.42, -0.95 },
			{ -0.5, -0.95 },
			{ -0.42, -0.3 },
			{ -0.56, 0.3 },
			{ 0.95, -0.7 },
			{ 0.9, -0.05 },
		},
		{ { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 1 }, { 8, 12, 13 } },
		{ { -0.26, 0.3 }, { 0.08, 0.3 } },
	},
	{ -- whale
		{
			{ 0.95, 0.0 },
			{ 0.6, 0.42 },
			{ 0.0, 0.42 },
			{ -0.5, 0.12 },
			{ -0.85, 0.5 },
			{ -1.0, 0.1 },
			{ -0.4, -0.35 },
			{ 0.3, -0.45 },
			{ 0.3, 0.8 },
			{ 0.05, 1.0 },
			{ 0.6, 1.0 },
		},
		{ { 1, 2, 3, 4, 5, 6, 7, 8, 1 }, { 3, 9, 10 }, { 9, 11 } },
		{ { 0.55, 0.1 } },
	},
	{ -- ship
		{
			{ -0.9, -0.3 },
			{ 0.95, -0.3 },
			{ 0.6, -0.8 },
			{ -0.55, -0.8 },
			{ 0.0, -0.3 },
			{ 0.0, 1.0 },
			{ 0.75, 0.05 },
			{ -0.6, 0.0 },
		},
		{ { 1, 2, 3, 4, 1 }, { 5, 6, 7, 5 }, { 6, 8 } },
		{},
	},
	{ -- rabbit
		{
			{ -0.35, 1.0 },
			{ -0.2, 0.35 },
			{ 0.05, 0.4 },
			{ 0.2, 1.0 },
			{ 0.3, 0.3 },
			{ 0.2, -0.1 },
			{ 0.55, -0.55 },
			{ 0.35, -0.95 },
			{ -0.5, -0.95 },
			{ -0.6, -0.45 },
			{ -0.35, -0.05 },
			{ -0.42, 0.25 },
			{ 0.85, -0.6 },
		},
		{ { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 1 }, { 7, 13, 8 } },
		{ { -0.18, 0.12 }, { 0.1, 0.12 } },
	},
	{ -- frog
		{
			{ -0.65, 0.65 },
			{ -0.3, 0.45 },
			{ 0.3, 0.45 },
			{ 0.65, 0.65 },
			{ 0.85, 0.15 },
			{ 0.6, -0.35 },
			{ 1.0, -0.75 },
			{ 0.4, -0.75 },
			{ -0.4, -0.75 },
			{ -1.0, -0.75 },
			{ -0.6, -0.35 },
			{ -0.85, 0.15 },
		},
		{ { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 1 } },
		{ { -0.5, 0.3 }, { 0.5, 0.3 } },
	},
}

function Witch.sign(kit: Any, kind: number): Any
	return Toon.thing(kit, "witch.sign" .. kind, function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local sign = SIGNS[kind]
		card.step = 0.004
		-- What it is, as a breath of light: with the lines alone nobody sees a whale.
		for _, chain in sign[2] do
			if #chain > 4 and chain[1] == chain[#chain] then
				local body = {}
				for i = 1, #chain - 1 do
					local p = sign[1][chain[i]]
					table.insert(body, p[1])
					table.insert(body, p[2])
				end
				card:Fill(body, w.Colour.mix(0x7A3FD0, 0xFFC8F0, 0.32))
			end
		end
		for _, chain in sign[2] do
			for i = 1, #chain - 1 do
				local a, b = sign[1][chain[i]], sign[1][chain[i + 1]]
				card:Line({ a, b }, 0.05, k.lilac, 1)
			end
		end
		for i, p in sign[1] do
			local r = 0.06 + 0.035 * (i % 3)
			card:Fill(Brush.star(p[1], p[2], r * 1.7, 0.3, 4), k.moon)
			card:Fill(oval(p[1], p[2], r * 0.62, r * 0.62), 0xFFFFFF)
		end
		for _, p in sign[3] do
			card:Line(
				{ { p[1] - 0.09, p[2] - 0.03 }, { p[1], p[2] + 0.06 }, { p[1] + 0.09, p[2] - 0.03 } },
				0.045,
				k.pale,
				3
			)
		end
		return card.shape
	end, CARD)
end

function Witch.gap(kit: Any): Any
	return Toon.thing(kit, "witch.gap", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local path = crescent(0, 48)
		local n = #path / 2
		for i = 1, n do
			if i % 4 < 2 then
				local j = i % n + 1
				card:Line(
					{ { path[i * 2 - 1], path[i * 2] }, { path[j * 2 - 1], path[j * 2] } },
					0.055,
					k.pale,
					1
				)
			end
		end
		card:Fill(oval(-0.55, 0.62, 0.1, 0.1), k.ink)
		card:Fill(oval(-0.55, 0.62, 0.07, 0.07), k.silver)
		return card.shape
	end, CARD)
end

function Witch.hat(kit: Any): Any
	return Toon.thing(kit, "witch.hat", function(w, c)
		local card, k = Toon.card(w), Witch.colours(w, c)
		local function rim(v: number): { Any }
			local list = {}
			for i = 0, 24 do
				local u = -3.6 + i * 0.3
				list[i + 1] = { u, v + 0.16 * u * u / 4 + 0.05 * sin(u * 2.4) }
			end
			return list
		end
		local path = { 3.6, 7.2, -3.6, 7.2 }
		for _, p in rim(0) do
			table.insert(path, p[1])
			table.insert(path, p[2])
		end
		card:Fill(path, k.deep)
		card:Line(rim(0.04), 0.13, k.violet, 1)
		card:Line(rim(0.16), 0.035, k.main, 1)
		-- Gold stars on the underside of the brim, small ones further in.
		for i = 1, 13 do
			local u = -3.1 + (i - 1) * 0.52
			local v = 0.5 + 0.16 * u * u / 4 + 0.16 * hash(i, 1)
			local r = 0.16 + 0.07 * hash(i, 2)
			card:Fill(Brush.star(u, v, r * 1.25, 0.5, 5, hash(i, 3)), k.ink)
			card:Fill(Brush.star(u, v, r, 0.5, 5, hash(i, 3)), k.star)
		end
		for i = 1, 60 do
			local u, v = -3.4 + 6.8 * hash(i, 4), 1.2 + 5.6 * hash(i, 5)
			card:Fill(
				Brush.star(u, v, 0.03 + 0.06 * hash(i, 6), 0.34, 4),
				if i % 3 == 0 then k.lilac else k.pale
			)
		end
		return card.shape
	end, CARD)
end

return Witch
