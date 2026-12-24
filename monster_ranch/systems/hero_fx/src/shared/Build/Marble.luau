--!native
--[[
	Marble: a museum after closing time, and what it thinks of that (set laurel).

		Marble.statue(kit, who, pose) -> thing      cat bear duck on a plinth, stands on the origin, about 5 high:
		                                    "noble" (as by day) "dance" "dance2" "caught" (somebody has a light)
		Marble.plinth(kit) -> thing         for one more: 1.7 to each side, 1.5 high
		Marble.guard(kit, how) -> thing     a frog with a cap and a moustache, 3.4 high: 1 2 (walks to the left) "nose" (looks very
		                                    closely, to the left) "still" (is a statue) "party" "party2"
		Marble.beam(kit) -> thing           the light of his torch: from the origin to the left, 12 long
		Marble.lion(kit, awake) -> thing    a very large head, 3 to each side, its middle at the origin
		Marble.hand(kit, "back"|"front") -> thing       a hand that holds somebody: 3 to each side, the palm at v = 0
		Marble.wing(kit, side, 1|2) -> thing            a golden branch, from the origin to the right (-1: left), 5.6 long
		Marble.wreath(kit) -> thing         one unit round, open above
		Marble.pigeon(kit, how) -> thing    "sit" "oh" "sleep" "fly" "fly2", stands on the origin, 1.1 high
		Marble.block(kit, 1..3) -> thing    a block, half a duck, a duck: 6 high
		Marble.artist(kit, step 1|2, mood) -> thing     a mouse with a beret, a hammer and a chisel, 2.3 high
				Marble.column(kit) -> thing         a small one, 1.5 high
		Marble.ball(kit) -> thing           a mirror ball on its string, one unit round, its middle at the origin
		Marble.glint(kit, 1..4) -> thing    what it throws on the wall, one unit round
		Marble.night(kit) -> thing          before the picture: nothing, 2.1 to each side
		Marble.eyes(kit, 1..3, open) -> thing           two eyes, 0.3 wide: round, of a cat, tired
		Marble.room(kit, 1 the hall by night|2 gold) -> thing
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, rad = math.sin, math.cos, math.pi, math.floor, math.rad
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Marble = {}

local K = {
	ink = 0x2A2438,
	white = 0xFFFFFF,
	stone = 0xF3F0EE,
	shade = 0xD2CEDC,
	deep = 0xA29DB8,
	gold = 0xFFC83A,
	pale = 0xFFEB9A,
	dark = 0xC4851C,
}

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 37.9 + n * 71.3) * 5381.7
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "marble." .. key, function(w)
		local card = Toon.card(w)
		fn(card, w, w.Colour.mix)
		return card.shape
	end, CARD)
end
local function rim(card: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.09, K.ink)
	card:Fill(path, colour)
end
local function limb(card: Any, points: { Any }, wide: number, colour: number)
	card:Line(points, wide + 0.16, K.ink, 4)
	card:Line(points, wide, colour, 4)
	local last = points[#points]
	card:Fill(oval(last[1], last[2], wide * 0.72 + 0.07, wide * 0.72 + 0.07), K.ink)
	card:Fill(oval(last[1], last[2], wide * 0.72, wide * 0.72), colour)
end
-- Where it was mended, with gold.
local function crack(card: Any, points: { Any }, wide: number?)
	local w = wide or 0.09
	card:Line(points, { w, w * 0.9, w * 0.3 }, K.gold, 1)
end

-- ─── Those who stand there ───────────────────────────────────────────────────────────

local function plinth(card: Any, half: number, high: number)
	rim(card, box(-half, 0, half, 0.3), K.shade)
	rim(card, box(-half + 0.2, 0.26, half - 0.2, high - 0.24), K.stone)
	card:Fill(box(half - 0.62, 0.3, half - 0.22, high - 0.26), K.shade)
	rim(card, box(-half + 0.04, high - 0.3, half - 0.04, high), K.stone)
	card:Fill(box(-half + 0.08, high - 0.28, half - 0.08, high - 0.18), K.shade)
	rim(card, Pals.box(-0.5, high * 0.36, 0.5, high * 0.36 + 0.34, 0.06), K.gold, 0.05)
	card:Fill(box(-0.32, high * 0.36 + 0.14, 0.32, high * 0.36 + 0.2), K.dark)
end

function Marble.plinth(kit: Any): Any
	return make(kit, "plinth", function(card)
		plinth(card, 1.7, 1.5)
		crack(card, { { -1.4, 1.1 }, { -1.05, 0.8 }, { -1.15, 0.45 } })
	end)
end

local WIDE = { cat = 0.72, bear = 0.98, duck = 0.8 }
local TALL = { cat = 1.75, bear = 1.8, duck = 1.4 }

local function hat(card: Any, x: number, y: number, tone: number)
	local path = { x - 0.32, y, x + 0.34, y + 0.06, x + 0.06, y + 0.86 }
	rim(card, path, tone, 0.07)
	card:Fill({ x - 0.2, y + 0.28, x + 0.24, y + 0.32, x + 0.18, y + 0.5, x - 0.12, y + 0.46 }, 0xFFF4C0)
	card:Fill(oval(x + 0.06, y + 0.88, 0.13, 0.13), K.ink)
	card:Fill(oval(x + 0.06, y + 0.88, 0.08, 0.08), 0xFFF4C0)
end

function Marble.statue(kit: Any, who: string, pose: string): Any
	return make(kit, "statue" .. who .. pose, function(card, w)
		local B = 1.3
		plinth(card, 1.35, B)
		local wide, tall = WIDE[who], TALL[who]
		local top = B + tall
		local party = pose ~= "noble"
		local lean = if pose == "dance"
			then 0.26
			elseif pose == "dance2" then -0.26
			elseif pose == "caught" then 0.12
			else 0
		-- One leg is free.
		local kick = if pose == "dance"
			then 1
			elseif pose == "dance2" then -1
			elseif pose == "caught" then 1
			else 0
		for side = -1, 1, 2 do
			local out = if kick == side then 0.75 else 0.04
			local up = if kick == side then 0.34 else 0
			limb(card, {
				{ side * wide * 0.42 + lean * 0.3, B + 0.55 },
				{ side * (wide * 0.46 + out), B + 0.14 + up },
			}, 0.3, K.shade)
		end
		-- The arm behind.
		local a0, a1 = { -wide * 0.8 + lean, top - 0.34 }, { wide * 0.8 + lean, top - 0.34 }
		local left, right
		if pose == "noble" then
			if who == "cat" then
				left, right =
					{ a0, { -1.5, top + 0.1 }, { -1.55, top + 1.1 } },
					{ a1, { 1.3, top - 0.7 }, { 1.0, top - 1.3 } }
			elseif who == "bear" then
				left, right =
					{ a0, { -1.5, top - 0.9 }, { -0.75, top - 1.05 } },
					{ a1, { 1.35, top - 0.8 }, { 0.5, top - 0.02 } }
			else
				left, right =
					{ a0, { -1.2, top - 0.8 }, { -0.8, top - 1.1 } },
					{ a1, { 1.4, top }, { 1.75, top + 0.9 } }
			end
		elseif pose == "dance" then
			left, right =
				{ a0, { -1.5, top + 0.2 }, { -1.3, top + 1.0 } },
				{ a1, { 1.6, top - 0.1 }, { 2.0, top + 0.6 } }
		elseif pose == "dance2" then
			left, right =
				{ a0, { -1.6, top - 0.1 }, { -2.0, top + 0.6 } },
				{ a1, { 1.5, top + 0.2 }, { 1.3, top + 1.0 } }
		else
			left, right =
				{ a0, { -1.6, top - 0.1 }, { -1.9, top - 0.9 } }, { a1, { 1.6, top }, { 1.7, top + 0.95 } }
		end
		limb(card, left, 0.26, K.shade)
		-- The toga.
		local cloth = soft({
			{ -wide * 0.72 + lean, top },
			{ -wide - 0.05 + lean * 0.7, top - 0.7 },
			{ -wide * 1.1, B + 0.42 },
			{ -wide * 0.5, B + 0.3 },
			{ wide * 0.5, B + 0.34 },
			{ wide * 1.1, B + 0.46 },
			{ wide + 0.05 + lean * 0.7, top - 0.7 },
			{ wide * 0.72 + lean, top },
			{ lean, top + 0.1 },
		}, 4)
		rim(card, cloth, K.stone)
		card:Fill(
			soft({
				{ wide * 0.4 + lean, top - 0.1 },
				{ wide * 0.66 + lean, top - 0.2 },
				{ wide * 0.94, B + 0.6 },
				{ wide * 0.4, B + 0.46 },
			}, 4),
			K.shade
		)
		for i = 0, 2 do
			card:Line({
				{ -wide * 0.6 + lean + i * 0.12, top - 0.2 },
				{ i * 0.22 - 0.1 + lean * 0.5, top - 0.9 },
				{ wide * (0.2 + 0.28 * i), B + 0.6 },
			}, { 0.03, 0.07, 0.03 }, K.deep, 4)
		end
		crack(card, { { -wide * 0.7, B + 0.95 }, { -wide * 0.3, B + 0.8 }, { -wide * 0.42, B + 0.5 } })
		limb(card, right, 0.26, K.stone)
		-- What they hold.
		if pose == "noble" then
			if who == "cat" then
				rim(card, oval(-1.55, top + 1.36, 0.56, 0.5), K.shade, 0.08)
				card:Fill(oval(-1.6, top + 1.4, 0.36, 0.31), K.stone)
			elseif who == "duck" then
				rim(card, Pals.box(1.45, top + 0.98, 2.05, top + 1.24, 0.1), K.stone, 0.07)
			end
		elseif who == "cat" then
			local h = if pose == "dance" then left[3] else right[3]
			rim(card, {
				h[1] - 0.24,
				h[2] + 0.62,
				h[1] + 0.3,
				h[2] + 0.62,
				h[1] + 0.2,
				h[2] + 0.02,
				h[1] - 0.14,
				h[2] + 0.02,
			}, 0xFF8CBC, 0.07)
			card:Line({ { h[1] + 0.06, h[2] + 0.4 }, { h[1] + 0.34, h[2] + 1.0 } }, 0.08, 0x46B4F0, 1)
		elseif who == "bear" then
			local h = if pose == "dance" then right[3] else if pose == "dance2" then left[3] else right[3]
			card:Line({ { h[1], h[2] }, { h[1] + 0.1, h[2] + 0.8 } }, 0.05, K.ink, 1)
			rim(card, oval(h[1] + 0.12, h[2] + 1.3, 0.46, 0.54), 0xFF5A5A, 0.07)
			card:Fill(oval(h[1] - 0.04, h[2] + 1.48, 0.1, 0.14), 0xFFC0B0)
		else
			local h = if pose == "dance2" then left[3] else right[3]
			rim(card, {
				h[1] - 0.06,
				h[2] - 0.05,
				h[1] + 0.1,
				h[2] - 0.05,
				h[1] + 0.36,
				h[2] + 0.9,
				h[1] - 0.3,
				h[2] + 0.9,
			}, K.gold, 0.07)
			card:Fill(oval(h[1] + 0.03, h[2] + 0.9, 0.3, 0.1), K.dark)
		end
		-- The head.
		local hx, hy = lean * 1.5, top + 0.62
		local size = if who == "bear" then 0.86 elseif who == "duck" then 0.78 else 0.8
		Pals.head(card, w, {
			kind = who,
			x = hx,
			y = hy,
			size = size,
			mood = if pose == "noble" then "sleep" elseif pose == "caught" then "oh" else "happy",
			coat = K.stone,
			ink = K.ink,
		})
		if party then
			hat(card, hx + 0.1, hy + size * 0.72, ({ cat = 0x46B4F0, bear = 0xFFC83A, duck = 0xFF6AA8 })[who])
		else
			-- Leaves, as they had them then.
			for side = -1, 1, 2 do
				for i = 0, 2 do
					local a = rad(66 - 26 * i)
					card:Fill(
						oval(
							hx + side * size * 0.86 * cos(a),
							hy + size * 0.86 * sin(a),
							0.2,
							0.1,
							side * (0.5 + 0.4 * i)
						),
						K.ink
					)
					card:Fill(
						oval(
							hx + side * size * 0.86 * cos(a),
							hy + size * 0.86 * sin(a),
							0.15,
							0.06,
							side * (0.5 + 0.4 * i)
						),
						K.gold
					)
				end
			end
		end
	end)
end

-- ─── He who has the light ────────────────────────────────────────────────────────────

function Marble.guard(kit: Any, how: any): Any
	return make(kit, "guard" .. how, function(card, w)
		local coat, cloth, shade = 0x7AC45A, 0x2E4A9A, 0x1E3270
		local still = how == "still"
		local party = how == "party" or how == "party2"
		local nose = how == "nose"
		local lean = if nose then -0.55 elseif how == "party" then 0.24 elseif how == "party2" then -0.24 else 0
		for side = -1, 1, 2 do
			local out, up = side * 0.36, 0
			if how == 1 then
				out, up = side * 0.36 - 0.1, if side < 0 then 0.24 else 0
			elseif how == 2 then
				out, up = side * 0.36 - 0.1, if side > 0 then 0.24 else 0
			elseif party then
				up = if (how == "party") == (side > 0) then 0.4 else 0
			end
			card:Line({ { side * 0.3, 0.9 }, { out, 0.16 + up } }, 0.4, K.ink, 1)
			card:Line({ { side * 0.3, 0.9 }, { out, 0.2 + up } }, 0.26, shade, 1)
			rim(
				card,
				soft({
					{ out - 0.38, 0.0 + up },
					{ out + 0.2, 0.0 + up },
					{ out + 0.2, 0.28 + up },
					{ out - 0.16, 0.28 + up },
				}, 3),
				K.ink,
				0.04
			)
		end
		local top = 2.0
		-- The arm that has nothing to do.
		if party then
			limb(card, { { 0.6 + lean, 1.8 }, { 1.2 + lean, 2.0 }, { 1.4 + lean, 2.7 } }, 0.24, coat)
		elseif still then
			limb(card, { { 0.6, 1.8 }, { 1.2, 2.1 }, { 1.1, 3.0 } }, 0.24, coat)
		else
			limb(
				card,
				{ { 0.62 + lean, 1.8 }, { 1.02 + lean * 0.6, 1.2 }, { 0.62 + lean * 0.4, 0.98 } },
				0.24,
				coat
			)
		end
		rim(
			card,
			soft({
				{ -0.7, 0.7 },
				{ 0.7, 0.7 },
				{ 0.82 + lean * 0.5, 1.4 },
				{ 0.5 + lean, top + 0.1 },
				{ -0.5 + lean, top + 0.1 },
				{ -0.82 + lean * 0.5, 1.4 },
			}, 4),
			cloth
		)
		card:Fill(
			soft({
				{ 0.3 + lean * 0.4, 0.8 },
				{ 0.62, 0.8 },
				{ 0.72 + lean * 0.5, 1.4 },
				{ 0.42 + lean, top - 0.1 },
				{ 0.3 + lean, 1.6 },
			}, 3),
			shade
		)
		card:Fill(box(-0.76, 0.86, 0.76, 1.02), K.ink)
		rim(card, box(-0.16, 0.82, 0.16, 1.06), K.gold, 0.04)
		for i = 0, 1 do
			card:Fill(oval(lean * (0.5 + 0.3 * i), 1.28 + i * 0.34, 0.07, 0.07), K.gold)
		end
		card:Fill(Brush.star(0.4 + lean * 0.8, 1.66, 0.16, 0.45, 5), K.gold)
		local hx, hy = lean * 1.9, top + 0.52
		local mood = if party then "happy" elseif still then "sleep" elseif nose then "sulk" else "smile"
		Pals.head(
			card,
			w,
			{ kind = "frog", x = hx, y = hy, size = 0.72, mood = mood, coat = coat, ink = K.ink }
		)
		if nose then
			-- Very closely.
			for side = -1, 1, 2 do
				card:Fill(oval(hx + side * 0.36, hy + 0.12, 0.3, 0.32), K.ink)
				card:Fill(oval(hx + side * 0.36, hy + 0.12, 0.24, 0.26), K.white)
				card:Fill(oval(hx + side * 0.36 - 0.1, hy + 0.08, 0.1, 0.13), K.ink)
			end
		end
		-- The moustache came with the job.
		for side = -1, 1, 2 do
			card:Line(
				{ { hx, hy - 0.2 }, { hx + side * 0.3, hy - 0.32 }, { hx + side * 0.58, hy - 0.16 } },
				{ 0.2, 0.17, 0.05 },
				0x7A5030,
				4
			)
		end
		if still then
			for side = -1, 1, 2 do
				for i = 0, 2 do
					local a = rad(74 - 26 * i)
					card:Fill(
						oval(
							hx + side * 0.7 * cos(a),
							hy + 0.12 + 0.68 * sin(a),
							0.2,
							0.1,
							side * (0.5 + 0.4 * i)
						),
						K.ink
					)
					card:Fill(
						oval(
							hx + side * 0.7 * cos(a),
							hy + 0.12 + 0.68 * sin(a),
							0.15,
							0.06,
							side * (0.5 + 0.4 * i)
						),
						K.gold
					)
				end
			end
		else
			local tilt = if party then 0.16 else 0
			rim(
				card,
				soft({
					{ hx - 0.56, hy + 0.62 },
					{ hx - 0.66 + tilt, hy + 0.98 },
					{ hx + tilt, hy + 1.16 + tilt },
					{ hx + 0.66 + tilt, hy + 0.98 + tilt },
					{ hx + 0.56, hy + 0.62 + tilt },
				}, 4),
				cloth,
				0.08
			)
			card:Fill({
				hx - 0.54,
				hy + 0.6,
				hx + 0.54,
				hy + 0.6 + tilt,
				hx + 0.54,
				hy + 0.72 + tilt,
				hx - 0.54,
				hy + 0.72,
			}, K.gold)
			rim(
				card,
				soft({
					{ hx - 0.62, hy + 0.6 },
					{ hx - 0.2, hy + 0.46 },
					{ hx + 0.4, hy + 0.52 },
					{ hx + 0.58, hy + 0.62 + tilt },
				}, 4),
				K.ink,
				0.02
			)
		end
		-- The torch, or what he holds instead.
		if party then
			limb(card, { { -0.6 + lean, 1.8 }, { -1.2 + lean, 2.0 }, { -1.4 + lean, 2.7 } }, 0.24, coat)
		elseif still then
			limb(card, { { -0.6, 1.8 }, { -1.1, 1.4 }, { -0.7, 0.98 } }, 0.24, coat)
		else
			local tx, ty = -1.15 + lean * 0.5, 1.5
			limb(card, { { -0.6 + lean, 1.76 }, { -0.8 + lean * 0.6, 1.36 }, { tx, ty } }, 0.24, coat)
			rim(card, {
				tx + 0.3,
				ty - 0.13,
				tx + 0.3,
				ty + 0.13,
				tx - 0.2,
				ty + 0.13,
				tx - 0.46,
				ty + 0.3,
				tx - 0.46,
				ty - 0.3,
				tx - 0.2,
				ty - 0.13,
			}, 0x5A5A6A, 0.06)
			card:Fill(oval(tx - 0.47, ty, 0.1, 0.27), 0xFFF6C0)
		end
	end)
end

function Marble.beam(kit: Any): Any
	return make(kit, "beam", function(card, _, mix)
		for i, tone in
			{ mix(0x39407A, 0xFFE9A0, 0.22), mix(0x39407A, 0xFFE9A0, 0.42), mix(0x39407A, 0xFFE9A0, 0.66) }
		do
			local k = 1 - 0.27 * (i - 1)
			local path = { 0, -0.24 * k, 0, 0.24 * k }
			for q = 0, 10 do
				local a = rad(90 + 18 * q)
				table.insert(path, -10.4 + 1.9 * k * cos(a))
				table.insert(path, 0.9 + 3.5 * k * sin(a))
			end
			card:Fill(path, tone)
		end
	end)
end

-- ─── Large ───────────────────────────────────────────────────────────────────────────

function Marble.lion(kit: Any, awake: boolean): Any
	return make(kit, "lion" .. tostring(awake), function(card)
		-- A mane, curl by curl.
		for ring = 1, 2 do
			local n, r, s =
				if ring == 1 then 15 else 13,
				if ring == 1 then 2.5 else 1.95,
				if ring == 1 then 0.62 else 0.56
			for i = 0, n - 1 do
				local a = (i + 0.5 * ring) / n * 2 * pi
				local u, v = r * cos(a), r * 0.96 * sin(a) + 0.1
				card:Fill(oval(u, v, s + 0.1, s + 0.1), K.ink)
				card:Fill(oval(u, v, s, s), if ring == 1 then K.shade else K.stone)
				local arc = {}
				for q = 0, 5 do
					local b = a + 1.2 + q * 0.95
					local k = s * (0.62 - 0.09 * q)
					arc[q + 1] = { u + k * cos(b), v + k * sin(b) }
				end
				card:Line(arc, { 0.05, 0.09, 0.05 }, K.deep, 2)
			end
		end
		for side = -1, 1, 2 do
			rim(card, oval(side * 1.24, 1.42, 0.46, 0.46), K.stone, 0.1)
			card:Fill(oval(side * 1.24, 1.38, 0.24, 0.24), K.deep)
		end
		local face = soft({
			{ -1.5, 0.5 },
			{ -1.1, 1.4 },
			{ 0, 1.62 },
			{ 1.1, 1.4 },
			{ 1.5, 0.5 },
			{ 1.3, -0.7 },
			{ 0.7, -1.5 },
			{ 0, -1.66 },
			{ -0.7, -1.5 },
			{ -1.3, -0.7 },
		}, 4)
		rim(card, face, K.stone, 0.12)
		card:Fill(
			soft(
				{ { 0.9, 1.3 }, { 1.42, 0.5 }, { 1.24, -0.66 }, { 0.68, -1.4 }, { 0.9, -0.4 }, { 1.0, 0.5 } },
				4
			),
			K.shade
		)
		-- Nose.
		card:Fill(
			soft({ { -0.34, 0.7 }, { 0.34, 0.7 }, { 0.46, -0.24 }, { 0, -0.4 }, { -0.46, -0.24 } }, 4),
			K.shade
		)
		card:Fill(
			soft({ { -0.44, -0.12 }, { 0.44, -0.12 }, { 0.24, -0.46 }, { 0, -0.56 }, { -0.24, -0.46 } }, 4),
			K.ink
		)
		card:Fill(soft({ { -0.32, -0.16 }, { 0.3, -0.16 }, { 0.12, -0.3 }, { -0.12, -0.3 } }, 3), K.gold)
		for side = -1, 1, 2 do
			local u = side * 0.74
			if awake then
				card:Fill(
					soft({ { u - 0.42, 0.34 }, { u, 0.66 }, { u + 0.42, 0.34 }, { u, 0.12 } }, 4),
					K.ink
				)
				card:Fill(oval(u, 0.37, 0.24, 0.21), K.gold)
				card:Fill(oval(u, 0.37, 0.09, 0.17), K.ink)
				card:Fill(oval(u - 0.08, 0.46, 0.06, 0.06), K.white)
			else
				card:Line(
					{ { u - 0.4, 0.38 }, { u, 0.2 }, { u + 0.4, 0.38 } },
					{ 0.06, 0.14, 0.06 },
					K.ink,
					4
				)
			end
			card:Line(
				{ { side * 0.3, 0.76 }, { side * 0.8, 1.0 }, { side * 1.2, 0.76 } },
				{ 0.14, 0.2, 0.06 },
				K.ink,
				4
			)
			for i = 0, 2 do
				card:Fill(oval(side * (0.62 + 0.14 * (i % 2)), -0.52 - 0.16 * i, 0.045, 0.045), K.deep)
			end
		end
		if awake then
			local mouth = soft({
				{ -0.72, -0.64 },
				{ 0, -0.56 },
				{ 0.72, -0.64 },
				{ 0.56, -1.22 },
				{ 0, -1.44 },
				{ -0.56, -1.22 },
			}, 4)
			card:Fill(mouth, K.ink)
			card:Fill(oval(0, -1.2, 0.34, 0.18), 0xFF7A6A)
			for side = -1, 1, 2 do
				card:Fill({ side * 0.56, -0.66, side * 0.28, -0.62, side * 0.4, -0.98 }, K.white)
			end
		else
			card:Line({ { 0, -0.5 }, { 0, -0.74 } }, 0.08, K.ink, 1)
			card:Line(
				{ { -0.62, -0.72 }, { -0.3, -0.92 }, { 0, -0.74 }, { 0.3, -0.92 }, { 0.62, -0.72 } },
				{ 0.05, 0.1, 0.05 },
				K.ink,
				4
			)
		end
		crack(card, { { -1.36, 0.9 }, { -0.96, 0.6 }, { -1.1, 0.0 }, { -0.8, -0.3 } }, 0.13)
		crack(card, { { 0.2, 1.56 }, { 0.36, 1.2 }, { 0.12, 1.0 } }, 0.12)
		crack(card, { { 1.3, -0.4 }, { 1.0, -0.7 }, { 1.06, -1.1 } }, 0.12)
		crack(card, { { 2.6, 1.0 }, { 2.1, 0.8 }, { 1.9, 0.3 } }, 0.12)
		crack(card, { { -2.5, -0.9 }, { -2.0, -0.8 }, { -1.7, -1.3 } }, 0.12)
	end)
end

function Marble.hand(kit: Any, part: string): Any
	return make(kit, "hand" .. part, function(card)
		if part == "back" then
			-- Four fingers, behind her.
			for i = 0, 3 do
				local u = -2.2 + 1.3 * i
				local tip = 1.5 + 0.5 * sin((i + 0.6) * 0.95)
				rim(
					card,
					soft({
						{ u - 0.5, -0.5 },
						{ u - 0.58, tip - 0.6 },
						{ u - 0.4, tip },
						{ u, tip + 0.2 },
						{ u + 0.4, tip },
						{ u + 0.58, tip - 0.6 },
						{ u + 0.5, -0.5 },
					}, 4),
					K.stone,
					0.12
				)
				card:Fill(
					soft({
						{ u + 0.16, -0.4 },
						{ u + 0.24, tip - 0.6 },
						{ u + 0.16, tip - 0.1 },
						{ u + 0.44, tip - 0.5 },
						{ u + 0.42, -0.4 },
					}, 3),
					K.shade
				)
				card:Line(
					{ { u - 0.36, tip - 0.9 }, { u + 0.3, tip - 0.94 } },
					{ 0.03, 0.07, 0.03 },
					K.deep,
					2
				)
			end
			crack(card, { { -1.2, 1.5 }, { -0.9, 1.1 }, { -1.1, 0.6 } }, 0.12)
			return
		end
		local palm = soft({
			{ -2.9, 0.1 },
			{ -1.6, -0.24 },
			{ 0, -0.3 },
			{ 1.6, -0.2 },
			{ 2.5, 0.3 },
			{ 3.1, 1.1 },
			{ 3.5, 0.9 },
			{ 3.3, 0.0 },
			{ 2.5, -1.2 },
			{ 1.4, -2.0 },
			{ 1.3, -3.4 },
			{ 1.4, -6.0 },
			{ -1.4, -6.0 },
			{ -1.3, -3.4 },
			{ -1.6, -2.0 },
			{ -2.6, -1.2 },
		}, 4)
		rim(card, palm, K.stone, 0.12)
		card:Fill(
			soft({
				{ 2.4, 0.1 },
				{ 3.1, 0.8 },
				{ 2.4, -1.1 },
				{ 1.2, -2.0 },
				{ 1.1, -5.9 },
				{ 0.5, -5.9 },
				{ 0.5, -2.2 },
				{ 1.5, -1.0 },
			}, 4),
			K.shade
		)
		card:Line({ { -2.0, -0.7 }, { 0, -1.1 }, { 1.7, -0.7 } }, { 0.04, 0.1, 0.04 }, K.deep, 4)
		card:Line({ { -1.2, -1.5 }, { 0, -1.7 }, { 0.9, -1.4 } }, { 0.04, 0.09, 0.04 }, K.deep, 4)
		crack(card, { { -2.2, -0.2 }, { -1.6, -0.9 }, { -1.8, -1.4 }, { -1.1, -2.2 } }, 0.15)
		crack(card, { { 0.8, -0.3 }, { 0.5, -0.8 }, { 0.9, -1.3 } }, 0.13)
		crack(card, { { -0.6, -3.2 }, { -0.1, -3.9 }, { -0.5, -4.6 } }, 0.13)
	end)
end

-- ─── Gold ────────────────────────────────────────────────────────────────────────────

local function leaf(card: Any, u: number, v: number, turn: number, long: number, tone: number, line: number?)
	local ca, sa = cos(turn), sin(turn)
	local function at(points: { Any }): { number }
		local out = {}
		for _, p in points do
			table.insert(out, u + p[1] * long * ca - p[2] * long * sa)
			table.insert(out, v + p[1] * long * sa + p[2] * long * ca)
		end
		return out
	end
	local shape = { { 0, 0 }, { 0.3, 0.2 }, { 0.66, 0.19 }, { 1, 0 }, { 0.66, -0.19 }, { 0.3, -0.2 } }
	local path = at(shape)
	card:Rim(path, line or 0.08, K.ink)
	card:Fill(path, tone)
	card:Fill(
		at({ { 0.06, 0 }, { 0.34, 0.14 }, { 0.66, 0.12 }, { 0.92, 0 } }),
		if tone == K.gold then K.pale else K.gold
	)
end

function Marble.wing(kit: Any, side: number, step: number): Any
	return make(kit, "wing" .. side .. step, function(card)
		local s = if step == 1 then 0.05 else -0.05
		for branch = 1, 3 do
			local long = ({ 5.4, 4.4, 3.1 })[branch]
			local rise = ({ 0.95, 0.42, -0.24 })[branch] + s
			local function on(k: number): (number, number, number)
				-- It bends up, then down.
				local a = rise + 0.5 * (0.5 - k)
				return side * long * k * cos(a), long * k * sin(a) + 0.2, a - 0.3 * k
			end
			local stem = {}
			for q = 0, 6 do
				local u, v = on(q / 6)
				stem[q + 1] = { u, v }
			end
			card:Line(stem, { 0.24, 0.18, 0.06 }, K.ink, 2)
			card:Line(stem, { 0.13, 0.09, 0.02 }, K.dark, 2)
			local n = 6 - branch
			for q = 1, n do
				local k = q / (n + 0.35)
				local u, v, a = on(k)
				for way = -1, 1, 2 do
					local turn = a + way * 0.72
					leaf(
						card,
						u,
						v,
						if side > 0 then turn else pi - turn,
						1.32 - 0.1 * branch - 0.4 * k,
						if (q + way) % 4 < 2 then K.gold else K.dark
					)
				end
			end
			local u, v, a = on(1)
			leaf(card, u, v, if side > 0 then a else pi - a, 0.96, K.gold)
		end
	end)
end

function Marble.wreath(kit: Any): Any
	return make(kit, "wreath", function(card)
		for side = -1, 1, 2 do
			for i = 0, 8 do
				local a = rad(-90 + side * (6 + 16.5 * i))
				local out = if i % 2 == 0 then 1 else -1
				local along = a + side * pi / 2
				leaf(
					card,
					0.9 * cos(a),
					0.9 * sin(a),
					along - side * out * 0.5,
					0.42 - 0.012 * i,
					if out > 0 then K.gold else K.dark,
					0.03
				)
			end
		end
		for i = -1, 1, 2 do
			card:Line({ { 0, -0.92 }, { i * 0.2, -1.14 }, { i * 0.14, -1.3 } }, { 0.12, 0.1, 0.04 }, K.ink, 3)
			card:Line(
				{ { 0, -0.92 }, { i * 0.2, -1.14 }, { i * 0.14, -1.28 } },
				{ 0.08, 0.07, 0.02 },
				0x3E6AD8,
				3
			)
		end
	end)
end

-- ─── Those who come and go ───────────────────────────────────────────────────────────

function Marble.pigeon(kit: Any, how: string): Any
	return make(kit, "pigeon" .. how, function(card)
		local coat, dark, neck = 0x9AA6C4, 0x6A749A, 0x5AB89A
		local fly = how == "fly" or how == "fly2"
		local lift = if fly then 0.2 else 0
		if not fly then
			for side = -1, 1, 2 do
				card:Line({ { side * 0.14, 0.2 }, { side * 0.16, 0.04 } }, 0.09, 0xFF7A5A, 1)
				card:Line({ { side * 0.04, 0.04 }, { side * 0.3, 0.04 } }, 0.07, 0xFF7A5A, 1)
			end
		end
		if fly then
			local up = if how == "fly" then 0.62 else -0.28
			for side = -1, 1, 2 do
				rim(
					card,
					soft({
						{ side * 0.2, 0.62 },
						{ side * 0.7, 0.62 + up * 0.8 },
						{ side * 1.24, 0.6 + up },
						{ side * 1.06, 0.42 + up * 0.6 },
						{ side * 0.74, 0.34 + up * 0.3 },
						{ side * 0.24, 0.32 },
					}, 4),
					dark,
					0.07
				)
				card:Fill(
					soft({
						{ side * 0.3, 0.56 },
						{ side * 0.7, 0.56 + up * 0.7 },
						{ side * 0.9, 0.5 + up * 0.74 },
						{ side * 0.6, 0.4 + up * 0.3 },
					}, 3),
					coat
				)
			end
		end
		rim(
			card,
			soft({
				{ -0.36, 0.14 + lift },
				{ 0.36, 0.14 + lift },
				{ 0.48, 0.42 + lift },
				{ 0.24, 0.78 + lift },
				{ -0.24, 0.78 + lift },
				{ -0.48, 0.42 + lift },
			}, 4),
			coat,
			0.07
		)
		if not fly then
			for side = -1, 1, 2 do
				card:Fill(
					soft({
						{ side * 0.46, 0.5 },
						{ side * 0.36, 0.62 },
						{ side * 0.24, 0.4 },
						{ side * 0.32, 0.18 },
					}, 3),
					dark
				)
			end
		end
		card:Fill(oval(0, 0.7 + lift, 0.25, 0.14), neck)
		card:Fill(oval(0, 0.63 + lift, 0.21, 0.08), 0xB87AD8)
		local down = if how == "sleep" then -0.08 else 0
		rim(card, oval(0, 0.96 + lift + down, 0.29, 0.27), coat, 0.07)
		-- Eyes on both sides, and nothing between them.
		for side = -1, 1, 2 do
			local u, v = side * 0.17, 1.0 + lift + down
			if how == "sleep" then
				card:Line({ { u - 0.08, v }, { u, v - 0.05 }, { u + 0.08, v } }, 0.05, K.ink, 3)
			else
				local r = if how == "oh" then 0.13 else 0.105
				card:Fill(oval(u, v, r + 0.03, r + 0.03), K.ink)
				card:Fill(oval(u, v, r, r), 0xFFB04A)
				card:Fill(oval(u + side * 0.02, v, 0.045, 0.045), K.ink)
			end
		end
		card:Fill({ -0.08, 0.92 + lift + down, 0.08, 0.92 + lift + down, 0, 0.76 + lift + down }, K.ink)
		card:Fill({ -0.045, 0.9 + lift + down, 0.045, 0.9 + lift + down, 0, 0.8 + lift + down }, 0xFFF0D8)
	end)
end

-- ─── Work ────────────────────────────────────────────────────────────────────────────

function Marble.block(kit: Any, stage: number): Any
	return make(kit, "block" .. stage, function(card, w)
		local function duck(low: number)
			-- What the block wanted to be.
			rim(
				card,
				soft({
					{ -1.5, low },
					{ 1.5, low },
					{ 1.86, low + 1.2 },
					{ 1.2, low + 2.4 },
					{ -1.2, low + 2.4 },
					{ -1.86, low + 1.2 },
				}, 4),
				K.stone,
				0.12
			)
			card:Fill(
				soft({
					{ 0.8, low + 0.16 },
					{ 1.4, low + 0.1 },
					{ 1.7, low + 1.2 },
					{ 1.1, low + 2.2 },
					{ 1.1, low + 1.2 },
				}, 4),
				K.shade
			)
			for side = -1, 1, 2 do
				card:Line(
					{ { side * 1.5, low + 1.7 }, { side * 1.1, low + 0.9 }, { side * 0.6, low + 1.0 } },
					{ 0.06, 0.14, 0.05 },
					K.deep,
					4
				)
			end
			Pals.head(card, w, {
				kind = "duck",
				x = 0,
				y = low + 3.4,
				size = 1.4,
				mood = "smile",
				coat = K.stone,
				ink = K.ink,
			})
		end
		if stage == 3 then
			duck(0.0)
			return
		end
		if stage == 2 then
			duck(1.0)
		end
		local high = if stage == 1 then 5.8 else 2.3
		local path = if stage == 1
			then { -1.7, 0, 1.7, 0, 1.74, 5.6, 1.5, 5.8, -1.6, 5.76, -1.74, 5.4 }
			else {
				-1.7,
				0,
				1.7,
				0,
				1.74,
				1.8,
				1.2,
				2.3,
				0.7,
				1.9,
				0.1,
				2.2,
				-0.6,
				1.8,
				-1.1,
				2.3,
				-1.74,
				1.7,
			}
		rim(card, path, K.stone, 0.12)
		card:Fill({ 1.0, 0.04, 1.66, 0.04, 1.7, high * 0.8, 1.3, high * 0.92, 1.0, high * 0.8 }, K.shade)
		for i = 0, floor(high * 2.4) do
			local u, v = -1.4 + 2.6 * hash(i, 1), 0.3 + (high - 1) * hash(i, 2)
			card:Line({ { u, v }, { u + 0.3, v + 0.16 } }, { 0.03, 0.08, 0.02 }, K.deep, 1)
		end
		card:Line(
			{ { -1.5, high * 0.7 }, { -0.9, high * 0.62 }, { -1.1, high * 0.44 } },
			{ 0.1, 0.07, 0.02 },
			K.deep,
			1
		)
	end)
end

function Marble.artist(kit: Any, step: number, mood: string): Any
	return make(kit, "artist" .. step .. mood, function(card, w)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.24, 0.09, 0.22, 0.12), K.ink)
			card:Fill(oval(side * 0.24, 0.1, 0.15, 0.07), 0x8A5A3A)
		end
		-- A smock with everything on it that it ever made.
		rim(
			card,
			soft({
				{ -0.5, 0.14 },
				{ 0.5, 0.14 },
				{ 0.46, 0.7 },
				{ 0.26, 1.08 },
				{ -0.26, 1.08 },
				{ -0.46, 0.7 },
			}, 4),
			0x5A8AD8,
			0.08
		)
		for _, p in
			{
				{ -0.2, 0.4, 0xFFD22E },
				{ 0.18, 0.6, 0xFF6AA8 },
				{ 0.02, 0.28, K.white },
				{ 0.26, 0.32, 0x7ACB5A },
			}
		do
			card:Fill(oval(p[1], p[2], 0.08, 0.06), p[3])
		end
		-- The chisel is held to the left, the hammer comes from the right.
		limb(card, { { -0.3, 0.9 }, { -0.6, 0.86 }, { -0.86, 1.0 } }, 0.13, 0xC4BED0)
		rim(card, { -0.72, 0.94, -0.7, 1.08, -1.44, 1.14, -1.46, 1.0 }, 0xB8C4D0, 0.05)
		Pals.head(
			card,
			w,
			{ kind = "mouse", x = 0, y = 1.52, size = 0.55, mood = mood, coat = 0xC4BED0, ink = K.ink }
		)
		rim(
			card,
			soft(
				{ { -0.5, 1.86 }, { -0.62, 2.04 }, { -0.1, 2.26 }, { 0.46, 2.16 }, { 0.5, 1.9 }, { 0, 1.84 } },
				4
			),
			0xE8384A,
			0.08
		)
		card:Line({ { -0.08, 2.22 }, { -0.04, 2.4 } }, 0.08, K.ink, 1)
		if step == 1 then
			limb(card, { { 0.3, 0.9 }, { 0.72, 1.1 }, { 0.8, 1.7 } }, 0.13, 0xC4BED0)
			card:Line({ { 0.8, 1.6 }, { 0.92, 2.3 } }, 0.12, 0x9A6A3A, 1)
			rim(card, { 0.6, 2.26, 1.2, 2.16, 1.26, 2.5, 0.66, 2.6 }, 0x7A7A8A, 0.06)
		else
			limb(card, { { 0.3, 0.86 }, { 0.2, 0.6 }, { -0.2, 0.92 } }, 0.13, 0xC4BED0)
			card:Line({ { -0.14, 0.86 }, { -0.36, 1.3 } }, 0.12, 0x9A6A3A, 1)
			rim(card, { -0.72, 1.2, -0.2, 1.42, -0.32, 1.72, -0.84, 1.5 }, 0x7A7A8A, 0.06)
		end
	end)
end

function Marble.column(kit: Any): Any
	return make(kit, "column", function(card)
		rim(card, box(-0.42, 0, 0.42, 0.16), K.shade, 0.06)
		rim(card, { -0.28, 0.14, 0.28, 0.14, 0.24, 1.2, -0.24, 1.2 }, K.stone, 0.06)
		for i = -1, 1 do
			card:Line({ { i * 0.14, 0.2 }, { i * 0.12, 1.14 } }, 0.05, K.shade, 1)
		end
		for side = -1, 1, 2 do
			rim(card, oval(side * 0.27, 1.24, 0.14, 0.13), K.stone, 0.05)
			card:Fill(oval(side * 0.27, 1.24, 0.05, 0.05), K.deep)
		end
		rim(card, box(-0.42, 1.32, 0.42, 1.48), K.stone, 0.06)
		crack(card, { { -0.2, 0.9 }, { 0, 0.72 }, { -0.08, 0.5 } }, 0.06)
	end)
end

function Marble.ball(kit: Any): Any
	return make(kit, "ball", function(card)
		card:Line({ { 0, 1 }, { 0, 9 } }, 0.1, K.ink, 1)
		card:Fill(oval(0, 0, 1.1, 1.1), K.ink)
		card:Fill(oval(0, 0, 1, 1), 0xB8C4E8)
		local tones = { 0xFF8CC8, 0x8FE0FF, 0xFFF2B0, 0xC8A8FF, 0xFFFFFF, 0x9AA8D8 }
		card.step = 0.0004
		for row = -3, 3 do
			local v = row * 0.27
			local half = math.sqrt(1 - v * v)
			for q = -3, 3 do
				local u = sin(q * 0.42) * half
				local wide = 0.13 * half * cos(q * 0.42)
				if math.abs(u) + wide < 0.97 * half then
					card:Fill(
						box(u - wide, v - 0.1, u + wide, v + 0.1),
						tones[1 + floor(6 * hash(row * 9 + q, 3)) % 6]
					)
				end
			end
		end
		card.step = nil
		card:Up(0.012)
		card:Fill(Brush.star(-0.42, 0.46, 0.5, 0.2, 4), K.white)
		rim(card, box(-0.16, 0.96, 0.16, 1.2), K.gold, 0.06)
	end)
end

function Marble.glint(kit: Any, tone: number): Any
	return make(kit, "glint" .. tone, function(card, _, mix)
		local c = ({ 0xFF6AB8, 0x4AD0FF, 0xFFD84A, 0x9A7AFF })[tone]
		card:Fill(oval(0, 0, 1, 0.8), mix(0x39407A, c, 0.42))
		card:Fill(oval(0, 0, 0.7, 0.54), mix(0x39407A, c, 0.7))
	end)
end

-- ─── Before the picture ──────────────────────────────────────────────────────────────

function Marble.night(kit: Any): Any
	return make(kit, "night", function(card)
		card:Fill(box(-2.2, -1.3, 2.2, 1.3), 0x120F24)
	end)
end

function Marble.eyes(kit: Any, kind: number, open: boolean): Any
	return make(kit, "eyes" .. kind .. tostring(open), function(card)
		for side = -1, 1, 2 do
			local u = side * 0.085
			if not open then
				card:Line({ { u - 0.05, 0.01 }, { u, -0.015 }, { u + 0.05, 0.01 } }, 0.016, 0xFFF6D0, 3)
			elseif kind == 1 then
				card:Fill(oval(u, 0, 0.066, 0.076), 0xFFF6D0)
				card:Fill(oval(u + 0.015, 0, 0.03, 0.036), 0x120F24)
			elseif kind == 2 then
				card:Fill(oval(u, 0, 0.066, 0.056, side * 0.3), 0xFFD84A)
				card:Fill(oval(u, 0, 0.014, 0.046), 0x120F24)
			else
				card:Fill(oval(u, 0, 0.066, 0.06), 0xD0F0FF)
				card:Fill(oval(u, -0.01, 0.028, 0.03), 0x120F24)
				card:Fill(box(u - 0.075, 0.012, u + 0.075, 0.07), 0x120F24)
			end
		end
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Marble.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "marble.room" .. kind, function(w)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = if kind == 1 then 56 else 46, sides = 40 })
		if kind == 1 then
			room:Wall({
				{ -2, 0x20244E },
				{ 0, 0x20244E },
				{ 0, 0x565EA0 },
				{ 2, 0x565EA0 },
				{ 2, 0x39407A },
				{ 7, 0x383F79 },
				{ 12, 0x373E77 },
				{ 17, 0x363D75 },
				{ 22, 0x353B73 },
				{ 26, 0x343A71 },
				{ 30, 0x333970 },
				{ 30, 0x565EA0 },
				{ 32, 0x565EA0 },
				{ 32, 0x262B5A },
				{ 60, 0x1A1E44 },
				{ 90, 0x12142E },
			})
			room:Floor({ { 0, 0x5A62A0 }, { 9, 0x454C88 }, { 26, 0x363C74 }, { 56.4, 0x20244E } })
			-- Tall windows, and the moon in the middle of one.
			for i = -2, 2 do
				local turn = 180 + i * 29 + 8
				local function pane(up: number, low: number, high: number, round: boolean?)
					for k, tone in { 0x6A72B4, 0x9AB4EC } do
						local wide = if k == 1 then 6.2 else 5.4
						local edge = if k == 1 then 0.8 else 0
						local path = { -wide, low - edge, wide, low - edge }
						if round then
							for q = 0, 8 do
								local a = q / 8 * pi
								table.insert(path, wide * cos(a))
								table.insert(path, low + wide * sin(a))
							end
						else
							table.insert(path, wide)
							table.insert(path, high + edge)
							table.insert(path, -wide)
							table.insert(path, high + edge)
						end
						room:Draw(path, turn, up, tone, 0.3 + 0.1 * k)
					end
				end
				pane(9, -3.4, 3.4)
				pane(17, -3.4, 3.4)
				pane(23.6, -2.2, 0, true)
				if i == -1 then
					room:Draw(oval(0.4, 0, 2.7, 2.7), turn, 17, 0xFFF8E0, 0.6)
					room:Draw(oval(1.1, 0.8, 0.6, 0.5), turn, 17, 0xE8DCC0, 0.7)
					room:Draw(oval(-0.7, -0.8, 0.8, 0.7), turn, 17, 0xE8DCC0, 0.7)
				end
				for up = 9, 25, 8 do
					room:Draw(box(-0.3, -4, 0.3, 4), turn, up, 0x565EA0, 0.8)
				end
				-- A column between two of them.
				local side = turn + 14.5
				room:Beam({ side, 0 }, { side, 30 }, 4.4, 4.4, 0x4A5290, 0x4A5290, 0.9)
				room:Beam({ side, 0 }, { side, 30 }, 3.4, 3.4, 0x8A92C8, 0x7A82BC, 1.0)
				room:Beam({ side - 0.9, 0 }, { side - 0.9, 30 }, 0.8, 0.8, 0xB0B8E4, 0xA0A8D8, 1.1)
				room:Beam({ side + 0.9, 0 }, { side + 0.9, 30 }, 0.5, 0.5, 0x6A72B0, 0x6A72B0, 1.1)
				room:Draw(box(-2.9, 0, 2.9, 1.8), side, 0, 0x8A92C8, 1.2)
				room:Draw(box(-2.9, -1.4, 2.9, 0.6), side, 30, 0x8A92C8, 1.2)
			end
			return room.shape
		end
		local rows: { any } = { { -84, 0xE88A2A }, { -24, 0xFFB03A }, { -4, 0xFFD85A } }
		for up = 2, 84, 6 do
			local s = up / 84
			table.insert(rows, {
				up,
				if s < 0.36
					then mix(0xFFEFA0, 0xFF9A5A, s / 0.36)
					elseif s < 0.62 then mix(0xFF9A5A, 0x8A4AB8, (s - 0.36) / 0.26)
					else mix(0x8A4AB8, 0x2A2A7A, (s - 0.62) / 0.38),
			})
		end
		table.insert(rows, { 90, 0x2A2A7A })
		room:Wall(rows)
		for i = 0, 14 do
			room:Beam({ 180 + (i - 7) * 4, 14 }, { 180 + (i - 7) * 13, 80 }, 1.4, 7, 0xFFFBE0, 0xD89AC8, 0.2)
		end
		for i = 0, 26 do
			local turn, up = 100 + 160 * hash(i, 1), 44 + 36 * hash(i, 2)
			room:Draw(Brush.star(0, 0, 0.4 + 0.5 * hash(i, 3), 0.3, 4), turn, up, 0xFFF8D0, 0.5)
		end
		-- What stood here once, stands again.
		for i = 0, 7 do
			local out = 24 + 13 * (i % 4)
			local turn = 180 + (if i < 4 then out else -out)
			local high = 32 - 4 * (i % 4)
			room:Beam({ turn, -24 }, { turn, high }, 6.4, 6.4, 0xC88A4A, 0xC88A4A, 0.6)
			room:Beam({ turn, -24 }, { turn, high }, 5.4, 5.4, 0xFFE8B8, 0xFFF6E4, 0.7)
			for q, k in { -1.5, 0.1, 1.6 } do
				local wide = if q == 3 then 1.6 else 0.6
				room:Beam({ turn + k, -24 }, { turn + k, high }, wide, wide, 0xE8B880, 0xF0CCA0, 0.8)
			end
			room:Draw(box(-4.2, -0.4, 4.2, 1.8), turn, high, 0xC88A4A, 0.9)
			room:Draw(box(-3.9, 0, 3.9, 1.6), turn, high, 0xFFF6E4, 1.0)
			for way = -1, 1, 2 do
				room:Draw(oval(way * 2.9, -0.5, 1.4, 1.3), turn, high, 0xC88A4A, 1.1)
				room:Draw(oval(way * 2.9, -0.5, 1.1, 1.0), turn, high, 0xFFE8C0, 1.2)
				room:Draw(oval(way * 2.9, -0.5, 0.4, 0.4), turn, high, 0xC88A4A, 1.3)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

return Marble
