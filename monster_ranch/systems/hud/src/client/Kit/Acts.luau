--# selene: allow(mixed_table)
--[[
	Acts: pictures that say what happens, not what a thing is called (previews/reports/icons_blind.md: two readers who knew nothing of
	the game took a ring, a paw and a star for something else). Small figures of coloured felt act it out, over and over, a second or two long;
	with less movement (Env.calm) they stand still in their clearest moment.

		Acts.Plain[name] = { parts }                one drawing in the colours of the cloth, instead of the one in core/client/UI/Pictures
		Acts.Scenes[name] = { seconds, still, layers = { layer }, move = fn(u, layer(n, x, y, turn?, scale?, gone?)) }
		    layer = { draw, colours, x, y, size, state? }      x, y: its middle, of 100 points; size: its side, 1 = the whole picture
		    u runs from 0 to 1 in `seconds`; still = the u that is shown when nothing may move
		Acts.Draw[name] = parts                     the figures; the language is that of core/client/UI/Shapes: a square from -50 to 50
		Acts.Means[name] = scene                    what an old picture means on a prompt over a thing (Hud:Offer)
]]

local Shapes = require(
	game:GetService("Players").LocalPlayer.PlayerScripts
		:WaitForChild("Core")
		:WaitForChild("UI")
		:WaitForChild("Shapes")
) :: any

local function part(c: number, kind: string, ...: any): any
	local one: any = { kind, ... }
	one.c = c
	return one
end
-- no outline of its own: a detail on what lies below
local function fine(c: number, kind: string, ...: any): any
	local one = part(c, kind, ...)
	one.line, one.flat = false, true
	return one
end

local rgb = Color3.fromRGB
local INK = rgb(40, 22, 52)
local MINT = { rgb(64, 205, 178), rgb(205, 250, 228), INK }
local SUN = { rgb(255, 198, 58), rgb(255, 243, 190), INK }
local LILAC = { rgb(170, 122, 255), rgb(232, 214, 255), INK }
local SKIN = { rgb(255, 205, 165), rgb(64, 120, 240), INK }
local CHILD = { rgb(255, 205, 165), rgb(232, 62, 58), INK }
local GLASS = { rgb(178, 236, 250), rgb(255, 255, 255), INK }
local DRAPE = { rgb(140, 84, 226), rgb(255, 205, 80), INK }
local NIGHT = { rgb(52, 28, 70), rgb(255, 255, 255), INK }
local BRASS = { rgb(255, 190, 48), rgb(150, 86, 48), INK }
local FLASH = { rgb(255, 214, 64), rgb(255, 255, 255), INK }
local PAPER = { rgb(255, 250, 236), rgb(255, 255, 255), INK }

-- The same drawing, looking the other way.
local function mirror(parts: { any }): { any }
	local out = {}
	for i, one in parts do
		local two = table.clone(one)
		local kind = two[1]
		if kind == "poly" or kind == "line" or kind == "blob" then
			two[2] = table.clone(two[2])
			for n = 1, #two[2], 2 do
				two[2][n] = -two[2][n]
			end
		elseif kind == "union" then
			two[2] = mirror(two[2])
		elseif kind == "cap" then
			two[2], two[4] = -two[2], -two[4]
		else
			two[2] = -two[2]
			if kind == "box" and two[7] then
				two[7] = -two[7]
			elseif kind == "arc" then
				two[5], two[6] = 180 - two[6], 180 - two[5]
			end
		end
		if two.cut then
			two.cut = mirror({ two.cut })[1]
		end
		out[i] = two
	end
	return out
end

-- Stitches along an outline, `deep` of it inward, from the share `from` of its way to the share `to`.
local function sewn(
	c: number,
	points: { number },
	deep: number,
	from: number,
	to: number,
	count: number
): { any }
	local n = #points // 2
	local ways, all = {}, 0
	for i = 1, n do
		local j = i % n + 1
		local ax, ay, bx, by =
			points[i * 2 - 1] * deep, points[i * 2] * deep, points[j * 2 - 1] * deep, points[j * 2] * deep
		local long = math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
		ways[i] = { ax, ay, bx, by, all, long }
		all += long
	end
	local function at(share: number): (number, number)
		local way = share % 1 * all
		for _, one in ways do
			if way <= one[5] + one[6] then
				local k = (way - one[5]) / one[6]
				return one[1] + (one[3] - one[1]) * k, one[2] + (one[4] - one[2]) * k
			end
		end
		return ways[1][1], ways[1][2]
	end
	local out = {}
	for i = 0, count - 1 do
		local share = i / count
		if share >= from and share < to then
			local ax, ay = at(share + 0.15 / count)
			local bx, by = at(share + 0.65 / count)
			table.insert(out, fine(c, "cap", ax, ay, bx, by, 2.6))
		end
	end
	return out
end
local HEART = { 0, -20, 12, -36, 32, -38, 46, -18, 38, 10, 0, 45, -38, 10, -46, -18, -32, -38, -12, -36 }
-- a heart of cloth with somebody's face in it
local function hearted(from: number, to: number, stitch: number, awake: boolean): { any }
	local parts = { { "blob", HEART } }
	table.move(sewn(stitch, HEART, 0.84, from, to, 22), 1, 22, 2, parts)
	local face = 2
	table.insert(parts, fine(face, "poly", { -21, -4, -20, -24, -5, -15 }, 2))
	table.insert(parts, fine(face, "poly", { 21, -4, 20, -24, 5, -15 }, 2))
	table.insert(parts, fine(face, "disc", 0, 1, 20))
	for side = -1, 1, 2 do
		table.insert(
			parts,
			if awake then fine(3, "disc", side * 9, -1, 4.6) else fine(3, "arc", side * 9, -3, 5, 20, 160, 2)
		)
	end
	table.insert(parts, fine(3, "arc", 0, 5, 5, 20, 160, if awake then 2.4 else 1.6))
	return parts
end

-- the place of a heart that is not there yet: a hole with a seam of chalk around it, and the first stitches
local function heartless(): { any }
	local parts = { { "blob", HEART } }
	table.move(sewn(2, HEART, 0.84, 0, 1, 22), 1, 22, 2, parts)
	return parts
end

local EARS = {
	{ "poly", { -32, -8, -34, -44, -6, -28 }, 4 },
	{ "poly", { 32, -8, 34, -44, 6, -28 }, 4 },
}

local Draw: { [string]: { any } } = {
	burst = {
		{ "poly", Shapes.star(8, 46, 24), 2 },
		fine(2, "poly", Shapes.star(8, 24, 12), 1),
	},
	-- a small one, seen from the front
	pup = {
		{ "union", { { "disc", 0, 18, 19 }, { "cap", -11, 30, -11, 41, 7 }, { "cap", 11, 30, 11, 41, 7 } } },
		{
			"union",
			{
				{ "disc", 0, -8, 26 },
				{ "poly", { -24, -16, -27, -44, -5, -30 }, 3 },
				{ "poly", { 24, -16, 27, -44, 5, -30 }, 3 },
			},
		},
		fine(2, "disc", 0, 1, 11),
		fine(3, "disc", -11, -9, 5),
		fine(3, "disc", 11, -9, 5),
		fine(3, "arc", 0, 0, 5, 20, 160, 2.2),
	},
	-- only its head, the eyes shut with pleasure
	purr = {
		{ "union", { { "disc", 0, 6, 36 }, EARS[1], EARS[2] } },
		fine(2, "disc", 0, 20, 15),
		fine(3, "arc", -16, 6, 8, 195, 345, 3.2),
		fine(3, "arc", 16, 6, 8, 195, 345, 3.2),
		fine(3, "arc", 0, 15, 7, 20, 160, 3),
	},
	-- a child's flat hand, from the right
	palm = {
		part(2, "box", 38, -6, 22, 34, 4, 8),
		{
			"union",
			{
				{ "cap", -36, 14, 6, 0, 9 },
				{ "cap", -30, 24, 6, 10, 8 },
				{ "box", 14, 0, 34, 28, 11 },
				{ "cap", 10, -8, -10, -20, 7 },
			},
		},
		fine(3, "line", { -26, 18, 2, 7 }, 2),
	},
	heartsewn = hearted(0, 1, 2, true),
	gap = {
		{ "box", 0, 2, 84, 88, 4 },
		fine(2, "disc", -10, -2, 10),
		fine(2, "disc", 11, -2, 10),
		fine(3, "disc", -8, 0, 5),
		fine(3, "disc", 9, 0, 5),
	},
	drape = {
		{ "poly", { -24, -45, 14, -45, 9, -18, -10, 8, -5, 45, -24, 45 }, 4 },
		fine(3, "line", { 3, -40, -2, -16, -14, 6 }, 2.4),
		fine(3, "line", { -11, -40, -14, -14, -19, 6 }, 2.4),
		part(2, "box", -16, 11, 20, 11, 4, -8),
	},
	bell = {
		{ "disc", 0, 34, 9, c = 2 },
		part(2, "box", 0, -36, 15, 24, 7),
		{ "blob", { 0, -26, 17, -21, 23, 0, 28, 17, 38, 27, 0, 30, -38, 27, -28, 17, -23, 0, -17, -21 } },
		fine(3, "line", { -27, 15, 0, 19, 27, 15 }, 2.4),
	},
	waves = { { "arc", -44, 0, 44, -38, 38, 6 }, { "arc", -44, 0, 78, -30, 30, 6 } },
	jar = {
		{ "box", 0, 8, 66, 76, 20 },
		fine(2, "cap", -23, -12, -23, 4, 3),
		{ "box", 0, -36, 50, 15, 4, c = 3 },
	},
	-- light that runs out of the glass
	rays = {
		fine(1, "cap", -47, 8, -40, 8, 3.4),
		fine(1, "cap", 40, 8, 47, 8, 3.4),
		fine(1, "cap", -45, -23, -39, -18, 3.4),
		fine(1, "cap", 45, -23, 39, -18, 3.4),
		fine(1, "cap", -45, 39, -39, 34, 3.4),
		fine(1, "cap", 45, 39, 39, 34, 3.4),
	},
	-- a face with its brows drawn together, right before a bump
	-- a pup that means it, and its boxing glove (it looks to the right)
	boxer = {
		{ "union", { { "disc", 0, 18, 19 }, { "cap", -11, 30, -13, 41, 7 }, { "cap", 11, 30, 13, 41, 7 } } },
		{
			"union",
			{
				{ "disc", 0, -8, 26 },
				{ "poly", { -24, -16, -27, -44, -5, -30 }, 3 },
				{ "poly", { 24, -16, 27, -44, 5, -30 }, 3 },
			},
		},
		fine(3, "disc", -5, -4, 5),
		fine(3, "disc", 14, -4, 5),
		fine(3, "cap", -13, -17, 0, -11, 3.4),
		fine(3, "cap", 21, -17, 9, -11, 3.4),
		fine(3, "cap", 0, 9, 10, 9, 2.6),
	},
	glove = {
		{ "cap", -34, 4, -18, 2, 9, c = 2 },
		{ "union", { { "disc", 6, 0, 21 }, { "cap", -4, -16, 8, -20, 8 } } },
		fine(3, "arc", 4, -8, 12, 10, 120, 2.6),
	},
	-- times two
	double = {
		{ "union", { { "cap", -40, 0, -18, 24, 5.5 }, { "cap", -18, 0, -40, 24, 5.5 } } },
		{
			"line",
			{
				-0.5,
				-12.9,
				1.9,
				-17.8,
				5.8,
				-21.6,
				10.9,
				-23.7,
				16.3,
				-23.8,
				21.5,
				-22.0,
				25.7,
				-18.4,
				28.3,
				-13.6,
				29.0,
				-8.2,
				27.7,
				-2.9,
				24.6,
				1.6,
				0,
				27,
				31,
				27,
			},
			6.5,
		},
	},
	grim = {
		{ "union", { { "disc", 0, 6, 38 }, EARS[1], EARS[2] } },
		fine(3, "line", { -30, -12, -7, -1 }, 4.5),
		fine(3, "line", { 30, -12, 7, -1 }, 4.5),
		fine(3, "disc", -15, 8, 5.5),
		fine(3, "disc", 15, 8, 5.5),
		fine(3, "arc", 0, 34, 11, 205, 335, 4),
	},
	napper = {
		{ "union", { { "disc", 0, 6, 38 }, EARS[1], EARS[2] } },
		fine(2, "disc", 0, 21, 15),
		fine(3, "arc", -17, 4, 9, 20, 160, 3.6),
		fine(3, "arc", 17, 4, 9, 20, 160, 3.6),
		fine(3, "disc", 0, 20, 4),
	},
	view = {
		{ "box", 0, 0, 90, 72, 10 },
		fine(2, "blob", { -42, 33, -42, 14, -20, 6, 10, 16, 42, 8, 42, 33 }),
	},
	dash = {
		{
			"union",
			{
				{ "cap", -46, -36, -34, -44, 3.4 },
				{ "cap", 46, -36, 34, -44, 3.4 },
				{ "cap", -46, 36, -34, 44, 3.4 },
				{ "cap", 46, 36, 34, 44, 3.4 },
			},
		},
	},
	thought = {
		{
			"union",
			{
				{ "disc", -22, 2, 22 },
				{ "disc", 4, -12, 26 },
				{ "disc", 26, 4, 20 },
				{ "disc", 6, 14, 22 },
				{ "disc", -14, 14, 16 },
			},
		},
	},
	puffs = { { "disc", -12, 14, 20 }, { "disc", 24, -20, 28 } },
	up = { { "poly", { 0, -46, 38, -4, 15, -4, 15, 44, -15, 44, -15, -4, -38, -4 }, 4 } },
	tee = {
		{
			"union",
			{
				{ "poly", { -22, -22, 22, -22, 23, 44, -23, 44 }, 4 },
				{ "cap", -18, -13, -38, 8, 10 },
				{ "cap", 18, -13, 38, 8, 10 },
			},
		},
		fine(3, "arc", 0, -23, 10, 10, 170, 3),
		fine(2, "box", 0, 8, 44, 9, 1),
		fine(2, "box", 0, 26, 45, 9, 1),
	},
	hook = {
		{
			"union",
			{
				{ "arc", 0, -34, 9, 175, 430, 5 },
				{ "cap", 0, -26, 0, -18, 5 },
				{ "line", { -40, 2, 0, -20, 40, 2 }, 6 },
			},
		},
	},
	snips = {
		part(2, "poly", { -5, 8, -19, -46, 9, -4 }, 2),
		part(2, "poly", { 5, 8, 19, -46, -9, -4 }, 2),
		{
			"union",
			{
				{ "arc", -17, 31, 11, 0, 360, 5.5 },
				{ "arc", 17, 31, 11, 0, 360, 5.5 },
				{ "cap", 2, 2, -10, 20, 5 },
				{ "cap", -2, 2, 10, 20, 5 },
			},
		},
	},
	cloth = {
		{ "poly", { -46, -30, 40, -34, 46, 32, -42, 36 }, 5 },
		fine(2, "poly", { -30, -30, -18, -31, -13, 34, -25, 35 }, 1),
		fine(2, "poly", { 6, -32, 18, -33, 24, 32, 12, 33 }, 1),
		fine(2, "poly", { -45, -16, 41, -20, 42, -9, -44, -5 }, 1),
		fine(2, "poly", { -43, 12, 44, 8, 45, 19, -42, 23 }, 1),
	},
	chair = {
		{
			"union",
			{
				{ "box", -19, -14, 15, 60, 6 },
				{ "box", 2, 14, 52, 15, 6 },
				{ "cap", -20, 18, -20, 40, 7 },
				{ "cap", 21, 18, 21, 40, 7 },
			},
		},
		fine(2, "cap", -21, -34, -21, -4, 3),
	},
	handglass = {
		{ "union", { { "disc", 0, -12, 36 }, { "cap", 0, 22, 0, 43, 7 } } },
		part(2, "disc", 0, -12, 27),
	},
	apple = {
		{ "union", { { "disc", -11, 6, 25 }, { "disc", 11, 6, 25 }, { "disc", 0, 18, 22 } } },
		fine(3, "cap", 0, -14, 5, -32, 4),
		fine(2, "disc", -17, -2, 6),
	},
	trough = {
		{ "poly", { -48, -14, 48, -14, 32, 34, -32, 34 }, 9 },
		fine(2, "cap", -14, 10, 14, 10, 4),
		fine(2, "disc", -17, 6, 6),
		fine(2, "disc", -17, 14, 6),
		fine(2, "disc", 17, 6, 6),
		fine(2, "disc", 17, 14, 6),
	},
	heap = {
		{
			"union",
			{
				{ "disc", -24, 6, 14 },
				{ "disc", 24, 6, 14 },
				{ "disc", 0, 0, 17 },
				{ "disc", -12, -4, 12 },
				{ "disc", 13, -5, 12 },
			},
		},
		fine(2, "disc", -20, 1, 3),
		fine(2, "disc", 4, -7, 3),
		fine(2, "disc", 24, 1, 3),
	},
	sprout = {
		{
			"union",
			{
				{ "cap", 0, 46, 0, -4, 4.5 },
				{ "blob", { 0, 32, -10, 12, -40, 4, -44, 18, -26, 34 } },
				{ "blob", { 0, 26, 10, 8, 40, 0, 44, 14, 26, 28 } },
			},
		},
	},
	bloom = {
		{
			"union",
			{
				{ "disc", 0, -26, 17 },
				{ "disc", 25, -8, 17 },
				{ "disc", 15, 21, 17 },
				{ "disc", -15, 21, 17 },
				{ "disc", -25, -8, 17 },
			},
		},
		part(2, "disc", 0, 0, 14),
	},
	arrive = { { "poly", { -26, -22, 26, -22, 0, 26 }, 4 } },
	heartgap = heartless(),
	open = {
		{ "box", 0, 10, 66, 74, 20 },
		fine(2, "cap", -21, -6, -21, 20, 4),
		{ "box", 22, -39, 50, 13, 4, 24, c = 3 },
	},
	child = {
		fine(3, "cap", -9, 28, -9, 44, 5),
		fine(3, "cap", 9, 28, 9, 44, 5),
		part(2, "poly", { -10, -4, 10, -4, 20, 28, -20, 28 }, 4),
		part(2, "disc", 0, -26, 23),
		{ "disc", 0, -21, 17 },
		fine(3, "disc", -6, -20, 3),
		fine(3, "disc", 7, -20, 3),
	},
	zed = {
		{ "line", { -34, -2, -8, -2, -34, 30, -6, 30 }, 7 },
		{ "line", { 10, -38, 30, -38, 10, -12, 32, -12 }, 6 },
	},
	hop = {
		{ "arc", 0, 26, 38, 195, 230, 4 },
		{ "arc", 0, 26, 38, 252, 288, 4 },
		{ "arc", 0, 26, 38, 310, 345, 4 },
	},
	gawp = {
		{ "union", { { "disc", 0, 6, 38 }, EARS[1], EARS[2] } },
		fine(3, "disc", 0, 21, 16),
		fine(2, "disc", 0, 29, 8),
		fine(3, "arc", -18, -3, 8, 20, 160, 3.2),
		fine(3, "arc", 18, -3, 8, 20, 160, 3.2),
	},
	mop = {
		{
			"blob",
			{
				0,
				-46,
				26,
				-40,
				40,
				-16,
				40,
				12,
				46,
				30,
				30,
				36,
				14,
				30,
				-14,
				30,
				-30,
				36,
				-46,
				30,
				-40,
				12,
				-40,
				-16,
				-26,
				-40,
			},
		},
		part(2, "blob", { -20, -10, 0, -16, 22, -8, 23, 10, 13, 26, 0, 30, -13, 26, -23, 10 }),
		fine(3, "disc", -9, 6, 3.6),
		fine(3, "disc", 9, 6, 3.6),
		fine(3, "arc", 0, 11, 7, 20, 160, 2.6),
	},
	comb = {
		{
			"union",
			{
				{ "box", 24, 0, 18, 88, 7 },
				{ "cap", -14, -36, 18, -36, 5 },
				{ "cap", -14, -18, 18, -18, 5 },
				{ "cap", -14, 0, 18, 0, 5 },
				{ "cap", -14, 18, 18, 18, 5 },
				{ "cap", -14, 36, 18, 36, 5 },
			},
		},
	},
	seam = { { "box", 0, 0, 90, 12, 6 } },
	-- somebody nobody has seen yet
	shade = {
		{
			"union",
			{
				{
					"blob",
					{ 0, -30, 22, -28, 32, -4, 34, 24, 26, 42, 0, 44, -26, 42, -34, 24, -32, -4, -22, -28 },
				},
				EARS[1],
				EARS[2],
			},
		},
	},
	asks = {
		{ "union", { { "arc", 0, -16, 19, 180, 405, 10 }, { "cap", 11, -2, 0, 10, 10 } } },
		{ "disc", 0, 36, 11 },
	},
	glad = {
		{ "disc", 0, 0, 40 },
		fine(3, "disc", -14, -8, 6),
		fine(3, "disc", 14, -8, 6),
		fine(3, "arc", 0, 4, 18, 15, 165, 5),
	},
	cross = {
		{ "disc", 0, 0, 40 },
		fine(3, "line", { -24, -18, -7, -10 }, 4),
		fine(3, "line", { 24, -18, 7, -10 }, 4),
		fine(3, "disc", -13, -2, 5),
		fine(3, "disc", 13, -2, 5),
		fine(3, "arc", 0, 28, 14, 200, 340, 4.5),
	},
	swap = {
		{ "union", { { "arc", 0, 0, 34, 200, 318, 7 }, { "poly", { 16, -36, 42, -34, 32, -8 }, 2 } } },
		{ "union", { { "arc", 0, 0, 34, 20, 138, 7 }, { "poly", { -16, 36, -42, 34, -32, 8 }, 2 } } },
	},
	dancer = {
		{
			"union",
			{ { "cap", -2, 8, -20, 24, 7 }, { "cap", -20, 24, -12, 42, 6.5 }, { "cap", 2, 8, 22, 40, 7 } },
			c = 3,
		},
		{
			"union",
			{
				{ "cap", -4, -12, -28, -30, 6 },
				{ "cap", 4, -12, 26, -2, 6 },
				{ "cap", 26, -2, 34, -22, 5.5 },
			},
		},
		part(2, "poly", { -13, -14, 13, -14, 15, 14, -15, 14 }, 5),
		{ "disc", 0, -30, 15 },
		fine(3, "arc", 0, -34, 13, 185, 355, 4),
		fine(3, "disc", -5, -29, 2.4),
		fine(3, "disc", 5, -29, 2.4),
		fine(3, "arc", 0, -26, 5, 20, 160, 1.8),
	},
	tune = {
		{
			"union",
			{
				{ "disc", -10, 27, 18 },
				{ "box", 3, -8, 11, 72, 3 },
				{ "blob", { -2, -44, 10, -30, 30, -18, 32, 4, 24, 16, 22, -2, 8, -12, -2, -12 } },
			},
		},
	},
	-- mouth wide open, glad
	singer = {
		{ "union", { { "disc", 0, 6, 38 }, EARS[1], EARS[2] } },
		fine(3, "disc", -17, -4, 5),
		fine(3, "disc", 17, -4, 5),
		fine(3, "disc", 0, 20, 15),
		fine(2, "disc", 0, 28, 8),
	},
	bow = {
		{ "arc", 0, 22, 42, 180, 360, 6.5 },
		fine(2, "arc", 0, 22, 30, 180, 360, 6.5),
		fine(3, "arc", 0, 22, 18, 180, 360, 6.5),
	},
	fluffs = {
		{ "union", { { "disc", -36, 20, 12 }, { "disc", -22, 24, 10 } } },
		{ "union", { { "disc", 36, 20, 12 }, { "disc", 22, 24, 10 } } },
	},
	-- night over two hills
	sky = {
		{ "box", 0, 0, 92, 92, 14 },
		fine(2, "disc", -30, -32, 2.6),
		fine(2, "disc", 32, -34, 2.6),
		fine(2, "disc", 6, -38, 2),
		fine(3, "blob", { -44, 44, -44, 30, -24, 18, -4, 30, 16, 20, 34, 24, 44, 34, 44, 44 }),
	},
	veil = {
		{ "blob", { -40, -14, -22, -34, -4, -18, 14, -36, 40, -24, 40, 14, 20, 2, 4, 20, -14, 6, -40, 24 } },
		fine(
			2,
			"blob",
			{ -38, -14, -22, -30, -4, -14, 14, -32, 38, -20, 38, -12, 16, -20, -2, -4, -20, -18, -38, -4 }
		),
	},
	star = { { "poly", Shapes.star(4, 46, 15), 3 } },
	-- a ball with an arrow round it
	spin = {
		{ "union", { { "arc", 0, 0, 36, 150, 392, 7.5 }, { "poly", { 16, 26, 44, 34, 46, 4 }, 2 } } },
	},
	brick = { { "box", 0, 0, 90, 44, 8 }, fine(2, "cap", -32, -10, 10, -10, 4) },
	flake = {
		{
			"union",
			{
				{ "cap", 0, 0, 34.6, 20.0, 7 },
				{ "cap", 0, 0, 0.0, 40.0, 7 },
				{ "cap", 0, 0, -34.6, 20.0, 7 },
				{ "cap", 0, 0, -34.6, -20.0, 7 },
				{ "cap", 0, 0, -0.0, -40.0, 7 },
				{ "cap", 0, 0, 34.6, -20.0, 7 },
				{ "cap", 19.1, 11.0, 30.8, 5.5, 5 },
				{ "cap", 19.1, 11.0, 20.2, 24.0, 5 },
				{ "cap", 0.0, 22.0, 10.6, 29.5, 5 },
				{ "cap", 0.0, 22.0, -10.6, 29.5, 5 },
				{ "cap", -19.1, 11.0, -20.2, 24.0, 5 },
				{ "cap", -19.1, 11.0, -30.8, 5.5, 5 },
				{ "cap", -19.1, -11.0, -30.8, -5.5, 5 },
				{ "cap", -19.1, -11.0, -20.2, -24.0, 5 },
				{ "cap", -0.0, -22.0, -10.6, -29.5, 5 },
				{ "cap", -0.0, -22.0, 10.6, -29.5, 5 },
				{ "cap", 19.1, -11.0, 20.2, -24.0, 5 },
				{ "cap", 19.1, -11.0, 30.8, -5.5, 5 },
			},
		},
	},
	needle = {
		{ "cap", -32, 32, 24, -24, 9 },
		fine(3, "cap", 20, -20, 27, -27, 3),
		fine(2, "cap", -26, 24, 8, -10, 3),
	},
}

-- ─── Scenes ──────────────────────────────────────────────────────────────────────────

local pi, sin = math.pi, math.sin
-- 0 to 1 and back, soft
local function wave(u: number): number
	return 0.5 - 0.5 * math.cos(u * 2 * pi)
end
local function ease(u: number): number
	local v = math.clamp(u, 0, 1)
	return v * v * (3 - 2 * v)
end

local ROSE = { rgb(255, 92, 140), rgb(255, 214, 222), rgb(112, 16, 62) }
local VIEW = { rgb(150, 218, 255), rgb(110, 206, 110), INK }
local STEEL = { rgb(176, 200, 222), rgb(255, 255, 255), INK }

local Scenes: { [string]: any } = {
	-- the place where a heart may be sewn in: somebody could become a friend
	wish = {
		seconds = 1.6,
		still = 0.1,
		layers = {
			{
				draw = "heartgap",
				colours = { rgb(96, 70, 112), rgb(236, 220, 240), INK },
				x = 0,
				y = 0,
				size = 1,
			},
			{ draw = "needle", colours = STEEL, x = 17, y = 27, size = 0.6 },
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, wave(u) * 9, -wave(u) * 9)
		end,
	},
	-- sewn shut: the friend is awake in it and hops
	love = {
		seconds = 1.4,
		still = 0,
		layers = { { draw = "heartsewn", colours = ROSE, x = 0, y = 0, size = 1 } },
		move = function(u: number, layer: any)
			local up = if u < 0.3
				then sin(u / 0.3 * pi)
				elseif u < 0.5 then 0.45 * sin((u - 0.3) / 0.2 * pi)
				else 0
			layer(1, 0, -up * 12, 0, 1 + up * 0.05)
		end,
	},
	-- a head with a lot of hair, and the comb in it
	hair = {
		seconds = 2,
		still = 0.25,
		layers = {
			{
				draw = "mop",
				colours = { rgb(236, 92, 150), rgb(255, 214, 178), INK },
				x = -4,
				y = 2,
				size = 0.96,
			},
			{
				draw = "comb",
				colours = { rgb(84, 190, 240), rgb(255, 255, 255), INK },
				x = 24,
				y = -14,
				size = 0.56,
			},
		},
		move = function(u: number, layer: any)
			local w = wave(u)
			layer(1, 0, 0)
			layer(2, w * 5, w * 24, 8 + w * 10)
		end,
	},
	snow = {
		seconds = 4,
		still = 0,
		layers = {
			{
				draw = "flake",
				colours = { rgb(150, 222, 255), rgb(255, 255, 255), INK },
				x = 0,
				y = 0,
				size = 1,
			},
		},
		move = function(u: number, layer: any)
			layer(1, 0, sin(u * 2 * pi) * 3, sin(u * 2 * pi) * 20)
		end,
	},
	-- not known yet: a shadow, and what may it be?
	question = {
		seconds = 2,
		still = 0.25,
		layers = {
			{
				draw = "shade",
				colours = { rgb(86, 58, 118), rgb(120, 90, 150), INK },
				x = 0,
				y = 0,
				size = 1,
			},
			{ draw = "asks", colours = FLASH, x = 0, y = 9, size = 0.52 },
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, 0, -2 * wave(u), sin(u * 2 * pi) * 8, 0.95 + 0.1 * wave(u))
		end,
	},
	-- another face, and back again
	face = {
		seconds = 2.4,
		still = 0.2,
		layers = {
			{ draw = "cross", colours = LILAC, x = 20, y = 14, size = 0.66 },
			{ draw = "glad", colours = SUN, x = -20, y = -10, size = 0.66 },
			{ draw = "swap", colours = PAPER, x = 24, y = -28, size = 0.42 },
		},
		move = function(u: number, layer: any)
			local turn = if u > 0.5 then ease((u - 0.5) / 0.2) else 0
			turn -= if u > 0.9 then ease((u - 0.9) / 0.1) else 0
			layer(1, 0, 0, 0, 1 + 0.15 * turn)
			layer(2, 0, 0, 0, 1 - 0.15 * turn)
			layer(3, 0, 0, turn * 180)
		end,
	},
	pose = {
		seconds = 1.2,
		still = 0,
		layers = {
			{
				draw = "dancer",
				colours = { rgb(255, 205, 165), rgb(255, 92, 140), rgb(60, 56, 140) },
				x = -6,
				y = 3,
				size = 0.92,
			},
			{ draw = "tune", colours = SUN, x = 36, y = -26, size = 0.38 },
			{ draw = "tune", colours = MINT, x = -40, y = 16, size = 0.32 },
		},
		move = function(u: number, layer: any)
			local w = sin(u * 2 * pi)
			layer(1, w * 3, -math.abs(w) * 4, w * 10)
			layer(2, 0, w * 5, w * 14)
			layer(3, 0, -w * 5, -w * 14)
		end,
	},
	sing = {
		seconds = 1.6,
		still = 0.3,
		layers = {
			{ draw = "singer", colours = MINT, x = -12, y = 10, size = 0.76 },
			{ draw = "tune", colours = SUN, x = 32, y = -18, size = 0.42 },
			{ draw = "tune", colours = LILAC, x = 10, y = -36, size = 0.3 },
		},
		move = function(u: number, layer: any)
			local w = wave(u)
			layer(1, 0, 0, -8 * w, 0.96 + 0.06 * w)
			layer(2, u * 5, 4 - u * 10, 12, 0.7 + 0.4 * u, u > 0.92)
			layer(3, 0, 3 - u * 7, -10, 0.7 + 0.4 * u, u > 0.92)
		end,
	},
	jump = {
		seconds = 1.2,
		still = 0.3,
		layers = {
			{ draw = "seam", colours = PAPER, x = -10, y = 42, size = 0.7 },
			{ draw = "pup", colours = SUN, x = -10, y = 10, size = 0.7 },
			{ draw = "up", colours = PAPER, x = 33, y = 0, size = 0.5 },
		},
		move = function(u: number, layer: any)
			local up = if u < 0.6 then sin(u / 0.6 * pi) else 0
			layer(1, 0, 0)
			layer(2, 0, -up * 22, 0, if u > 0.6 and u < 0.72 then 0.92 else 1)
			layer(3, 0, -10 * up)
		end,
	},
	rainbow = {
		seconds = 2,
		still = 0,
		layers = {
			{
				draw = "bow",
				colours = { rgb(246, 70, 74), rgb(255, 214, 64), rgb(72, 140, 250) },
				x = 0,
				y = 0,
				size = 1,
			},
			{ draw = "fluffs", colours = PAPER, x = 0, y = 6, size = 1 },
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, 0, sin(u * 2 * pi) * 1.5)
		end,
	},
	aurora = {
		seconds = 3,
		still = 0,
		layers = {
			{
				draw = "sky",
				colours = { rgb(38, 44, 110), rgb(255, 255, 255), rgb(20, 18, 54) },
				x = 0,
				y = 0,
				size = 0.96,
			},
			{
				draw = "veil",
				colours = { rgb(70, 226, 160), rgb(190, 255, 210), rgb(38, 44, 110) },
				x = 0,
				y = 2,
				size = 0.8,
			},
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, sin(u * 2 * pi) * 2, 0, sin(u * 2 * pi) * 4)
		end,
	},
	-- how one looks in it
	mirror = {
		seconds = 2,
		still = 0.25,
		layers = {
			{
				draw = "handglass",
				colours = { rgb(255, 120, 160), rgb(196, 240, 250), INK },
				x = 0,
				y = 0,
				size = 1,
			},
			{
				draw = "mop",
				colours = { rgb(120, 70, 40), rgb(255, 205, 165), INK },
				x = 0,
				y = -11,
				size = 0.42,
			},
			{ draw = "star", colours = FLASH, x = 37, y = -34, size = 0.36 },
			{ draw = "star", colours = FLASH, x = -36, y = 22, size = 0.28 },
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, 0, 0, sin(u * 2 * pi) * 9)
			layer(3, 0, 0, 0, 0.6 + 0.4 * wave(u + 0.25))
			layer(4, 0, 0, 0, 0.6 + 0.4 * wave(u + 0.75))
		end,
	},
	-- turn a thing round
	turn = {
		seconds = 1.8,
		still = 0,
		layers = {
			{ draw = "spin", colours = PAPER, x = 0, y = 0, size = 1 },
			{ draw = "chair", colours = SUN, x = 0, y = 0, size = 0.6 },
		},
		move = function(u: number, layer: any)
			local k = ease(u / 0.7)
			layer(1, 0, 0, 90 * k)
			layer(2, 0, 0, 90 * k, 1, u > 0.94)
		end,
	},
	hanger = {
		seconds = 1.8,
		still = 0,
		layers = {
			{
				draw = "hook",
				colours = { rgb(190, 120, 66), rgb(255, 255, 255), INK },
				x = 0,
				y = 0,
				size = 1,
			},
			{
				draw = "tee",
				colours = { rgb(76, 148, 250), rgb(255, 250, 236), INK },
				x = 0,
				y = 10,
				size = 0.84,
			},
		},
		move = function(u: number, layer: any)
			local w = sin(u * 2 * pi)
			layer(1, 0, 0, w * 5)
			layer(2, -w * 2, 0, w * 5)
		end,
	},
	-- cloth, and the scissors that cut it
	fabric = {
		seconds = 1.6,
		still = 0,
		layers = {
			{
				draw = "cloth",
				colours = { rgb(255, 120, 160), rgb(255, 238, 240), INK },
				x = -6,
				y = 14,
				size = 0.86,
			},
			{
				draw = "snips",
				colours = { rgb(76, 148, 250), rgb(226, 234, 242), INK },
				x = 22,
				y = -18,
				size = 0.62,
			},
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, -5 * wave(u), 5 * wave(u), -128 + 10 * sin(u * 4 * pi))
		end,
	},
	-- food flies into its mouth
	feed = {
		seconds = 1.4,
		still = 0.2,
		layers = {
			{ draw = "singer", colours = MINT, x = -10, y = 8, size = 0.84 },
			{
				draw = "apple",
				colours = { rgb(236, 56, 60), rgb(255, 200, 190), rgb(74, 30, 34) },
				x = 32,
				y = -30,
				size = 0.42,
			},
		},
		move = function(u: number, layer: any)
			local t = ease((u - 0.2) / 0.5)
			layer(1, 0, 0, 0, if u > 0.7 and u < 0.85 then 1.06 else 1)
			layer(2, -40 * t, 54 * t - 12 * sin(t * pi), -60 * t, 1 - 0.5 * t, u > 0.7)
		end,
	},
	-- the two ways a camera can be: the picture stands, or it is thrown about
	calm = {
		seconds = 3,
		still = 0,
		layers = {
			{ draw = "view", colours = VIEW, x = 0, y = 0, size = 1 },
			{ draw = "pup", colours = SUN, x = 0, y = 4, size = 0.56 },
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, 0, -2 * wave(u))
		end,
	},
	wild = {
		seconds = 0.9,
		still = 0.2,
		layers = {
			{ draw = "view", colours = VIEW, x = 0, y = 0, size = 0.86 },
			{ draw = "pup", colours = SUN, x = 0, y = 2, size = 0.62 },
			{ draw = "dash", colours = PAPER, x = 0, y = 0, size = 1 },
		},
		move = function(u: number, layer: any)
			local w = sin(u * 2 * pi)
			layer(1, w * 4, -w * 3, w * 13)
			layer(2, w * 8, -math.abs(w) * 10, w * 24)
			layer(3, 0, 0, 0, 1, u > 0.5)
		end,
	},
	-- a full bowl for somebody hungry
	bowl = {
		seconds = 1.4,
		still = 0,
		layers = {
			{ draw = "purr", colours = SUN, x = 0, y = -20, size = 0.62 },
			{
				draw = "heap",
				colours = { rgb(190, 110, 60), rgb(240, 180, 120), INK },
				x = 0,
				y = 8,
				size = 0.92,
			},
			{
				draw = "trough",
				colours = { rgb(76, 148, 250), rgb(210, 230, 255), INK },
				x = 0,
				y = 26,
				size = 0.92,
			},
		},
		move = function(u: number, layer: any)
			layer(1, 0, 4 * wave(u * 2))
			layer(2, 0, 0)
			layer(3, 0, 0)
		end,
	},
	leaf = {
		seconds = 2,
		still = 0.5,
		layers = {
			{
				draw = "sprout",
				colours = { rgb(84, 204, 96), rgb(205, 250, 200), INK },
				x = 0,
				y = 6,
				size = 0.88,
			},
			{
				draw = "bloom",
				colours = { rgb(255, 120, 170), rgb(255, 214, 64), INK },
				x = 0,
				y = -17,
				size = 0.62,
			},
		},
		move = function(u: number, layer: any)
			local up = math.min(ease(u / 0.35), 1 - ease((u - 0.9) / 0.1))
			layer(1, 0, 0, sin(u * 2 * pi) * 3)
			layer(2, 0, (1 - up) * 10, up * 40, 0.25 + 0.75 * up)
		end,
	},
	-- one more on top
	tower = {
		seconds = 1.8,
		still = 0.32,
		layers = {
			{ draw = "brick", colours = LILAC, x = 0, y = 34, size = 0.66 },
			{ draw = "brick", colours = MINT, x = 3, y = 9, size = 0.54 },
			{ draw = "brick", colours = SUN, x = -2, y = -12, size = 0.42 },
		},
		move = function(u: number, layer: any)
			layer(1, 0, 0)
			layer(2, 0, 0)
			local down = if u < 0.45 then (u / 0.45) ^ 2 else 1
			layer(3, 0, -26 * (1 - down), 10 * (1 - down), 1, u > 0.95)
		end,
	},
	-- come, let us fight: forehead to forehead
	fight = {
		seconds = 1.5,
		still = 0.66,
		layers = {
			{ draw = "boxer", colours = MINT, x = -25, y = 9, size = 0.7 },
			{ draw = "boxer", colours = SUN, x = 25, y = 9, size = 0.7, flip = true },
			{ draw = "burst", colours = FLASH, x = 0, y = -25, size = 0.5 },
			{
				draw = "glove",
				colours = { rgb(76, 148, 250), rgb(255, 255, 255), INK },
				x = -9,
				y = 17,
				size = 0.42,
			},
			{
				draw = "glove",
				colours = { rgb(76, 148, 250), rgb(255, 255, 255), INK },
				x = 9,
				y = 17,
				size = 0.42,
				flip = true,
			},
		},
		move = function(u: number, layer: any)
			local back = if u < 0.5 then ease(u / 0.5) elseif u < 0.6 then 1 - (u - 0.5) / 0.1 else 0
			local shake = if u > 0.6 and u < 0.85 then sin(u * 90) * 1.5 * (0.85 - u) / 0.25 else 0
			layer(1, -back * 4 + shake, 0, 6 - back * 12)
			layer(2, back * 4 + shake, 0, back * 12 - 6)
			local pop = if u < 0.58
				then 0
				elseif u < 0.68 then (u - 0.58) / 0.1 * 1.15
				else 1.15 - 0.4 * ease((u - 0.68) / 0.3)
			layer(3, 0, 0, u * 30, pop, u < 0.58 or u > 0.96)
			layer(4, -back * 16 + shake, 0)
			layer(5, back * 16 + shake, 0)
		end,
	},
	-- a hand strokes a small head that leans into it
	stroke = {
		seconds = 1.8,
		still = 0.3,
		layers = {
			{ draw = "purr", colours = SUN, x = -6, y = 17, size = 0.72 },
			{ draw = "palm", colours = SKIN, x = 8, y = -27, size = 0.66 },
		},
		move = function(u: number, layer: any)
			local w = sin(u * 2 * pi)
			layer(1, w * 2.5, -math.abs(w) * 1.5, w * 5)
			layer(2, w * 9, math.abs(w) * 2, w * 5)
		end,
	},
	-- what does this one dream of?
	dream = {
		seconds = 2.4,
		still = 0.15,
		layers = {
			{ draw = "napper", colours = LILAC, x = -20, y = 23, size = 0.6 },
			{ draw = "puffs", colours = PAPER, x = 0, y = -4, size = 0.16 },
			{ draw = "thought", colours = PAPER, x = 17, y = -20, size = 0.74 },
			{ draw = "pup", colours = SUN, x = 18, y = -19, size = 0.38 },
		},
		move = function(u: number, layer: any)
			local w = wave(u)
			layer(1, 0, 0, 0, 1 + 0.04 * w)
			layer(2, 0, 0)
			layer(3, 0, 0, 0, 1 + 0.03 * w)
			layer(4, sin(u * 2 * pi) * 5, -math.abs(sin(u * 4 * pi)) * 5, sin(u * 2 * pi) * 12)
		end,
	},
	-- two eyes peep through a curtain
	secret = {
		seconds = 2,
		still = 0.4,
		layers = {
			{ draw = "gap", colours = NIGHT, x = 0, y = 0, size = 0.88 },
			{ draw = "drape", colours = DRAPE, x = -22, y = 0, size = 0.92 },
			{ draw = "drape", colours = DRAPE, x = 22, y = 0, size = 0.92, flip = true },
		},
		move = function(u: number, layer: any)
			local w = if u < 0.5 then sin(u * 2 * pi) else 0
			local shake = if u > 0.72 and u < 0.92 then sin(u * 80) * 1.6 else 0
			layer(1, w * 1.5, 0)
			layer(2, -w * 5 + shake, 0)
			layer(3, w * 5 + shake, 0)
		end,
	},
	-- a hand bell swings
	bell = {
		seconds = 1.2,
		still = 0.2,
		layers = {
			{ draw = "bell", colours = BRASS, x = 0, y = 2, size = 0.86 },
			{ draw = "waves", colours = PAPER, x = 41, y = 14, size = 0.32 },
			{ draw = "waves", colours = PAPER, x = -41, y = 14, size = 0.32, flip = true },
		},
		move = function(u: number, layer: any)
			local w = sin(u * 2 * pi)
			layer(1, w * 3, 0, -w * 17)
			layer(2, 0, 0, 0, 1, w < 0.3)
			layer(3, 0, 0, 0, 1, w > -0.3 and w < 0.95)
		end,
	},
	-- a second one, just the same, slides out from behind
	copy = {
		seconds = 1.8,
		still = 0.6,
		layers = {
			{ draw = "pup", colours = MINT, x = -17, y = 0, size = 0.74 },
			{ draw = "pup", colours = MINT, x = -17, y = 0, size = 0.74 },
		},
		move = function(u: number, layer: any)
			local out = ease((u - 0.1) / 0.35) * (1 - ease((u - 0.88) / 0.1))
			layer(1, out * 36, -2 * sin(out * pi), out * 6)
			layer(2, 0, 0)
		end,
	},
	-- it hops, and its echo hops after it, twice
	twin = { -- a pup that hops twice, and what that is called
		seconds = 1.8,
		still = 0.7,
		layers = {
			{ draw = "pup", colours = MINT, x = -22, y = 4, size = 0.76 },
			{ draw = "double", colours = PAPER, x = 24, y = 6, size = 0.62 },
		},
		move = function(u: number, layer: any)
			local hop = if u < 0.6 then u / 0.3 % 1 else 0
			layer(1, 0, -sin(hop * pi) * 13)
			layer(2, 0, 0, 0, if u > 0.3 and u < 0.5 then 1 + 0.25 * sin((u - 0.3) / 0.2 * pi) else 1)
		end,
	},
	-- from here to over there
	leap = {
		seconds = 1.6,
		still = 0.42,
		layers = {
			{ draw = "hop", colours = PAPER, x = 0, y = 3, size = 1 },
			{ draw = "arrive", colours = PAPER, x = 35, y = 17, size = 0.3 },
			{ draw = "seam", colours = MINT, x = -31, y = 40, size = 0.38 },
			{ draw = "seam", colours = MINT, x = 31, y = 40, size = 0.38 },
			{ draw = "pup", colours = SUN, x = 0, y = 12, size = 0.6 },
		},
		move = function(u: number, layer: any)
			local t = ease(math.clamp((u - 0.12) / 0.6, 0, 1))
			for n = 1, 4 do
				layer(n, 0, 0)
			end
			layer(5, -32 + 64 * t, -38 * sin(t * pi), (t - 0.5) * 30, 1, u > 0.96)
		end,
	},
	zed = {
		seconds = 2.4,
		still = 0.3,
		layers = { { draw = "zed", colours = PAPER, x = 0, y = 0, size = 1 } },
		move = function(u: number, layer: any)
			layer(1, sin(u * 2 * pi) * 8, -sin(u * 2 * pi) * 12, 0, 0.85 + 0.2 * wave(u))
		end,
	},
	spark = {
		seconds = 1,
		still = 0,
		layers = { { draw = "burst", colours = FLASH, x = 0, y = 0, size = 1 } },
		move = function(u: number, layer: any)
			layer(1, 0, 0, u * 40)
		end,
	},
	yawn = {
		seconds = 2,
		still = 0.3,
		layers = { { draw = "gawp", colours = LILAC, x = 0, y = 2, size = 0.98 } },
		move = function(u: number, layer: any)
			layer(1, 0, 0, sin(u * 2 * pi) * 5, 0.94 + 0.08 * wave(u))
		end,
	},
}

-- ─── One drawing ─────────────────────────────────────────────────────────────────────

local Plain: { [string]: any } = {
	-- the first finger taps: it is the outer one, with the thumb below it. The older picture had one finger up between two others.
	hand = {
		{
			"union",
			{
				{ "cap", -21, -26, -8, 8, 9 },
				{ "cap", 9, -5, 11, 10, 9 },
				{ "cap", 26, 0, 26, 14, 8.5 },
				{ "cap", -32, 18, -12, 28, 8 },
				{ "box", 9, 22, 48, 30, 13 },
			},
		},
		fine(3, "cap", 0, -2, 2, 9, 2),
		fine(3, "cap", 18, 0, 19, 10, 2),
		part(2, "box", 10, 42, 42, 13, 4),
		fine(2, "cap", -38, -22, -47, -20, 2.2),
		fine(2, "cap", -34, -39, -41, -46, 2.2),
		fine(2, "cap", -17, -42, -13, -50, 2.2),
	},
	wings = {
		{
			"union",
			{
				{ "cap", -8, 4, -40, -32, 11 },
				{ "cap", -8, 8, -42, -8, 10 },
				{ "cap", -8, 14, -36, 14, 9 },
				{ "cap", -8, 20, -26, 30, 8 },
			},
		},
		{
			"union",
			{
				{ "cap", 8, 4, 40, -32, 11 },
				{ "cap", 8, 8, 42, -8, 10 },
				{ "cap", 8, 14, 36, 14, 9 },
				{ "cap", 8, 20, 26, 30, 8 },
			},
		},
		fine(2, "cap", -14, 0, -38, -28, 3),
		fine(2, "cap", 14, 0, 38, -28, 3),
	},
	lasso = {
		{ "line", { 10, 10, 20, 26, 6, 38, -16, 34, -36, 44 }, 5.5 },
		{
			"blob",
			{ 0, -46, 36, -38, 47, -16, 32, 8, 0, 14, -32, 8, -47, -16, -36, -38 },
			cut = { "blob", { 0, -33, 24, -27, 32, -16, 22, -4, 0, 1, -22, -4, -32, -16, -24, -27 } },
		},
		part(2, "box", 9, 12, 16, 15, 5, 20),
	},
	list = {
		{ "box", 0, 0, 76, 88, 9 },
		fine(3, "disc", -22, -22, 6),
		fine(3, "cap", -6, -22, 24, -22, 5),
		fine(3, "disc", -22, 1, 6),
		fine(3, "cap", -6, 1, 24, 1, 5),
		fine(3, "disc", -22, 24, 6),
		fine(3, "cap", -6, 24, 24, 24, 5),
	},
	mute = {
		{ "poly", { -44, -14, -24, -14, 2, -36, 2, 36, -24, 14, -44, 14 }, 5 },
		part(2, "union", { { "cap", 18, -14, 42, 14, 6 }, { "cap", 42, -14, 18, 14, 6 } }),
	},
	sound = {
		{ "poly", { -46, -14, -27, -14, -4, -36, -4, 36, -27, 14, -46, 14 }, 5 },
		part(2, "arc", -4, 0, 21, -42, 42, 5.5),
		part(2, "arc", -4, 0, 41, -42, 42, 5.5),
	},
	-- on to the end
	skip = {
		{ "poly", { -44, -30, -12, 0, -44, 30 }, 5 },
		{ "poly", { -8, -30, 24, 0, -8, 30 }, 5 },
		{ "box", 38, 0, 13, 66, 5 },
	},
	-- two pans, one hangs lower
	scale = {
		{ "box", 0, 42, 46, 11, 5 },
		{ "cap", 0, -30, 0, 38, 5 },
		{ "cap", -34, -34, 34, -18, 5 },
		part(2, "poly", { -48, 0, -20, 0, -26, 14, -42, 14 }, 3),
		part(2, "poly", { 20, 17, 48, 17, 42, 31, 26, 31 }, 3),
		fine(3, "line", { -46, 0, -34, -32, -22, 0 }, 2.4),
		fine(3, "line", { 22, 17, 34, -16, 46, 17 }, 2.4),
	},
	candy = {
		{ "poly", { -22, 0, -47, -22, -42, 0, -47, 22 }, 3, c = 2 },
		{ "poly", { 22, 0, 47, -22, 42, 0, 47, 22 }, 3, c = 2 },
		{ "disc", 0, 0, 27 },
		fine(2, "arc", 0, 0, 14, 0, 260, 4.5),
	},
	comet = {
		part(2, "poly", { -48, -44, 8, -14, -14, 10 }, 3),
		part(2, "poly", { -26, -48, 16, -14, 0, 0 }, 2),
		part(2, "poly", { -48, -20, -2, 4, -10, 18 }, 2),
		{ "disc", 15, 15, 26 },
		fine(3, "disc", 9, 13, 4),
		fine(3, "disc", 25, 13, 4),
		fine(3, "arc", 17, 20, 6, 20, 160, 2.6),
	},
	-- a fire on logs: somebody camps here
	flame = {
		part(2, "cap", -34, 40, 34, 26, 7),
		part(2, "cap", 34, 40, -34, 26, 7),
		{
			"blob",
			{ 4, -48, 12, -28, 27, -12, 29, 8, 18, 26, 0, 29, -18, 26, -29, 8, -23, -12, -13, -4, -8, -28 },
		},
		fine(2, "blob", { 2, -6, 12, 8, 9, 20, 0, 24, -10, 20, -11, 8 }),
	},
}
Plain.lefthand = mirror(Plain.hand)

return {
	Draw = Draw,
	Mirror = mirror,
	Scenes = Scenes,
	Plain = Plain,
	Child = CHILD,
	Glass = GLASS,
	Glow = FLASH,
	Night = { rgb(50, 62, 146), rgb(150, 170, 240), INK },
	Empty = { rgb(232, 240, 238), rgb(255, 255, 255), rgb(92, 92, 118) },
	Hollow = { rgb(74, 42, 88), rgb(120, 84, 134), rgb(34, 14, 44) },
	Paper = PAPER,
	Means = {
		ring = "fight",
		bubble = "dream",
		star = "secret",
		sound = "bell",
		feather = "leap",
		note = "sing",
		sparkle = "mirror",
	},
}
