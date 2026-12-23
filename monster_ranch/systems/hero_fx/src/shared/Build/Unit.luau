--!native
--[[
	Unit: the hangar of the small cat-eared robot knight (set cometunit): helper robots, a box with parts, a giant of a cat.

		Unit.bot(kit, kind 1..3, mood) -> thing      a round helper, one unit to each side; its glow below is Unit.jet
		                                      "calm" "look" "joy" "oh" "off"
		Unit.tool(kit, "cloth" "torch" "spanner") -> thing      its arm with a tool: root at the origin, one unit down
		Unit.screw(kit) -> thing              one unit long, its head up
		Unit.box(kit, open) -> thing          a cardboard box, foot at the origin, 1.7 to each side, 2.6 high
		Unit.plan(kit) -> thing               a sheet with her drawing on it, 1.5 to each side, 2 up and down
		Unit.part(kit, name, left?) -> thing  "helmet" "chest" "arm" "boot" "wing", in studs, their middle at the origin
		Unit.PLACES[name]                     where each belongs, counted from her feet: right in the picture, up, nearer
		Unit.board(kit) -> thing              five lamps with a sign each, 4.2 to each side; Unit.LAMPS[i] = where on it
		Unit.lamp(kit, "off" "red" "green")   a lamp with a face, one unit to its edge
		Unit.cat(kit, lit) -> thing           the head of the giant, one unit to each side, its middle at the origin
		Unit.eyes(kit, mood) -> thing         lies on it: "slit" "open" "happy" "low"
		Unit.paw(kit) -> thing                its paw, one unit to each side, it lies on the origin
		Unit.gate(kit, left?) -> thing        half a hangar door: its rim at the origin, 3.4 to the right (left), 1.75 up and down
		Unit.jet(kit, kind 1..2) -> thing     a jet of light, its root at the origin, one unit down
		Unit.comet(kit) -> thing              its head at the origin, its tail up to the left, 7 long
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi = math.sin, math.cos, math.pi
local Brush = Toon.Brush
local oval = Toon.oval
local CARD = { line = 0, tones = false }

local Unit = {
	LAMPS = { -3.2, -1.6, 0, 1.6, 3.2 },
	PLACES = {
		boot = { 0.42, 0.45, 0.3 },
		chest = { 0, 1.72, 0.25 },
		arm = { 1.08, 1.5, 0.35 },
		helmet = { 0, 3.55, 0.2 },
		wing = { 0.9, 2.1, -0.5 },
	},
}

function Unit.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.second, 0x160A1C, 0.72),
		cream = c.main,
		shade = mix(c.main, c.second, 0.24),
		bright = mix(c.main, 0xFFFFFF, 0.65),
		plum = c.second,
		deep = mix(c.second, 0x1E0C22, 0.45),
		lilac = mix(c.second, 0xFFD0F0, 0.35),
		orange = c.accent,
		glass = c.metal,
		cyan = c.glow,
		light = mix(c.glow, 0xFFFFFF, 0.65),
		steel = 0xB9C2E2,
		dull = 0x7A82AC,
		card = 0xD9A066,
		brown = 0xA86F3E,
	}
end

local function block(u: number, v: number, ru: number, rv: number, turn: number?, square: number?): { number }
	return Brush.oval(u, v, ru, rv, if turn then math.deg(turn) else nil, square or 5)
end

local function ear(
	card: Any,
	k: Any,
	s: number,
	u: number,
	v: number,
	size: number,
	outer: number,
	inner: number
)
	local function path(m: number): { number }
		return {
			s * (u - 0.42 * size * m),
			v - 0.1 * size,
			s * (u + 0.42 * size * m),
			v - 0.3 * size,
			s * (u + 0.34 * size * m),
			v + 0.62 * size * m,
		}
	end
	card:Rim(path(1), 0.07 * math.max(size, 0.6), k.ink)
	card:Fill(path(1), outer)
	card:Fill(path(0.55), inner)
end

-- ─── The helpers ─────────────────────────────────────────────────────────────────────

function Unit.bot(kit: Any, kind: number, mood: string): Any
	return Toon.thing(kit, "unit.bot" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Unit.colours(w, c)
		local cap = ({ k.orange, k.plum, k.cream })[kind]
		for s = -1, 1, 2 do
			ear(card, k, s, 0.55, 0.78, 0.75, if kind == 2 then k.orange else k.plum, k.cyan)
		end
		if kind == 3 then
			card:Line({ { 0, 0.9 }, { 0.05, 1.3 } }, 0.13, k.ink)
			card:Fill(oval(0.05, 1.38, 0.17, 0.17), k.ink)
			card:Fill(oval(0.05, 1.38, 0.11, 0.11), k.cyan)
		end
		card:Fill(oval(0, 0, 1.0, 0.95), k.ink)
		card:Fill(oval(0, 0, 0.92, 0.87), k.shade)
		card:Fill(oval(-0.04, 0.05, 0.86, 0.8), if kind == 3 then k.bright else k.cream)
		-- A cap, and the seam of it.
		local dome = {}
		for i = 0, 12 do
			local a = -pi / 2 + i / 12 * pi
			table.insert(dome, sin(a) * 0.92)
			table.insert(dome, 0.22 + cos(a) * 0.65)
		end
		card:Fill(dome, k.ink)
		card:Fill(Toon.grow(dome, -0.05), cap)
		card:Line({ { -0.5, 0.62 }, { -0.2, 0.75 } }, { 0.04, 0.09 }, 0xFFFFFF)
		-- The glass it looks out of.
		card:Fill(block(0, 0.08, 0.72, 0.38), k.ink)
		card:Fill(block(0, 0.08, 0.66, 0.32), k.glass)
		card:Line({ { 0.3, 0.32 }, { 0.44, 0.1 } }, { 0.06, 0.05 }, w.Colour.mix(k.glass, 0xFFFFFF, 0.35))
		for s = -1, 1, 2 do
			local x = s * 0.27
			if mood == "calm" then
				card:Fill(oval(x, 0.08, 0.1, 0.17), k.cyan)
				card:Fill(oval(x - 0.02, 0.14, 0.04, 0.06), 0xFFFFFF)
			elseif mood == "look" then
				card:Fill(oval(x, -0.03, 0.12, 0.1), k.cyan)
			elseif mood == "joy" then
				card:Line(
					{ { x - 0.13, 0.02 }, { x, 0.17 }, { x + 0.13, 0.02 } },
					{ 0.06, 0.1, 0.06 },
					k.cyan
				)
			elseif mood == "oh" then
				card:Fill(oval(x, 0.09, 0.17, 0.2), k.cyan)
				card:Fill(oval(x, 0.09, 0.09, 0.11), k.glass)
			else
				card:Line({ { x - 0.1, 0.18 }, { x + 0.1, -0.02 } }, 0.075, k.orange)
				card:Line({ { x + 0.1, 0.18 }, { x - 0.1, -0.02 } }, 0.075, k.orange)
			end
		end
		-- A stripe, and the hole its screw belongs in.
		card:Fill(block(0, -0.5, 0.4, 0.1), if kind == 1 then k.plum else k.orange)
		card:Fill(oval(0, -0.72, 0.1, 0.07), k.ink)
		return card.shape
	end, CARD)
end

function Unit.jet(kit: Any, kind: number): Any
	return Toon.thing(kit, "unit.jet" .. kind, function(w, c)
		local card, k = Toon.card(w), Unit.colours(w, c)
		local function drop(wide: number, long: number, lean: number): { number }
			return Brush.smooth({
				{ -wide * 0.7, 0 },
				{ wide * 0.7, 0 },
				{ wide, -long * 0.3 },
				{ lean, -long },
				{ -wide, -long * 0.3 },
			}, true, 4)
		end
		local lean = if kind == 1 then 0.08 else -0.08
		card:Fill(drop(0.36, 1.06, lean), k.glass)
		card:Fill(drop(0.3, 0.95, lean), k.cyan)
		card:Fill(drop(0.18, 0.62, -lean), 0xFFFFFF)
		return card.shape
	end, CARD)
end

function Unit.tool(kit: Any, name: string): Any
	return Toon.thing(kit, "unit.tool" .. name, function(w, c)
		local card, k = Toon.card(w), Unit.colours(w, c)
		card:Line({ { 0, 0 }, { 0.22, -0.32 }, { 0, -0.62 } }, 0.24, k.ink)
		card:Line({ { 0, 0 }, { 0.22, -0.32 }, { 0, -0.62 } }, 0.13, k.dull)
		card:Fill(oval(0.22, -0.32, 0.12, 0.12), k.ink)
		card:Fill(oval(0.22, -0.32, 0.075, 0.075), k.orange)
		if name == "cloth" then
			local cloth = Brush.smooth({
				{ -0.45, -0.55 },
				{ 0, -0.7 },
				{ 0.42, -0.52 },
				{ 0.5, -1.05 },
				{ 0.1, -0.92 },
				{ -0.2, -1.12 },
				{ -0.5, -0.95 },
			}, true, 4)
			card:Rim(cloth, 0.05, k.ink)
			card:Fill(cloth, 0xFFFFFF)
			card:Line({ { -0.42, -0.86 }, { 0.44, -0.86 } }, 0.07, k.cyan)
		elseif name == "torch" then
			card:Fill(block(0, -0.78, 0.17, 0.24), k.ink)
			card:Fill(block(0, -0.78, 0.115, 0.185), k.orange)
			local flame = { -0.08, -1.0, 0.08, -1.0, 0, -1.38 }
			card:Rim(flame, 0.05, k.cyan)
			card:Fill(flame, 0xFFFFFF)
		else
			local head = Brush.smooth({
				{ -0.13, -0.6 },
				{ 0.13, -0.6 },
				{ 0.12, -1.0 },
				{ 0.34, -1.16 },
				{ 0.3, -1.46 },
				{ 0.12, -1.22 },
				{ -0.12, -1.22 },
				{ -0.3, -1.46 },
				{ -0.34, -1.16 },
				{ -0.12, -1.0 },
			}, true, 3)
			card:Rim(head, 0.055, k.ink)
			card:Fill(head, k.steel)
			card:Line({ { -0.05, -0.68 }, { -0.05, -1.0 } }, 0.06, 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

function Unit.screw(kit: Any): Any
	return Toon.thing(kit, "unit.screw", function(w, c)
		local card, k = Toon.card(w), Unit.colours(w, c)
		local shaft = { -0.17, 0.2, 0.17, 0.2, 0.14, -0.35, 0, -0.55, -0.14, -0.35 }
		local head = block(0, 0.33, 0.38, 0.17)
		card:Rim(shaft, 0.06, k.ink)
		card:Rim(head, 0.06, k.ink)
		card:Fill(shaft, k.steel)
		for i = 0, 3 do
			card:Line({ { -0.17, 0.1 - i * 0.15 }, { 0.17, 0.16 - i * 0.15 } }, 0.05, k.dull)
		end
		card:Fill(head, k.steel)
		card:Fill(block(-0.03, 0.37, 0.31, 0.09), 0xFFFFFF)
		card:Fill({ -0.07, 0.52, 0.07, 0.52, 0.07, 0.36, -0.07, 0.36 }, k.ink)
		return card.shape
	end, CARD)
end

-- ─── The box ─────────────────────────────────────────────────────────────────────────

local function sign(card: Any, u: number, v: number, size: number, colour: number)
	-- The head of a cat, in one colour.
	card:Fill(oval(u, v, 0.5 * size, 0.42 * size), colour)
	for s = -1, 1, 2 do
		card:Fill({
			u + s * 0.46 * size,
			v + 0.05 * size,
			u + s * 0.1 * size,
			v + 0.36 * size,
			u + s * 0.42 * size,
			v + 0.72 * size,
		}, colour)
	end
end

function Unit.box(kit: Any, open: boolean): Any
	return Toon.thing(kit, "unit.box" .. tostring(open), function(w, c)
		local card, k, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		local inside = mix(k.brown, k.ink, 0.45)
		if open then
			-- What is behind: the back wall, and four flaps that hang out.
			local back = { -1.6, 2.0, 1.6, 2.0, 1.45, 3.0, -1.45, 3.0 }
			card:Rim(back, 0.07, k.ink)
			card:Fill(back, inside)
			for s = -1, 1, 2 do
				local flap = { s * 1.65, 2.6, s * 2.75, 2.15, s * 2.65, 1.75, s * 1.65, 2.2 }
				card:Rim(flap, 0.07, k.ink)
				card:Fill(flap, mix(k.card, 0xFFFFFF, 0.25))
			end
		end
		local front = { -1.7, 0, 1.7, 0, 1.7, 2.6, -1.7, 2.6 }
		card:Rim(front, 0.08, k.ink)
		card:Fill(front, k.card)
		card:Fill({ -1.7, 0, 1.7, 0, 1.7, 0.35, -1.7, 0.35 }, mix(k.card, k.brown, 0.5))
		card:Fill({ 1.3, 0, 1.7, 0, 1.7, 2.6, 1.42, 2.6 }, mix(k.card, k.brown, 0.4))
		if open then
			local lip = { -1.7, 2.6, 1.7, 2.6, 1.95, 1.95, -1.95, 1.95 }
			card:Rim(lip, 0.06, k.ink)
			card:Fill(lip, mix(k.card, 0xFFFFFF, 0.3))
		else
			local tape = { -0.3, 2.6, 0.3, 2.6, 0.26, 1.85, 0.08, 1.95, -0.1, 1.83, -0.28, 1.93 }
			card:Rim(tape, 0.04, k.ink)
			card:Fill(tape, k.orange)
		end
		-- What it says: a cat, this side up, handle with paws.
		sign(card, -0.35, 0.95, 1.15, k.plum)
		for s = -1, 1, 2 do
			card:Fill(oval(-0.35 + s * 0.24, 0.98, 0.08, 0.13), k.card)
		end
		for i = 0, 1 do
			local x = 0.75 + i * 0.42
			card:Fill({ x - 0.15, 1.15, x + 0.15, 1.15, x, 1.45 }, k.plum)
			card:Fill({ x - 0.05, 0.75, x + 0.05, 0.75, x + 0.05, 1.18, x - 0.05, 1.18 }, k.plum)
		end
		card:Fill({ 0.55, 0.6, 1.37, 0.6, 1.37, 0.67, 0.55, 0.67 }, k.plum)
		return card.shape
	end, CARD)
end

function Unit.plan(kit: Any): Any
	return Toon.thing(kit, "unit.plan", function(w, c)
		local card, k, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		local blue, line = 0x2E62C8, 0xD8F4FF
		local sheet = { -1.5, -2, 1.5, -2, 1.5, 2, -1.5, 2 }
		card:Rim(sheet, 0.08, k.ink)
		card:Fill(sheet, 0xF2F8FF)
		card:Fill({ -1.4, -1.9, 1.4, -1.9, 1.4, 1.9, -1.4, 1.9 }, blue)
		for i = -2, 2 do
			card:Fill(
				{ i * 0.5 - 0.01, -1.9, i * 0.5 + 0.01, -1.9, i * 0.5 + 0.01, 1.9, i * 0.5 - 0.01, 1.9 },
				mix(blue, line, 0.25)
			)
			card:Fill(
				{ -1.4, i * 0.65 - 0.01, 1.4, i * 0.65 - 0.01, 1.4, i * 0.65 + 0.01, -1.4, i * 0.65 + 0.01 },
				mix(blue, line, 0.25)
			)
		end
		-- She, in five parts, and dotted lines between them.
		sign(card, 0, 1.0, 1.15, line)
		sign(card, 0, 1.0, 0.95, blue)
		card:Fill(block(0, 0.98, 0.36, 0.15), line)
		card:Fill(block(0, -0.12, 0.4, 0.36), line)
		card:Fill(oval(0, -0.05, 0.13, 0.13), blue)
		for s = -1, 1, 2 do
			card:Fill(block(s * 0.85, -0.2, 0.17, 0.33), line)
			card:Fill(block(s * 0.3, -1.25, 0.24, 0.24), line)
			for i = 0, 2 do
				card:Fill(oval(s * (0.5 + i * 0.09), -0.15, 0.025, 0.025), line)
				card:Fill(oval(s * 0.25, -0.62 - i * 0.12, 0.025, 0.025), line)
			end
			card:Line({ { s * 1.0, 0.55 }, { s * 1.25, 0.8 } }, 0.05, line)
		end
		return card.shape
	end, CARD)
end

local PARTS: { [string]: (Any, Any) -> () } = {
	helmet = function(card, k)
		for s = -1, 1, 2 do
			ear(card, k, s, 0.72, 0.75, 1.0, k.plum, k.cyan)
			card:Fill(oval(s * 1.12, -0.3, 0.3, 0.4), k.ink)
			card:Fill(oval(s * 1.12, -0.3, 0.22, 0.32), k.plum)
		end
		local dome = Brush.smooth({
			{ -1.1, -0.35 },
			{ -1.05, 0.45 },
			{ -0.55, 0.98 },
			{ 0.55, 0.98 },
			{ 1.05, 0.45 },
			{ 1.1, -0.35 },
			{ 0, -0.15 },
		}, true, 5)
		card:Rim(dome, 0.08, k.ink)
		card:Fill(dome, k.cream)
		card:Line({ { -0.6, 0.85 }, { -0.85, 0.35 } }, { 0.12, 0.14 }, k.orange)
		card:Line({ { 0.6, 0.85 }, { 0.85, 0.35 } }, { 0.12, 0.14 }, k.orange)
		card:Fill(block(0, 0.26, 0.88, 0.34, 0, 3.4), k.ink)
		card:Fill(block(0, 0.26, 0.82, 0.28, 0, 3.4), k.plum)
		card:Fill(block(0, 0.27, 0.7, 0.19, 0, 3.4), k.glass)
		card:Line({ { -0.45, 0.4 }, { -0.3, 0.16 } }, 0.1, 0x9AB4F0)
		card:Line({ { -0.25, 0.4 }, { -0.1, 0.16 } }, 0.05, 0x9AB4F0)
	end,
	chest = function(card, k)
		local body = Brush.smooth({
			{ -0.72, 0.5 },
			{ 0.72, 0.5 },
			{ 0.6, -0.1 },
			{ 0.42, -0.62 },
			{ -0.42, -0.62 },
			{ -0.6, -0.1 },
		}, true, 4)
		card:Rim(body, 0.07, k.ink)
		card:Fill(body, k.glass)
		local plate = Brush.smooth(
			{ { -0.7, 0.48 }, { 0.7, 0.48 }, { 0.56, -0.08 }, { 0, -0.22 }, { -0.56, -0.08 } },
			true,
			4
		)
		card:Rim(plate, 0.05, k.ink)
		card:Fill(plate, k.cream)
		card:Fill(oval(0, 0.1, 0.28, 0.28), k.ink)
		card:Fill(oval(0, 0.1, 0.21, 0.21), k.cyan)
		card:Fill(oval(-0.06, 0.17, 0.08, 0.08), 0xFFFFFF)
		card:Fill(block(0, -0.48, 0.34, 0.12), k.cream)
	end,
	arm = function(card, k)
		card:Fill(oval(0, -0.42, 0.36, 0.32), k.ink)
		card:Fill(oval(0, -0.42, 0.29, 0.25), k.plum)
		card:Fill(block(0, 0.08, 0.42, 0.42), k.ink)
		card:Fill(block(0, 0.08, 0.35, 0.35), k.cream)
		card:Fill(block(0.12, 0.08, 0.09, 0.28), k.orange)
		card:Fill(oval(0, 0.52, 0.27, 0.18), k.ink)
		card:Fill(oval(0, 0.52, 0.2, 0.12), k.cream)
	end,
	boot = function(card, k)
		card:Fill(block(0.03, -0.2, 0.44, 0.3), k.ink)
		card:Fill(block(0.03, -0.2, 0.37, 0.23), k.plum)
		card:Fill(block(0, 0.2, 0.38, 0.26), k.ink)
		card:Fill(block(0, 0.2, 0.31, 0.19), k.cream)
		card:Fill(block(0, 0.2, 0.07, 0.17), k.orange)
	end,
	wing = function(card, k)
		for i = 1, 3 do
			local a = 0.95 + (i - 1) * 0.42
			local dx, dy = sin(a), cos(a)
			local function on(r: number): { number }
				return { dx * r, dy * r }
			end
			card:Line({ on(0.1), on(1.7) }, { 0.3, 0.56 }, k.ink)
			card:Line({ on(0.1), on(1.2) }, { 0.18, 0.36 }, k.cream)
			card:Line({ on(1.15), on(1.68) }, { 0.36, 0.42 }, k.plum)
			card:Fill(oval(dx * 1.75, dy * 1.75, 0.25, 0.25), k.ink)
			card:Fill(oval(dx * 1.75, dy * 1.75, 0.18, 0.18), k.cyan)
			card:Fill(oval(dx * 1.75 - 0.04, dy * 1.75 + 0.05, 0.07, 0.07), 0xFFFFFF)
		end
		card:Fill(oval(0, 0, 0.28, 0.28), k.ink)
		card:Fill(oval(0, 0, 0.2, 0.2), k.plum)
	end,
}

function Unit.part(kit: Any, name: string, left: boolean?): Any
	return Toon.thing(kit, "unit.part" .. name .. tostring(left), function(w, c)
		local card = Toon.card(w, left)
		PARTS[name](card, Unit.colours(w, c))
		return card.shape
	end, CARD)
end

-- ─── The hangar ──────────────────────────────────────────────────────────────────────

function Unit.board(kit: Any): Any
	return Toon.thing(kit, "unit.board", function(w, c)
		local card, k, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		for s = -1, 1, 2 do
			card:Fill({ s * 3 - 0.09, 1, s * 3 + 0.09, 1, s * 3 + 0.09, 9, s * 3 - 0.09, 9 }, k.ink)
		end
		card:Fill(block(0, 0, 4.3, 1.42, 0, 9), k.ink)
		card:Fill(block(0, 0, 4.2, 1.32, 0, 9), k.cream)
		card:Fill(block(0, 0, 4.0, 1.12, 0, 9), k.ink)
		card:Fill(block(0, 0, 3.94, 1.06, 0, 9), k.glass)
		local line = mix(k.cyan, k.glass, 0.25)
		for i, x in Unit.LAMPS do
			-- What is asked: a heart, two ears, a fish, a nap, a star.
			local y = -0.6
			if i == 1 then
				card:Fill(oval(x - 0.12, y + 0.08, 0.16, 0.15), line)
				card:Fill(oval(x + 0.12, y + 0.08, 0.16, 0.15), line)
				card:Fill({ x - 0.27, y + 0.05, x + 0.27, y + 0.05, x, y - 0.28 }, line)
			elseif i == 2 then
				sign(card, x, y - 0.06, 0.55, line)
			elseif i == 3 then
				card:Fill(oval(x - 0.05, y, 0.27, 0.15), line)
				card:Fill({ x + 0.14, y, x + 0.36, y + 0.17, x + 0.36, y - 0.17 }, line)
				card:Fill(oval(x - 0.18, y + 0.03, 0.035, 0.035), k.glass)
			elseif i == 4 then
				card:Fill(oval(x, y, 0.25, 0.25), line)
				card:Fill(oval(x + 0.12, y + 0.07, 0.21, 0.21), k.glass)
			else
				card:Fill(Brush.star(x, y, 0.29, 0.45, 5, 0), line)
			end
		end
		return card.shape
	end, CARD)
end

function Unit.lamp(kit: Any, mood: string): Any
	return Toon.thing(kit, "unit.lamp" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		local colour = ({ off = mix(k.glass, k.dull, 0.45), red = 0xFF3B4E, green = 0x4BE38A })[mood]
		card:Fill(oval(0, 0, 1, 1), k.ink)
		card:Fill(oval(0, 0, 0.86, 0.86), mix(colour, k.ink, 0.25))
		card:Fill(oval(-0.04, 0.06, 0.78, 0.76), colour)
		if mood == "off" then
			for s = -1, 1, 2 do
				card:Line({ { s * 0.3 - 0.16, 0.08 }, { s * 0.3 + 0.16, 0.08 } }, 0.11, k.ink)
			end
			return card.shape
		end
		card:Line({ { -0.5, 0.42 }, { -0.25, 0.6 } }, { 0.08, 0.15 }, 0xFFFFFF)
		for s = -1, 1, 2 do
			local x = s * 0.3
			if mood == "red" then
				card:Fill(oval(x, 0.03, 0.11, 0.14), k.ink)
				card:Line({ { x + s * 0.2, 0.36 }, { x - s * 0.14, 0.2 } }, { 0.09, 0.12 }, k.ink)
			else
				card:Line(
					{ { x - 0.15, 0.03 }, { x, 0.19 }, { x + 0.15, 0.03 } },
					{ 0.07, 0.12, 0.07 },
					k.ink
				)
			end
		end
		if mood == "red" then
			card:Line({ { -0.2, -0.38 }, { 0, -0.26 }, { 0.2, -0.38 } }, { 0.07, 0.12, 0.07 }, k.ink)
		else
			card:Line({ { -0.24, -0.2 }, { 0, -0.38 }, { 0.24, -0.2 } }, { 0.07, 0.13, 0.07 }, k.ink)
		end
		return card.shape
	end, CARD)
end

function Unit.gate(kit: Any, left: boolean?): Any
	return Toon.thing(kit, "unit.gate" .. tostring(left), function(w, c)
		local card, k, mix = Toon.card(w, left), Unit.colours(w, c), w.Colour.mix
		card.step = 0.004
		card:Fill({ 0, -1.75, 3.4, -1.75, 3.4, 1.75, 0, 1.75 }, k.ink)
		card:Fill({ 0.03, -1.75, 3.4, -1.75, 3.4, 1.75, 0.03, 1.75 }, k.plum)
		-- Plates with a light upper edge.
		for row = 0, 3 do
			local y = -1.72 + row * 0.88
			for i = 0, 2 do
				local x = 0.52 + i * 0.98 + (row % 2) * 0.3
				local plate = { x, y, x + 0.92, y, x + 0.92, y + 0.82, x, y + 0.82 }
				card:Fill(plate, k.ink)
				card:Fill(Toon.grow(plate, -0.02), mix(k.plum, k.deep, 0.35 + 0.3 * ((row + i) % 2)))
				card:Fill(
					{ x + 0.03, y + 0.76, x + 0.89, y + 0.76, x + 0.89, y + 0.8, x + 0.03, y + 0.8 },
					k.lilac
				)
				for n = 0, 1 do
					card:Fill(oval(x + 0.1 + n * 0.72, y + 0.12, 0.035, 0.035), k.lilac)
				end
			end
		end
		-- The edge: stripes that say: mind your tail.
		card:Fill({ 0.03, -1.75, 0.42, -1.75, 0.42, 1.75, 0.03, 1.75 }, k.ink)
		for i = 0, 9 do
			local y = -1.9 + i * 0.4
			card:Fill(
				{ 0.05, y, 0.4, y + 0.24, 0.4, y + 0.44, 0.05, y + 0.2 },
				if i % 2 == 0 then k.orange else k.cream
			)
		end
		-- Half a seal: a paw.
		local function half(r: number): { number }
			local out = {}
			for i = 0, 14 do
				local a = i / 14 * pi
				table.insert(out, sin(a) * r)
				table.insert(out, cos(a) * r)
			end
			return out
		end
		card:Fill(half(0.86), k.ink)
		card:Fill(half(0.81), k.cream)
		card:Fill(half(0.7), k.glass)
		local pad = {}
		for i = 0, 10 do
			local a = i / 10 * pi
			table.insert(pad, sin(a) * 0.3)
			table.insert(pad, -0.16 + cos(a) * 0.25)
		end
		card:Fill(pad, k.cyan)
		card:Fill(oval(0.16, 0.28, 0.1, 0.14, -0.1), k.cyan)
		card:Fill(oval(0.41, 0.12, 0.09, 0.13, -0.5), k.cyan)
		return card.shape
	end, CARD)
end

-- ─── The giant ───────────────────────────────────────────────────────────────────────

function Unit.cat(kit: Any, lit: boolean): Any
	return Toon.thing(kit, "unit.cat" .. tostring(lit), function(w, c)
		local card, own, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		local k = own
		if not lit then
			k = {}
			for name, colour in own do
				k[name] = mix(colour, 0x140C2A, if name == "ink" then 0.5 else 0.8)
			end
			k.cyan, k.bright = mix(own.cyan, 0x140C2A, 0.75), mix(own.bright, 0x140C2A, 0.7)
		end
		-- Ears with a light in them.
		for s = -1, 1, 2 do
			local function path(m: number): { number }
				return Brush.smooth({
					{ s * (0.62 - 0.3 * m), 0.48 },
					{ s * (0.62 + 0.3 * m), 0.3 },
					{ s * (0.62 + 0.27 * m), 0.55 + 0.52 * m },
				}, true, 1)
			end
			card:Rim(path(1), 0.035, k.ink)
			card:Fill(path(1), k.plum)
			card:Fill(path(0.72), k.ink)
			card:Fill(path(0.62), k.cyan)
			card:Fill(path(0.36), mix(k.cyan, 0xFFFFFF, if lit then 0.5 else 0))
			-- Whiskers, three aerials each.
			for i = -1, 1 do
				local far = { s * 1.34, -0.22 + i * 0.17 }
				card:Line({ { s * 0.8, -0.2 + i * 0.07 }, far }, { 0.05, 0.035 }, k.ink)
				card:Line({ { s * 0.8, -0.2 + i * 0.07 }, far }, { 0.022, 0.014 }, k.steel)
				card:Fill(oval(far[1], far[2], 0.035, 0.035), k.ink)
				card:Fill(oval(far[1], far[2], 0.022, 0.022), k.orange)
			end
		end
		local head = block(0, 0, 1.0, 0.74, 0, 2.7)
		card:Rim(head, 0.035, k.ink)
		card:Fill(head, k.shade)
		card:Fill(block(-0.02, 0.045, 0.965, 0.69, 0, 2.7), k.cream)
		-- Cheeks of plum, a crest of orange, seams and rivets.
		for s = -1, 1, 2 do
			local cheek = Brush.smooth({
				{ s * 0.99, 0.08 },
				{ s * 0.72, 0.0 },
				{ s * 0.55, -0.34 },
				{ s * 0.6, -0.66 },
				{ s * 0.86, -0.5 },
			}, true, 4)
			card:Rim(cheek, 0.016, k.ink)
			card:Fill(cheek, k.plum)
			card:Line({ { s * 0.9, -0.05 }, { s * 0.72, -0.12 } }, 0.03, k.lilac)
			card:Line({ { s * 0.36, 0.68 }, { s * 0.3, 0.42 } }, { 0.09, 0.05 }, k.orange)
			card:Line({ { s * 0.55, 0.6 }, { s * 0.5, 0.4 } }, { 0.07, 0.04 }, k.orange)
			for i = 0, 2 do
				card:Fill(oval(s * (0.2 + i * 0.32), -0.625 + i * i * 0.03, 0.017, 0.017), k.ink)
			end
		end
		card:Line({ { 0, 0.7 }, { 0, 0.4 } }, { 0.12, 0.05 }, k.orange)
		-- The deep glass its eyes live in.
		local glass = Brush.smooth({
			{ -0.8, 0.18 },
			{ -0.62, 0.36 },
			{ 0, 0.3 },
			{ 0.62, 0.36 },
			{ 0.8, 0.18 },
			{ 0.62, -0.14 },
			{ 0.2, -0.08 },
			{ 0, 0.0 },
			{ -0.2, -0.08 },
			{ -0.62, -0.14 },
		}, true, 5)
		card:Rim(glass, 0.03, k.ink)
		card:Fill(glass, mix(k.glass, 0x0C0A20, 0.35))
		-- Muzzle, nose, two fangs.
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.17, -0.34, 0.235, 0.19), k.ink)
		end
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.17, -0.335, 0.215, 0.17), k.bright)
			for i = 0, 2 do
				card:Fill(oval(s * (0.17 + i * 0.07), -0.31 - 0.045 * (i % 2), 0.012, 0.012), k.ink)
			end
		end
		card:Line(
			{ { -0.36, -0.42 }, { -0.18, -0.5 }, { 0, -0.4 }, { 0.18, -0.5 }, { 0.36, -0.42 } },
			0.03,
			k.ink
		)
		for s = -1, 1, 2 do
			local fang = { s * 0.12, -0.475, s * 0.22, -0.49, s * 0.17, -0.58 }
			card:Rim(fang, 0.015, k.ink)
			card:Fill(fang, 0xFFFFFF)
		end
		local nose = Brush.smooth({ { -0.12, -0.16 }, { 0.12, -0.16 }, { 0, -0.29 } }, true, 3)
		card:Rim(nose, 0.022, k.ink)
		card:Fill(nose, k.orange)
		return card.shape
	end, CARD)
end

function Unit.eyes(kit: Any, mood: string): Any
	return Toon.thing(kit, "unit.eyes" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		for s = -1, 1, 2 do
			local x, y = s * 0.44, 0.115
			if mood == "slit" then
				card:Line(
					{ { x - 0.24, y }, { x, y - 0.03 }, { x + 0.24, y } },
					{ 0.015, 0.05, 0.015 },
					k.cyan
				)
				card:Line(
					{ { x - 0.16, y }, { x, y - 0.03 }, { x + 0.16, y } },
					{ 0.005, 0.025, 0.005 },
					0xFFFFFF
				)
			elseif mood == "open" then
				card:Fill(oval(x, y, 0.21, 0.2), mix(k.cyan, k.glass, 0.45))
				card:Fill(oval(x, y, 0.19, 0.18), k.cyan)
				card:Fill(oval(x, y - 0.03, 0.15, 0.12), k.light)
				card:Fill(oval(x, y, 0.045, 0.145), k.glass)
				card:Fill(oval(x - 0.075, y + 0.08, 0.05, 0.05), 0xFFFFFF)
				card:Fill(oval(x + 0.07, y - 0.08, 0.025, 0.025), 0xFFFFFF)
			elseif mood == "low" then
				-- Half shut: a cat that trusts somebody.
				local lid = {}
				for i = 0, 10 do
					local a = pi / 2 + i / 10 * pi
					table.insert(lid, x + sin(a) * 0.19)
					table.insert(lid, y + 0.03 + cos(a) * 0.17)
				end
				card:Fill(lid, k.cyan)
				card:Fill(oval(x, y - 0.03, 0.045, 0.06), k.glass)
				card:Line({ { x - 0.22, y + 0.035 }, { x + 0.22, y + 0.035 } }, 0.04, k.light)
			else
				card:Line(
					{ { x - 0.2, y - 0.07 }, { x, y + 0.1 }, { x + 0.2, y - 0.07 } },
					{ 0.03, 0.08, 0.03 },
					k.cyan
				)
				card:Line(
					{ { x - 0.13, y - 0.02 }, { x, y + 0.1 }, { x + 0.13, y - 0.02 } },
					{ 0.01, 0.035, 0.01 },
					0xFFFFFF
				)
			end
		end
		return card.shape
	end, CARD)
end

function Unit.paw(kit: Any): Any
	return Toon.thing(kit, "unit.paw", function(w, c)
		local card, k = Toon.card(w), Unit.colours(w, c)
		card:Fill(block(0, 1.35, 0.82, 0.7), k.ink)
		card:Fill(block(0, 1.35, 0.75, 0.63), k.cream)
		card:Fill(block(0, 1.35, 0.13, 0.6), k.orange)
		for _, x in { -0.62, 0.62, 0 } do
			card:Fill(oval(x, 0.45, 0.45, 0.5), k.ink)
			card:Fill(oval(x, 0.45, 0.38, 0.43), k.plum)
			card:Line({ { x - 0.18, 0.66 }, { x + 0.05, 0.76 } }, { 0.06, 0.1 }, k.lilac)
			local claw = { x - 0.1, 0.16, x + 0.1, 0.16, x, -0.04 }
			card:Rim(claw, 0.04, k.ink)
			card:Fill(claw, k.bright)
		end
		return card.shape
	end, CARD)
end

function Unit.comet(kit: Any): Any
	return Toon.thing(kit, "unit.comet", function(w, c)
		local card, k, mix = Toon.card(w), Unit.colours(w, c), w.Colour.mix
		local rows = {
			{ 1.12, 7.0, k.orange },
			{ 0.86, 5.6, mix(k.orange, k.cream, 0.55) },
			{ 0.62, 4.2, 0xFFFFFF },
		}
		for _, row in rows do
			local r, long = row[1], row[2]
			card:Fill(
				Brush.smooth({
					{ r * 0.72, -r * 0.7 },
					{ r * 0.95, r * 0.35 },
					{ -long * 0.22, r * 1.45 },
					{ -long * 0.8, long * 0.62 },
					{ -long * 0.5, long * 0.22 },
					{ -long * 0.72, long * 0.18 },
					{ -r * 1.2, -r * 0.25 },
					{ -r * 0.35, -r * 0.95 },
				}, true, 5),
				row[3]
			)
		end
		sign(card, 0.05, -0.1, 1.05, k.cyan)
		for s = -1, 1, 2 do
			card:Fill(oval(0.05 + s * 0.24, -0.08, 0.08, 0.13), k.glass)
		end
		return card.shape
	end, CARD)
end

return Unit
