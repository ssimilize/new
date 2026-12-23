--!native
--[[
	Kittens: giant kittens that look over the edge of whatever she stands on. Flat drawings that turn to the camera, one unit =
	one stud; the head is 4.6 wide, its middle at the origin, the chest goes down to -4.

		Kittens.body(kit, coat, hat?) -> thing     coat 1 .. 5; with a party hat unless hat = false; two paws on the edge at -2.1
		Kittens.face(kit, mood) -> thing           "wonder" "blow" "joy": the same for all, put it 0.1 nearer
		Kittens.eyes(kit) -> thing                 only the eyes, shining in the dark, where those of "wonder" will be
]]

local Toon = require(script.Parent.Toon)

type Any = any
local Brush = Toon.Brush
local Kittens = {}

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
	{ 0, 1.42 },
	{ 0.62, 1.45 },
	{ 1.02, 1.62 },
	{ 1.55, 2.32 },
	{ 1.88, 2.36 },
	{ 2.08, 1.3 },
	{ 2.3, 0.3 },
	{ 2.38, -0.4 },
	{ 1.95, -1.2 },
	{ 1.1, -1.72 },
	{ 0, -1.86 },
})
local CHEST = mirror({ { 0, -1.2 }, { 1.2, -1.4 }, { 1.75, -2.2 }, { 1.95, -4 }, { 0, -4 } })

local function flip(points: { { number } }, side: number): { { number } }
	local out = {}
	for i, p in points do
		out[i] = { p[1] * side, p[2] }
	end
	return out
end

-- The coats: { fur, darker, marks, belly }
local function coats(w: Any, c: Any): { { number } }
	local mix = w.Colour.mix
	local dark = Toon.ink(c)
	return {
		{ mix(c.second, 0xFFFFFF, 0.25), mix(c.second, c.tip, 0.45), mix(c.tip, 0xFF8A3A, 0.4), 0xFFFFFF },
		{
			mix(c.main, 0x9A86B8, 0.75),
			mix(c.main, 0x5E4A86, 0.7),
			mix(c.main, dark, 0.45),
			mix(c.second, 0xFFFFFF, 0.5),
		},
		{
			mix(c.tip, 0xFF9A3C, 0.45),
			mix(c.tip, 0xC8501E, 0.6),
			mix(c.tip, 0xA83A18, 0.72),
			mix(c.second, 0xFFFFFF, 0.3),
		},
		{
			mix(dark, 0x4A3560, 0.72),
			mix(dark, 0x2E1D42, 0.6),
			mix(dark, 0x6B5488, 0.75),
			mix(c.second, 0xFFFFFF, 0.5),
		},
		{
			mix(0xFFFFFF, c.second, 0.2),
			mix(0xE8D3E2, c.second, 0.3),
			mix(0xD9A6C0, c.second, 0.2),
			0xFFFFFF,
		},
	}
end

function Kittens.body(kit: Any, coat: number, hat: boolean?): Any
	return Toon.thing(kit, "kitten" .. coat .. tostring(hat ~= false), function(w, c)
		local card = Toon.card(w)
		local ink, own = Toon.ink(c), coats(w, c)[coat]
		local fur, deep, marks, belly = own[1], own[2], own[3], own[4]
		local rose = w.Colour.mix(0xFF9DAE, c.tip, 0.2)
		local head, chest = Brush.smooth(HEAD, true, 5), Brush.smooth(CHEST, true, 3)
		card:Rim(chest, 0.11, ink)
		card:Rim(head, 0.11, ink)
		card:Fill(chest, deep)
		card:Fill(
			Brush.smooth(mirror({ { 0, -1.5 }, { 0.7, -1.9 }, { 0.85, -3 }, { 0, -4 } }), true, 4),
			belly
		)
		card:Fill(head, fur)
		-- Light comes from below, from her: the top of the head lies in shade.
		card:Fill(
			Brush.smooth({
				{ -2.2, 1.0 },
				{ -1.72, 2.3 },
				{ -1.02, 1.6 },
				{ 0, 1.4 },
				{ 1.02, 1.6 },
				{ 1.72, 2.3 },
				{ 2.2, 1.0 },
				{ 1.2, 1.12 },
				{ 0, 0.98 },
				{ -1.2, 1.12 },
			}, true, 4),
			deep
		)
		for side = -1, 1, 2 do
			card:Fill(
				Brush.smooth(
					flip({ { 1.18, 1.5 }, { 1.68, 2.08 }, { 1.86, 1.2 }, { 1.55, 1.22 } }, side),
					true,
					4
				),
				rose
			)
			if coat ~= 5 then
				card:Line(flip({ { 2.26, 0.35 }, { 1.7, 0.24 } }, side), { 0.24, 0.02 }, marks)
				card:Line(flip({ { 2.3, -0.2 }, { 1.76, -0.16 } }, side), { 0.22, 0.02 }, marks)
			end
		end
		if coat ~= 5 then
			card:Line({ { 0, 1.38 }, { 0, 0.72 } }, { 0.28, 0.03 }, marks)
			card:Line({ { -0.42, 1.38 }, { -0.34, 0.86 } }, { 0.24, 0.03 }, marks)
			card:Line({ { 0.42, 1.38 }, { 0.34, 0.86 } }, { 0.24, 0.03 }, marks)
		else
			card:Fill(Brush.oval(1.15, 0.5, 0.95, 0.9), marks)
		end
		card:Fill(Brush.oval(0, -0.98, 1.0, 0.68), belly)
		if hat ~= false then
			local mix = w.Colour.mix
			local side = if coat % 2 == 0 then -1 else 1
			local base = ({ c.main, c.tip, c.main, c.accent, c.tip })[coat]
			local band = ({ c.accent, c.second, c.second, c.main, c.main })[coat]
			local function at(u: number, v: number): { number }
				local a = math.rad(-13 * side)
				return {
					0.3 * side + u * math.cos(a) - v * math.sin(a),
					1.28 + u * math.sin(a) + v * math.cos(a),
				}
			end
			local cone = Brush.smooth({
				at(-0.86, 0.04),
				at(0, -0.12),
				at(0.86, 0.04),
				at(0.46, 1.0),
				at(0.06, 1.92),
				at(-0.06, 1.92),
				at(-0.46, 1.0),
			}, true, 3)
			card:Up(0.02)
			card:Rim(cone, 0.1, ink)
			card:Fill(cone, base)
			for _, row in { { 0.36, 0.7 }, { 0.95, 0.42 }, { 1.42, 0.22 } } do
				card:Line(
					{ at(-row[2], row[1] - 0.04), at(0, row[1] - 0.14), at(row[2], row[1] - 0.04) },
					0.17,
					band
				)
			end
			local top = at(0, 2.02)
			for i, r in { 0.42, 0.33, 0.2 } do
				card:Fill(
					Brush.star(top[1], top[2], r, 0.74, 8, i * 9),
					({ ink, mix(band, 0xFFFFFF, 0.35), mix(band, 0xFFFFFF, 0.7) })[i]
				)
			end
		end
		-- The paws lie on the edge, before everything.
		card:Up(0.05)
		for side = -1, 1, 2 do
			local paw = Brush.oval(side * 1.5, -2.12, 0.62, 0.5, 0, 2.5)
			card:Rim(paw, 0.1, ink)
			card:Fill(paw, if coat == 4 or coat == 2 then belly else fur)
			card:Line({ { side * 1.5 - 0.2, -2.3 }, { side * 1.5 - 0.2, -2.56 } }, 0.07, ink)
			card:Line({ { side * 1.5 + 0.2, -2.3 }, { side * 1.5 + 0.2, -2.56 } }, 0.07, ink)
		end
		return card.shape
	end, { line = 0, tones = false })
end

local EYE = { 0.98, 0.0, 0.56, 0.66 }

function Kittens.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "kitten.face." .. mood, function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local ink = Toon.ink(c)
		local rose = mix(0xFF7C92, c.tip, 0.25)
		for side = -1, 1, 2 do
			local x, y = EYE[1] * side, EYE[2]
			if mood == "wonder" then
				card:Fill(Brush.oval(x, y, EYE[3] + 0.09, EYE[4] + 0.09), ink)
				card:Fill(Brush.oval(x, y - 0.03, EYE[3], EYE[4]), function(_, v)
					return mix(c.glow, mix(c.tip, 0xE05A1E, 0.5), math.clamp((v - y + 0.4) / 1, 0, 1))
				end)
				card:Fill(Brush.oval(x - side * 0.05, y + 0.02, EYE[3] * 0.74, EYE[4] * 0.8), ink)
				-- She is in their eyes: a small flame.
				local fire = Toon.flame(0.2, 0.62, 0.62)
				for i = 1, #fire, 2 do
					fire[i] += x - side * 0.05
					fire[i + 1] += y - 0.42
				end
				card:Fill(fire, mix(c.tip, c.glow, 0.4))
				card:Fill(Brush.oval(x + 0.17, y + 0.3, 0.13, 0.16), 0xFFFFFF)
				card:Fill(Brush.oval(x - 0.22, y - 0.2, 0.06, 0.08), 0xFFFFFF)
			elseif mood == "joy" then
				card:Line({
					{ x - 0.5, y - 0.12 },
					{ x - 0.22, y + 0.26 },
					{ x + 0.22, y + 0.26 },
					{ x + 0.5, y - 0.12 },
				}, { 0.12, 0.17, 0.17, 0.12 }, ink)
			else
				-- Squeezed shut: this takes all the breath there is.
				card:Line(
					{ { x - side * 0.5, y + 0.3 }, { x + side * 0.3, y }, { x - side * 0.5, y - 0.26 } },
					{ 0.1, 0.17, 0.1 },
					ink,
					2
				)
				card:Line(
					{ { x - side * 0.55, y + 0.62 }, { x + side * 0.25, y + 0.42 } },
					{ 0.05, 0.13 },
					ink
				)
			end
			local puffed = if mood == "blow" then 1.45 else 1
			card:Fill(Brush.oval(x + side * 0.55, y - 0.82, 0.4 * puffed, 0.24 * puffed), rose)
		end
		card:Fill(
			Brush.smooth({ { -0.2, -0.56 }, { 0, -0.52 }, { 0.2, -0.56 }, { 0, -0.78 } }, true, 4),
			mix(rose, ink, 0.12)
		)
		if mood == "blow" then
			card:Fill(Brush.oval(0, -1.1, 0.27, 0.3), ink)
			card:Fill(Brush.oval(0, -1.13, 0.15, 0.19), mix(rose, ink, 0.4))
		elseif mood == "joy" then
			card:Fill(
				Brush.smooth(
					{ { -0.52, -0.86 }, { 0, -0.98 }, { 0.52, -0.86 }, { 0.3, -1.42 }, { -0.3, -1.42 } },
					true,
					5
				),
				ink
			)
			card:Fill(Brush.oval(0, -1.33, 0.24, 0.14), rose)
			card:Fill({ -0.36, -0.93, -0.2, -0.97, -0.28, -1.12 }, 0xFFFFFF)
			card:Fill({ 0.2, -0.97, 0.36, -0.93, 0.28, -1.12 }, 0xFFFFFF)
		else
			card:Fill(Brush.oval(0, -1.12, 0.2, 0.17), ink)
			card:Line(
				{ { -0.42, -0.86 }, { -0.2, -0.98 }, { 0, -0.84 }, { 0.2, -0.98 }, { 0.42, -0.86 } },
				0.085,
				ink
			)
		end
		for side = -1, 1, 2 do
			for i = 0, 1 do
				card:Line(
					{ { side * 1.72, -0.7 - i * 0.28 }, { side * 2.75, -0.56 - i * 0.42 } },
					{ 0.07, 0.03 },
					mix(ink, 0xFFFFFF, 0.2)
				)
			end
		end
		return card.shape
	end, { line = 0, tones = false })
end

-- In the dark one sees nothing of them but this: large, slanted, with a slit. They only look dangerous.
function Kittens.eyes(kit: Any): Any
	return Toon.thing(kit, "kitten.eyes", function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		for side = -1, 1, 2 do
			local x = EYE[1] * side
			local lid = Brush.smooth(
				flip({
					{ 0.3, -0.18 },
					{ 0.62, 0.42 },
					{ 1.2, 0.62 },
					{ 1.66, 0.34 },
					{ 1.44, -0.4 },
					{ 0.86, -0.62 },
				}, side),
				true,
				6
			)
			card:Rim(lid, 0.12, mix(c.tip, c.main, 0.55))
			card:Fill(lid, function(_, v)
				return mix(
					mix(c.tip, 0xFF8A1E, 0.4),
					mix(c.glow, 0xFFFFFF, 0.25),
					math.clamp((v + 0.6) / 1.1, 0, 1)
				)
			end)
			card:Fill(Brush.oval(x, 0, 0.13, 0.5), Toon.ink(c))
			card:Fill(Brush.oval(x + 0.27, 0.24, 0.1, 0.12), 0xFFFFFF)
		end
		return card.shape
	end, { line = 0, tones = false })
end

return Kittens
