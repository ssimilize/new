--!native
--[[
	Pals: faces for whoever has a part in an effect. One pencil, one duck, one tin of beans: the same two eyes for all.

		Pals.face(card, w, { x, y, size, mood, ink, cheek?, gap?, look? })    drawn on a card (Toon.card). size = studs from one
		                          eye to the other; gap 1 = as said, more = further apart; look = -1..1, where the eyes go
		    moods: smile open oh sulk happy sleep grr shy wink blink
		Pals.colours(w, c) -> { ink, main, deep, pale, second, accent, soft, glow, metal, white, cheek }   the usual tones
		Pals.bright(w, colour) -> colour       the same tone, light enough for a dark face to be read on it
		Pals.moods(kit, key, fn, moods) -> flip       a face as its own drawing, one for each mood, for Toon's flip:
		                          face:Show("oh", place, scale). fn(card, w, c, mood) draws; nil = a plain face of 1 stud
		Pals.box(x0, y0, x1, y1, r) -> path           a box with round corners
		Pals.head(card, w, { kind, x, y, size, mood, coat?, ink })    somebody's head, size = from its middle to its side:
		                          cat duck frog bear bunny chick mouse. Its chin is at y - 0.85 size
]]

local Toon = require(script.Parent.Toon)
local Brush = Toon.Brush

type Any = any
local Pals = {}
local oval = Toon.oval

function Pals.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	local ink = Toon.ink(c)
	return {
		ink = ink,
		main = c.main,
		deep = mix(c.main, ink, 0.45),
		pale = mix(c.main, 0xFFFFFF, 0.55),
		second = c.second or 0xFFF4E0,
		accent = c.accent or c.main,
		soft = mix(c.accent or c.main, 0xFFFFFF, 0.5),
		glow = c.glow or 0xFFE27A,
		metal = c.metal or 0xC9CED8,
		white = 0xFFFDF6,
		cheek = 0xFF8FA8,
	}
end

function Pals.bright(w: Any, colour: number): number
	local r, g, b = colour // 65536 % 256, colour // 256 % 256, colour % 256
	local light = (0.3 * r + 0.59 * g + 0.11 * b) / 255
	return if light < 0.52 then w.Colour.mix(colour, 0xFFFFFF, (0.52 - light) / (1 - light)) else colour
end

function Pals.face(card: Any, _w: Any, o: Any)
	local x, y, s, mood = o.x or 0, o.y or 0, o.size or 1, o.mood or "smile"
	local ink, half = o.ink or 0x2A1B3D, s * 0.5 * (o.gap or 1)
	local look = (o.look or 0) * s * 0.05
	local thick = math.max(s * 0.085, 0.025)
	local function line(points: Any, much: number?)
		card:Line(points, { thick * 0.7, thick * (much or 1), thick * 0.7 }, ink, 4)
	end
	for side = -1, 1, 2 do
		local u = x + side * half
		if o.cheek ~= false then
			card:Fill(oval(u + side * s * 0.2, y - s * 0.24, s * 0.15, s * 0.09), o.cheek or 0xFF8FA8)
		end
		local shut = mood == "blink" or mood == "sleep" or mood == "wink" and side == 1
		if mood == "happy" then
			line({ { u - s * 0.17, y - s * 0.05 }, { u, y + s * 0.12 }, { u + s * 0.17, y - s * 0.05 } })
		elseif shut then
			line({ { u - s * 0.17, y + s * 0.03 }, { u, y - s * 0.07 }, { u + s * 0.17, y + s * 0.03 } })
		else
			local tall = if mood == "oh" then 0.25 else 0.2
			card:Fill(oval(u, y, s * 0.145, s * tall), ink)
			card:Fill(oval(u - s * 0.04 + look, y + s * tall * 0.4, s * 0.06, s * 0.07), 0xFFFFFF)
			if mood == "sulk" or mood == "grr" then
				-- A lid, and a brow that means it.
				local low = if mood == "grr" then 0.2 else 0.02
				card:Line({
					{ u - side * s * 0.22, y + s * (0.2 - low * 0.6) },
					{ u + side * s * 0.22, y + s * (0.2 + low) },
				}, thick * 1.3, ink, 1)
			end
		end
	end
	local v = y - s * 0.3
	if mood == "open" or mood == "happy" then
		card:Fill(
			Brush.smooth({
				{ x - s * 0.2, v + s * 0.06 },
				{ x + s * 0.2, v + s * 0.06 },
				{ x + s * 0.12, v - s * 0.16 },
				{ x - s * 0.12, v - s * 0.16 },
			}, true, 3),
			ink
		)
		card:Fill(oval(x, v - s * 0.11, s * 0.09, s * 0.055), 0xFF7A8C)
	elseif mood == "oh" then
		card:Fill(oval(x, v - s * 0.06, s * 0.09, s * 0.12), ink)
	elseif mood == "sulk" or mood == "grr" then
		line({ { x - s * 0.15, v - s * 0.06 }, { x, v + s * 0.05 }, { x + s * 0.15, v - s * 0.06 } })
	elseif mood == "shy" then
		line({
			{ x - s * 0.13, v },
			{ x - s * 0.04, v + s * 0.05 },
			{ x + s * 0.04, v - s * 0.03 },
			{ x + s * 0.13, v + s * 0.02 },
		})
	else
		line({ { x - s * 0.15, v + s * 0.05 }, { x, v - s * 0.06 }, { x + s * 0.15, v + s * 0.05 } })
	end
end

function Pals.box(x0: number, y0: number, x1: number, y1: number, r: number): { number }
	local path = {}
	for corner = 0, 3 do
		local x = if corner == 0 or corner == 3 then x1 - r else x0 + r
		local y = if corner < 2 then y1 - r else y0 + r
		for i = 0, 3 do
			local a = (corner + i / 3) * math.pi / 2
			table.insert(path, x + math.cos(a) * r)
			table.insert(path, y + math.sin(a) * r)
		end
	end
	return path
end

local COATS = {
	cat = 0xFFB45E,
	duck = 0xFFD94A,
	chick = 0xFFE88A,
	frog = 0x6FCF5E,
	bear = 0xB9794A,
	bunny = 0xF6ECE6,
	mouse = 0xB4B8CC,
}

function Pals.head(card: Any, w: Any, o: Any)
	local x, y, s, kind = o.x or 0, o.y or 0, o.size or 1, o.kind or "cat"
	local mix, ink = w.Colour.mix, o.ink or 0x2A1B3D
	local coat = o.coat or COATS[kind]
	local dark, pale = mix(coat, ink, 0.22), mix(coat, 0xFFFFFF, 0.55)
	local thick = o.line or s * 0.11
	local face = oval(x, y, s, s * 0.86)
	local ears: { { number } } = {}
	local inner: { { number } } = {}
	for side = -1, 1, 2 do
		if kind == "cat" then
			table.insert(ears, {
				x + side * s * 0.92,
				y + s * 0.2,
				x + side * s * 0.8,
				y + s * 1.18,
				x + side * s * 0.2,
				y + s * 0.72,
			})
			table.insert(inner, {
				x + side * s * 0.78,
				y + s * 0.5,
				x + side * s * 0.72,
				y + s * 0.95,
				x + side * s * 0.42,
				y + s * 0.72,
			})
		elseif kind == "bear" or kind == "mouse" then
			local big = if kind == "mouse" then 0.52 else 0.34
			table.insert(ears, oval(x + side * s * 0.74, y + s * 0.72, s * big, s * big))
			table.insert(inner, oval(x + side * s * 0.74, y + s * 0.72, s * big * 0.55, s * big * 0.55))
		elseif kind == "bunny" then
			table.insert(ears, oval(x + side * s * 0.38, y + s * 1.25, s * 0.22, s * 0.68, -side * 0.12))
			table.insert(inner, oval(x + side * s * 0.38, y + s * 1.25, s * 0.1, s * 0.48, -side * 0.12))
		elseif kind == "frog" then
			table.insert(ears, oval(x + side * s * 0.52, y + s * 0.68, s * 0.34, s * 0.34))
		end
	end
	if kind == "duck" or kind == "chick" then
		table.insert(ears, {
			x - s * 0.16,
			y + s * 0.7,
			x - s * 0.1,
			y + s * 1.14,
			x + s * 0.06,
			y + s * 0.92,
			x + s * 0.24,
			y + s * 1.08,
			x + s * 0.2,
			y + s * 0.7,
		})
	end
	for _, ear in ears do
		card:Rim(ear, thick, ink)
	end
	card:Rim(face, thick, ink)
	for _, ear in ears do
		card:Fill(ear, coat)
	end
	for _, one in inner do
		card:Fill(one, if kind == "bear" then pale else 0xFFA9BC)
	end
	card:Fill(face, coat)
	if kind == "cat" then
		for i = -1, 1 do
			card:Line(
				{ { x + i * s * 0.24, y + s * 0.8 }, { x + i * s * 0.2, y + s * 0.5 } },
				{ s * 0.13, s * 0.03 },
				dark,
				1
			)
		end
		card:Fill(oval(x, y - s * 0.38, s * 0.42, s * 0.3), pale)
	elseif kind == "bear" then
		card:Fill(oval(x, y - s * 0.32, s * 0.38, s * 0.3), pale)
	end
	Pals.face(card, w, { x = x, y = y + s * 0.02, size = s * 1.02, mood = o.mood, ink = ink })
	if kind == "duck" or kind == "chick" then
		local open = o.mood == "open" or o.mood == "happy" or o.mood == "oh"
		if open then
			card:Fill(oval(x, y - s * 0.46, s * 0.26, s * 0.17), 0xD9542E)
		end
		card:Fill(oval(x, y - s * 0.27, s * 0.36, s * 0.16), ink)
		card:Fill(oval(x, y - s * 0.26, s * 0.3, s * 0.11), 0xFF8A34)
	elseif kind == "cat" or kind == "bear" or kind == "mouse" or kind == "bunny" then
		card:Fill(
			oval(x, y - s * 0.17, s * 0.09, s * 0.065),
			if kind == "mouse" or kind == "bunny" then 0xFF7F9E else ink
		)
	end
end

function Pals.moods(kit: Any, key: string, moods: { string }, fn: any?): Any
	local faces: Any = {}
	for _, mood in moods do
		faces[mood] = Toon.thing(kit, key .. "." .. mood, function(w, c)
			local card = Toon.card(w)
			if fn then
				fn(card, w, c, mood)
			else
				Pals.face(card, w, { size = 1, mood = mood, ink = Toon.ink(c) })
			end
			return card.shape
		end, { line = 0, tones = false })
	end
	return Toon.flip(kit, faces)
end

return Pals
