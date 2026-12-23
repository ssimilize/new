--!native
--[[
	Umbra: the king of shadows and his court (set shadowking). Cats made of night with a violet edge and stars in their fur.
	All faces are drawn for a head whose half width is 1, its middle at the origin, so small ones and the giant share them.

		Umbra.small(kit, kind) -> thing       one of the court, kind 1..3: a head and a body that ends in wisps, down to -1.5
		Umbra.back(kit) -> thing              the king as he lies: back and paws, down to -1.45, 2.1 to each side
		Umbra.head(kit) -> thing              his head, before it
		Umbra.hand(kit) -> thing              his paw held out, seen from its toes: she stands on it, its top at the origin, 1 to each
		                                      side
		Umbra.maw(kit) -> thing               his mouth, wide open, one unit to each side: to be swallowed by
		Umbra.face(kit, mood) -> thing        "nap" "proud" "want" "gulp" "yawn" "peek" "wide" "droop" "content"; put it 0.05 nearer
		Umbra.crown(kit) -> thing             one unit wide, its foot at the origin
		Umbra.ring(kit) -> thing              the same crown as a real one, in studs: 5 wide, she stands in it like in a tower
		Umbra.floor(kit) -> thing             his head as a shadow on the ground, 1 to each side; up in the drawing = away from
		                                      who looks: Umbra.lie(kit, place, turn?) -> cframe
		Umbra.floorEyes(kit, mood) -> thing   the eyes in it: "nap" "wide"
		Umbra.puddle(kit) -> thing            a small round shadow, 1 to each side
		Umbra.arm(kit) Umbra.tail(kit)        in studs: see there
		Umbra.bubble(kit)                     what a sleeper blows out of his nose, one unit wide, it hangs at its left lower edge
]]

local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local Brush = Toon.Brush
local rad, sin, cos = math.rad, math.sin, math.cos
local CARD = { line = 0, tones = false }

local Umbra = {}

local function mirror(half: { { number } }): { { number } }
	local all = table.clone(half)
	for i = #half, 1, -1 do
		if math.abs(half[i][1]) > 0.01 then
			table.insert(all, { -half[i][1], half[i][2] })
		end
	end
	return all
end

local HEAD = mirror({
	{ 0, 0.6 },
	{ 0.3, 0.62 },
	{ 0.48, 0.72 },
	{ 0.72, 1.12 },
	{ 0.85, 1.12 },
	{ 0.94, 0.66 },
	{ 1.03, 0.2 },
	{ 1.0, -0.2 },
	{ 0.76, -0.54 },
	{ 0.36, -0.7 },
	{ 0, -0.73 },
})

function Umbra.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.main, 0x0A0516, 0.75),
		night = mix(c.main, 0x150C28, 0.45),
		deep = mix(c.main, 0x0A0516, 0.5),
		edge = mix(c.second, c.accent, 0.12),
		lit = mix(c.accent, 0xFFFFFF, 0.12),
		eye = mix(c.accent, 0xF2D4FF, 0.55),
		rose = mix(c.accent, 0xFF6FB5, 0.55),
		pale = mix(c.accent, 0xFFFFFF, 0.8),
	}
end

-- Night with an edge: rim, violet, and the dark inside.
local function fur(card: Any, path: { number }, k: Any, wide: number, rim: number?, inside: any?)
	card:Rim(path, rim or wide * 0.55, k.ink)
	card:Fill(path, k.edge)
	card:Fill(Toon.grow(path, -wide), inside or k.night)
end

local function stars(card: Any, k: Any, rows: { { number } })
	for _, r in rows do
		card:Fill(Brush.star(r[1], r[2], r[3], 0.3, 4), k.lit)
	end
end

local WISPS = {
	{
		{ 0.42, -0.5 },
		{ 0.5, -0.85 },
		{ 0.62, -1.12 },
		{ 0.92, -1.2 },
		{ 0.6, -1.36 },
		{ 0.32, -1.22 },
		{ 0.18, -1.44 },
		{ -0.12, -1.52 },
		{ -0.12, -1.3 },
		{ -0.36, -1.24 },
		{ -0.62, -1.38 },
		{ -0.54, -1.1 },
		{ -0.48, -0.8 },
		{ -0.42, -0.5 },
	},
	{
		{ 0.42, -0.5 },
		{ 0.48, -0.8 },
		{ 0.54, -1.1 },
		{ 0.66, -1.4 },
		{ 0.34, -1.26 },
		{ 0.1, -1.22 },
		{ 0.02, -1.48 },
		{ -0.34, -1.52 },
		{ -0.28, -1.28 },
		{ -0.6, -1.2 },
		{ -0.94, -1.3 },
		{ -0.7, -1.02 },
		{ -0.5, -0.8 },
		{ -0.42, -0.5 },
	},
}

function Umbra.small(kit: Any, kind: number): Any
	return Toon.thing(kit, "umbra.small" .. kind, function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		fur(card, Brush.smooth(WISPS[kind % 2 + 1], true, 3), k, 0.1, 0.07)
		card:Up(0.02)
		local head = Brush.smooth(HEAD, true, 4)
		fur(card, head, k, 0.1, 0.07)
		for side = -1, 1, 2 do
			card:Fill(
				Brush.smooth({ { side * 0.6, 0.72 }, { side * 0.76, 0.98 }, { side * 0.84, 0.62 } }, true, 3),
				if kind == 2 then k.rose else k.edge
			)
		end
		if kind == 3 then
			-- One of them has a pale patch.
			card:Fill(Brush.oval(0.44, 0.12, 0.34, 0.36), k.edge)
		end
		stars(card, k, { { -0.12, 0.42, 0.09 }, { 0.05, -0.98, 0.1 }, { -0.7, -0.05, 0.06 } })
		return card.shape
	end, CARD)
end

-- Light lies on the floor of his hall: below he is less dark, so that somebody dark can stand before him.
local function dusk(w: Any, k: Any, low: number, high: number): (number, number) -> number
	local mix = w.Colour.mix
	return function(_, y)
		return mix(mix(k.lit, k.night, 0.5), k.night, math.clamp((y - low) / (high - low), 0, 1))
	end
end

function Umbra.back(kit: Any): Any
	return Toon.thing(kit, "umbra.back", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local back = Brush.smooth(
			mirror({
				{ 0, 0.42 },
				{ 1.0, 0.5 },
				{ 1.7, 0.16 },
				{ 2.08, -0.5 },
				{ 2.14, -1.2 },
				{ 1.9, -1.5 },
				{ 0, -1.5 },
			}),
			true,
			7
		)
		fur(card, back, k, 0.06, 0.035, dusk(w, k, -1.5, 0.2))
		stars(card, k, {
			{ 1.35, 0.02, 0.07 },
			{ 1.7, -0.5, 0.045 },
			{ 1.42, -0.86, 0.06 },
			{ -1.3, -0.1, 0.05 },
			{ -1.66, -0.6, 0.07 },
			{ -1.4, -1.0, 0.04 },
			{ 1.86, -1.0, 0.035 },
		})
		-- He lies on his paws.
		for side = -1, 1, 2 do
			local paw = Brush.smooth({
				{ side * 0.1, -0.92 },
				{ side * 0.5, -0.72 },
				{ side * 1.15, -0.8 },
				{ side * 1.42, -1.12 },
				{ side * 1.2, -1.42 },
				{ side * 0.5, -1.46 },
				{ side * 0.12, -1.3 },
			}, true, 6)
			fur(card, paw, k, 0.055, 0.03, dusk(w, k, -1.6, -0.7))
			for i = 0, 1 do
				local x = side * (0.42 + i * 0.32)
				card:Line({ { x, -1.2 }, { x - side * 0.03, -1.4 } }, { 0.03, 0.05 }, k.edge)
			end
		end
		return card.shape
	end, CARD)
end

function Umbra.head(kit: Any): Any
	return Toon.thing(kit, "umbra.head", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local head = Brush.smooth(HEAD, true, 8)
		fur(card, head, k, 0.055, 0.035)
		for side = -1, 1, 2 do
			card:Fill(
				Brush.smooth({ { side * 0.58, 0.7 }, { side * 0.77, 1.0 }, { side * 0.86, 0.62 } }, true, 6),
				k.edge
			)
			-- Fur on the cheeks.
			card:Fill({ side * 0.98, 0.0, side * 1.16, -0.12, side * 0.97, -0.16 }, k.edge)
			card:Fill({ side * 0.96, -0.16, side * 1.1, -0.32, side * 0.88, -0.32 }, k.edge)
		end
		stars(card, k, {
			{ -0.16, 0.44, 0.06 },
			{ 0.12, 0.34, 0.035 },
			{ -0.74, 0.34, 0.035 },
			{ 0.8, 0.22, 0.045 },
		})
		return card.shape
	end, CARD)
end

function Umbra.hand(kit: Any): Any
	return Toon.thing(kit, "umbra.hand", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local inside = dusk(w, k, -1.7, -0.1)
		local arm = Brush.smooth({
			{ -0.72, -0.5 },
			{ 0.72, -0.5 },
			{ 0.7, -1.4 },
			{ 0.62, -3.4 },
			{ -0.62, -3.4 },
			{ -0.7, -1.4 },
		}, true, 4)
		fur(card, arm, k, 0.06, 0.035, inside)
		local palm = Brush.smooth({
			{ -0.98, -0.16 },
			{ -0.6, 0.06 },
			{ 0, 0.03 },
			{ 0.6, 0.06 },
			{ 0.98, -0.16 },
			{ 0.92, -0.62 },
			{ 0.4, -0.84 },
			{ -0.4, -0.84 },
			{ -0.92, -0.62 },
		}, true, 6)
		fur(card, palm, k, 0.06, 0.035, inside)
		-- Four toes, and what a cat has under them.
		for i = -1.5, 1.5 do
			local x = i * 0.46
			local toe = Brush.oval(x, -0.3 - 0.06 * math.abs(i), 0.27, 0.3)
			fur(card, toe, k, 0.045, 0.03, inside)
			card:Fill(Brush.oval(x, -0.36 - 0.06 * math.abs(i), 0.13, 0.15), k.rose)
		end
		stars(card, k, { { -0.3, -1.3, 0.07 }, { 0.26, -1.7, 0.05 }, { 0.05, -2.3, 0.06 } })
		return card.shape
	end, CARD)
end

function Umbra.maw(kit: Any): Any
	return Toon.thing(kit, "umbra.maw", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local mix = w.Colour.mix
		local mouth = Brush.smooth(
			mirror({ { 0, 0.62 }, { 0.6, 0.72 }, { 1.0, 0.3 }, { 0.9, -0.4 }, { 0.42, -0.76 }, { 0, -0.8 } }),
			true,
			8
		)
		card:Rim(mouth, 0.1, k.edge)
		local gum, far = mix(k.rose, 0x6A0F58, 0.72), 0x240A34
		card:Fill(mouth, gum)
		-- The way down, darker and darker.
		for i, share in { 0.78, 0.58, 0.4 } do
			local path = {}
			for n = 1, #mouth, 2 do
				path[n], path[n + 1] = mouth[n] * share, mouth[n + 1] * share + 0.1
			end
			card:Fill(path, mix(gum, far, i / 3))
		end
		-- The drop at the back of the throat is a small star.
		card:Line({ { 0, 0.46 }, { 0, 0.3 } }, { 0.05, 0.03 }, k.rose)
		card:Fill(Brush.star(0, 0.2, 0.12, 0.5, 5), k.lit)
		card:Fill(
			Brush.smooth({
				{ -0.52, -0.62 },
				{ -0.36, -0.3 },
				{ 0, -0.36 },
				{ 0.36, -0.3 },
				{ 0.52, -0.62 },
				{ 0, -0.79 },
			}, true, 6),
			k.rose
		)
		card:Line({ { 0, -0.38 }, { 0, -0.7 } }, { 0.03, 0.05 }, mix(k.rose, k.ink, 0.35))
		for side = -1, 1, 2 do
			card:Fill({ side * 0.78, 0.62, side * 0.44, 0.7, side * 0.56, 0.2 }, 0xFFFFFF)
			card:Fill({ side * 0.72, -0.6, side * 0.5, -0.72, side * 0.58, -0.38 }, k.pale)
		end
		return card.shape
	end, CARD)
end

local EYE = { 0.45, 0.02 }

function Umbra.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "umbra.face." .. mood, function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local mix = w.Colour.mix
		local function ball(x: number, r: number, tall: number, slit: number, lid: number?)
			local y = EYE[2]
			card:Fill(Brush.oval(x, y, r + 0.05, tall + 0.05), k.edge)
			card:Fill(Brush.oval(x, y, r, tall), function(_, v)
				return mix(k.lit, k.pale, math.clamp((v - y + tall) / (2 * tall), 0, 1))
			end)
			card:Fill(Brush.oval(x, y - 0.01, slit, tall * 0.8), k.ink)
			card:Fill(Brush.oval(x + r * 0.34, y + tall * 0.36, r * 0.2, tall * 0.2), 0xFFFFFF)
			card:Fill(Brush.oval(x - r * 0.4, y - tall * 0.4, r * 0.1, tall * 0.1), 0xFFFFFF)
			if lid then
				-- The lid comes down over it.
				local path = {}
				for i = 0, 10 do
					local a = rad(180 * i / 10)
					table.insert(path, x + cos(a) * (r + 0.075))
					table.insert(path, y + math.max(sin(a) * (tall + 0.075), lid * tall))
				end
				card:Fill(path, k.night)
				card:Line(
					{ { x - r - 0.05, y + lid * tall }, { x + r + 0.05, y + lid * tall } },
					0.05,
					k.edge
				)
			end
		end
		for side = -1, 1, 2 do
			local x, y = EYE[1] * side, EYE[2]
			if mood == "nap" or (mood == "peek" and side == 1) then
				-- Asleep: a heavy half moon, as on his sheet.
				card:Fill(
					Brush.smooth({
						{ x - 0.27, y + 0.04 },
						{ x, y - 0.03 },
						{ x + 0.27, y + 0.04 },
						{ x + 0.17, y - 0.1 },
						{ x, y - 0.15 },
						{ x - 0.17, y - 0.1 },
					}, true, 5),
					k.eye
				)
			elseif mood == "proud" or mood == "content" then
				card:Line({
					{ x - 0.24, y - 0.07 },
					{ x - 0.1, y + 0.11 },
					{ x + 0.1, y + 0.11 },
					{ x + 0.24, y - 0.07 },
				}, { 0.05, 0.085, 0.085, 0.05 }, k.eye)
			elseif mood == "yawn" then
				card:Line(
					{ { x - side * 0.22, y + 0.12 }, { x + side * 0.14, y }, { x - side * 0.2, y - 0.08 } },
					{ 0.05, 0.08, 0.05 },
					k.eye,
					2
				)
			elseif mood == "want" then
				ball(x, 0.23, 0.27, 0.12)
			elseif mood == "gulp" then
				ball(x, 0.27, 0.3, 0.045)
			elseif mood == "peek" then
				ball(x, 0.25, 0.25, 0.05, 0.1)
			elseif mood == "wide" then
				ball(x, 0.31, 0.34, 0.055)
			elseif mood == "droop" then
				ball(x, 0.27, 0.27, 0.1, 0.0)
			end
			if mood ~= "wide" and mood ~= "peek" then
				card:Fill(Brush.oval(x + side * 0.28, y - 0.27, 0.13, 0.07), k.rose)
			end
		end
		local y = -0.27
		card:Fill(
			Brush.smooth(
				{ { -0.07, y + 0.05 }, { 0, y + 0.065 }, { 0.07, y + 0.05 }, { 0, y - 0.03 } },
				true,
				3
			),
			k.rose
		)
		if mood == "yawn" then
			-- Everything there is: tongue, two fangs, and the night goes on inside.
			local mouth = Brush.smooth(
				mirror({
					{ 0, y - 0.05 },
					{ 0.2, y - 0.03 },
					{ 0.34, y - 0.16 },
					{ 0.3, y - 0.36 },
					{ 0.14, y - 0.47 },
					{ 0, y - 0.49 },
				}),
				true,
				7
			)
			card:Rim(mouth, 0.035, k.edge)
			card:Fill(mouth, mix(k.rose, 0x4A0F4A, 0.8))
			card:Fill(Brush.oval(0, y - 0.38, 0.19, 0.095), k.rose)
			for side = -1, 1, 2 do
				card:Fill({ side * 0.24, y - 0.06, side * 0.12, y - 0.045, side * 0.17, y - 0.19 }, 0xFFFFFF)
			end
		elseif mood == "gulp" then
			card:Fill(Brush.oval(0, y - 0.15, 0.07, 0.085), k.eye)
		else
			card:Line({
				{ -0.17, y - 0.07 },
				{ -0.085, y - 0.14 },
				{ 0, y - 0.05 },
				{ 0.085, y - 0.14 },
				{ 0.17, y - 0.07 },
			}, 0.045, k.eye)
		end
		return card.shape
	end, CARD)
end

function Umbra.crown(kit: Any): Any
	return Toon.thing(kit, "umbra.crown", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local mix = w.Colour.mix
		local light, shade = mix(c.metal, 0xFFFFFF, 0.45), mix(c.metal, c.main, 0.3)
		local path = { -0.42, 0, 0, -0.05, 0.42, 0, 0.56, 0.6, 0.27, 0.33, 0, 0.72, -0.27, 0.33, -0.56, 0.6 }
		card:Rim(path, 0.06, k.ink)
		for i, tip in { { -0.56, 0.63 }, { 0, 0.76 }, { 0.56, 0.63 } } do
			card:Fill(Brush.oval(tip[1], tip[2], 0.13, 0.13), k.ink)
			card:Fill(Brush.oval(tip[1], tip[2], 0.08, 0.08), if i == 2 then c.accent else light)
		end
		card:Fill(path, function(u)
			return if u < 0 then light else c.metal
		end)
		card:Fill({ 0.12, -0.035, 0.42, 0, 0.56, 0.6, 0.27, 0.33 }, shade)
		card:Fill(
			{ -0.42, 0, 0, -0.05, 0.42, 0, 0.445, 0.12, 0, 0.07, -0.445, 0.12 },
			mix(c.metal, c.main, 0.45)
		)
		for i = -1, 1 do
			card:Fill(Brush.oval(i * 0.24, 0.045, 0.05, 0.05), if i == 0 then c.accent else k.pale)
		end
		return card.shape
	end, CARD)
end

local SPIKES, ROUND, WIDE = 8, 48, 2.5

function Umbra.ring(kit: Any): Any
	return Toon.thing(kit, "umbra.ring", function(w, c)
		local S, mix = w.Shape, w.Colour.mix
		local shape = S.new()
		local owner = shape:Part("ball")
		local light, dark = mix(c.metal, 0xFFFFFF, 0.5), mix(c.metal, c.main, 0.35)
		local band = mix(c.metal, c.main, 0.5)
		local rows = {}
		for i = 0, ROUND - 1 do
			local a = i / ROUND * 2 * math.pi
			local s = i / ROUND * SPIKES % 1
			local up = 1.0 + 1.25 * math.abs(1 - 2 * s) ^ 1.15
			local out = WIDE + 0.16 * up
			rows[i] = {
				outer = {
					shape:Vertex(sin(a) * WIDE, 0, cos(a) * WIDE),
					shape:Vertex(sin(a) * (WIDE + 0.08), 0.5, cos(a) * (WIDE + 0.08)),
					shape:Vertex(sin(a) * out, up, cos(a) * out),
				},
				inner = {
					shape:Vertex(sin(a) * (WIDE - 0.18), 0, cos(a) * (WIDE - 0.18)),
					shape:Vertex(sin(a) * (out - 0.18), up, cos(a) * (out - 0.18)),
				},
			}
		end
		local function quad(a: number, b: number, d: number, e: number, colour: number)
			shape:Triangle(a, b, d, colour, -1, owner)
			shape:Triangle(a, d, e, colour, -1, owner)
		end
		for i = 0, ROUND - 1 do
			local p, q = rows[i], rows[(i + 1) % ROUND]
			local face = if i % (ROUND // SPIKES) < ROUND // SPIKES // 2 then light else c.metal
			quad(p.outer[1], q.outer[1], q.outer[2], p.outer[2], band)
			quad(p.outer[2], q.outer[2], q.outer[3], p.outer[3], face)
			quad(p.outer[3], q.outer[3], q.inner[2], p.inner[2], light)
			quad(q.inner[1], p.inner[1], p.inner[2], q.inner[2], dark)
		end
		for i = 0, SPIKES - 1 do
			local a = i / SPIKES * 2 * math.pi
			local out = WIDE + 0.27
			shape:Add(
				S.ball(V(0.52, 0.52, 0.52), 2):Paint(if i % 2 == 0 then c.accent else light),
				CFrame.new(sin(a) * out, 2.4, cos(a) * out)
			)
			local b = a + math.pi / SPIKES
			shape:Add(
				S.ball(V(0.34, 0.34, 0.2), 1)
					:Paint(if i % 2 == 0 then mix(c.accent, 0xFFFFFF, 0.6) else c.accent),
				CFrame.new(sin(b) * (WIDE + 0.06), 0.27, cos(b) * (WIDE + 0.06)) * CFrame.Angles(0, b, 0)
			)
		end
		return shape
	end, { line = 0.05, tones = { level = 0, depth = 0.8 } })
end

function Umbra.puddle(kit: Any): Any
	return Toon.thing(kit, "umbra.puddle", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local path = {}
		for i = 0, 27 do
			local a = i / 28 * 2 * math.pi
			local r = 1 + 0.05 * sin(a * 5)
			table.insert(path, cos(a) * r)
			table.insert(path, sin(a) * r)
		end
		card:Fill(Toon.grow(path, 0.05), k.ink)
		card:Fill(path, k.edge)
		card:Fill(Toon.grow(path, -0.13), k.night)
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Umbra.lie(kit: Any, place: Vector3, turn: number?): CFrame
	local out = kit:Facing(place).LookVector * V(1, 0, 1)
	out = if out.Magnitude > 0.05 then out.Unit else V(0, 0, 1)
	return CFrame.lookAt(place, place + out) * CFrame.Angles(0, turn or 0, 0)
end

local LIE = 1.15 -- the drawing is a little longer than wide, because it is seen so flat

function Umbra.floor(kit: Any): Any
	return Toon.thing(kit, "umbra.floor", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local head = Brush.smooth(HEAD, true, 6)
		for i = 2, #head, 2 do
			head[i] *= LIE
		end
		card:Fill(Toon.grow(head, 0.035), k.ink)
		card:Fill(head, k.edge)
		card:Fill(Toon.grow(head, -0.05), k.night)
		card:Fill(Brush.oval(0, 0.05, 0.62, 0.5), k.deep)
		for side = -1, 1, 2 do
			card:Fill(
				Brush.smooth({ { side * 0.6, 0.82 }, { side * 0.76, 1.12 }, { side * 0.84, 0.72 } }, true, 4),
				k.edge
			)
		end
		stars(card, k, {
			{ -0.3, 0.52, 0.055 },
			{ 0.42, 0.42, 0.04 },
			{ -0.8, 0.2, 0.045 },
			{ 0.76, 0.0, 0.05 },
			{ 0.1, 0.62, 0.03 },
		})
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Umbra.floorEyes(kit: Any, mood: string): Any
	return Toon.thing(kit, "umbra.floorEyes." .. mood, function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		for side = -1, 1, 2 do
			local x, y = side * 0.52, -0.36
			if mood == "nap" then
				card:Line(
					{ { x - 0.2, y + 0.05 }, { x, y - 0.06 }, { x + 0.2, y + 0.05 } },
					{ 0.05, 0.12, 0.05 },
					k.eye
				)
			else
				card:Fill(Brush.oval(x, y, 0.23, 0.27), k.edge)
				card:Fill(Brush.oval(x, y, 0.19, 0.23), k.eye)
				card:Fill(Brush.oval(x, y - 0.01, 0.055, 0.18), k.ink)
				card:Fill(Brush.oval(x + 0.07, y + 0.09, 0.045, 0.06), 0xFFFFFF)
			end
		end
		card:Line(
			{ { -0.12, -0.6 }, { -0.06, -0.66 }, { 0, -0.6 }, { 0.06, -0.66 }, { 0.12, -0.6 } },
			0.045,
			k.eye
		)
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

-- Out of the ground at (-2.6, -4), over, and the paw hangs at (0, 0): put it where the paw has to be.
function Umbra.arm(kit: Any): Any
	return Toon.thing(kit, "umbra.arm", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local points =
			{ { -2.0, -8.6 }, { -2.6, -4.6 }, { -2.65, -0.9 }, { -1.6, 1.15 }, { -0.35, 0.95 }, { 0, 0.1 } }
		local widths = { 2.3, 1.7, 1.35, 1.2, 1.15, 1.2 }
		local thin, rim = {}, {}
		for i, one in widths do
			thin[i], rim[i] = one - 0.3, one + 0.16
		end
		card:Fill(Brush.ribbon(points, rim, 7), k.ink)
		card:Fill(Brush.ribbon(points, widths, 7), k.edge)
		card:Fill(Brush.ribbon(points, thin, 7), k.night)
		stars(
			card,
			k,
			{ { -2.6, -3.6, 0.22 }, { -2.5, -0.7, 0.16 }, { -2.4, -6, 0.17 }, { -1.5, 1.0, 0.15 } }
		)
		card:Up(0.02)
		local paw = Brush.smooth({
			{ -0.75, 0.42 },
			{ 0, 0.6 },
			{ 0.75, 0.42 },
			{ 0.92, -0.18 },
			{ 0.6, -0.66 },
			{ 0, -0.6 },
			{ -0.6, -0.66 },
			{ -0.92, -0.18 },
		}, true, 5)
		fur(card, paw, k, 0.14, 0.09)
		for i = -1, 1 do
			local toe = Brush.oval(i * 0.55, -0.6 - 0.1 * (1 - math.abs(i)), 0.34, 0.3)
			card:Rim(toe, 0.08, k.edge)
			card:Fill(toe, k.night)
		end
		return card.shape
	end, CARD)
end

-- Its root at the origin, it curls up to the right: 5 high, with smoke for a tip.
function Umbra.tail(kit: Any): Any
	return Toon.thing(kit, "umbra.tail", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local points = {
			{ 0, -0.4 },
			{ 1.3, 0.1 },
			{ 2.3, 1.1 },
			{ 2.2, 2.4 },
			{ 1.4, 3.3 },
			{ 1.6, 4.4 },
			{ 2.5, 5.2 },
		}
		local widths = { 1.3, 1.35, 1.3, 1.2, 1.1, 0.95, 0.35 }
		local thin, rim = {}, {}
		for i, one in widths do
			thin[i], rim[i] = math.max(one - 0.3, 0.05), one + 0.16
		end
		card:Fill(Brush.ribbon(points, rim, 7), k.ink)
		card:Fill(Brush.ribbon(points, widths, 7), k.edge)
		card:Fill(Brush.ribbon(points, thin, 7), k.night)
		for _, p in { { 3.1, 5.3, 0.27 }, { 3.6, 4.9, 0.17 }, { 3.2, 6.0, 0.15 } } do
			card:Fill(Brush.oval(p[1], p[2], p[3] + 0.06, p[3] + 0.06), k.ink)
			card:Fill(Brush.oval(p[1], p[2], p[3], p[3]), k.edge)
		end
		stars(card, k, { { 1.7, 0.5, 0.18 }, { 2.2, 1.9, 0.14 }, { 1.5, 3.4, 0.16 } })
		return card.shape
	end, CARD)
end

function Umbra.bubble(kit: Any): Any
	return Toon.thing(kit, "umbra.bubble", function(w, c)
		local card, k = Toon.card(w), Umbra.colours(w, c)
		local mix = w.Colour.mix
		local ball = Brush.oval(0.46, 0.46, 0.46, 0.46, 0, nil, 30)
		card:Rim(ball, 0.03, k.edge)
		card:Fill(ball, function(u, v)
			return mix(k.lit, mix(k.pale, 0x9FE0FF, 0.35), math.clamp((u + v) / 1.7, 0, 1))
		end)
		card:Fill(Brush.oval(0.44, 0.44, 0.36, 0.36), mix(k.pale, k.lit, 0.35))
		card:Line({ { 0.2, 0.52 }, { 0.27, 0.68 }, { 0.42, 0.76 } }, { 0.03, 0.08, 0.03 }, 0xFFFFFF)
		card:Fill(Brush.oval(0.68, 0.28, 0.05, 0.05), 0xFFFFFF)
		return card.shape
	end, CARD)
end

return Umbra
