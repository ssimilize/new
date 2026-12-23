--!native
--[[
	Fans: who comes for the set One More Song (encore), and the hall they come to.

		Fans.body(kit, kind 1..4) -> thing    a round fan, one stud high, its foot at the origin, looking to -Z
		Fans.face(kit, "cheer" | "star" | "faint" | "cry") -> thing       lies on every body
		Fans.stick(kit, kind 1..3) -> thing   a light stick in a small hand; the hand is at the origin, it points up, 0.95 long
		Fans.balloon(kit) -> thing            a heart on a string; the end of the string is at the origin
		Fans.disc(kit, beat 1 | 2) -> thing   the round stage on the ground: one stud to its edge; the lamps change with the beat
		Fans.lid(kit, side 1 | -1) -> thing   one half of the hatch, a half disc of one stud
		Fans.beam(kit, kind) -> thing         a cone of light one can see through: 1 long, downwards, 0.12 wide above, 1 below
		Fans.pool(kit) -> thing               where it falls on the ground, one stud to its edge
		Fans.lamp(kit) -> thing               the lamp a beam comes out of, one stud wide, its light at the origin, shining down
		Fans.hole(kit) -> thing               the dark below the hatch, one stud to its edge
		Fans.drum(kit) -> thing               the side of the stage when it is up: its top at the origin, 1.5 deep, one stud wide
		Fans.tower(kit) -> thing              loudspeakers on each other: 3 wide, 9.4 high, its foot at the origin
		Fans.cone(kit) -> thing               one loudspeaker, one stud to its edge, that can jump
		Fans.loud(kit) -> thing               the tower with all its loudspeakers in it, for many at once
		Fans.CONES                            where they sit on the tower: { x, y, size }
		Fans.crowd(kit, kind 1 | 2) -> thing  a row of them from behind, dark, 16 wide, with their sticks alight
		Fans.colours(w, c) -> table
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local Brush = Toon.Brush
local CARD = { line = 0, tones = false }

local Fans = {
	CONES = { { 0, 1.75, 1.2 }, { 0, 4.75, 1.2 }, { -0.62, 7.0, 0.5 }, { 0.62, 7.0, 0.5 }, { 0, 8.35, 0.62 } },
}

function Fans.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	local dark = mix(c.metal, 0x120E2C, 0.35)
	return {
		ink = mix(c.metal, 0x120E2C, 0.55),
		dark = dark,
		night = mix(c.metal, 0x0A0820, 0.72),
		white = mix(c.main, 0xFFFFFF, 0.5),
		pink = c.accent,
		violet = mix(c.second, c.accent, 0.12),
		lilac = mix(c.second, 0xFFFFFF, 0.55),
		cyan = c.glow,
		hair = c.hair,
	}
end

local function ball(u: number, v: number, r: number, bumps: number, much: number): { number }
	local path = {}
	local n = bumps * 6
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		local s = r + much * math.abs(sin(a * bumps / 2))
		table.insert(path, u + cos(a) * s)
		table.insert(path, v + sin(a) * s * 0.96)
	end
	return path
end

local function heart(u: number, v: number, r: number): { number }
	local path = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * pi
		table.insert(path, u + r * 1.02 * sin(a) ^ 3)
		table.insert(
			path,
			v + r * (0.82 * cos(a) - 0.32 * cos(2 * a) - 0.12 * cos(3 * a) - 0.05 * cos(4 * a))
		)
	end
	return path
end

local function flip(path: { number }): { number }
	local out = table.clone(path)
	for i = 1, #out, 2 do
		out[i] = -out[i]
	end
	return out
end

-- ─── The small ones ──────────────────────────────────────────────────────────────────

function Fans.body(kit: Any, kind: number): Any
	return Toon.thing(kit, "fans.body" .. kind, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local coat = ({
			mix(k.pink, 0xFFFFFF, 0.42),
			mix(k.cyan, 0xFFFFFF, 0.45),
			mix(k.hair, 0xFFE0B0, 0.45),
			k.lilac,
		})[kind]
		local shade = mix(coat, k.violet, 0.3)
		local rim = 0.05
		local body = ball(0, 0.5, 0.42, 11, 0.055)
		-- Feet, then what they wear on their heads, then the ball.
		for side = -1, 1, 2 do
			local foot = Brush.oval(side * 0.19, 0.05, 0.13, 0.075)
			card:Rim(foot, rim, k.ink)
			card:Fill(foot, mix(coat, k.violet, 0.5))
		end
		if kind == 1 then
			-- Two buns.
			for side = -1, 1, 2 do
				local bun = ball(side * 0.36, 0.9, 0.13, 6, 0.03)
				card:Rim(bun, rim, k.ink)
				card:Fill(bun, coat)
				card:Fill(Brush.oval(side * 0.34, 0.86, 0.07, 0.06), shade)
			end
		elseif kind == 2 then
			-- A tuft that will not lie down.
			local tuft =
				{ -0.12, 0.88, -0.24, 1.16, -0.02, 1.05, 0.08, 1.24, 0.12, 1.02, 0.3, 1.08, 0.14, 0.86 }
			card:Rim(tuft, rim, k.ink)
			card:Fill(tuft, coat)
		elseif kind == 4 then
			-- The ears of a rabbit; one is bent.
			for side = -1, 1, 2 do
				local ear = Brush.smooth(
					if side < 0
						then {
							{ -0.26, 0.86 },
							{ -0.33, 1.2 },
							{ -0.24, 1.38 },
							{ -0.13, 1.2 },
							{ -0.08, 0.9 },
						}
						else {
							{ 0.08, 0.9 },
							{ 0.12, 1.16 },
							{ 0.3, 1.26 },
							{ 0.5, 1.06 },
							{ 0.4, 1.0 },
							{ 0.26, 0.86 },
						},
					true,
					4
				)
				card:Rim(ear, rim, k.ink)
				card:Fill(ear, coat)
			end
			card:Fill(
				Brush.smooth(
					{ { -0.23, 0.94 }, { -0.26, 1.18 }, { -0.22, 1.27 }, { -0.16, 1.16 }, { -0.14, 0.95 } },
					true,
					3
				),
				k.pink
			)
		end
		card:Rim(body, rim, k.ink)
		card:Fill(body, shade)
		card:Fill(ball(-0.03, 0.545, 0.37, 11, 0.05), coat)
		card:Fill(Brush.oval(-0.16, 0.8, 0.11, 0.05, 24), mix(coat, 0xFFFFFF, 0.6))
		if kind == 3 then
			-- A headband with her bow.
			local band = Brush.smooth({
				{ -0.45, 0.66 },
				{ -0.2, 0.79 },
				{ 0.2, 0.79 },
				{ 0.45, 0.66 },
				{ 0.42, 0.79 },
				{ 0.2, 0.91 },
				{ -0.2, 0.91 },
				{ -0.42, 0.79 },
			}, true, 3)
			card:Rim(band, 0.03, k.ink)
			card:Fill(band, k.violet)
			for side = -1, 1, 2 do
				local loop = { 0.0, 0.92, side * 0.27, 1.1, side * 0.3, 0.84 }
				card:Rim(loop, 0.035, k.ink)
				card:Fill(loop, k.pink)
			end
			card:Fill(Brush.oval(0, 0.93, 0.07, 0.07), k.cyan)
		elseif kind == 2 then
			-- Her name on the belly, as a heart.
			card:Fill(heart(0, 0.24, 0.11), k.pink)
		end
		return card.shape
	end, CARD)
end

function Fans.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "fans.face" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local ink = k.ink
		for side = -1, 1, 2 do
			local x = side * 0.17
			if mood == "cheer" then
				card:Line(
					{ { x - 0.085, 0.55 }, { x, 0.635 }, { x + 0.085, 0.55 } },
					{ 0.035, 0.05, 0.035 },
					ink
				)
			elseif mood == "star" then
				card:Fill(Brush.oval(x, 0.58, 0.105, 0.13), ink)
				card:Fill(Brush.star(x, 0.585, 0.1, 0.45, 5, 0), mix(k.cyan, 0xFFFFFF, 0.6))
			elseif mood == "cry" then
				card:Fill(Brush.oval(x, 0.58, 0.095, 0.12), ink)
				card:Fill(Brush.oval(x - 0.03, 0.63, 0.04, 0.045), 0xFFFFFF)
				card:Fill(Brush.oval(x + 0.035, 0.53, 0.025, 0.025), 0xFFFFFF)
				card:Fill(
					{ x - 0.05, 0.45, x + 0.05, 0.45, x + 0.085, 0.24, x, 0.19, x - 0.085, 0.24 },
					mix(k.cyan, 0xFFFFFF, 0.55)
				)
			else
				for turn = -1, 1, 2 do
					card:Line(
						{ { x - 0.08, 0.57 - 0.08 * turn }, { x + 0.08, 0.57 + 0.08 * turn } },
						0.045,
						ink
					)
				end
			end
			card:Fill(Brush.oval(side * 0.31, 0.45, 0.07, 0.04), mix(k.pink, 0xFF5A8A, 0.3))
		end
		if mood == "faint" then
			card:Line({ { -0.1, 0.4 }, { -0.04, 0.44 }, { 0.02, 0.39 }, { 0.08, 0.43 } }, 0.035, ink)
			local tongue = Brush.oval(0.07, 0.37, 0.045, 0.065)
			card:Fill(tongue, mix(k.pink, 0xFF5A7A, 0.5))
		else
			local wide, tall = if mood == "cry" then 0.09 else 0.12, if mood == "cry" then 0.07 else 0.13
			local mouth = Brush.smooth({
				{ -wide, 0.46 },
				{ 0, 0.44 },
				{ wide, 0.46 },
				{ wide * 0.7, 0.46 - tall },
				{ 0, 0.43 - tall * 1.2 },
				{ -wide * 0.7, 0.46 - tall },
			}, true, 4)
			card:Fill(mouth, mix(ink, 0x7A1840, 0.5))
			card:Fill(Brush.oval(0, 0.45 - tall, wide * 0.6, tall * 0.4), mix(k.pink, 0xFF6A7A, 0.5))
		end
		return card.shape
	end, CARD)
end

function Fans.stick(kit: Any, kind: number): Any
	return Toon.thing(kit, "fans.stick" .. kind, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local light = ({ k.cyan, k.pink, mix(k.hair, 0xFFE070, 0.5) })[kind]
		local rod = Brush.smooth(
			{ { -0.075, 0.24 }, { -0.085, 0.82 }, { 0, 0.94 }, { 0.085, 0.82 }, { 0.075, 0.24 } },
			true,
			4
		)
		card:Rim(rod, 0.045, k.ink)
		card:Fill(rod, light)
		card:Fill(
			Brush.smooth(
				{ { -0.035, 0.32 }, { -0.04, 0.76 }, { 0, 0.85 }, { 0.04, 0.76 }, { 0.035, 0.32 } },
				true,
				4
			),
			mix(light, 0xFFFFFF, 0.8)
		)
		local grip = { -0.07, -0.12, 0.07, -0.12, 0.085, 0.24, -0.085, 0.24 }
		card:Rim(grip, 0.04, k.ink)
		card:Fill(grip, k.white)
		card:Fill({ -0.08, 0.17, 0.08, 0.17, 0.085, 0.24, -0.085, 0.24 }, k.pink)
		local hand = Brush.oval(0, 0, 0.11, 0.1)
		card:Rim(hand, 0.04, k.ink)
		card:Fill(hand, mix(k.lilac, 0xFFFFFF, 0.35))
		return card.shape
	end, CARD)
end

function Fans.balloon(kit: Any): Any
	return Toon.thing(kit, "fans.balloon", function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		card:Line({ { 0, 0 }, { 0.05, 0.4 }, { -0.03, 0.8 }, { 0, 1.1 } }, 0.035, k.ink)
		local shape = heart(0, 1.62, 0.52)
		card:Rim(shape, 0.05, k.ink)
		card:Fill(shape, mix(k.pink, k.violet, 0.3))
		card:Fill(heart(-0.03, 1.66, 0.44), k.pink)
		card:Fill(Brush.oval(-0.24, 1.82, 0.08, 0.13, 30), mix(k.pink, 0xFFFFFF, 0.75))
		return card.shape
	end, CARD)
end

-- ─── The stage ───────────────────────────────────────────────────────────────────────

local function round(r: number, n: number, from: number?, to: number?): { number }
	local path = {}
	local a0, a1 = from or 0, to or 360
	local last = if to then n else n - 1
	for i = 0, last do
		local a = rad(a0 + (a1 - a0) * i / n)
		table.insert(path, cos(a) * r)
		table.insert(path, sin(a) * r)
	end
	return path
end

function Fans.disc(kit: Any, beat: number): Any
	return Toon.thing(kit, "fans.disc" .. beat, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		card:Fill(round(1, 40), k.ink)
		card:Fill(round(0.96, 40), k.cyan)
		card:Fill(round(0.9, 40), k.ink)
		card:Fill(round(0.87, 40), k.violet)
		-- The lamps in the edge.
		card:Fill(round(0.7, 40), k.dark)
		for i = 0, 15 do
			local a = i / 16 * 2 * pi
			local on = i % 2 == beat % 2
			card:Fill(
				Brush.oval(
					cos(a) * 0.785,
					sin(a) * 0.785,
					if on then 0.062 else 0.045,
					if on then 0.062 else 0.045
				),
				if on then 0xFFFFFF else k.pink
			)
		end
		card:Fill(Brush.star(0, 0, 0.6, 0.5, 5, 0), k.violet)
		card:Fill(Brush.star(0, 0, 0.5, 0.5, 5, 0), if beat == 1 then k.pink else mix(k.pink, 0xFFFFFF, 0.35))
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Fans.lid(kit: Any, side: number): Any
	return Toon.thing(kit, "fans.lid" .. side, function(w, c)
		local card, k = Toon.card(w), Fans.colours(w, c)
		local half = round(1, 20, -90, 90)
		local small = round(0.86, 20, -90, 90)
		if side < 0 then
			half, small = flip(half), flip(small)
		end
		card:Fill(half, k.ink)
		card:Fill(small, k.dark)
		-- Yellow stripes would be the workshop; here they are cyan and pink.
		for i = -3, 3 do
			local y = i * 0.23
			local wide = math.sqrt(math.max(0.7 - y * y, 0.02))
			card:Fill(
				{ side * 0.05, y - 0.05, side * wide, y - 0.05, side * wide, y + 0.05, side * 0.05, y + 0.05 },
				if i % 2 == 0 then k.cyan else k.pink
			)
		end
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Fans.beam(kit: Any, kind: number): Any
	local thing = Toon.thing(kit, "fans.beam" .. kind, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local light = mix(({ k.cyan, k.pink })[kind], 0xFFFFFF, 0.35)
		card:Fill({ -0.06, 0, 0.06, 0, 0.5, -1, -0.5, -1 }, light)
		return card.shape
	end, CARD)
	thing.part.Transparency = 0.5
	return thing
end

function Fans.pool(kit: Any): Any
	return Toon.thing(kit, "fans.pool", function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		card:Fill(round(1, 36), mix(k.cyan, 0xFFFFFF, 0.5))
		card:Fill(round(0.92, 36), mix(k.cyan, 0xFFFFFF, 0.9))
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Fans.lamp(kit: Any): Any
	return Toon.thing(kit, "fans.lamp", function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local shell = Brush.smooth(
			{ { -0.42, 0 }, { -0.44, 0.45 }, { -0.25, 0.86 }, { 0.25, 0.86 }, { 0.44, 0.45 }, { 0.42, 0 } },
			true,
			4
		)
		card:Rim(shell, 0.07, k.ink)
		card:Fill(shell, mix(k.dark, k.violet, 0.5))
		card:Fill({ -0.3, 0.18, -0.1, 0.18, -0.08, 0.7, -0.2, 0.7 }, k.lilac)
		for side = -1, 1, 2 do
			local door = { side * 0.42, 0.06, side * 0.66, -0.34, side * 0.54, -0.4, side * 0.34, 0 }
			card:Rim(door, 0.05, k.ink)
			card:Fill(door, k.pink)
		end
		card:Fill(Brush.oval(0, 0.0, 0.38, 0.12), k.ink)
		card:Fill(Brush.oval(0, -0.01, 0.33, 0.085), 0xFFFFFF)
		return card.shape
	end, CARD)
end

function Fans.hole(kit: Any): Any
	return Toon.thing(kit, "fans.hole", function(w, c)
		local card, k = Toon.card(w), Fans.colours(w, c)
		card:Fill(round(1, 40), k.cyan)
		card:Fill(round(0.95, 40), k.ink)
		card:Fill(round(0.9, 40), k.night)
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Fans.drum(kit: Any): Any
	return Toon.thing(kit, "fans.drum", function(w, c)
		local k, mix = Fans.colours(w, c), w.Colour.mix
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local n = 32
		-- Bands around it, and lamps in the widest.
		local rows = {
			{ 0, k.cyan },
			{ -0.1, k.cyan },
			{ -0.1, k.ink },
			{ -0.16, k.ink },
			{ -0.16, k.violet },
			{ -1.02, mix(k.violet, k.dark, 0.6) },
			{ -1.02, k.pink },
			{ -1.14, k.pink },
			{ -1.14, k.dark },
			{ -1.6, k.night },
		}
		local function point(i: number, y: number, r: number): number
			local a = i / n * 2 * pi
			return shape:Vertex(sin(a) * r, y, -cos(a) * r)
		end
		local function face(a: number, b: number, d: number, one: number, two: number, three: number)
			local at = #shape.c
			shape:Triangle(a, b, d, one, -1, owner)
			shape.c[at + 1], shape.c[at + 2], shape.c[at + 3] = one, two, three
		end
		for i = 0, n - 1 do
			for r = 1, #rows - 1 do
				local low, high = rows[r + 1], rows[r]
				if high[1] - low[1] < 0.001 then
					continue
				end
				local a, b = point(i, high[1], 1), point(i + 1, high[1], 1)
				local d, e = point(i + 1, low[1], 1), point(i, low[1], 1)
				face(a, b, d, high[2], high[2], low[2])
				face(a, d, e, high[2], low[2], low[2])
			end
			if i % 2 == 0 then
				local lit = if i % 4 == 0 then 0xFFFFFF else k.pink
				local a, b = point(i + 0.55, -0.4, 1.012), point(i + 1.45, -0.4, 1.012)
				local d, e = point(i + 1.45, -0.78, 1.012), point(i + 0.55, -0.78, 1.012)
				face(a, b, d, lit, lit, lit)
				face(a, d, e, lit, lit, lit)
			end
		end
		return shape
	end, CARD)
end

local function speaker(card: Any, w: Any, k: Any, x: number, y: number, r: number)
	local mix = w.Colour.mix
	local function disc(much: number, colour: number, u: number?, v: number?)
		card:Fill(Brush.oval(x + (u or 0) * r, y + (v or 0) * r, much * r, much * r), colour)
	end
	disc(1, k.ink)
	disc(0.93, k.cyan)
	disc(0.84, k.ink)
	disc(0.78, mix(k.violet, k.dark, 0.35))
	disc(0.59, mix(k.violet, 0xFFFFFF, 0.12), -0.05, 0.07)
	disc(0.42, k.ink)
	disc(0.36, k.pink)
	disc(0.1, 0xFFFFFF, -0.1, 0.13)
end

function Fans.cone(kit: Any): Any
	return Toon.thing(kit, "fans.cone", function(w, c)
		local card = Toon.card(w)
		speaker(card, w, Fans.colours(w, c), 0, 0, 1)
		return card.shape
	end, CARD)
end

local function tower(kit: Any, loud: boolean): Any
	return Toon.thing(kit, "fans.tower" .. tostring(loud), function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		-- Its side, then three boxes, each with a rail that shines.
		local side = { 1.5, 0, 2.1, 0.35, 2.1, 9.2, 1.5, 9.4 }
		card:Rim(side, 0.09, k.ink)
		card:Fill(side, mix(k.dark, k.night, 0.6))
		local y = 0
		for i, tall in { 3.2, 3.0, 3.2 } do
			local box = { -1.5, y, 1.5, y, 1.5, y + tall, -1.5, y + tall }
			card:Rim(box, 0.09, k.ink)
			card:Fill(box, mix(k.dark, k.violet, 0.25))
			card:Fill(
				{ -1.5, y + tall - 0.16, 1.5, y + tall - 0.16, 1.5, y + tall, -1.5, y + tall },
				if i == 2 then k.pink else k.cyan
			)
			for s = -1, 1, 2 do
				card:Fill(Brush.oval(s * 1.3, y + 0.24, 0.09, 0.09), k.lilac)
				card:Fill(Brush.oval(s * 1.3, y + tall - 0.4, 0.09, 0.09), k.lilac)
			end
			y += tall
		end
		if loud then
			for _, row in Fans.CONES do
				speaker(card, w, k, row[1], row[2], row[3])
			end
		end
		return card.shape
	end, CARD)
end

function Fans.tower(kit: Any): Any
	return tower(kit, false)
end

function Fans.loud(kit: Any): Any
	return tower(kit, true)
end

function Fans.crowd(kit: Any, kind: number): Any
	return Toon.thing(kit, "fans.crowd" .. kind, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local skin = mix(k.night, k.violet, 0.3)
		local edge = if kind == 1 then mix(k.cyan, k.night, 0.35) else mix(k.pink, k.night, 0.35)
		for i = 0, 8 do
			local x = -8 + i * 2 + 0.35 * sin(i * 5 + kind)
			local s = 1.75 + 0.35 * sin(i * 3.7 + kind * 2)
			-- The stick first, it is held up in front of them.
			local lean = 14 * sin(i * 2.3 + kind)
			local light = ({ k.cyan, k.pink, mix(k.hair, 0xFFE070, 0.5) })[(i + kind) % 3 + 1]
			local side = if i % 2 == 0 then 1 else -1
			local hx, hy = x + side * s * 0.42, s * 1.05
			local dx, dy = sin(rad(lean)), cos(rad(lean))
			card:Line({ { x + side * s * 0.3, s * 0.6 }, { hx, hy } }, 0.24 * s, skin)
			card:Line({ { hx, hy }, { hx + dx * 1.25, hy + dy * 1.25 } }, 0.34, k.ink)
			card:Line({ { hx + dx * 0.2, hy + dy * 0.2 }, { hx + dx * 1.2, hy + dy * 1.2 } }, 0.22, light)
			card:Line({ { hx + dx * 0.3, hy + dy * 0.3 }, { hx + dx * 1.1, hy + dy * 1.1 } }, 0.1, 0xFFFFFF)
			local body = ball(x, s * 0.42, s * 0.46, 9, s * 0.05)
			card:Rim(body, 0.09, edge)
			if (i + kind) % 3 == 0 then
				for e = -1, 1, 2 do
					local ear =
						{ x + e * s * 0.1, s * 0.8, x + e * s * 0.42, s * 0.72, x + e * s * 0.36, s * 1.12 }
					card:Rim(ear, 0.08, edge)
					card:Fill(ear, skin)
				end
			end
			card:Fill(body, skin)
		end
		return card.shape
	end, CARD)
end

Fans.heart, Fans.round = heart, round
return Fans
