--!native
--[[
	Gems: a mirror that knows it all, a duck that is fairer, and a fan of crystal (set gemqueen).

		Gems.mirror(kit) -> thing           a tall mirror on two feet: stands on the origin, 2.6 to each side, 8 high; the middle of
		                                    its glass is at 4.6
		Gems.LOOKS, Gems.look(kit, mood) -> thing      its face, the origin between the eyes: "sleep" "sulk" "read" "oh" "love"
		Gems.cloth(kit) -> thing            a dust cloth over the mirror, same origin
		Gems.paper(kit) -> thing            the edge of a long list on the floor: one long to the left of the origin, 0.5 high
		Gems.roll(kit) -> thing             what is still rolled up, 0.5 to each side
		Gems.duck(kit, mood) -> thing       the fairest: head and shoulders with a crown, one unit to each side: "smirk" "oh" "love"
		Gems.her(kit) -> thing              she herself with a crown, as the mirror sees her: head and shoulders, as Gems.duck
		Gems.diva(kit, mood) -> thing       all of it, stands on the origin, 2 high, with dark glasses: "cool" "sulk" "happy"
		Gems.crack(kit, 1..3) -> thing      cracks in the glass, same origin as the mirror
		Gems.shard(kit, 1..4) -> thing      cut stones, half a unit to each side: pink, ice, lilac, clear
		Gems.feather(kit, 1|2) -> thing     a crystal feather from the origin up, 10 long, its stone at 9.2: pink or ice
		Gems.eye(kit, mood) -> thing        the eye in that stone, 0.9 to each side: "open" "love"
		Gems.fan(kit) -> thing              feathers over the whole picture, from the origin (Reel:Over at 0, -1.1)
		Gems.heart(kit) -> thing            one unit to each side
		Gems.tape(kit) -> thing             two strips over a crack
		Gems.room(kit, 1|2) -> thing        Room: 1 her dressing room in the evening, 2 a stage
		Gems.hand(kit, mood) -> thing       a hand mirror with a face, its middle at the origin, 1 to each side: "love" "oh" "sleep"
		Gems.gem(kit, step 1|2, kind 1|2) -> thing     a stone with two legs, stands on the origin, 1.3 high
		Gems.bottle(kit, how) -> thing      a perfume bottle with a bulb on the left, stands on the origin, 4.4 high, its nozzle looks to
		                                    the right at 3.75: "calm" "press" "big" "oh"
		Gems.mist(kit) -> thing             a pink cloud, one unit to each side
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, min, abs = math.sin, math.cos, math.pi, math.floor, math.min, math.abs
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Gems = {}

local function colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.main, 0x240A34, 0.84),
		main = c.main,
		deep = mix(c.main, 0x240A34, 0.45),
		pink = 0xFF7AD0,
		rose = 0xFFB4E4,
		blush = 0xFFE0F4,
		ice = 0x8FD8FF,
		frost = 0xCBEFFF,
		sea = 0x5AA8F0,
		lilac = 0xB79AFF,
		gold = 0xFFC93C,
		coin = 0xFFF0A8,
		brass = 0xD98E1E,
		white = 0xFFFFFF,
		mix = mix,
	}
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 57.1 + n * 119.3) * 7213.9
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "gems." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, colours(w, c), w)
		return card.shape
	end, CARD)
end
local function sparkle(card: Any, u: number, v: number, r: number, tone: number?)
	card:Fill(Brush.star(u, v, r, 0.26, 4), tone or 0xFFFFFF)
end

-- A cut stone: the outline, then its faces from the crown to the point.
local function stone(
	card: Any,
	k: Any,
	u: number,
	v: number,
	s: number,
	light: number,
	mid: number,
	dark: number,
	rim: number?
)
	local path = {
		u - s,
		v + s * 0.25,
		u - s * 0.58,
		v + s * 0.72,
		u + s * 0.58,
		v + s * 0.72,
		u + s,
		v + s * 0.25,
		u,
		v - s,
	}
	card:Rim(path, rim or s * 0.14, k.ink)
	card:Fill(path, mid)
	card:Fill({ u - s, v + s * 0.25, u - s * 0.36, v + s * 0.25, u, v - s }, dark)
	card:Fill({ u - s * 0.36, v + s * 0.25, u + s * 0.36, v + s * 0.25, u, v - s }, light)
	card:Fill({
		u - s * 0.58,
		v + s * 0.72,
		u + s * 0.58,
		v + s * 0.72,
		u + s * 0.36,
		v + s * 0.25,
		u - s * 0.36,
		v + s * 0.25,
	}, 0xFFFFFF)
	card:Fill({ u + s * 0.58, v + s * 0.72, u + s, v + s * 0.25, u + s * 0.36, v + s * 0.25 }, light)
end

-- ─── The mirror ──────────────────────────────────────────────────────────────────────

function Gems.mirror(kit: Any): Any
	return make(kit, "mirror", function(card, k)
		for side = -1, 1, 2 do
			local foot = soft({
				{ side * 1.0, 1.4 },
				{ side * 1.6, 0.9 },
				{ side * 2.5, 0.35 },
				{ side * 2.7, 0.0 },
				{ side * 1.6, 0.05 },
				{ side * 0.7, 0.8 },
			}, 4)
			card:Rim(foot, 0.15, k.ink)
			card:Fill(foot, k.gold)
		end
		-- Curls round the frame, then the frame, then the glass.
		for i = 0, 15 do
			local a = i / 16 * 2 * pi + pi / 16
			local u, v = 2.42 * cos(a), 4.6 + 3.3 * sin(a)
			card:Fill(oval(u, v, 0.62, 0.62), k.ink)
		end
		for i = 0, 15 do
			local a = i / 16 * 2 * pi + pi / 16
			local u, v = 2.42 * cos(a), 4.6 + 3.3 * sin(a)
			card:Fill(oval(u, v, 0.48, 0.48), k.gold)
			card:Fill(oval(u, v, 0.24, 0.24), k.brass)
			card:Fill(oval(u - 0.1, v + 0.14, 0.13, 0.1), k.coin)
		end
		card:Fill(oval(0, 4.6, 2.62, 3.5), k.ink)
		card:Fill(oval(0, 4.6, 2.48, 3.36), k.gold)
		card:Fill(oval(-0.06, 4.7, 2.3, 3.18), k.coin)
		card:Fill(oval(0, 4.6, 2.22, 3.1), k.ink)
		card:Fill(oval(0, 4.6, 2.08, 2.96), 0x8E7CF0)
		card:Fill(oval(0, 4.35, 1.94, 2.66), 0xA99CFF)
		card:Fill({ -1.5, 5.9, -0.7, 6.9, -1.75, 4.6, -1.8, 5.1 }, 0xD9D2FF)
		card:Fill({ 0.9, 2.2, 1.6, 3.2, 1.3, 2.7 }, 0xD9D2FF)
		stone(card, k, 0, 8.05, 0.72, k.rose, k.pink, k.main)
	end)
end

Gems.LOOKS = { "sleep", "sulk", "read", "oh", "love" }
function Gems.look(kit: Any, mood: string): Any
	return make(kit, "look" .. mood, function(card, k)
		for side = -1, 1, 2 do
			local u = side * 0.78
			if mood == "sleep" then
				card:Line(
					{ { u - 0.4, 0.04 }, { u, -0.18 }, { u + 0.4, 0.04 } },
					{ 0.12, 0.2, 0.12 },
					k.ink,
					4
				)
			elseif mood == "love" then
				local path = soft({
					{ u, -0.42 },
					{ u + 0.5, 0.06 },
					{ u + 0.44, 0.42 },
					{ u + 0.16, 0.44 },
					{ u, 0.24 },
					{ u - 0.16, 0.44 },
					{ u - 0.44, 0.42 },
					{ u - 0.5, 0.06 },
				}, 4)
				card:Rim(path, 0.1, k.ink)
				card:Fill(path, 0xFF4F9A)
				card:Fill(oval(u - 0.2, 0.22, 0.1, 0.08), 0xFFFFFF)
			else
				local big = if mood == "oh" then 1.18 else 1
				card:Fill(oval(u, 0, 0.42 * big, 0.48 * big), k.ink)
				card:Fill(oval(u, 0, 0.33 * big, 0.39 * big), 0xFFFFFF)
				local du, dv = if mood == "read" then 0.0 else -0.1, if mood == "read" then -0.16 else 0
				card:Fill(
					oval(u + du, dv, if mood == "oh" then 0.1 else 0.18, if mood == "oh" then 0.13 else 0.22),
					k.ink
				)
				card:Fill(oval(u + du - 0.06, dv + 0.09, 0.06, 0.07), 0xFFFFFF)
				if mood == "sulk" then
					card:Fill(box(u - 0.46, 0.05, u + 0.46, 0.52), 0xA99CFF)
					card:Line({ { u - 0.46, 0.05 }, { u + 0.46, 0.05 } }, 0.13, k.ink, 1)
				end
			end
			card:Fill(oval(side * 1.22, -0.62, 0.32, 0.18), if mood == "love" then 0xFF7AB8 else 0xC98CF0)
		end
		if mood == "read" then
			-- Two round glasses, it is a serious matter.
			for side = -1, 1, 2 do
				card:Ring(oval(side * 0.78, -0.02, 0.66, 0.66), 0.17, k.ink)
				card:Ring(oval(side * 0.78, -0.02, 0.66, 0.66), 0.07, k.gold)
				card:Fill(
					{ side * 0.78 - 0.4, 0.2, side * 0.78 - 0.1, 0.46, side * 0.78 - 0.34, 0.02 },
					0xFFFFFF
				)
			end
			card:Line({ { -0.16, 0.08 }, { 0, 0.18 }, { 0.16, 0.08 } }, 0.13, k.ink, 3)
			card:Line({ { -0.24, -1.05 }, { 0.24, -1.0 } }, 0.13, k.ink, 1)
		elseif mood == "oh" then
			card:Fill(oval(0, -1.1, 0.24, 0.32), k.ink)
		elseif mood == "love" then
			card:Fill(
				soft({ { -0.5, -0.8 }, { 0, -0.88 }, { 0.5, -0.8 }, { 0.3, -1.3 }, { -0.3, -1.3 } }, 4),
				k.ink
			)
			card:Fill(oval(0, -1.2, 0.24, 0.1), 0xFF7A9C)
		elseif mood == "sulk" then
			card:Line({ { -0.3, -1.1 }, { 0, -0.98 }, { 0.3, -1.1 } }, { 0.09, 0.15, 0.09 }, k.ink, 4)
		else
			card:Line({ { -0.24, -0.95 }, { 0, -1.05 }, { 0.24, -0.95 } }, { 0.09, 0.15, 0.09 }, k.ink, 4)
			card:Fill(oval(0.62, -0.85, 0.2, 0.24), 0xD9F2FF)
		end
		-- A long nose, it looks down on everybody.
		card:Line(
			{ { 0, 0.1 }, { 0.03, -0.34 }, { -0.12, -0.56 }, { 0.1, -0.6 } },
			{ 0.05, 0.1, 0.11, 0.05 },
			k.deep,
			4
		)
	end)
end

function Gems.cloth(kit: Any): Any
	return make(kit, "cloth", function(card, k)
		local path = Brush.smooth({
			{ -2.7, 0.7 },
			{ -2.1, 1.1 },
			{ -1.4, 0.6 },
			{ -0.6, 1.0 },
			{ 0.2, 0.5 },
			{ 1.0, 1.0 },
			{ 1.8, 0.55 },
			{ 2.8, 0.9 },
			{ 3.0, 4.6 },
			{ 2.5, 7.4 },
			{ 1.0, 8.6 },
			{ 0, 8.95 },
			{ -1.0, 8.6 },
			{ -2.5, 7.4 },
			{ -3.0, 4.6 },
		}, true, 4)
		card:Rim(path, 0.16, k.ink)
		card:Fill(path, 0xEDE6FF)
		for _, p in
			{
				{ { -1.6, 0.9 }, { -1.9, 4 }, { -1.1, 7.6 } },
				{ { -0.2, 0.9 }, { -0.3, 4 }, { 0.1, 8.0 } },
				{ { 1.4, 0.9 }, { 1.7, 4 }, { 1.0, 7.6 } },
			}
		do
			card:Line(p, { 0.08, 0.34, 0.06 }, 0xC9BCEC, 5)
		end
		-- How long has it been? A spider knows.
		card:Line({ { 1.9, 6.9 }, { 1.9, 5.2 } }, 0.05, 0xA99CC8, 1)
		card:Fill(oval(1.9, 5.05, 0.24, 0.22), k.ink)
		for side = -1, 1, 2 do
			for i = 0, 2 do
				card:Line({
					{ 1.9, 5.05 },
					{ 1.9 + side * 0.36, 5.25 - i * 0.16 },
					{ 1.9 + side * 0.44, 4.9 - i * 0.14 },
				}, 0.05, k.ink, 2)
			end
			card:Fill(oval(1.9 + side * 0.08, 5.08, 0.05, 0.06), 0xFFFFFF)
		end
	end)
end

function Gems.paper(kit: Any): Any
	return make(kit, "paper", function(card, k)
		card.step = 0.004
		card:Fill(box(-1, 0, 0, 0.56), k.ink)
		card:Fill(box(-1, 0.05, 0, 0.5), 0xFFF4DA)
		for i = 0, 27 do
			local u = -0.985 + i * 0.035
			card:Fill(
				box(u, 0.28 + 0.06 * hash(i, 1), u + 0.012 + 0.012 * hash(i, 2), 0.36 + 0.06 * hash(i, 1)),
				k.lilac
			)
			card:Fill(box(u, 0.13, u + 0.008 + 0.014 * hash(i, 3), 0.2), k.lilac)
		end
	end)
end

function Gems.roll(kit: Any): Any
	return make(kit, "roll", function(card, k)
		card:Fill(oval(0, 0, 0.6, 0.6), k.ink)
		card:Fill(oval(0, 0, 0.5, 0.5), 0xFFF4DA)
		local coil = {}
		for i = 0, 16 do
			local a = i * 0.8
			local r = 0.42 - i * 0.024
			table.insert(coil, { r * cos(a), r * sin(a) })
		end
		card:Line(coil, 0.055, 0xC9A66A, 2)
	end)
end

-- ─── The fairest ─────────────────────────────────────────────────────────────────────

local function crown(card: Any, k: Any, u: number, v: number, s: number)
	local path = {
		u - s,
		v,
		u + s,
		v,
		u + s * 1.15,
		v + s * 1.1,
		u + s * 0.5,
		v + s * 0.55,
		u,
		v + s * 1.35,
		u - s * 0.5,
		v + s * 0.55,
		u - s * 1.15,
		v + s * 1.1,
	}
	card:Rim(path, s * 0.16, k.ink)
	card:Fill(path, k.gold)
	for i, p in { { -1.15, 1.1 }, { 0, 1.35 }, { 1.15, 1.1 } } do
		card:Fill(oval(u + p[1] * s, v + p[2] * s, s * 0.22, s * 0.22), k.ink)
		card:Fill(oval(u + p[1] * s, v + p[2] * s, s * 0.14, s * 0.14), if i == 2 then k.pink else k.ice)
	end
	card:Fill(oval(u, v + s * 0.32, s * 0.16, s * 0.16), 0xFF4F9A)
end

function Gems.duck(kit: Any, mood: string): Any
	return make(kit, "duck" .. mood, function(card, k)
		local coat = 0xFFD84A
		local body = soft({
			{ -0.86, -1.5 },
			{ -0.8, -0.95 },
			{ -0.4, -0.62 },
			{ 0.4, -0.62 },
			{ 0.8, -0.95 },
			{ 0.86, -1.5 },
		}, 4)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		-- A collar of pearls.
		for i = -3, 3 do
			card:Fill(oval(i * 0.17, -0.66 - 0.035 * (9 - i * i) * 0.4, 0.12, 0.12), k.ink)
			card:Fill(oval(i * 0.17, -0.66 - 0.035 * (9 - i * i) * 0.4, 0.085, 0.085), 0xFFFFFF)
		end
		card:Fill(oval(0, 0, 0.86, 0.78), k.ink)
		card:Fill(oval(0, 0, 0.77, 0.69), coat)
		card:Fill(oval(-0.3, 0.34, 0.2, 0.11, 0.5), 0xFFF3B0)
		for side = -1, 1, 2 do
			local u = side * 0.36
			if mood == "love" then
				local s = 0.21
				local path = soft({
					{ u, 0.1 - s },
					{ u + s, 0.16 },
					{ u + s * 0.8, 0.32 },
					{ u + s * 0.3, 0.33 },
					{ u, 0.24 },
					{ u - s * 0.3, 0.33 },
					{ u - s * 0.8, 0.32 },
					{ u - s, 0.16 },
				}, 3)
				card:Rim(path, 0.05, k.ink)
				card:Fill(path, 0xFF4F9A)
			elseif mood == "oh" then
				card:Fill(oval(u, 0.16, 0.2, 0.24), k.ink)
				card:Fill(oval(u, 0.16, 0.155, 0.195), 0xFFFFFF)
				card:Fill(oval(u, 0.16, 0.05, 0.065), k.ink)
			else
				-- Half shut, with lashes: it knows.
				card:Fill(oval(u, 0.12, 0.14, 0.17), k.ink)
				card:Fill(oval(u - 0.04, 0.17, 0.045, 0.05), 0xFFFFFF)
				card:Fill(box(u - 0.19, 0.15, u + 0.19, 0.34), coat)
				card:Line({ { u - 0.2, 0.15 }, { u + 0.2, 0.15 } }, 0.07, k.ink, 1)
				for i = 0, 1 do
					card:Line({
						{ u + side * (0.12 + i * 0.07), 0.16 },
						{ u + side * (0.22 + i * 0.1), 0.3 - i * 0.06 },
					}, 0.05, k.ink, 1)
				end
			end
			card:Fill(oval(side * 0.56, -0.14, 0.14, 0.09), 0xFF9AB0)
		end
		local bill = soft(
			{ { -0.36, -0.1 }, { 0, 0.0 }, { 0.36, -0.1 }, { 0.26, -0.3 }, { 0, -0.36 }, { -0.26, -0.3 } },
			4
		)
		card:Rim(bill, 0.06, k.ink)
		card:Fill(bill, 0xFF9030)
		if mood == "oh" then
			card:Fill(oval(0, -0.24, 0.14, 0.09), k.ink)
		else
			card:Line(
				{ { -0.26, -0.18 }, { 0.02, -0.24 }, { 0.28, -0.12 } },
				{ 0.03, 0.05, 0.04 },
				0xB8541A,
				3
			)
		end
		crown(card, k, 0, 0.66, 0.34)
	end)
end

function Gems.her(kit: Any): Any
	return Toon.thing(kit, "gems.her", function(w, c)
		local card, k = Toon.card(w), colours(w, c)
		local hair, skin = c.hair or 0xFF9AB0, c.skin or 0xFFE0D0
		local pale = k.mix(hair, 0xFFFFFF, 0.4)
		local dress = soft({
			{ -0.8, -1.5 },
			{ -0.62, -0.95 },
			{ -0.3, -0.7 },
			{ 0.3, -0.7 },
			{ 0.62, -0.95 },
			{ 0.8, -1.5 },
		}, 4)
		-- The hair: a tower of curls.
		local curls = {
			{ 0, 0.66, 0.62 },
			{ -0.62, 0.36, 0.46 },
			{ 0.62, 0.36, 0.46 },
			{ -0.74, -0.22, 0.38 },
			{ 0.74, -0.22, 0.38 },
			{ 0.72, -0.76, 0.27 },
		}
		for _, p in curls do
			card:Fill(oval(p[1], p[2], p[3] + 0.09, p[3] + 0.09), k.ink)
		end
		card:Rim(dress, 0.09, k.ink)
		for _, p in curls do
			card:Fill(oval(p[1], p[2], p[3], p[3]), hair)
			card:Ring(oval(p[1] - 0.02, p[2] + 0.02, p[3] * 0.55, p[3] * 0.55), 0.07, pale)
		end
		card:Fill(dress, k.main)
		card:Fill(oval(0, -0.1, 0.62, 0.6), k.ink)
		card:Fill(oval(0, -0.1, 0.55, 0.53), skin)
		card:Fill(
			soft({
				{ -0.6, 0.1 },
				{ -0.4, 0.5 },
				{ 0.1, 0.55 },
				{ 0.5, 0.4 },
				{ 0.6, 0.02 },
				{ 0.3, 0.28 },
				{ -0.1, 0.22 },
				{ -0.4, 0.2 },
			}, 4),
			hair
		)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.24, -0.12, 0.11, 0.15), k.ink)
			card:Fill(oval(side * 0.24 - 0.03, -0.06, 0.04, 0.05), 0xFFFFFF)
			card:Fill(oval(side * 0.38, -0.3, 0.1, 0.06), 0xFF9AB0)
		end
		card:Line({ { -0.1, -0.36 }, { 0.02, -0.41 }, { 0.14, -0.34 } }, { 0.03, 0.06, 0.03 }, k.ink, 3)
		for i = -2, 2 do
			stone(card, k, i * 0.17, -0.76 - 0.02 * (4 - i * i), 0.12, 0xFFFFFF, k.frost, k.ice, 0.03)
		end
		crown(card, k, 0, 0.9, 0.3)
		return card.shape
	end, CARD)
end

function Gems.diva(kit: Any, mood: string): Any
	return make(kit, "diva" .. mood, function(card, k)
		local coat = 0xFFD84A
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.24, 0.05, 0.25, 0.1), k.ink)
			card:Fill(oval(side * 0.24, 0.07, 0.18, 0.06), 0xFF9030)
		end
		local body = soft({
			{ -1.0, 0.9 },
			{ -0.72, 0.3 },
			{ 0, 0.1 },
			{ 0.62, 0.3 },
			{ 0.72, 0.8 },
			{ 0.2, 1.0 },
			{ -0.4, 0.8 },
		}, 4)
		card:Rim(body, 0.08, k.ink)
		card:Fill(body, coat)
		-- A boa.
		for i = 0, 6 do
			local a = -0.2 + i * 0.56
			card:Fill(oval(0.1 + 0.52 * cos(a), 0.86 - 0.16 * sin(a), 0.24, 0.2), k.ink)
		end
		for i = 0, 6 do
			local a = -0.2 + i * 0.56
			card:Fill(
				oval(0.1 + 0.52 * cos(a), 0.86 - 0.16 * sin(a), 0.18, 0.14),
				if i % 2 == 0 then k.pink else k.rose
			)
		end
		card:Fill(oval(0.12, 1.36, 0.6, 0.54), k.ink)
		card:Fill(oval(0.12, 1.36, 0.52, 0.46), coat)
		if mood == "happy" then
			for side = -1, 1, 2 do
				local u = 0.12 + side * 0.22
				card:Line(
					{ { u - 0.11, 1.38 }, { u, 1.48 }, { u + 0.11, 1.38 } },
					{ 0.04, 0.07, 0.04 },
					k.ink,
					3
				)
			end
		else
			card:Line({ { -0.42, 1.52 }, { 0.66, 1.52 } }, 0.07, k.ink, 1)
			for side = -1, 1, 2 do
				local u = 0.12 + side * 0.26
				card:Fill(oval(u, 1.42, 0.25, 0.19), k.ink)
				card:Fill(oval(u - 0.08, 1.48, 0.08, 0.05, 0.4), k.pink)
			end
		end
		local bill =
			soft({ { -0.16, 1.24 }, { 0.12, 1.3 }, { 0.4, 1.24 }, { 0.3, 1.06 }, { -0.06, 1.06 } }, 3)
		card:Rim(bill, 0.05, k.ink)
		card:Fill(bill, 0xFF9030)
		if mood == "sulk" then
			card:Line({ { -0.04, 1.1 }, { 0.12, 1.17 }, { 0.28, 1.1 } }, { 0.03, 0.05, 0.03 }, 0xA8441A, 3)
		else
			card:Line({ { -0.04, 1.18 }, { 0.12, 1.11 }, { 0.3, 1.2 } }, { 0.03, 0.05, 0.03 }, 0xA8441A, 3)
		end
		crown(card, k, 0.12, 1.8, 0.24)
	end)
end

function Gems.crack(kit: Any, kind: number): Any
	return make(kit, "crack" .. kind, function(card)
		for i = 1, 3 + kind * 3 do
			local a = i * 2.4
			local u, v = 0.3, 4.9
			local points = { { u, v } }
			local long = (0.6 + 0.62 * kind) * (0.7 + 0.5 * hash(i, 2))
			for n = 1, 3 do
				local b = a + (hash(i, n + 4) - 0.5) * 1.1
				u += cos(b) * long / 3
				v += sin(b) * long / 2.4
				table.insert(points, { u, v })
			end
			card:Line(points, { 0.13, 0.03 }, 0xFFFFFF, 1)
		end
	end)
end

function Gems.tape(kit: Any): Any
	return make(kit, "tape", function(card, k)
		for i = 0, 1 do
			local a = if i == 0 then 0.5 else -0.7
			local c, s = cos(a), sin(a)
			local path = {}
			for _, p in { { -1.1, -0.24 }, { 1.1, -0.24 }, { 1.1, 0.24 }, { -1.1, 0.24 } } do
				table.insert(path, p[1] * c - p[2] * s)
				table.insert(path, p[1] * s + p[2] * c)
			end
			card:Rim(path, 0.08, k.ink)
			card:Fill(path, 0xFFE9C0)
			sparkle(card, 0.7 * c, 0.7 * s, 0.16, k.pink)
			sparkle(card, -0.7 * c, -0.7 * s, 0.16, k.pink)
		end
	end)
end

function Gems.heart(kit: Any): Any
	return make(kit, "heart", function(card, k)
		local path = soft({
			{ 0, -0.95 },
			{ 0.9, -0.1 },
			{ 0.95, 0.55 },
			{ 0.45, 0.85 },
			{ 0, 0.5 },
			{ -0.45, 0.85 },
			{ -0.95, 0.55 },
			{ -0.9, -0.1 },
		}, 5)
		card:Rim(path, 0.16, k.ink)
		card:Fill(path, 0xFF4F9A)
		card:Fill(oval(-0.42, 0.42, 0.22, 0.14, 0.6), 0xFFFFFF)
	end)
end

-- ─── Crystal ─────────────────────────────────────────────────────────────────────────

function Gems.shard(kit: Any, kind: number): Any
	return make(kit, "shard" .. kind, function(card, k)
		local tones = ({
			{ k.blush, k.rose, k.pink },
			{ k.white, k.frost, k.ice },
			{ k.white, 0xDCCEFF, k.lilac },
			{ k.white, 0xF4FBFF, 0xCFE4FF },
		})[kind]
		stone(card, k, 0, 0.06, 0.46, tones[1], tones[2], tones[3], 0.07)
		sparkle(card, -0.2, 0.26, 0.15)
	end)
end

function Gems.feather(kit: Any, kind: number): Any
	return make(kit, "feather" .. kind, function(card, k)
		local light, mid, dark = k.blush, k.pink, k.main
		if kind == 2 then
			light, mid, dark = k.white, k.ice, k.sea
		end
		local path = { -0.32, 0, 0.32, 0, 1.35, 7.0, 1.05, 8.4, 0, 9.4, -1.05, 8.4, -1.35, 7.0 }
		card:Rim(path, 0.2, k.ink)
		card:Fill(path, mid)
		card:Fill({ -0.32, 0, 0, 0, 0, 9.4, -1.05, 8.4, -1.35, 7.0 }, k.mix(mid, light, 0.45))
		card:Fill({ 0.32, 0, 1.35, 7.0, 0.55, 6.6 }, k.mix(mid, dark, 0.45))
		card:Fill({ -0.2, 0.6, 0.0, 0.6, -0.35, 7.4, -0.85, 6.9 }, light)
		-- Light that broke in it.
		for i = 0, 2 do
			local v = 2.6 + i * 1.5
			local s = 0.12 * v + 0.05
			card:Fill({ -s, v, s, v + 0.5, s, v + 0.78, -s, v + 0.28 }, k.mix(light, 0xFFFFFF, 0.5))
		end
		-- The stone at its end.
		local gem = { 0, 10.5, 1.25, 9.2, 0, 7.6, -1.25, 9.2 }
		card:Rim(gem, 0.2, k.ink)
		card:Fill(gem, 0xEAF6FF)
		card:Fill({ 0, 10.5, 1.25, 9.2, 0.45, 9.2 }, 0xBFDCFF)
		card:Fill({ 0, 7.6, 1.25, 9.2, 0.45, 9.2 }, 0xA9C6F8)
		card:Fill({ 0, 7.6, -1.25, 9.2, -0.45, 9.2 }, 0xD3E6FF)
		card:Fill({ 0, 10.5, -1.25, 9.2, -0.45, 9.2 }, 0xFFFFFF)
	end)
end

function Gems.eye(kit: Any, mood: string): Any
	return make(kit, "eye" .. mood, function(card, k)
		card:Fill(oval(0, 0, 0.86, 0.72), k.ink)
		if mood == "love" then
			card:Fill(oval(0, 0, 0.75, 0.61), 0xFFE0F0)
			local path = soft({
				{ 0, -0.46 },
				{ 0.44, -0.04 },
				{ 0.46, 0.27 },
				{ 0.2, 0.4 },
				{ 0, 0.24 },
				{ -0.2, 0.4 },
				{ -0.46, 0.27 },
				{ -0.44, -0.04 },
			}, 4)
			card:Fill(path, 0xFF3F92)
			card:Fill(oval(-0.2, 0.18, 0.1, 0.07), 0xFFFFFF)
		else
			card:Fill(oval(0, 0, 0.75, 0.61), 0xFFFFFF)
			card:Fill(oval(0, -0.06, 0.45, 0.47), k.main)
			card:Fill(oval(0, -0.06, 0.26, 0.29), k.ink)
			card:Fill(oval(-0.14, 0.12, 0.13, 0.13), 0xFFFFFF)
		end
		for i = -1, 1 do
			card:Line(
				{ { i * 0.46, 0.66 - 0.12 * abs(i) }, { i * 0.66, 0.98 - 0.16 * abs(i) } },
				{ 0.13, 0.04 },
				k.ink,
				1
			)
		end
	end)
end

function Gems.fan(kit: Any): Any
	return make(kit, "fan", function(card, k)
		card:Fill(oval(0, 0, 3.3, 3.3), k.ink)
		local many = 13
		for i = 0, many - 1 do
			local a = pi * (i + 0.5) / many
			local half = pi / many * 0.5 * 0.93
			local tones = if i % 2 == 0 then { k.pink, k.rose, k.main } else { k.ice, k.frost, k.sea }
			local function at(r: number, b: number): (number, number)
				return r * cos(a + b), r * sin(a + b)
			end
			local u1, v1 = at(3.1, -half)
			local u2, v2 = at(3.1, half)
			local u3, v3 = at(3.1, 0)
			card:Fill({ 0, 0, u1, v1, u2, v2 }, tones[1])
			card:Fill({ 0, 0, u3, v3, u2, v2 }, tones[2])
			local u4, v4 = at(3.1, -half * 0.4)
			card:Fill({ 0, 0, u1, v1, u4, v4 }, k.mix(tones[1], tones[3], 0.5))
			local g, h = at(1.75, 0)
			stone(card, k, g, h, 0.13, 0xFFFFFF, 0xEAF6FF, 0xBFDCFF, 0.025)
			sparkle(card, g - 0.05, h + 0.06, 0.07)
		end
		card:Fill(oval(0, 0, 0.42, 0.42), k.ink)
		stone(card, k, 0, 0.2, 0.3, k.rose, k.pink, k.main, 0.04)
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Gems.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "gems.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = if kind == 1 then 20 else 40, sides = 40 })
		if kind == 1 then
			local wall = 0x6A3FA8
			local rows: { any } = { { -4, 0x43246E }, { 3, 0x8A55C4 } }
			for up = 9, 84, 6 do
				table.insert(rows, {
					up,
					if up < 30
						then mix(0x8A55C4, wall, (up - 3) / 27)
						else mix(wall, 0x2E1656, (up - 30) / 60),
				})
			end
			table.insert(rows, { 90, 0x2E1656 })
			room:Wall(rows)
			room:Floor({ { 0, 0xE69AD8 }, { 8, 0xC070C8 }, { 14, 0x8A48A8 }, { 20.2, 0x5A2E86 } })
			-- Wallpaper: broad stripes.
			for i = 0, 15 do
				local turn = 84 + i * 12.8
				room:Beam({ turn, 3 }, { turn, 66 }, 6.2, 8.5, 0x9C68DC, 0x4E2A88, 0.2)
			end
			for i = 0, 40 do
				room:Beam(
					{ 80 + i * 5, -1 },
					{ 80 + i * 5, 4.4 },
					4.5,
					4.5,
					if i % 2 == 0 then 0x5A2E86 else 0x64348F,
					if i % 2 == 0 then 0x5A2E86 else 0x64348F,
					0.3
				)
			end
			-- A window with a moon in it, curtains.
			local turn, tall = 185, 22
			local function pane(path: { number }, colour: any, depth: number)
				local own = {}
				for n = 1, #path, 2 do
					own[n], own[n + 1] = path[n], path[n + 1] - 4.2
				end
				room:Draw(
					own,
					turn,
					tall,
					if type(colour) == "function"
						then function(u, v)
							return colour(u, v + 4.2)
						end
						else colour,
					depth + 0.9
				)
			end
			pane({ -2.6, 0, 2.6, 0, 2.6, 8.4, -2.6, 8.4 }, k.ink, 0)
			pane({ -2.3, 0.3, 2.3, 0.3, 2.3, 8.1, -2.3, 8.1 }, function(_, v)
				return mix(0xFF9AC8, 0x2C2A80, min(v / 7, 1))
			end, 0.1)
			pane(oval(0.7, 5.8, 1.0, 1.0), 0xFFF4C0, 0.2)
			pane(oval(1.05, 6.0, 0.82, 0.82), 0x3E3890, 0.25)
			for i = 1, 9 do
				pane(Brush.star(-2 + 4 * hash(i, 1), 3.4 + 4.4 * hash(i, 2), 0.2, 0.3, 4), 0xFFFFFF, 0.25)
			end
			pane({ -0.1, 0.3, 0.1, 0.3, 0.1, 8.1, -0.1, 8.1 }, k.ink, 0.35)
			pane({ -2.3, 3.9, 2.3, 3.9, 2.3, 4.1, -2.3, 4.1 }, k.ink, 0.35)
			for side = -1, 1, 2 do
				local cloth = soft({
					{ side * 3.6, 9 },
					{ side * 1.2, 9 },
					{ side * 1.6, 5.4 },
					{ side * 2.7, 3.6 },
					{ side * 2.6, -0.4 },
					{ side * 3.8, -0.4 },
				}, 4)
				pane(Toon.grow(cloth, 0.14), k.ink, 0.45)
				pane(cloth, k.main, 0.55)
				pane({ side * 2.4, 4.2, side * 3.7, 4.4, side * 3.7, 3.8, side * 2.4, 3.6 }, k.gold, 0.65)
			end
			-- Pictures of herself. All of them.
			for i, p in { { 152, 20, 1.9 }, { 134, 27, 1.35 }, { 133, 13, 1.45 } } do
				local s = p[3]
				room:Draw(oval(0, 0, s * 1.05, s * 1.3), p[1], p[2], k.ink, 0.9)
				room:Draw(oval(0, 0, s * 0.95, s * 1.18), p[1], p[2], k.gold, 1.0)
				room:Draw(
					oval(0, 0, s * 0.76, s * 0.98),
					p[1],
					p[2],
					if i == 2 then 0x9BE0F0 else 0xFFD0EC,
					0.7
				)
				local hair = c.hair or 0xF0A0A0
				for n = 0, 6 do
					local a = -0.3 + n * 0.62
					room:Draw(
						oval(0.5 * s * cos(a), s * 0.14 + 0.5 * s * sin(a), s * 0.26, s * 0.26),
						p[1],
						p[2],
						hair,
						1.2
					)
				end
				room:Draw(oval(0, -s * 0.72, s * 0.5, s * 0.26), p[1], p[2], k.main, 1.25)
				room:Draw(oval(0, 0, s * 0.46, s * 0.46), p[1], p[2], c.skin or 0xFFE0D0, 1.3)
				room:Draw(
					{ -0.44 * s, 0.1 * s, 0.44 * s, 0.1 * s, 0.3 * s, 0.44 * s, -0.3 * s, 0.44 * s },
					p[1],
					p[2],
					hair,
					1.35
				)
				for side = -1, 1, 2 do
					room:Draw(oval(side * s * 0.2, -s * 0.05, s * 0.07, s * 0.12), p[1], p[2], k.ink, 1.4)
				end
				room:Draw({ -0.1 * s, -0.24 * s, 0.1 * s, -0.24 * s, 0, -0.32 * s }, p[1], p[2], k.ink, 1.4)
				room:Draw({
					-0.3 * s,
					0.62 * s,
					0.3 * s,
					0.62 * s,
					0.36 * s,
					0.94 * s,
					0.14 * s,
					0.76 * s,
					0,
					1.02 * s,
					-0.14 * s,
					0.76 * s,
					-0.36 * s,
					0.94 * s,
				}, p[1], p[2], k.gold, 1.45)
			end
		else
			-- A stage of light.
			local low, mid, top = 0xFF9AE0, 0xB03AC8, 0x2C0E5A
			local rows: { any } = { { -60, 0x5A1A8A }, { -4, 0xE070D8 } }
			for up = 0, 84, 6 do
				local s = up / 70
				table.insert(
					rows,
					{ up, if s < 0.4 then mix(low, mid, s / 0.4) else mix(mid, top, min((s - 0.4) / 0.5, 1)) }
				)
			end
			table.insert(rows, { 90, top })
			room:Wall(rows)
			for i = 0, 6 do
				local turn = 180 + (i - 3) * 30
				room:Beam(
					{ 180 + (i - 3) * 9, -6 },
					{ turn, 80 },
					3.4,
					25,
					if i % 2 == 0 then 0xFFD8F4 else 0xD4EEFF,
					mix(mid, top, 0.3),
					0.3
				)
			end
			for i = 1, 90 do
				local s = 0.18 + 0.5 * hash(i, 3) ^ 2
				room:Draw(
					Brush.star(0, 0, s, 0.24, 4),
					180 + (hash(i, 1) - 0.5) * 190,
					2 + 70 * hash(i, 2),
					if i % 3 == 0 then 0xCBEFFF else 0xFFFFFF,
					0.7
				)
			end
			-- Rock crystal grows round it.
			for i = 0, 21 do
				local turn = 100 + i * 7.6
				local tall = 1.6 + 11 * (abs(turn - 180) / 80) ^ 1.2 + 4.5 * hash(i, 5)
				local wide = 0.9 + 1.3 * hash(i, 6)
				local lean = (turn - 180) / 80 * 3.4 + 2.2 * (hash(i, 8) - 0.5)
				local tone = if i % 2 == 0 then 0xFF7AD0 else 0x8FD8FF
				local path = {
					-wide,
					-8,
					wide,
					-8,
					wide + lean * 0.7,
					tall * 0.72,
					lean,
					tall,
					-wide + lean * 0.7,
					tall * 0.62,
				}
				room:Draw(Toon.grow(path, 0.2), turn, -4, k.ink, 0.8 + 0.01 * i)
				room:Draw(path, turn, -4, mix(tone, 0x7A2AB0, 0.35), 0.9 + 0.01 * i)
				room:Draw(
					{ -wide * 0.7, -8, 0, -8, lean * 0.9, tall * 0.95, -wide * 0.7 + lean * 0.7, tall * 0.6 },
					turn,
					-4,
					mix(tone, 0xFFFFFF, 0.25),
					1 + 0.01 * i
				)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

-- ─── For every day ───────────────────────────────────────────────────────────────────

function Gems.hand(kit: Any, mood: string): Any
	return make(kit, "hand" .. mood, function(card, k, w)
		card:Fill(box(-0.24, -2.3, 0.24, -0.8), k.ink)
		card:Fill(box(-0.15, -2.2, 0.15, -0.8), k.gold)
		card:Fill(oval(0, -2.3, 0.32, 0.3), k.ink)
		card:Fill(oval(0, -2.3, 0.22, 0.2), k.pink)
		card:Fill(oval(0, 0, 1.14, 1.2), k.ink)
		card:Fill(oval(0, 0, 1.03, 1.09), k.gold)
		card:Fill(oval(0, 0, 0.86, 0.92), k.ink)
		card:Fill(oval(0, 0, 0.79, 0.85), 0xBDB2FF)
		card:Fill({ -0.6, 0.35, -0.3, 0.68, -0.66, 0.1 }, 0xFFFFFF)
		if mood == "love" then
			for side = -1, 1, 2 do
				local u, s = side * 0.32, 0.23
				local path = soft({
					{ u, 0.12 - s },
					{ u + s, 0.16 },
					{ u + s * 0.8, 0.34 },
					{ u + s * 0.3, 0.35 },
					{ u, 0.26 },
					{ u - s * 0.3, 0.35 },
					{ u - s * 0.8, 0.34 },
					{ u - s, 0.16 },
				}, 3)
				card:Rim(path, 0.05, k.ink)
				card:Fill(path, 0xFF4F9A)
				card:Fill(oval(side * 0.52, -0.2, 0.15, 0.1), 0xFF8FC0)
			end
			card:Fill(soft({ { -0.2, -0.22 }, { 0.2, -0.22 }, { 0.12, -0.46 }, { -0.12, -0.46 } }, 3), k.ink)
		else
			Pals.face(card, w, { x = 0, y = 0.12, size = 0.66, mood = mood, ink = k.ink })
		end
		stone(card, k, 0, 1.2, 0.26, k.rose, k.pink, k.main, 0.06)
	end)
end

function Gems.gem(kit: Any, step: number, kind: number): Any
	return make(kit, "gem" .. step .. kind, function(card, k, w)
		local a, b = if step == 1 then 0.12 else 0, if step == 1 then 0 else 0.12
		for side = -1, 1, 2 do
			local up = if side < 0 then a else b
			card:Line({ { side * 0.2, 0.5 }, { side * 0.22, 0.06 + up } }, 0.13, k.ink, 1)
			card:Fill(oval(side * 0.26 + 0.03, 0.06 + up, 0.17, 0.09), k.ink)
		end
		local tones = if kind == 1 then { k.blush, k.rose, k.pink } else { k.white, k.frost, k.ice }
		local u, v, s = 0, 0.82, 0.62
		stone(card, k, u, v, s, tones[1], tones[2], tones[3], 0.08)
		Pals.face(card, w, { x = 0, y = 0.84, size = 0.44, mood = "open", ink = k.ink })
	end)
end

function Gems.bottle(kit: Any, how: string): Any
	return make(kit, "bottle" .. how, function(card, k, w)
		-- The bulb and its hose.
		local big = if how == "press" then 0.62 elseif how == "big" then 1.5 elseif how == "oh" then 0.8 else 1
		card:Line(
			{ { 0, 3.7 }, { -0.9, 3.9 }, { -1.5, 3.4 }, { -1.7, 2.7 } },
			{ 0.36, 0.34, 0.34, 0.34 },
			k.ink,
			5
		)
		card:Line(
			{ { 0, 3.7 }, { -0.9, 3.9 }, { -1.5, 3.4 }, { -1.7, 2.7 } },
			{ 0.18, 0.16, 0.16, 0.16 },
			k.gold,
			5
		)
		local bu, bv, bw, bh = -1.75, 2.1, 0.78 * big, 0.86 * (if how == "press" then 0.95 else big)
		card:Fill(oval(bu, bv, bw + 0.12, bh + 0.12), k.ink)
		card:Fill(oval(bu, bv, bw, bh), k.pink)
		for i = -1, 1 do
			card:Line({
				{ bu + i * bw * 0.4, bv + bh * 0.8 },
				{ bu + i * bw * 0.62, bv },
				{ bu + i * bw * 0.4, bv - bh * 0.8 },
			}, { 0.03, 0.09, 0.03 }, k.main, 4)
		end
		card:Fill(oval(bu - bw * 0.4, bv + bh * 0.42, bw * 0.2, bh * 0.14, 0.5), 0xFFFFFF)
		-- A tassel.
		card:Line({ { bu, bv - bh }, { bu, bv - bh - 0.5 } }, { 0.24, 0.42 }, k.ink, 1)
		card:Line({ { bu, bv - bh }, { bu, bv - bh - 0.44 } }, { 0.1, 0.28 }, k.gold, 1)
		-- The neck, the nozzle.
		card:Fill(box(-0.5, 2.9, 0.5, 4.1), k.ink)
		card:Fill(box(-0.39, 3.0, 0.39, 4.0), k.gold)
		card:Fill(box(-0.3, 3.1, -0.1, 3.9), k.coin)
		card:Fill({ 0.35, 3.5, 0.95, 3.42, 0.95, 4.08, 0.35, 4.0 }, k.ink)
		card:Fill({ 0.4, 3.6, 0.86, 3.54, 0.86, 3.96, 0.4, 3.9 }, k.coin)
		stone(card, k, 0, 4.45, 0.42, k.white, k.frost, k.ice, 0.09)
		-- The bottle: a stone itself.
		local path = { -1.55, 0.9, -0.85, 0, 0.85, 0, 1.55, 0.9, 1.4, 2.2, 0.6, 3.0, -0.6, 3.0, -1.4, 2.2 }
		card:Rim(path, 0.13, k.ink)
		card:Fill(path, k.rose)
		card:Fill({ -1.55, 0.9, -0.85, 0, 0.85, 0, 1.55, 0.9, 1.47, 1.6, -1.47, 1.6 }, k.pink)
		card:Fill({ -1.4, 2.2, -0.6, 3.0, -0.3, 3.0, -0.95, 1.6, -1.47, 1.6 }, k.blush)
		card:Fill({ 1.4, 2.2, 0.6, 3.0, 0.95, 1.6, 1.47, 1.6 }, 0xFF9ADB)
		Pals.face(card, w, {
			x = 0,
			y = 1.72,
			size = 1.0,
			mood = if how == "oh"
				then "oh"
				elseif how == "big" then "grr"
				elseif how == "press" then "happy"
				else "smile",
			ink = k.ink,
		})
	end)
end

function Gems.mist(kit: Any): Any
	return make(kit, "mist", function(card, k)
		local rows = {
			{ 0, 0, 0.62 },
			{ -0.55, -0.12, 0.42 },
			{ 0.55, -0.1, 0.44 },
			{ -0.28, 0.4, 0.42 },
			{ 0.32, 0.42, 0.4 },
			{ 0, -0.42, 0.46 },
		}
		for _, p in rows do
			card:Fill(oval(p[1], p[2], p[3], p[3] * 0.9), 0xFF9ADB)
		end
		for _, p in rows do
			card:Fill(oval(p[1] - 0.03, p[2] + 0.05, p[3] * 0.86, p[3] * 0.77), 0xFFC4EC)
		end
		for _, p in rows do
			card:Fill(oval(p[1] - 0.06, p[2] + 0.12, p[3] * 0.6, p[3] * 0.5), 0xFFE9F8)
		end
		for i = 1, 7 do
			sparkle(
				card,
				1.3 * (hash(i, 1) - 0.5),
				1.1 * (hash(i, 2) - 0.5),
				0.1 + 0.07 * hash(i, 3),
				if i % 2 == 0 then k.gold else 0xFFFFFF
			)
		end
	end)
end

return Gems
