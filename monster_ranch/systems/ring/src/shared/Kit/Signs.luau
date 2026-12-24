--[[
	Signs: the drawings of the twelve powers and the nine stuffs in the ring. Drawn as one draws them in a comic: a thick dark
	rim, two or three flat colours, a light; they shine by themselves, so a storm may darken the world around them.
	client/Signs puts them up, client/Spells and client/Traits say when.

	Ten studs are as tall as the body they belong to. Each looks at the lens (+Z), its origin is where one holds it: the
	tip of the bolt, the head of the comet, the foot of the flower. What is painted white and grey takes a colour from whoever
	puts it. One mesh each, 60 to 900 triangles.
]]

local Toon = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Toon) :: any
local Brush = Toon.Brush

local sin, cos, pi, rad = math.sin, math.cos, math.pi, math.rad
local INK = 0x1B1038
local WHITE = 0xFFFFFF

type Path = { number }

local function oval(u: number, v: number, ru: number, rv: number?, turn: number?): Path
	return Toon.oval(u, v, ru, rv or ru, turn)
end

-- A star with uneven points: r from `low` to `high`, `thin` deep in between.
local function spiky(many: number, high: number, low: number, thin: number, seed: number): Path
	local out = {}
	for i = 0, many * 2 - 1 do
		local a = i / many * pi + 0.12 * sin(i * 2.3 + seed)
		local far = low + (high - low) * (0.5 + 0.5 * sin(i * 3.1 + seed * 1.7))
		if i % 2 == 1 then
			far *= thin
		end
		table.insert(out, cos(a) * far)
		table.insert(out, sin(a) * far)
	end
	return out
end

local function mix(a: number, b: number, u: number): number
	u = math.clamp(u, 0, 1)
	local function one(shift: number): number
		local x, y = a // shift % 256, b // shift % 256
		return math.floor(x + (y - x) * u + 0.5) * shift
	end
	return one(65536) + one(256) + one(1)
end

-- draw(card): u to the right, v up. Behind first.
local function sign(draw: (any) -> (), step: number?)
	return function(make)
		local card = Toon.card(make)
		card.step = step or 0.05
		-- What an outline leaves over where it was grown or cut: slivers nobody sees.
		local lay = card._triangle
		card._triangle = function(self, p, colour)
			local ax, ay, bx, by = p[3] - p[1], p[4] - p[2], p[5] - p[1], p[6] - p[2]
			local long = math.max(ax * ax + ay * ay, bx * bx + by * by, (bx - ax) ^ 2 + (by - ay) ^ 2)
			if math.abs(ax * by - ay * bx) > long * 0.004 then
				lay(self, p, colour)
			end
		end
		draw(card)
		local shape = card.shape:Turn(0, 180, 0)
		if Toon.Fit then
			for i, value in shape.c do
				shape.c[i] = Toon.fit(value)
			end
		end
		return { make.Craft.piece(shape, "Neon", { light = true, tile = false }) }
	end
end

-- Many round things as one: first all their rims, then all of them.
local function lumps(card: any, list: { { number } }, rim: number, ink: number, colour: any)
	for _, p in list do
		card:Fill(oval(p[1], p[2], p[3] + rim, (p[4] or p[3]) + rim), ink)
	end
	for _, p in list do
		card:Fill(oval(p[1], p[2], p[3], p[4]), colour)
	end
end

local function eye(card: any, u: number, v: number, r: number)
	card:Fill(oval(u, v, r, r * 1.35), INK)
	card:Fill(oval(u + r * 0.25, v + r * 0.5, r * 0.38), WHITE)
end

local R: { [string]: any } = {}

-- ─── Light ──────────────────────────────────────────────────────────────────────────

-- Held at its tip; it comes from far above the picture.
R["toon/sign_bolt"] = sign(function(card)
	local path = {
		0,
		-0.4,
		3.1,
		8.4,
		1.3,
		8.1,
		4.6,
		15.6,
		2.4,
		15.3,
		6.4,
		26,
		-0.6,
		26,
		-1.7,
		13.1,
		0.2,
		13.4,
		-2.3,
		6.3,
		-0.4,
		6.6,
	}
	local arms = {
		{ { { 2.6, 16 }, { 5.4, 13.6 }, { 5.2, 12.4 }, { 8.2, 9.4 } }, { 1.5, 1, 0.8, 0 } },
		{ { { -0.8, 12 }, { -3.6, 10.6 }, { -3.3, 9.2 }, { -5.6, 6.6 } }, { 1.4, 0.9, 0.7, 0 } },
	}
	for _, arm in arms do
		local fat = {}
		for i, w in arm[2] do
			fat[i] = w + 1
		end
		card:Line(arm[1], fat, INK, 3)
	end
	card:Rim(path, 0.7, INK)
	for _, arm in arms do
		card:Line(arm[1], arm[2], 0xFFD21F, 3)
	end
	card:Fill(path, 0xFFC814)
	card:Fill(Toon.grow(path, -0.42), 0xFFEE6A)
	card:Line(
		{ { 0.1, 1.4 }, { 1, 7.4 }, { 0.3, 7.4 }, { 2.2, 14.4 }, { 1.2, 14.4 }, { 2.7, 25 } },
		{ 0, 1.5, 1.2, 1.7, 1.3, 1.9 },
		WHITE,
		2
	)
end)

-- Where something hits. White: it takes the colour of who hits.
R["toon/sign_burst"] = sign(function(card)
	local path = spiky(12, 8, 5.6, 0.58, 1)
	card:Rim(path, 0.6, INK)
	card:Fill(path, 0xD2D2D2)
	card:Fill(spiky(12, 5.8, 4.1, 0.6, 1), WHITE)
end)

-- Lines that all point to one place, from outside the picture.
R["toon/sign_rays"] = sign(function(card)
	for i = 0, 21 do
		local a = i / 22 * 2 * pi + 0.09 * sin(i * 4.1)
		local w = 0.035 + 0.045 * (0.5 + 0.5 * sin(i * 2.7))
		local near = 9.5 + 3.4 * (0.5 + 0.5 * sin(i * 5.3))
		card:Fill({
			cos(a) * near,
			sin(a) * near,
			cos(a - w) * 34,
			sin(a - w) * 34,
			cos(a + w) * 34,
			sin(a + w) * 34,
		}, if i % 2 == 0 then WHITE else 0xDADADA)
	end
end, 0.02)

R["toon/sign_glint"] = sign(function(card)
	local path = Brush.star(0, 0, 9, 0.13, 4)
	local cross = Brush.star(0, 0, 4.6, 0.2, 4, 45)
	card:Rim(path, 0.5, 0x5C7BC4)
	card:Rim(cross, 0.5, 0x5C7BC4)
	card:Fill(cross, 0xCFE4FF)
	card:Fill(path, 0xEAF4FF)
	card:Fill(Brush.star(0, 0, 5.6, 0.16, 4), WHITE)
end)

-- Five fat points; white.
R["toon/sign_star"] = sign(function(card)
	local points = {}
	for i = 0, 9 do
		local a, r = i / 10 * 2 * pi + pi / 2, if i % 2 == 0 then 2 else 1.02
		points[i + 1] = { cos(a) * r, sin(a) * r }
	end
	local path = Brush.smooth(points, true, 2)
	card:Rim(path, 0.34, INK)
	card:Fill(path, 0xE6E6E6)
	card:Fill(Toon.grow(path, -0.34), WHITE)
end)

-- Eyes in the dark: all one sees of somebody who has become a shadow.
R["toon/sign_eyes"] = sign(function(card)
	for _, way in { -1, 1 } do
		card:Fill(oval(way * 0.95, 0, 0.72, 0.94), WHITE)
		card:Fill(oval(way * 0.82, -0.1, 0.2, 0.26), INK)
	end
end)

-- ─── Wind and dust ──────────────────────────────────────────────────────────────────

-- One turn of a whirlwind: the half of it one has in front of oneself, and the half behind.
R["toon/sign_whirl"] = sign(function(card)
	local arc = { { -5.6, 1.3 }, { -3.6, -0.5 }, { 0, -1.35 }, { 3.6, -0.5 }, { 5.6, 1.3 } }
	card:Line(arc, { 0.5, 2.1, 2.9, 2.1, 0.5 }, 0x14706A)
	card:Line(arc, { 0, 1.4, 2.1, 1.4, 0 }, 0x7FEFC6)
	card:Line({ { -4.7, 0.6 }, { -2.6, -0.4 }, { 0.4, -0.9 }, { 3, -0.3 } }, { 0, 0.6, 0.8, 0 }, WHITE)
	card:Line({ { 1.2, -1.8 }, { 3, -1.3 }, { 4.6, -0.2 } }, { 0, 0.34, 0 }, 0xD9FFF0)
end)
R["toon/sign_whirl_back"] = sign(function(card)
	local arc = { { -5.6, 0.2 }, { -3.4, 1.4 }, { 0, 1.9 }, { 3.4, 1.4 }, { 5.6, 0.2 } }
	card:Line(arc, { 0.4, 1.2, 1.5, 1.2, 0.4 }, 0x14706A)
	card:Line(arc, { 0, 0.7, 1, 0.7, 0 }, 0x44C7A4)
end)

-- A line that flies: sharp behind, fat in front (its front is to the right). White.
R["toon/sign_streak"] = sign(function(card)
	local line = { { -6, 0.7 }, { -2, 0.15 }, { 2.4, 0 } }
	card:Line(line, { 0.2, 0.8, 1.1 }, INK)
	card:Line(line, { 0, 0.4, 0.66 }, WHITE)
end)

-- White: it takes the green of the wind that carries it.
R["toon/sign_leaf"] = sign(function(card)
	local path = Brush.smooth(
		{ { 0, 2.3 }, { 0.95, 1 }, { 0.9, -0.5 }, { 0, -1.8 }, { -0.9, -0.5 }, { -0.95, 1 } },
		true,
		3
	)
	card:Line({ { 0, -1.6 }, { 0.2, -2.8 } }, { 0.7, 0.6 }, INK, 2)
	card:Rim(path, 0.32, INK)
	card:Fill(path, 0xD2D2D2)
	card:Fill({ 0, 2.1, -0.85, 1, -0.8, -0.5, 0, -1.7 }, WHITE)
end)

-- Dust that rolls away on the ground; its foot is the ground.
R["toon/sign_dust"] = sign(function(card)
	local list = {
		{ -7.4, 1, 1.5 },
		{ 7.4, 1, 1.5 },
		{ -5, 1.7, 2.1 },
		{ 5, 1.6, 2.2 },
		{ -2.2, 1.2, 1.9 },
		{ 2.4, 1.3, 1.8 },
		{ 0, 0.8, 1.5 },
	}
	lumps(card, list, 0.42, 0x6B4A3A, 0xF2D9B0)
	for _, p in list do
		card:Fill(oval(p[1] - 0.25 * p[3], p[2] + 0.3 * p[3], p[3] * 0.52), 0xFFF3DA)
	end
end)

R["toon/sign_smoke"] = sign(function(card)
	local list = { { -1.2, 0, 1.5 }, { 1.1, 0.3, 1.4 }, { 0, 1.4, 1.5 } }
	lumps(card, list, 0.36, INK, 0x5E5474)
	card:Line({ { -1.4, 0.1 }, { -0.4, 1.3 }, { 0.8, 0.9 }, { 0.3, 0.1 } }, { 0, 0.34, 0.34, 0 }, 0x9E93B8)
end)

-- A cloud that covers somebody, half asleep.
R["toon/sign_cloud"] = sign(function(card)
	local list = {
		{ -6, -0.6, 2.5, 2.2 },
		{ 6, -0.4, 2.6, 2.3 },
		{ -3.3, 1.5, 3, 2.9 },
		{ 3.2, 1.7, 3.1, 3 },
		{ 0, 2.4, 3.2, 3.1 },
		{ 0, -1, 5.6, 2.3 },
	}
	lumps(card, list, 0.55, 0x2D3F78, 0xDCE9FF)
	for _, p in { { -5.7, -1.7, 2.1, 0.9 }, { 5.7, -1.6, 2.2, 0.9 }, { 0, -2.5, 4.9, 0.75 } } do
		card:Fill(oval(p[1], p[2], p[3], p[4]), 0xA3BFEF)
	end
	card:Fill(oval(-0.9, 3.9, 1.8, 0.8, 0.15), WHITE)
	card:Fill(oval(-4.3, 2.7, 1.2, 0.7, 0.5), WHITE)
	for _, way in { -1, 1 } do
		card:Fill(oval(way * 2.9, -0.4, 0.95, 0.55), 0xFFB3CE)
		card:Line(
			{ { way * 2.6, 0.75 }, { way * 1.85, 0.3 }, { way * 1.1, 0.75 } },
			{ 0.4, 0.46, 0.4 },
			0x2D3F78
		)
	end
	card:Fill(oval(0, -0.3, 0.5, 0.62), 0x2D3F78)
	card:Fill(oval(0, -0.45, 0.3, 0.34), 0xE46A92)
end)

R["toon/sign_drop"] = sign(function(card)
	local path = Brush.smooth(
		{ { 0, 2.2 }, { 0.75, 0.5 }, { 1.05, -0.5 }, { 0, -1.5 }, { -1.05, -0.5 }, { -0.75, 0.5 } },
		true,
		3
	)
	card:Rim(path, 0.3, INK)
	card:Fill(path, 0xE2E2E2)
	card:Fill(oval(-0.35, -0.35, 0.26, 0.5, 0.3), WHITE)
end)

-- ─── Fire ───────────────────────────────────────────────────────────────────────────

-- Held at its head; its tail goes up.
R["toon/sign_comet"] = sign(function(card)
	local function tail(wide: number, long: number): Path
		local points = {
			{ 0, -3.2 },
			{ 2.4, -2.1 },
			{ 3.3, 0.4 },
			{ 3.2, 4 },
			{ 2.7, 7.4 },
			{ 3.8, 12.5 },
			{ 1.5, 9 },
			{ 1.2, 14 },
			{ 0.5, 21 },
			{ -0.5, 13.5 },
			{ -1.7, 17 },
			{ -1.7, 9.4 },
			{ -3.7, 11.6 },
			{ -3.1, 4.4 },
			{ -3.3, 0.4 },
			{ -2.4, -2.1 },
		}
		for _, p in points do
			p[1] *= wide
			p[2] = if p[2] > 0 then p[2] * long else p[2] * wide
		end
		return Brush.smooth(points, true, 3)
	end
	local whole = tail(1, 1)
	card:Rim(whole, 0.65, INK)
	card:Fill(whole, 0xFF4A1C)
	card:Fill(tail(0.8, 0.8), 0xFF8A1F)
	card:Fill(tail(0.6, 0.58), 0xFFD33B)
	card:Fill(oval(0, 0, 2.7), 0xFFF0A8)
	card:Fill(oval(-0.5, 0.7, 1.7, 1.3), WHITE)
	eye(card, -0.95, -0.35, 0.36)
	eye(card, 0.95, -0.35, 0.36)
	card:Fill(oval(0, -1.3, 0.5, 0.36), 0xA3231C)
end)

-- ─── Bubble, balloons ───────────────────────────────────────────────────────────────

R["toon/sign_bubble"] = sign(function(card)
	local function shine(u: number, v: number): number
		local a = math.atan2(v, u) / pi
		return mix(
			mix(0x7FE4FF, 0xFFA4E4, 0.5 + 0.5 * sin(a * pi * 1.5)),
			0xB9A4FF,
			0.5 + 0.5 * cos(a * pi * 2)
		)
	end
	card:Ring(oval(0, 0, 7.3), 0.42, 0x2E5FA8)
	card:Ring(oval(0, 0, 6.85), 0.9, shine)
	card:Ring(oval(0, 0, 6.35), 0.22, WHITE)
	card:Line({ { -5.2, 0.9 }, { -4.6, 3 }, { -2.9, 4.6 }, { -0.9, 5.3 } }, { 0, 1.25, 1.25, 0 }, WHITE)
	card:Fill(oval(-5, -0.9, 0.42, 0.6), WHITE)
	card:Line({ { 5.2, -1.4 }, { 4.2, -3.4 }, { 2.4, -4.8 } }, { 0, 0.62, 0 }, 0xE2F8FF)
end)
-- What is inside of it: laid behind the body, half to be seen through.
R["toon/sign_bubble_skin"] = sign(function(card)
	card:Fill(oval(0, 0, 7), function(u, v)
		return mix(0xBFF1FF, 0xD9C4FF, 0.5 - (u + v) / 14)
	end)
	card:Fill(oval(0.8, -0.8, 5.4), 0xDDF7FF)
end)

R["toon/sign_pop"] = sign(function(card)
	for i = 0, 11 do
		local a = i / 12 * 2 * pi
		local from, to = 5.4 + 0.7 * (i % 2), 8.2 + 1 * (i % 2)
		local line = { { cos(a) * from, sin(a) * from }, { cos(a) * to, sin(a) * to } }
		card:Line(line, { 0.6, 1.3 }, INK, 2)
		card:Line(line, { 0.16, 0.74 }, WHITE, 2)
	end
end)

-- Held at the end of its string.
R["toon/sign_balloon"] = sign(function(card)
	card:Line({ { 0, 0 }, { 0.35, 2.4 }, { -0.25, 4.6 }, { 0, 6.6 } }, { 0.34, 0.34 }, INK)
	local path = Brush.smooth({
		{ 0, 6.9 },
		{ 1.5, 8 },
		{ 2.8, 10.2 },
		{ 2.5, 12.8 },
		{ 0, 14.2 },
		{ -2.5, 12.8 },
		{ -2.8, 10.2 },
		{ -1.5, 8 },
	}, true, 3)
	local knot = { 0, 7.1, 0.75, 6, -0.75, 6 }
	card:Rim(knot, 0.36, INK)
	card:Rim(path, 0.42, INK)
	card:Fill(knot, 0xC4C4C4)
	card:Fill(path, 0xD4D4D4)
	card:Fill(oval(-0.3, 11.1, 2.1, 2.5), WHITE)
	card:Fill(oval(-1.1, 12.3, 0.5, 0.85, -0.5), WHITE)
end)

-- ─── The hole ───────────────────────────────────────────────────────────────────────

R["toon/sign_hole"] = sign(function(card)
	local arms = { { 0x6A22E0, 0 }, { 0xFF5FC8, 1 }, { 0xA974FF, 2 } }
	local function arm(turn: number, more: number): ({ any }, { number })
		local points, widths = {}, {}
		for i = 0, 6 do
			local u = i / 6
			local a, r = turn - u * 2.6, 2.6 + 5.4 * u
			points[i + 1] = { cos(a) * r, sin(a) * r }
			widths[i + 1] = 3 * (1 - u) ^ 0.8 + more * (1 - 0.5 * u)
		end
		return points, widths
	end
	for _, one in arms do
		local points, widths = arm(one[2] * 2 * pi / 3, 0.95)
		card:Line(points, widths, INK, 3)
	end
	for _, one in arms do
		local points, widths = arm(one[2] * 2 * pi / 3, 0)
		card:Line(points, widths, one[1], 3)
	end
	card:Fill(oval(0, 0, 3.7), 0xF6D9FF)
	card:Fill(oval(0, 0, 3.25), 0x8A35F0)
	card:Fill(oval(0, 0, 2.75), 0x0A0318)
	card:Line({ { -1.9, 1 }, { -1.2, 1.75 }, { -0.2, 2.1 } }, { 0, 0.3, 0 }, 0x6A3BC0)
end)

-- Grass that has let go of the ground; held at its root.
R["toon/sign_tuft"] = sign(function(card)
	local blades = {
		{ { 0, 0 }, { -0.9, 1.6 }, { -2.2, 2.9 } },
		{ { 0, 0 }, { 0.9, 1.7 }, { 2.4, 2.7 } },
		{ { 0, 0 }, { -0.35, 2.2 }, { -0.8, 4.1 } },
		{ { 0, 0 }, { 0.5, 2 }, { 1, 3.6 } },
	}
	for _, blade in blades do
		card:Line(blade, { 1.3, 1.2, 0.5 }, INK, 3)
	end
	card:Fill(oval(0, -0.1, 1.15, 0.85), INK)
	for i, blade in blades do
		card:Line(blade, { 0.7, 0.62, 0 }, if i % 2 == 0 then 0x3FB53A else 0x7DDC45, 3)
	end
	card:Fill(oval(0, -0.2, 0.8, 0.5), 0x9A6238)
end)

-- ─── Ground ─────────────────────────────────────────────────────────────────────────

-- Lies flat: put it with its face up.
R["toon/sign_crack"] = sign(function(card)
	local lines = {}
	for i = 0, 8 do
		local a = i / 9 * 2 * pi + 0.2 * sin(i * 3)
		local far = 6.4 + 2.8 * (0.5 + 0.5 * sin(i * 2.1))
		local b = a + (if i % 2 == 0 then 0.24 else -0.24)
		table.insert(lines, {
			{ 0, 0 },
			{ cos(b) * far * 0.36, sin(b) * far * 0.36 },
			{ cos(a) * far * 0.6, sin(a) * far * 0.6 },
			{ cos(b) * far, sin(b) * far },
		})
	end
	for _, line in lines do
		card:Line(line, { 3, 2.1, 1.5, 0.4 }, 0xE8A65C, 2)
	end
	card:Fill(spiky(9, 3.6, 2.8, 0.75, 2), 0xE8A65C)
	for _, line in lines do
		card:Line(line, { 2, 1.2, 0.7, 0 }, 0x3A1B2E, 2)
	end
	card:Fill(spiky(9, 2.7, 2, 0.75, 2), 0x3A1B2E)
end)

-- What stands up out of the ground when somebody lands on it: half a star. Its foot is the ground.
R["toon/sign_shock"] = sign(function(card)
	local function half(scale: number): Path
		local out = {}
		for i = 0, 18 do
			local a = i / 18 * pi
			local far = if i % 2 == 0 then 5 else 8.6 + 2.6 * sin(i * 1.7 + 0.6)
			table.insert(out, cos(a) * far * scale * 1.12)
			table.insert(out, sin(a) * far * scale)
		end
		return out
	end
	local whole = half(1)
	card:Rim(whole, 0.6, INK)
	card:Fill(whole, 0xFF8E2B)
	card:Fill(half(0.8), 0xFFC94A)
	card:Fill(half(0.58), 0xFFF3C6)
end)

R["toon/sign_rock"] = sign(function(card)
	local path = { -1.3, -0.7, 0.2, -1.25, 1.35, -0.5, 1.15, 0.75, 0, 1.3, -1.2, 0.6 }
	card:Rim(path, 0.32, INK)
	card:Fill(path, 0xA9734B)
	card:Fill({ -1.2, 0.6, 0, 1.3, 1.15, 0.75, 0.1, 0.25 }, 0xE0AE74)
end)

-- ─── Rope ───────────────────────────────────────────────────────────────────────────

-- Four studs of rope, twisted; white. Held in its middle, it goes up and down.
R["toon/sign_rope"] = sign(function(card)
	card:Fill({ -0.78, -2.1, 0.78, -2.1, 0.78, 2.1, -0.78, 2.1 }, INK)
	card:Fill({ -0.46, -2.1, 0.46, -2.1, 0.46, 2.1, -0.46, 2.1 }, WHITE)
	for i = -2, 1 do
		local v = i * 1.05
		card:Fill({ -0.46, v, -0.46, v + 0.4, 0.46, v + 1, 0.46, v + 0.6 }, 0xB4B4B4)
	end
end, 0.03)

-- Around somebody's middle: a real ring, five studs from its middle, lying flat.
R["toon/sign_loop"] = function(make)
	local points = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * pi
		points[i + 1] = { cos(a) * 5, 0, sin(a) * 5 }
	end
	local ring = make.Shape.tube(points, 0.42, { sides = 8, closed = true, smooth = 1, colour = WHITE })
	ring:Paint(function(x, y, z)
		if math.abs(y) > 0.35 then -- its upper and its lower edge are dark: a line round it, from every side
			return INK
		end
		local a = math.atan2(z, x) / (2 * pi) * 28 + y * 0.9
		return if a % 1 < 0.3 then 0xB8B8B8 else WHITE
	end)
	return { make.Craft.piece(ring, "Neon", { light = true, tile = false }) }
end

-- ─── Flower ─────────────────────────────────────────────────────────────────────────

local function petal(u: number, v: number, turn: number, long: number, wide: number): Path
	local points = {
		{ 0, 0 },
		{ wide * 0.8, long * 0.4 },
		{ wide, long * 0.72 },
		{ wide * 0.45, long * 0.98 },
		{ 0, long * 0.9 },
		{ -wide * 0.45, long * 0.98 },
		{ -wide, long * 0.72 },
		{ -wide * 0.8, long * 0.4 },
	}
	local c, s = cos(turn), sin(turn)
	for _, p in points do
		p[1], p[2] = u + p[1] * c - p[2] * s, v + p[1] * s + p[2] * c
	end
	return Brush.smooth(points, true, 3)
end

R["toon/sign_flower"] = sign(function(card)
	for i = 0, 7 do
		card:Rim(petal(0, 0, (i + 0.5) / 8 * 2 * pi, 9, 2.4), 0.5, INK)
	end
	for i = 0, 7 do
		card:Fill(petal(0, 0, (i + 0.5) / 8 * 2 * pi, 9, 2.4), 0xE83E8C)
	end
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		card:Rim(petal(0, 0, a, 7.8, 2.5), 0.45, INK)
		card:Fill(petal(0, 0, a, 7.8, 2.5), 0xFF86BE)
		card:Fill(petal(-sin(a) * 1.6, cos(a) * 1.6, a, 4.9, 1.3), 0xFFC1DE)
	end
	card:Fill(oval(0, 0, 3.1), INK)
	card:Fill(oval(0, 0, 2.65), 0xFFB81F)
	card:Fill(oval(-0.2, 0.3, 2.1), 0xFFDB4D)
	eye(card, -0.85, 0.35, 0.34)
	eye(card, 0.85, 0.35, 0.34)
	card:Line({ { -0.7, -0.6 }, { 0, -1.1 }, { 0.7, -0.6 } }, { 0.3, 0.34, 0.3 }, INK, 3)
end)

R["toon/sign_petal"] = sign(function(card)
	local path = petal(0, -1.6, 0, 3.4, 1.25)
	card:Rim(path, 0.3, INK)
	card:Fill(path, 0xFF86BE)
	card:Fill(petal(0, -0.9, 0, 2.1, 0.6), 0xFFC9E2)
end)

-- ─── Sound ──────────────────────────────────────────────────────────────────────────

-- One wave of a call that goes to the right. White.
R["toon/sign_wave"] = sign(function(card)
	-- As one draws a sound: a piece of a ring round the mouth, everywhere as thick, round at its ends.
	local arc = {}
	for i = 0, 8 do
		local a = rad(-48 + i * 12)
		arc[i + 1] = { cos(a) * 6.6 - 5.6, sin(a) * 6.6 }
	end
	local function round(size: number, colour: number)
		local wide = table.create(9, size)
		card:Line(arc, wide, colour, 2)
		for _, i in { 1, 9 } do
			card:Fill(oval(arc[i][1], arc[i][2], size / 2), colour)
		end
	end
	round(2, INK)
	round(1.1, WHITE)
end)

-- ─── The nine stuffs ────────────────────────────────────────────────────────────────

local function crown(high: number): Path
	local points = { { -5.4, 0 } }
	for i = 0, 6 do
		local u = i / 6 * 2 - 1
		local tall = high * (1 - 0.35 * math.abs(u)) * (if i % 2 == 0 then 0.8 else 1)
		table.insert(points, { u * 6.4 - 0.36, tall * 0.92 })
		table.insert(points, { u * 6.6, tall + 0.5 })
		table.insert(points, { u * 6.4 + 0.36, tall * 0.92 })
		if i < 6 then
			table.insert(points, { (u + 1 / 6) * 5.4, high * 0.28 })
		end
	end
	table.insert(points, { 5.4, 0 })
	table.insert(points, { 3, -0.8 })
	table.insert(points, { -3, -0.8 })
	return Brush.smooth(points, true, 2)
end

-- Ink jumps up around who jumps in. Dark with a light rim: ink is seen on everything.
R["toon/sign_ink"] = sign(function(card)
	local path = crown(5.4)
	card:Rim(path, 0.5, 0x8FD6FF)
	for _, p in { { -5.6, 6.6, 0.5 }, { -1.6, 7.6, 0.42 }, { 2.7, 7.2, 0.55 }, { 6.6, 5.8, 0.4 } } do
		card:Fill(oval(p[1], p[2], p[3] + 0.32), 0x8FD6FF)
		card:Fill(oval(p[1], p[2], p[3]), 0x1A1446)
	end
	card:Fill(path, 0x1A1446)
	card:Line({ { -4.6, 0.7 }, { -2.4, 0.1 }, { 0.6, 0 } }, { 0, 0.55, 0 }, 0x5D78D8)
end)
-- The same of anything else: white, with a dark rim.
R["toon/sign_splash"] = sign(function(card)
	local path = crown(5)
	card:Rim(path, 0.42, INK)
	card:Fill(path, 0xD0D0D0)
	card:Line({ { -4.6, 0.8 }, { -1.6, 0.2 }, { 2.6, 0.4 }, { 4.8, 1.1 } }, { 0, 0.9, 0.7, 0 }, WHITE)
end)

-- A rolling pin: what clay is made flat with. Held in its middle, it lies across.
R["toon/sign_pin"] = sign(function(card)
	local function box(u: number, v: number, wide: number, high: number, soft: number): Path
		return Brush.smooth({
			{ u - wide + soft, v - high },
			{ u + wide - soft, v - high },
			{ u + wide, v - high + soft },
			{ u + wide, v + high - soft },
			{ u + wide - soft, v + high },
			{ u - wide + soft, v + high },
			{ u - wide, v + high - soft },
			{ u - wide, v - high + soft },
		}, true, 2)
	end
	for _, way in { -1, 1 } do
		local handle = box(way * 10, 0, 2.3, 1.1, 0.8)
		card:Rim(handle, 0.5, INK)
		card:Fill(handle, 0xE2453C)
		card:Fill(box(way * 10, 0.4, 1.7, 0.34, 0.3), 0xFF8A78)
	end
	local barrel = box(0, 0, 8.2, 2.6, 0.9)
	card:Rim(barrel, 0.5, INK)
	card:Fill(barrel, 0xD9924E)
	card:Fill(box(0, 0.5, 7.9, 1.7, 0.6), 0xF3B872)
	card:Fill(box(-0.6, 1.3, 6.6, 0.42, 0.36), 0xFFE0AE)
	for _, line in { { -5, -1.2, 3.2 }, { 1.6, -1.6, 4.4 }, { 3.8, -0.4, 1.8 } } do
		card:Line(
			{ { line[1], line[2] }, { line[1] + line[3], line[2] + 0.1 } },
			{ 0.05, 0.3, 0.05 },
			0xB06E33,
			2
		)
	end
end)
R["toon/sign_lump"] = sign(function(card)
	local path = Brush.smooth(
		{ { 1.2, 0.1 }, { 0.6, 1 }, { -0.7, 0.9 }, { -1.2, -0.2 }, { -0.4, -1.1 }, { 0.9, -0.8 } },
		true,
		3
	)
	card:Rim(path, 0.3, INK)
	card:Fill(path, 0xD96B3C)
	card:Fill(oval(-0.3, 0.3, 0.5, 0.36, 0.5), 0xF6A878)
end)

-- White: it has the colour of the wool that comes from it.
R["toon/sign_yarn"] = sign(function(card)
	card:Fill(oval(0, 0, 3.7), INK)
	card:Fill(oval(0, 0, 3.2), 0xD6D6D6)
	-- Three windings over each other, every one of some threads side by side.
	local function winding(turn: number, side: number, from: number, to: number, light: number, dark: number)
		local c, n = cos(turn), sin(turn)
		local function thread(k: number): { { number } }
			local out = {}
			for i = 0, 6 do
				local u = i / 6 * 2 - 1
				local x = u * math.sqrt(math.max(0, 9.4 - k * k)) * 0.98
				local y = k + side * (1 - u * u) * 0.75
				out[i + 1] = { x * c - y * n, x * n + y * c }
			end
			return out
		end
		for k = from, to do
			card:Line(thread(k * 0.72), { 0.5, 0.72, 0.78, 0.78, 0.78, 0.72, 0.5 }, dark, 2)
		end
		for k = from, to do
			card:Line(thread(k * 0.72 + 0.08), { 0.2, 0.42, 0.48, 0.5, 0.48, 0.42, 0.2 }, light, 2)
		end
	end
	winding(0.15, 1, -3, 3, 0xD2D2D2, 0x9C9C9C)
	winding(-0.95, -1, -2, 1, 0xE8E8E8, 0xA6A6A6)
	winding(0.85, 1, -1, 1, WHITE, 0xB0B0B0)
end)

-- A bar of light that runs over a mirror.
R["toon/sign_sheen"] = sign(function(card)
	card:Fill({ -1.6, -6, 0.6, -6, 3, 6, 0.8, 6 }, WHITE)
	card:Fill({ 1.5, -6, 2.2, -6, 4.6, 6, 3.9, 6 }, 0xE2F0FF)
end)

R["toon/sign_splat"] = sign(function(card)
	local points = {}
	for i = 0, 17 do
		local a = i / 18 * 2 * pi
		local r = if i % 2 == 0 then 3.5 + 0.5 * sin(i * 2.9) else 5 + 1.6 * sin(i * 1.9 + 1)
		points[i + 1] = { cos(a) * r, sin(a) * r }
	end
	local path = Brush.smooth(points, true, 3)
	card:Rim(path, 0.45, INK)
	local drips =
		{ { { -2, -2 }, { -2.1, -6.2 } }, { { 1.4, -2 }, { 1.5, -7.6 } }, { { 3, -1.4 }, { 3.1, -4.6 } } }
	for _, drip in drips do
		card:Line(drip, { 1.7, 2.3 }, INK, 3)
	end
	card:Fill(path, 0xE8E8E8)
	for _, drip in drips do
		card:Line(drip, { 1, 1.45 }, 0xE8E8E8, 3)
	end
	card:Fill(oval(-1.5, 1.7, 1.2, 0.7, 0.6), WHITE)
	for _, p in { { 6.6, 3.2, 0.7 }, { -6.4, 3.8, 0.55 }, { -6.3, -2.6, 0.8 }, { 6.2, -3.3, 0.5 } } do
		card:Fill(oval(p[1], p[2], p[3] + 0.32), INK)
		card:Fill(oval(p[1], p[2], p[3]), 0xE8E8E8)
	end
end)

-- A piece of film that waves, five pictures long, and the sign that it runs back.
R["toon/sign_film"] = sign(function(card)
	local function wave(u: number): number
		return 1.5 * sin(u * 0.27)
	end
	local function band(from: number, to: number, low: number, high: number, colour: number)
		local steps = math.max(1, math.ceil((to - from) / 1.3))
		for i = 0, steps - 1 do
			local a, b = from + (to - from) * i / steps, from + (to - from) * (i + 1) / steps
			card:Fill({ a, wave(a) + low, b, wave(b) + low, b, wave(b) + high, a, wave(a) + high }, colour)
			card:Up(-0.05)
		end
		card:Up(0.05)
	end
	band(-19.6, 19.6, -3.9, 3.9, 0xF6F1E4)
	band(-19.6, 19.6, -3.5, 3.5, 0x17131F)
	for i = -14, 14 do
		for _, v in { -2.95, 2.95 } do
			band(i * 1.35 - 0.36, i * 1.35 + 0.36, v - 0.34, v + 0.34, 0xF6F1E4)
			card:Up(-0.05)
		end
	end
	card:Up(0.05)
	for i = -2, 2 do
		band(i * 7.6 - 3.3, i * 7.6 + 3.3, -2.2, 2.2, if i % 2 == 0 then 0xF1E7CE else 0xCFC3A6)
	end
end)
R["toon/sign_back"] = sign(function(card)
	for _, u in { 0.4, -4.4 } do
		card:Rim({ u - 2.4, 0, u + 1.9, -2.9, u + 1.9, 2.9 }, 0.5, INK)
	end
	for _, u in { 0.4, -4.4 } do
		card:Fill({ u - 2.4, 0, u + 1.9, -2.9, u + 1.9, 2.9 }, 0xFFF6DF)
	end
end)

-- One seed of a dandelion; held where its hairs meet.
R["toon/sign_seed"] = sign(function(card)
	card:Line({ { 0, 0 }, { 0.2, -1.6 }, { 0, -3 } }, { 0.5, 0.5 }, 0x5C6FB5, 3)
	for i = 0, 6 do
		local a = rad(22 + i * 136 / 6)
		local u, v = cos(a) * 2.5, sin(a) * 2.5
		card:Line({ { 0, 0 }, { u, v } }, { 0.42, 0.3 }, 0x5C6FB5, 2)
		card:Fill(oval(u, v, 0.62), 0x5C6FB5)
		card:Fill(oval(u, v, 0.42), WHITE)
	end
	card:Fill(oval(0, -3.1, 0.42, 0.75), 0x9A6238)
end)
R["toon/sign_fluff"] = sign(function(card)
	local list = {}
	for i = 0, 10 do
		local a = i / 11 * 2 * pi
		list[i + 1] = { cos(a) * 5, sin(a) * 4.8, 2.2 }
	end
	table.insert(list, { 0, 0, 5 })
	lumps(card, list, 0.45, 0x5C6FB5, 0xF3F5FF)
	for i = 0, 10, 2 do
		local a = i / 11 * 2 * pi + 0.3
		card:Line({
			{ cos(a) * 4.2 - 0.9, sin(a) * 4 },
			{ cos(a) * 4.2, sin(a) * 4 + 0.75 },
			{ cos(a) * 4.2 + 0.9, sin(a) * 4 },
		}, { 0, 0.36, 0 }, 0xBCC8F2, 3)
	end
end)

R["toon/sign_moon"] = sign(function(card)
	card:Fill(oval(0, 0, 9.2), 0x4C5BB8)
	card:Fill(oval(0, 0, 8.2), 0x8D9AE8)
	card:Fill(oval(0, 0, 7.4), 0xF6EFC4)
	card:Fill(oval(0.9, -0.9, 6), 0xFFFBE6)
	for _, p in { { -3.6, 3, 1.5 }, { 3.9, -3.2, 1.2 }, { 4.2, 2.9, 0.8 }, { -4.6, -2, 0.9 } } do
		card:Fill(oval(p[1], p[2], p[3]), 0xD9CD96)
		card:Fill(oval(p[1] + 0.15, p[2] - 0.15, p[3] * 0.74), 0xEADFAE)
	end
	for _, way in { -1, 1 } do
		card:Line({ { way * 2.5, 0.9 }, { way * 1.65, 0.35 }, { way * 0.8, 0.9 } }, { 0.4, 0.5, 0.4 }, INK, 3)
		card:Fill(oval(way * 2.8, -0.5, 0.9, 0.5), 0xFFB9C6)
	end
	card:Line({ { -0.6, -0.5 }, { 0, -0.95 }, { 0.6, -0.5 } }, { 0.36, 0.4, 0.36 }, INK, 3)
end)

return R
