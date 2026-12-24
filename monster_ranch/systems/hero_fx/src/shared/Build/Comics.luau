--!native
--[[
	Comics: pages of ink, and who falls out of their sky (set comet).

		Comics.panel(kit, 1..4) -> thing    a panel on the page, its floor is the line v = 0, the middle at u = 0. 1 the roof at
		                                    night, 9.4 to each side, 11 high (5: the same in colour); 2 the sky that falls, 8 to each side, 11 high; 3 and 4
		                                    small ones, 4 to each side, 5 high (a cat asleep, a mouse that reads)
		Comics.meteor(kit, mood) -> thing   one unit round, its middle at the origin: "grr" "cross" "sulk" "crack" (ink and paper)
		Comics.tail(kit, 1|2) -> thing      its tail of ink, from the origin up, 5 long
		Comics.baby(kit, mood, 1|2) -> thing            what was in it: a small flame, 2 high, stands on the origin, in colour.
		                                    "cry" "oh" "smile" "happy"
		Comics.comet(kit, 1..3) -> thing    a small comet that is happy, its face at the origin, one unit round, its tail up to the
		                                    right, 5 long: red, blue, pink
		Comics.mother(kit, mood) -> thing   as the meteor, but with lashes and curlers: "look" "wink"
		Comics.say(kit, what) -> thing      a balloon, its tip at the origin, 2 high: "!" "?" "heart" "drop"
		Comics.pow(kit, 1|2?) -> thing      a star that means it, one unit round (2: in blue)
		Comics.cape(kit, side, 1|2) -> thing            a cape that burns, as a wing: from the origin to the right (-1: left), 5.6 long
		Comics.mate(kit, kind, mood, step) -> thing     a small helper in mask and cape (frog chick mouse), stands on the origin,
		                                    1.7 high: step 1 2 "land" (one knee, one fist) "flat" (on the nose)
		Comics.crater(kit, mended) -> thing             lies flat, one unit round
		Comics.cone(kit) -> thing           a traffic cone, 1.6 high
		Comics.sweeper(kit, step 1|2, mood) -> thing    a mouse with helmet and broom, 2.3 high
		Comics.leaf(kit) -> thing           a page that turns: before the picture, 1.95 to each side, its curl to the left
		Comics.flood(kit) -> thing          rings of printed colour, one unit round
		Comics.room(kit, 1|2) -> thing      Room: 1 paper, 2 the page in the middle of the book
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, max, min, rad =
	math.sin, math.cos, math.pi, math.floor, math.max, math.min, math.rad
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Comics = {}

local K = {
	ink = 0x17141F,
	paper = 0xF6F2E6,
	white = 0xFFFFFF,
	pale = 0xD9D5CC,
	grey = 0xA8A5A2,
	mid = 0x74727A,
	dark = 0x3E3C48,
	petrol = 0x0F4A66,
	petrollight = 0x1F7898,
	orange = 0xFF7A1E,
	yellow = 0xFFD22E,
	red = 0xF2382E,
	cream = 0xFFF0C8,
}

-- The same page from the printer's.
local PRINT = {
	ink = 0x17141F,
	mid = 0x3E8CC8,
	dark = 0x1A3E7A,
	paper = 0xFFE27A,
	white = 0xFFF6DC,
	pale = 0xFFB85A,
	grey = 0xE8743A,
}

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 29.7 + n * 83.1) * 6841.3
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "comics." .. key, function(w)
		local card = Toon.card(w)
		fn(card, w, w.Colour.mix)
		return card.shape
	end, CARD)
end
local function rim(card: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.09, K.ink)
	card:Fill(path, colour)
end
-- Printed grey: dots in rows, larger to one side.
local function dots(
	card: Any,
	u0: number,
	v0: number,
	u1: number,
	v1: number,
	step: number,
	colour: number,
	size: (number) -> number
)
	local row = 0
	local v = v0
	card.step = 0
	while v <= v1 do
		local u = u0 + (if row % 2 == 0 then 0 else step / 2)
		while u <= u1 do
			local r = size((v - v0) / (v1 - v0))
			if r > 0.02 then
				card:Fill({ u - r, v, u, v - r, u + r, v, u, v + r }, colour)
			end
			u += step
		end
		v += step * 0.5
		row += 1
	end
	card.step = nil
	card:Up(0.012)
end

-- ─── The page ────────────────────────────────────────────────────────────────────────

local function frame(card: Any, half: number, low: number, high: number, colour: number)
	card:Fill(box(-half - 0.24, low - 0.24, half + 0.24, high + 0.24), K.ink)
	card:Fill(box(-half, low, half, high), colour)
end
-- And its edge again, over what sticks out.
local function edge(card: Any, half: number, low: number, high: number)
	card:Fill(box(-half - 0.24, low - 0.24, half + 0.24, low), K.ink)
	card:Fill(box(-half - 0.24, high, half + 0.24, high + 0.24), K.ink)
	card:Fill(box(-half - 0.24, low, -half, high), K.ink)
	card:Fill(box(half, low, half + 0.24, high), K.ink)
end

function Comics.panel(kit: Any, which: number): Any
	return make(kit, "panel" .. which, function(card, w)
		if which == 1 or which == 5 then
			local K = if which == 5 then PRINT else K
			local W, L, H = 9.4, -1.4, 9.6
			frame(card, W, L, H, K.mid)
			card:Fill(box(-W, 3.4, W, H), K.dark)
			dots(card, -W + 0.4, 2.4, W - 0.4, 6.4, 0.72, K.dark, function(s)
				return 0.34 * s + 0.03
			end)
			-- The moon, and a sky somebody drew in a hurry.
			card:Fill(oval(-5.2, 6.9, 1.7, 1.7), K.ink)
			card:Fill(oval(-5.2, 6.9, 1.56, 1.56), K.paper)
			card:Fill(oval(-4.7, 7.3, 0.34, 0.3), K.pale)
			card:Fill(oval(-5.7, 6.4, 0.44, 0.38), K.pale)
			card:Fill(oval(-5.0, 6.2, 0.2, 0.18), K.pale)
			card.step = 0
			for i = 1, 16 do
				local u, v = -8.6 + 17.2 * hash(i, 1), 5.4 + 3.8 * hash(i, 2)
				if (u + 5.2) ^ 2 + (v - 6.9) ^ 2 > 4.4 then
					card:Fill(Brush.star(u, v, 0.1 + 0.16 * hash(i, 3), 0.3, 4), K.white)
				end
			end
			card.step = nil
			card:Up(0.012)
			-- The city.
			card.step = 0.0004
			for i = 0, 10 do
				local u = -W + 1.72 * i
				local wide, high = 1.72, 1.6 + 3.2 * hash(i, 4)
				local u1 = min(u + wide, W)
				card:Fill(box(u, L, u1, high), K.ink)
				if i % 3 == 0 then
					card:Fill(box(u + 0.7, high, u + 0.86, high + 0.9), K.ink)
				end
				for a = 0, 2 do
					for b = 0, 4 do
						local wu, wv = u + 0.26 + a * 0.46, high - 0.5 - b * 0.62
						if wv > 0.5 and wu + 0.24 < u1 and hash(i * 7 + a, b + 5) > 0.45 then
							card:Fill(box(wu, wv, wu + 0.24, wv + 0.32), K.paper)
						end
					end
				end
			end
			card.step = nil
			-- Her roof.
			card:Fill(box(-W, L, W, 0), K.pale)
			card:Fill(box(-W, -0.24, W, 0), K.white)
			card:Fill(box(-W, -0.36, W, -0.24), K.ink)
			card:Fill(box(-W, -0.04, W, 0.08), K.ink)
			for i = 0, 15 do
				card:Fill(box(-W + 0.2 + 1.24 * i, L, -W + 0.28 + 1.24 * i, -0.36), K.grey)
			end
			-- A chimney, a tank.
			rim(card, box(5.4, 0.04, 6.6, 1.8), K.grey, 0.12)
			rim(card, box(5.2, 1.7, 6.8, 2.1), K.white, 0.12)
			card:Fill(box(6.2, 0.06, 6.58, 1.7), K.mid)
			for side = -1, 1, 2 do
				card:Line({ { -7.4 + side * 0.7, 0 }, { -7.4 + side * 0.5, 1.4 } }, 0.2, K.ink, 1)
			end
			rim(card, box(-8.4, 1.3, -6.4, 3.3), K.grey, 0.12)
			card:Fill(box(-8.3, 1.36, -7.9, 3.24), K.white)
			rim(card, { -8.6, 3.3, -6.2, 3.3, -7.4, 4.3 }, K.white, 0.12)
			edge(card, W, L, H)
		elseif which == 2 then
			local W, L, H = 8, -1.4, 9.6
			frame(card, W, L, H, K.white)
			-- Everything points at what comes.
			local cu, cv = 3.6, 7.4
			for i = 0, 43 do
				local a = i / 44 * 2 * pi + 0.05 * hash(i, 1)
				local wide = 0.022 + 0.05 * hash(i, 2)
				local near = 2.4 + 1.8 * hash(i, 3)
				-- As far as the frame lets it.
				local ca, sa = cos(a), sin(a)
				local far = 40
				if ca > 0.001 then
					far = min(far, (W - cu) / ca)
				elseif ca < -0.001 then
					far = min(far, (-W - cu) / ca)
				end
				if sa > 0.001 then
					far = min(far, (H - cv) / sa)
				elseif sa < -0.001 then
					far = min(far, (L - cv) / sa)
				end
				if far > near then
					local b = wide * far
					far -= 0.9 * b
					card:Fill({
						cu + near * ca,
						cv + near * sa,
						cu + far * ca - b * sa,
						cv + far * sa + b * ca,
						cu + far * ca + b * sa,
						cv + far * sa - b * ca,
					}, if i % 3 == 0 then K.grey else K.dark)
				end
			end
			card:Fill(box(-W, L, W, 0), K.pale)
			card:Fill(box(-W, -0.24, W, 0), K.white)
			card:Fill(box(-W, -0.36, W, -0.24), K.ink)
			card:Fill(box(-W, -0.04, W, 0.08), K.ink)
			for i = 0, 12 do
				card:Fill(box(-W + 0.5 + 1.24 * i, L, -W + 0.58 + 1.24 * i, -0.36), K.grey)
			end
			edge(card, W, L, H)
		elseif which == 3 then
			frame(card, 4, 0, 5, K.pale)
			dots(card, -3.7, 0.4, 3.7, 4.6, 0.6, K.grey, function(s)
				return 0.24 * (1 - s) + 0.02
			end)
			-- Nothing happens here.
			card:Fill(box(-4, 0, 4, 1.0), K.white)
			card:Fill(box(-4, 1.0, 4, 1.12), K.ink)
			rim(
				card,
				soft({
					{ -2.0, 1.0 },
					{ -2.1, 1.9 },
					{ -1.0, 2.7 },
					{ 0.6, 2.7 },
					{ 1.9, 2.0 },
					{ 2.0, 1.0 },
					{ 0, 0.85 },
				}, 4),
				K.dark,
				0.12
			)
			Pals.head(
				card,
				w,
				{ kind = "cat", x = -1.4, y = 1.8, size = 0.9, mood = "sleep", coat = K.mid, ink = K.ink }
			)
			for i = 0, 2 do
				local u, v, s = 0.4 + i * 0.9, 3.0 + i * 0.6, 0.24 + 0.1 * i
				card:Line(
					{ { u - s, v + s }, { u + s, v + s }, { u - s, v - s }, { u + s, v - s } },
					0.13,
					K.ink,
					1
				)
			end
			edge(card, 4, 0, 5)
		else
			frame(card, 4, 0, 5, K.white)
			dots(card, -3.7, 0.4, 3.7, 4.6, 0.6, K.pale, function(s)
				return 0.26 * s + 0.02
			end)
			card:Fill(box(-4, 0, 4, 0.8), K.grey)
			card:Fill(box(-4, 0.8, 4, 0.92), K.ink)
			-- It reads what will happen on the next page.
			rim(
				card,
				soft({ { -1.1, 0.9 }, { -1.0, 2.0 }, { 0, 2.3 }, { 1.0, 2.0 }, { 1.1, 0.9 } }, 4),
				K.grey,
				0.12
			)
			Pals.head(
				card,
				w,
				{ kind = "mouse", x = 0, y = 2.9, size = 0.95, mood = "oh", coat = K.pale, ink = K.ink }
			)
			for side = -1, 1, 2 do
				rim(card, { 0, 0.9, side * 1.6, 1.1, side * 1.6, 2.3, 0, 2.0 }, K.paper, 0.1)
				card:Fill({ side * 0.25, 1.2, side * 0.8, 1.24, side * 0.8, 1.9, side * 0.25, 1.84 }, K.dark)
				card:Fill({ side * 0.95, 1.3, side * 1.4, 1.34, side * 1.4, 2.0, side * 0.95, 1.94 }, K.grey)
			end
			edge(card, 4, 0, 5)
		end
	end)
end

-- ─── What falls ──────────────────────────────────────────────────────────────────────

local function rock(card: Any, tones: { number }, mood: string, w: Any, s: number?)
	local points = {}
	for i = 0, 12 do
		local a = i / 13 * 2 * pi
		local r = 1 + 0.07 * sin(i * 2.9) - 0.05 * (i % 2)
		points[i + 1] = { r * cos(a), r * sin(a) }
	end
	local path = soft(points, 2)
	card:Rim(path, 0.1, K.ink)
	card:Fill(path, tones[1])
	card:Fill(
		soft({
			{ -0.86, 0.1 },
			{ -0.6, 0.66 },
			{ 0, 0.88 },
			{ 0.6, 0.66 },
			{ 0.72, 0.2 },
			{ 0.2, -0.1 },
			{ -0.4, -0.2 },
		}, 4),
		tones[2]
	)
	for i, p in
		{
			{ -0.62, 0.52, 0.17 },
			{ 0.62, 0.42, 0.13 },
			{ 0.1, 0.72, 0.12 },
			{ -0.7, -0.35, 0.14 },
			{ 0.66, -0.42, 0.18 },
			{ -0.1, -0.76, 0.13 },
		}
	do
		card:Fill(oval(p[1], p[2], p[3] * 1.15, p[3] * 0.9), K.ink)
		card:Fill(oval(p[1] + 0.02, p[2] - 0.025, p[3] * 0.92, p[3] * 0.66), tones[3])
		if i % 2 == 0 then
			card:Fill(oval(p[1], p[2] + p[3] * 1.05, p[3] * 0.8, 0.02), K.white)
		end
	end
	if w then
		Pals.face(
			card,
			w,
			{ x = 0, y = 0.0, size = (s or 1) * 0.84, mood = mood, ink = K.ink, cheek = tones[4] }
		)
	end
end

function Comics.meteor(kit: Any, mood: string): Any
	return make(kit, "meteor" .. mood, function(card, w)
		local grey = { K.grey, K.pale, K.mid, K.mid }
		if mood == "cross" then
			rock(card, grey, "oh", nil)
			-- It looks at a finger.
			for side = -1, 1, 2 do
				card:Fill(oval(side * 0.34, 0.02, 0.26, 0.3), K.ink)
				card:Fill(oval(side * 0.34, 0.02, 0.2, 0.24), K.white)
				card:Fill(oval(side * 0.24, -0.1, 0.1, 0.12), K.ink)
				card:Fill({ side * 0.1, 0.4, side * 0.62, 0.56, side * 0.6, 0.42, side * 0.1, 0.3 }, K.ink)
			end
			card:Line({ { -0.2, -0.42 }, { 0, -0.38 }, { 0.2, -0.42 } }, 0.08, K.ink, 3)
		elseif mood == "grr" then
			rock(card, grey, "grr", nil)
			for side = -1, 1, 2 do
				card:Fill(
					{ side * 0.08, 0.02, side * 0.62, 0.34, side * 0.56, -0.12, side * 0.22, -0.16 },
					K.ink
				)
				card:Fill(
					{ side * 0.18, 0.0, side * 0.54, 0.2, side * 0.5, -0.06, side * 0.26, -0.1 },
					K.white
				)
				card:Fill(oval(side * 0.36, 0.0, 0.06, 0.08), K.ink)
				card:Line({ { side * 0.04, 0.12 }, { side * 0.72, 0.5 } }, { 0.12, 0.2 }, K.ink, 1)
			end
			-- Teeth.
			card:Fill(
				soft({
					{ -0.44, -0.36 },
					{ 0, -0.3 },
					{ 0.44, -0.36 },
					{ 0.38, -0.66 },
					{ 0, -0.72 },
					{ -0.38, -0.66 },
				}, 3),
				K.ink
			)
			for i = -1, 1 do
				card:Fill({ i * 0.22 - 0.1, -0.35, i * 0.22 + 0.1, -0.35, i * 0.22, -0.52 }, K.white)
				card:Fill({ i * 0.22 - 0.02, -0.67, i * 0.22 + 0.18, -0.65, i * 0.22 + 0.08, -0.52 }, K.white)
			end
		elseif mood == "crack" then
			rock(card, grey, "sulk", w)
			card:Line(
				{ { 0.05, 1.0 }, { -0.12, 0.7 }, { 0.14, 0.46 }, { -0.04, 0.24 } },
				{ 0.16, 0.12, 0.09, 0.03 },
				K.ink,
				1
			)
			card:Line({ { -0.12, 0.7 }, { -0.5, 0.6 }, { -0.66, 0.3 } }, { 0.1, 0.08, 0.02 }, K.ink, 1)
			card:Line({ { 0.14, 0.46 }, { 0.5, 0.52 }, { 0.8, 0.26 } }, { 0.1, 0.08, 0.02 }, K.ink, 1)
		else
			rock(card, grey, mood, w)
		end
	end)
end

function Comics.tail(kit: Any, step: number): Any
	return make(kit, "tail" .. step, function(card)
		local s = if step == 1 then 1 else -1
		local function flame(wide: number, long: number, lean: number): { number }
			return soft({
				{ -0.95 * wide, -0.1 },
				{ -1.0 * wide, 0.9 },
				{ (-0.8 + 0.2 * s) * wide, 2.0 },
				{ -0.62 * wide, 1.6 },
				{ (-0.4 + lean) * wide, long * 0.72 },
				{ -0.16 * wide, long * 0.5 },
				{ (0.1 - lean) * wide, long },
				{ 0.3 * wide, long * 0.52 },
				{ (0.56 + lean) * wide, long * 0.7 },
				{ 0.72 * wide, 1.5 },
				{ (0.95 - 0.15 * s) * wide, 2.1 },
				{ 1.0 * wide, 0.8 },
				{ 0.95 * wide, -0.1 },
			}, 2)
		end
		card:Rim(flame(1, 5, 0.14 * s), 0.11, K.ink)
		card:Fill(flame(1, 5, 0.14 * s), K.dark)
		card:Fill(flame(0.74, 3.9, -0.12 * s), K.grey)
		card:Fill(flame(0.5, 2.9, 0.1 * s), K.white)
	end)
end

function Comics.baby(kit: Any, mood: string, step: number): Any
	return make(kit, "baby" .. mood .. step, function(card, w)
		local s = if step == 1 then 1 else -1
		local function flame(k: number, v0: number): { number }
			return soft({
				{ 0, v0 },
				{ -0.6 * k, v0 + 0.12 * k },
				{ -0.86 * k, v0 + 0.66 * k },
				{ (-0.72 - 0.08 * s) * k, v0 + 1.2 * k },
				{ -0.42 * k, v0 + 1.16 * k },
				{ (-0.28 + 0.1 * s) * k, v0 + 1.72 * k },
				{ -0.02 * k, v0 + 1.4 * k },
				{ (0.2 + 0.12 * s) * k, v0 + 2.05 * k },
				{ 0.4 * k, v0 + 1.3 * k },
				{ (0.74 - 0.06 * s) * k, v0 + 1.42 * k },
				{ 0.86 * k, v0 + 0.66 * k },
				{ 0.6 * k, v0 + 0.12 * k },
			}, 3)
		end
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.34, 0.05, 0.2, 0.12), K.ink)
			card:Fill(oval(side * 0.34, 0.06, 0.14, 0.07), 0xFFB23A)
		end
		card:Rim(flame(1, 0.06), 0.1, K.ink)
		card:Fill(flame(1, 0.06), K.red)
		card:Fill(flame(0.84, 0.1), K.orange)
		card:Fill(flame(0.64, 0.14), 0xFFB52E)
		card:Fill(oval(0, 0.6, 0.6, 0.44), 0xFFE27A)
		if mood == "cry" then
			for side = -1, 1, 2 do
				-- Two fountains.
				card:Line(
					{ { side * 0.3, 0.72 }, { side * 0.72, 1.0 }, { side * 1.1, 0.8 }, { side * 1.24, 0.3 } },
					{ 0.1, 0.17, 0.2, 0.1 },
					K.ink,
					4
				)
				card:Line(
					{ { side * 0.3, 0.72 }, { side * 0.72, 1.0 }, { side * 1.1, 0.8 }, { side * 1.24, 0.34 } },
					{ 0.05, 0.1, 0.12, 0.05 },
					0x6CD0FF,
					4
				)
				card:Line(
					{ { side * 0.44, 0.72 }, { side * 0.28, 0.82 }, { side * 0.12, 0.7 } },
					0.08,
					K.ink,
					3
				)
			end
			card:Fill(
				soft(
					{ { -0.26, 0.5 }, { 0, 0.56 }, { 0.26, 0.5 }, { 0.22, 0.2 }, { 0, 0.14 }, { -0.22, 0.2 } },
					4
				),
				K.ink
			)
			card:Fill(oval(0, 0.24, 0.13, 0.07), 0xFF7A8A)
		else
			Pals.face(card, w, { x = 0, y = 0.62, size = 0.56, mood = mood, ink = K.ink })
		end
	end)
end

function Comics.comet(kit: Any, tone: number): Any
	return make(kit, "comet" .. tone, function(card, w)
		local c = ({
			{ K.red, K.orange, K.yellow, 0xFFF2B0 },
			{ 0x1E7AD8, 0x46B4F0, 0x9FE8FF, 0xF0FFFF },
			{ 0xD8307A, 0xFF6AA8, 0xFFB8D8, 0xFFF2F8 },
		})[tone]
		local ca, sa = cos(rad(38)), sin(rad(38))
		-- Along the tail and across it.
		local function tail(k: number, long: number): { number }
			local points = {}
			for _, q in
				{
					{ 0.1, 0.98 },
					{ 1.7, 0.86 },
					{ 0.62 * long, 0.98 },
					{ 0.5 * long, 0.46 },
					{ 0.84 * long, 0.4 },
					{ 0.72 * long, 0.12 },
					{ long, -0.12 },
					{ 0.64 * long, -0.3 },
					{ 0.76 * long, -0.72 },
					{ 0.42 * long, -0.66 },
					{ 1.4, -0.98 },
					{ 0.1, -0.98 },
				}
			do
				local along, across = q[1], q[2] * k
				table.insert(points, along * ca - across * sa)
				table.insert(points, along * sa + across * ca)
			end
			return points
		end
		card:Rim(tail(1, 5), 0.12, K.ink)
		card:Fill(tail(1, 5), c[1])
		card:Fill(tail(0.74, 3.8), c[2])
		card:Fill(tail(0.46, 2.8), c[3])
		rim(card, oval(0, 0, 1, 1), c[2], 0.12)
		card:Fill(oval(-0.04, -0.04, 0.84, 0.84), c[3])
		card:Fill(oval(-0.1, -0.1, 0.66, 0.64), c[4])
		Pals.face(card, w, { x = -0.08, y = -0.06, size = 0.86, mood = "happy", ink = K.ink })
	end)
end

function Comics.mother(kit: Any, mood: string): Any
	return make(kit, "mother" .. mood, function(card)
		rock(card, { 0xE86A3A, 0xFF9A5A, 0xA83A2A }, "smile", nil)
		-- She was at the hairdresser's.
		for i, u in { -0.62, 0, 0.62 } do
			local v = 0.98 - 0.32 * math.abs(u)
			rim(card, Pals.box(u - 0.27, v - 0.14, u + 0.27, v + 0.18, 0.14), 0xFF8CC8, 0.07)
			for q = -1, 1 do
				card:Fill(box(u + q * 0.14 - 0.02, v - 0.1, u + q * 0.14 + 0.02, v + 0.14), 0xC8468A)
			end
			if i == 2 then
				card:Fill(oval(u, v + 0.02, 0.05, 0.05), K.white)
			end
		end
		for side = -1, 1, 2 do
			local u = side * 0.38
			if mood == "wink" and side > 0 then
				card:Line({ { u - 0.2, 0.06 }, { u, -0.06 }, { u + 0.2, 0.06 } }, 0.09, K.ink, 4)
			else
				card:Fill(oval(u, 0.04, 0.24, 0.28), K.ink)
				card:Fill(oval(u, 0.04, 0.18, 0.22), K.white)
				card:Fill(oval(u - 0.05, -0.02, 0.11, 0.14), K.ink)
				card:Fill(oval(u - 0.08, 0.04, 0.04, 0.05), K.white)
				-- Half a lid, painted.
				card:Fill(
					soft({ { u - 0.22, 0.12 }, { u - 0.14, 0.3 }, { u + 0.14, 0.3 }, { u + 0.22, 0.12 } }, 3),
					0x7AC8F0
				)
				card:Line({ { u - 0.24, 0.11 }, { u + 0.24, 0.11 } }, 0.06, K.ink, 1)
			end
			for i = 0, 2 do
				local a = rad(28 + 26 * i)
				local ex, ey = u + side * 0.2 * cos(a), 0.12 + 0.2 * sin(a)
				card:Line(
					{ { ex, ey }, { ex + side * 0.2 * cos(a), ey + 0.18 * sin(a) } },
					{ 0.07, 0.02 },
					K.ink,
					1
				)
			end
			card:Fill(oval(side * 0.66, -0.26, 0.17, 0.1), 0xFF6A8A)
		end
		-- Lips.
		card:Fill(
			soft({
				{ -0.34, -0.4 },
				{ -0.14, -0.3 },
				{ 0, -0.36 },
				{ 0.14, -0.3 },
				{ 0.34, -0.4 },
				{ 0.16, -0.58 },
				{ 0, -0.62 },
				{ -0.16, -0.58 },
			}, 4),
			K.ink
		)
		card:Fill(
			soft({
				{ -0.27, -0.4 },
				{ -0.13, -0.34 },
				{ 0, -0.4 },
				{ 0.13, -0.34 },
				{ 0.27, -0.4 },
				{ 0.13, -0.54 },
				{ 0, -0.57 },
				{ -0.13, -0.54 },
			}, 4),
			0xE8204A
		)
		card:Line({ { -0.26, -0.42 }, { 0, -0.46 }, { 0.26, -0.42 } }, 0.04, K.ink, 3)
	end)
end

function Comics.say(kit: Any, what: string): Any
	return make(kit, "say" .. what, function(card)
		local tail = { -0.32, 0.62, 0.0, 0.0, 0.16, 0.7 }
		card:Rim(tail, 0.1, K.ink)
		local path = oval(0, 1.28, 0.98, 0.74)
		rim(card, path, K.white, 0.1)
		card:Fill(tail, K.white)
		card:Fill(oval(0, 1.28, 0.94, 0.7), K.white)
		if what == "!" then
			card:Fill({ -0.2, 1.8, 0.24, 1.8, 0.1, 1.14, -0.06, 1.14 }, K.ink)
			card:Fill(oval(0.02, 0.9, 0.12, 0.12), K.ink)
		elseif what == "?" then
			card:Line(
				{ { -0.28, 1.5 }, { -0.1, 1.76 }, { 0.22, 1.7 }, { 0.26, 1.46 }, { 0.02, 1.28 }, { 0, 1.08 } },
				0.17,
				K.ink,
				4
			)
			card:Fill(oval(0, 0.86, 0.11, 0.11), K.ink)
		elseif what == "heart" then
			local s = 0.42
			card:Fill(
				soft({
					{ 0, 1.26 - s },
					{ -0.62 * s, 1.26 - 0.35 * s },
					{ -s, 1.26 + 0.2 * s },
					{ -0.85 * s, 1.26 + 0.72 * s },
					{ -0.4 * s, 1.26 + 0.84 * s },
					{ 0, 1.26 + 0.48 * s },
					{ 0.4 * s, 1.26 + 0.84 * s },
					{ 0.85 * s, 1.26 + 0.72 * s },
					{ s, 1.26 + 0.2 * s },
					{ 0.62 * s, 1.26 - 0.35 * s },
				}, 3),
				0xFF4F7E
			)
		else
			card:Fill(
				soft(
					{ { 0, 1.74 }, { -0.28, 1.2 }, { -0.2, 0.92 }, { 0, 0.84 }, { 0.2, 0.92 }, { 0.28, 1.2 } },
					4
				),
				0x6CD0FF
			)
			card:Fill(oval(-0.08, 1.08, 0.06, 0.1), K.white)
		end
	end)
end

function Comics.pow(kit: Any, tone: number?): Any
	return make(kit, "pow" .. (tone or 1), function(card)
		local c = if tone == 2 then { 0x1E6AC8, 0x7AD8FF } else { K.red, K.yellow }
		local function star(k: number, thin: number): { number }
			local path = {}
			for i = 0, 27 do
				local a = i / 28 * 2 * pi + 0.06
				local r = if i % 2 == 0
					then k * (0.86 + 0.14 * sin(i * 2.7))
					else k * thin * (0.95 + 0.07 * sin(i * 1.9))
				table.insert(path, r * cos(a))
				table.insert(path, r * sin(a))
			end
			return path
		end
		card:Fill(star(1.05, 0.7), K.ink)
		card:Fill(star(1, 0.68), c[1])
		card:Fill(star(0.84, 0.72), K.ink)
		card:Fill(star(0.8, 0.72), c[2])
		card:Fill(star(0.6, 0.76), K.white)
	end)
end

-- ─── What she becomes ────────────────────────────────────────────────────────────────

function Comics.cape(kit: Any, side: number, step: number): Any
	return make(kit, "cape" .. side .. step, function(card)
		local s = if step == 1 then 1 else -1
		-- Tongues of fire, one under the other; k makes it smaller, for the colours inside.
		local tips = { { 5.6, 3.6 }, { 5.9, 1.9 }, { 5.3, 0.4 }, { 4.5, -0.9 }, { 3.3, -1.9 }, { 2.0, -2.6 } }
		local function shape(k: number): { number }
			local points: { any } =
				{ { 0, 0.5 }, { side * 1.6 * k, 1.5 * k + 0.2 }, { side * 3.4 * k, 2.7 * k + 0.1 } }
			for i, tip in tips do
				local wag = 0.22 * s * (if i % 2 == 0 then 1 else -1)
				table.insert(points, { side * (tip[1] + wag) * k, (tip[2] + wag) * k })
				local after = tips[i + 1]
				if after then
					local u, v = (tip[1] + after[1]) / 2, (tip[2] + after[2]) / 2
					table.insert(points, { side * u * 0.72 * k, (v * 0.72 + 0.1) * k })
				end
			end
			table.insert(points, { side * 0.7 * k, -1.3 * k })
			table.insert(points, { 0, -0.7 * k })
			return Brush.smooth(points, true, 2)
		end
		card:Rim(shape(1), 0.14, K.ink)
		card:Fill(shape(1), K.yellow)
		card:Fill(shape(0.86), 0xFFA31E)
		card:Fill(shape(0.72), K.orange)
		card:Fill(shape(0.56), K.red)
		card:Fill(shape(0.4), K.petrol)
		-- Its printed shade.
		for i = 0, 5 do
			for q = 0, 3 do
				local u, v = 0.5 + i * 0.34, 0.75 - q * 0.36 + i * 0.12
				local r = 0.12 - 0.015 * i
				card:Fill(
					{ side * u - r, v, side * u, v - r, side * u + r, v, side * u, v + r },
					K.petrollight
				)
			end
		end
	end)
end

function Comics.mate(kit: Any, kind: string, mood: string, step: any): Any
	return make(kit, "mate" .. kind .. mood .. step, function(card, w)
		local coat = ({ frog = 0x7ACB5A, chick = 0xFFDE5A, mouse = 0xC4BED0 })[kind]
		local cape = ({ frog = K.red, chick = 0x3A8CF0, mouse = 0x8A4AE0 })[kind]
		local function head(x: number, y: number, how: string)
			Pals.head(
				card,
				w,
				{ kind = kind, x = x, y = y, size = 0.52, mood = how, coat = coat, ink = K.ink }
			)
			-- The mask is a band with two holes; the eyes lie over it.
			card:Line(
				{ { x - 0.52, y + 0.05 }, { x, y + 0.1 }, { x + 0.52, y + 0.05 } },
				{ 0.12, 0.3, 0.12 },
				cape,
				3
			)
			card:Line({ { x - 0.5, y + 0.08 }, { x - 0.78, y + 0.2 } }, { 0.12, 0.03 }, cape, 1)
			for side = -1, 1, 2 do
				if how == "sleep" or how == "sulk" then
					card:Line(
						{ { x + side * 0.21 - 0.1, y + 0.14 }, { x + side * 0.21 + 0.1, y } },
						0.06,
						K.ink,
						1
					)
					card:Line(
						{ { x + side * 0.21 - 0.1, y }, { x + side * 0.21 + 0.1, y + 0.14 } },
						0.06,
						K.ink,
						1
					)
				else
					card:Fill(oval(x + side * 0.21, y + 0.06, 0.13, 0.12), K.white)
					card:Fill(oval(x + side * 0.21, y + 0.05, 0.07, 0.08), K.ink)
				end
			end
		end
		if step == "flat" then
			-- That was not in the manual.
			rim(
				card,
				soft({ { 0.1, 0.1 }, { 1.2, 0.08 }, { 1.7, 0.3 }, { 1.2, 0.62 }, { 0.3, 0.7 } }, 4),
				cape,
				0.08
			)
			rim(card, oval(0.35, 0.34, 0.5, 0.28), coat, 0.08)
			head(-0.5, 0.46, "sulk")
			for i = 0, 2 do
				local a = 0.5 + i * 1.05
				local star = Brush.star(-0.5 + 0.85 * cos(a), 1.02 + 0.3 * sin(a), 0.19, 0.4, 5)
				card:Rim(star, 0.05, K.ink)
				card:Fill(star, K.yellow)
			end
			return
		end
		if step == "land" then
			rim(
				card,
				soft({
					{ -0.2, 0.7 },
					{ 0.4, 0.9 },
					{ 1.5, 1.1 },
					{ 1.3, 0.72 },
					{ 1.45, 0.4 },
					{ 0.9, 0.3 },
					{ 0.2, 0.1 },
				}, 4),
				cape,
				0.08
			)
			card:Line({ { 0.2, 0.4 }, { 0.56, 0.44 }, { 0.6, 0.08 } }, 0.24, K.ink, 2)
			card:Line({ { 0.2, 0.4 }, { 0.56, 0.44 }, { 0.6, 0.1 } }, 0.13, coat, 2)
			card:Line({ { -0.2, 0.42 }, { -0.62, 0.12 } }, 0.24, K.ink, 1)
			card:Line({ { -0.2, 0.42 }, { -0.62, 0.12 } }, 0.13, coat, 1)
			card:Fill(oval(-0.66, 0.12, 0.17, 0.14), K.ink)
			card:Fill(oval(-0.66, 0.13, 0.11, 0.09), coat)
			rim(card, oval(0, 0.42, 0.36, 0.32), coat, 0.08)
			head(-0.1, 1.0, mood)
			return
		end
		local lift = if step == 1 then 0.1 else -0.1
		rim(
			card,
			soft({
				{ -0.24, 0.82 },
				{ 0.24, 0.82 },
				{ 0.72, 0.5 + lift },
				{ 0.92, 0.12 + lift },
				{ 0.46, 0.2 },
				{ 0, 0.08 },
				{ -0.46, 0.2 },
				{ -0.92, 0.12 - lift },
				{ -0.72, 0.5 - lift },
			}, 4),
			cape,
			0.08
		)
		for side = -1, 1, 2 do
			local up = max(0, side * lift)
			card:Line({ { side * 0.16, 0.34 }, { side * 0.2, 0.09 + up } }, 0.13, K.ink, 1)
			card:Fill(oval(side * 0.25, 0.08 + up, 0.17, 0.09), K.ink)
		end
		rim(card, oval(0, 0.5, 0.36, 0.34), coat, 0.08)
		card:Fill(Brush.star(0, 0.52, 0.17, 0.42, 5), K.white)
		-- Hands on the hips.
		for side = -1, 1, 2 do
			card:Line({ { side * 0.28, 0.66 }, { side * 0.62, 0.58 }, { side * 0.34, 0.4 } }, 0.11, K.ink, 2)
		end
		head(0, 1.18, mood)
	end)
end

-- ─── The landing ─────────────────────────────────────────────────────────────────────

function Comics.crater(kit: Any, mended: boolean): Any
	return make(kit, "crater" .. tostring(mended), function(card)
		-- Cracks to all sides.
		for i = 0, 8 do
			local a = i / 9 * 2 * pi + 0.3 * hash(i, 1)
			local r = 1.2 + 0.7 * hash(i, 2)
			local b = a + 0.16 * (if i % 2 == 0 then 1 else -1)
			card:Line({
				{ 0.7 * cos(a), 0.7 * sin(a) },
				{ 0.98 * cos(b), 0.98 * sin(b) },
				{ r * cos(a), r * sin(a) },
			}, { 0.14, 0.1, 0.02 }, 0x3A3340, 1)
		end
		local points = {}
		for i = 0, 13 do
			local a = i / 14 * 2 * pi
			local r = 0.92 + 0.09 * (if i % 2 == 0 then 1 else -1) + 0.05 * hash(i, 3)
			points[i + 1] = { r * cos(a), r * sin(a) }
		end
		local path = soft(points, 1)
		card:Rim(path, 0.1, K.ink)
		card:Fill(path, 0xB8A690)
		card:Fill(oval(0, 0.04, 0.72, 0.68), 0x7A6A66)
		card:Fill(oval(0, 0.08, 0.52, 0.46), 0x4E4450)
		if mended then
			for i, p in { { -0.9, -0.62, 0.6 }, { 1.0, -0.4, -0.5 }, { 0.15, -1.05, 0.12 } } do
				local ca, sa = cos(p[3]), sin(p[3])
				local function quad(l: number, h: number): { number }
					local out = {}
					for _, q in { { -l, -h }, { l, -h }, { l, h }, { -l, h } } do
						table.insert(out, p[1] + q[1] * ca - q[2] * sa)
						table.insert(out, p[2] + q[1] * sa + q[2] * ca)
					end
					return out
				end
				card:Fill(quad(0.5, 0.2), K.ink)
				card:Fill(quad(0.44, 0.14), 0xFFC9A0)
				card:Fill(quad(0.15, 0.14), if i == 2 then 0xFFE4C8 else 0xFFF0E0)
			end
		end
		card.shape:Turn(90, 0, 0)
	end)
end

function Comics.cone(kit: Any): Any
	return make(kit, "cone", function(card, w)
		rim(card, Pals.box(-0.62, 0, 0.62, 0.24, 0.08), K.orange, 0.08)
		local path = soft({ { -0.44, 0.2 }, { 0.44, 0.2 }, { 0.14, 1.56 }, { 0, 1.64 }, { -0.14, 1.56 } }, 2)
		rim(card, path, K.orange, 0.08)
		card:Fill({ -0.34, 0.62, 0.34, 0.62, 0.26, 0.98, -0.26, 0.98 }, K.white)
		card:Fill({ -0.2, 1.24, 0.2, 1.24, 0.15, 1.44, -0.15, 1.44 }, K.white)
		Pals.face(card, w, { x = 0, y = 0.82, size = 0.28, mood = "smile", ink = K.ink, cheek = false })
	end)
end

function Comics.sweeper(kit: Any, step: number, mood: string): Any
	return make(kit, "sweeper" .. step .. mood, function(card, w)
		local lean = if step == 1 then 0.2 else -0.2
		-- The broom goes to and fro.
		card:Line({ { 0.6 + lean * 0.4, 1.9 }, { 0.92 - lean, 0.4 } }, 0.19, K.ink, 1)
		card:Line({ { 0.6 + lean * 0.4, 1.86 }, { 0.92 - lean, 0.42 } }, 0.09, 0xE0A860, 1)
		local u = 0.94 - lean
		rim(
			card,
			{ u - 0.2, 0.46, u + 0.2, 0.46, u + 0.42 - lean * 0.5, 0.02, u - 0.42 - lean * 0.5, 0.02 },
			0xFFD87A,
			0.07
		)
		for i = -1, 1 do
			card:Line({ { u + i * 0.1, 0.42 }, { u + i * 0.24 - lean * 0.5, 0.06 } }, 0.04, 0xC88A2A, 1)
		end
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.24, 0.09, 0.22, 0.12), K.ink)
			card:Fill(oval(side * 0.24, 0.1, 0.15, 0.07), 0x5A4A6A)
		end
		rim(
			card,
			soft({
				{ -0.42, 0.14 },
				{ 0.42, 0.14 },
				{ 0.44, 0.7 },
				{ 0.26, 1.06 },
				{ -0.26, 1.06 },
				{ -0.44, 0.7 },
			}, 4),
			0xFF9A2E,
			0.08
		)
		card:Fill(box(-0.38, 0.42, 0.38, 0.54), 0xFFF29A)
		card:Fill(box(-0.38, 0.72, 0.36, 0.82), 0xFFF29A)
		card:Line({ { 0.28, 0.9 }, { 0.66 + lean * 0.2, 1.1 } }, 0.15, K.ink, 1)
		Pals.head(
			card,
			w,
			{ kind = "mouse", x = 0, y = 1.5, size = 0.55, mood = mood, coat = 0xC4BED0, ink = K.ink }
		)
		-- Safety first.
		rim(
			card,
			soft({ { -0.5, 1.78 }, { -0.4, 2.12 }, { 0, 2.28 }, { 0.4, 2.12 }, { 0.5, 1.78 } }, 4),
			K.yellow,
			0.08
		)
		rim(card, Pals.box(-0.62, 1.7, 0.62, 1.84, 0.06), K.yellow, 0.07)
		card:Fill(box(-0.07, 1.86, 0.07, 2.22), K.white)
	end)
end

-- ─── Before the picture ──────────────────────────────────────────────────────────────

function Comics.leaf(kit: Any): Any
	return make(kit, "leaf", function(card, w)
		card:Fill(box(-1.95, -1.2, 2.1, 1.2), K.ink)
		card:Fill(box(-1.93, -1.2, 2.1, 1.2), K.paper)
		-- Panels nobody has read yet.
		for _, p in
			{
				{ -1.05, 0.14, 0.2, 0.96, K.pale },
				{ 0.32, 0.14, 1.8, 0.96, K.grey },
				{ -1.05, -0.96, 0.75, 0.02, K.white },
				{ 0.87, -0.96, 1.8, 0.02, K.dark },
			}
		do
			card:Fill(box(p[1] - 0.02, p[2] - 0.02, p[3] + 0.02, p[4] + 0.02), K.ink)
			card:Fill(box(p[1], p[2], p[3], p[4]), p[5])
		end
		dots(card, 0.38, 0.2, 1.76, 0.9, 0.11, K.dark, function(s)
			return 0.045 * (1 - s)
		end)
		card:Fill(oval(-0.42, 0.52, 0.27, 0.27), K.ink)
		card:Fill(oval(-0.42, 0.52, 0.245, 0.245), K.white)
		card:Fill(Brush.star(1.34, -0.46, 0.34, 0.45, 8), K.white)
		card:Fill(oval(-0.3, -0.36, 0.3, 0.26), K.grey)
		Pals.face(card, w, { x = -0.3, y = -0.34, size = 0.24, mood = "grr", ink = K.ink, cheek = false })
		for i = 0, 5 do
			card:Fill({ -0.05 + 0.12 * i, -0.06, 0.02 + 0.12 * i, -0.06, 0.06 + 0.06 * i, -0.24 }, K.ink)
		end
		-- It rolls up where it is held.
		for i, tone in { K.grey, K.pale, K.white, K.paper, K.pale } do
			card:Fill(box(-1.93 + 0.12 * (i - 1), -1.2, -1.93 + 0.12 * i, 1.2), tone)
		end
		card:Fill(box(-1.34, -1.2, -1.3, 1.2), K.mid)
		card:Fill(box(-1.3, -1.2, -1.2, 1.2), K.pale)
	end)
end

function Comics.flood(kit: Any): Any
	return make(kit, "flood", function(card)
		for i, tone in { 0x1EA8E8, 0xF23A8C, K.yellow, 0xFFF4B0 } do
			local r = 1 - 0.17 * (i - 1)
			local path = {}
			for q = 0, 35 do
				local a = q / 36 * 2 * pi
				local own = r * (1 + 0.035 * (if q % 2 == 0 then 1 else -1))
				table.insert(path, own * cos(a))
				table.insert(path, own * sin(a))
			end
			card:Fill(path, tone)
			-- Dots run before it.
			for q = 0, 27 do
				local a = (q + 0.5 * (i % 2)) / 28 * 2 * pi
				card:Fill(oval(r * 1.075 * cos(a), r * 1.075 * sin(a), 0.022, 0.022), tone)
			end
		end
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Comics.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "comics.room" .. kind, function(w)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = 46, sides = 40 })
		if kind == 1 then
			local rows: { any } = { { -84, 0xE8E2D2 } }
			for up = -60, 84, 12 do
				table.insert(rows, { up, K.paper })
			end
			table.insert(rows, { 90, 0xE8E2D2 })
			room:Wall(rows)
			return room.shape
		end
		local rows: { any } = { { -84, 0xC8261E }, { -40, K.red } }
		for up = -30, 84, 6 do
			table.insert(rows, {
				up,
				if up < 24
					then mix(K.red, 0xFF9A1E, (up + 30) / 54)
					else mix(0xFF9A1E, 0x1E6A98, min((up - 24) / 54, 1)),
			})
		end
		table.insert(rows, { 90, 0x1E6A98 })
		room:Wall(rows)
		-- Sun of ink and paper: every second ray.
		local cu, cv = 180, 14
		for i = 0, 23 do
			local a = i / 24 * 2 * pi
			local ca, sa = cos(a), sin(a)
			local far = 66
			if sa > 0 then
				far = min(far, (84 - cv) / sa)
			end
			local wide = 1.2 + 6.2 * far / 66
			room:Beam(
				{ cu + 9 * ca, cv + 9 * sa },
				{ cu + far * ca, cv + far * sa },
				2.0,
				wide * 1.5,
				0xFFF4C0,
				if sa > 0.3 then 0x5CC0E0 else K.yellow,
				0.2
			)
		end
		-- Printed dots, larger to the edge.
		for row = 0, 11 do
			for q = 0, 26 do
				local u, v = 96 + q * 6.4 + 3.2 * (row % 2), -34 + row * 9.4
				local far = math.sqrt(((u - cu) / 1.3) ^ 2 + (v - cv) ^ 2)
				local r = 0.3 + 0.02 * far
				if far > 26 and v < 80 then
					room:Draw(
						{ -r, 0, 0, -r, r, 0, 0, r },
						u,
						v,
						if v > 30 then 0x0F4A66 elseif far > 44 then K.red else K.orange,
						0.5
					)
				end
			end
		end
		return room.shape
	end, Room.PLAIN)
end

return Comics
