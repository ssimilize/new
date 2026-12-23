--# selene: allow(mixed_table)
--[[
	Pictures: the drawings behind UI.Icon, in the language of Shapes: { colour, parts }. `colour` names the icon's
	own colour in the skin (Skins.icons). To add one: chunky parts, no detail that dies at 24 px, then look at it
	with `python tools/shot.py ui_icons`.
]]

local Shapes = require(script.Parent.Shapes)

local function gloss(x: number, y: number, x2: number, y2: number, r: number)
	return { "cap", x, y, x2, y2, r, c = 2, line = false, flat = true }
end

local function ink(kind: string, ...: any)
	local part: any = { kind, ... }
	part.c = 3
	part.line = false
	return part
end

local function pale(kind: string, ...: any)
	local part: any = { kind, ... }
	part.c = 2
	return part
end

local function turned(points: { number }, degrees: number): { number }
	local cos, sin = math.cos(math.rad(degrees)), math.sin(math.rad(degrees))
	local out = {}
	for index = 1, #points, 2 do
		local x, y = points[index], points[index + 1]
		out[index], out[index + 1] = x * cos - y * sin, x * sin + y * cos
	end
	return out
end

local ARROW = { 0, -42, 40, 2, 17, 2, 17, 38, -17, 38, -17, 2, -40, 2 }
local function arrow(degrees: number)
	return { "leaf", { { "poly", turned(ARROW, degrees), 5 } } }
end

local HEART = { 0, -22, 14, -38, 36, -36, 45, -14, 34, 10, 0, 42, -34, 10, -45, -14, -36, -36, -14, -38 }
local EGG = { 0, -45, 21, -31, 33, -3, 31, 24, 14, 42, 0, 45, -14, 42, -31, 24, -33, -3, -21, -31 }
local BOLT = { 12, -46, -30, 6, -5, 6, -14, 46, 32, -12, 6, -12, 22, -46 }

return {
	star = { "gold", { { "poly", Shapes.star(5, 42, 21, 0, 3), 6 }, gloss(-11, -8, -4, -20, 4) } },
	egg = {
		"cream",
		{
			{ "blob", EGG },
			{ "disc", -13, 8, 8, c = 3, line = false },
			{ "disc", 13, -10, 6, c = 3, line = false },
			{ "disc", 11, 24, 5, c = 3, line = false },
			gloss(-15, -14, -9, -25, 4),
		},
	},
	paw = {
		"coral",
		{
			{ "blob", { 0, -4, 20, 8, 32, 28, 20, 41, 0, 36, -20, 41, -32, 28, -20, 8 } },
			{ "disc", -35, -7, 10 },
			{ "disc", -14, -30, 12 },
			{ "disc", 14, -30, 12 },
			{ "disc", 35, -7, 10 },
		},
	},
	feather = {
		"sky",
		{
			{ "blob", { 38, -44, 42, -18, 24, 10, -4, 26, -24, 26, -26, 6, -12, -20, 12, -38 } },
			ink("line", { 22, -24, -10, 14, -40, 44 }, 4),
			ink("line", { 6, -5, 26, -4 }, 3),
			ink("line", { -8, 11, 10, 14 }, 3),
			ink("line", { 8, -8, 6, -26 }, 3),
		},
	},
	scale = {
		"coral",
		{
			pale("box", 0, -36, 74, 14, 7),
			{ "box", 0, -24, 16, 16, 2 },
			{ "poly", { -28, -16, 28, -16, 40, 40, -40, 40 }, 5 },
			pale("disc", 0, 13, 19),
			ink("line", { 0, 14, 8, 3 }, 4),
		},
	},
	bowl = {
		"coral",
		{
			pale("union", { { "disc", -18, -10, 14 }, { "disc", 2, -18, 16 }, { "disc", 21, -9, 13 } }),
			{ "poly", { -40, -4, 40, -4, 30, 34, -30, 34 }, 6 },
			ink("disc", 0, 21, 6),
			ink("disc", -11, 11, 4),
			ink("disc", 0, 7, 4),
			ink("disc", 11, 11, 4),
		},
	},
	jump = {
		"leaf",
		{
			pale("box", 0, 39, 56, 13, 6.5),
			pale("box", 0, 25, 42, 13, 6.5),
			{ "poly", { 0, -46, 38, -8, 17, -8, 17, 16, -17, 16, -17, -8, -38, -8 }, 5 },
		},
	},
	feed = {
		"coral",
		{
			{ "poly", Shapes.star(5, 26, 13, 0, -21), 5, c = 2 },
			{ "poly", { -42, 4, 42, 4, 32, 38, -32, 38 }, 6 },
			ink("disc", 0, 26, 7),
			ink("disc", -12, 16, 4),
			ink("disc", 0, 12, 4),
			ink("disc", 12, 16, 4),
		},
	},
	book = {
		"grape",
		{
			{ "box", 0, 2, 72, 80, 9 },
			pale("box", 6, 30, 60, 12, 3),
			{ "box", -30, 0, 12, 76, 5 },
			{ "poly", Shapes.star(5, 18, 9, 9, -10), 3, c = 2 },
		},
	},
	tower = {
		"sky",
		{
			{ "disc", 0, 28, 17 },
			{ "box", 0, 2, 62, 16, 8 },
			{ "box", 0, -15, 46, 14, 7 },
			pale("poly", { 0, -48, 13, -26, -13, -26 }, 3),
			{ "box", 0, 38, 84, 14, 7 },
		},
	},
	moon = {
		"gold",
		{
			{ "disc", -4, 0, 41, cut = { "disc", 19, -11, 33 } },
			pale("poly", Shapes.star(4, 17, 6, 25, -15), 2),
		},
	},
	flag = {
		"red",
		{
			{ "blob", { -24, -38, 0, -32, 20, -40, 40, -32, 34, -14, 40, 4, 18, -2, 0, 6, -24, 0 } },
			pale("cap", -28, -40, -28, 42, 6),
		},
	},
	heart = { "red", { { "blob", HEART }, gloss(-26, -12, -20, -22, 5) } },
	gift = {
		"red",
		{
			{ "box", 0, 18, 68, 48, 6 },
			{ "box", 0, -10, 82, 20, 6 },
			pale("box", 0, 10, 14, 62, 2),
			{ "disc", -15, -30, 13, cut = { "disc", -15, -30, 3 }, c = 2 },
			{ "disc", 15, -30, 13, cut = { "disc", 15, -30, 3 }, c = 2 },
		},
	},
	bag = {
		"clay",
		{
			{ "arc", 0, -22, 17, 180, 360, 5 },
			{ "blob", { 0, -26, 26, -24, 36, 0, 38, 30, 26, 42, 0, 43, -26, 42, -38, 30, -36, 0, -26, -24 } },
			pale("box", 0, 20, 46, 30, 8),
			ink("cap", -8, 14, 8, 14, 4),
		},
	},
	gear = {
		"steel",
		{
			{
				"union",
				{
					{ "disc", 0, 0, 30 },
					{ "box", 0, 0, 20, 88, 5 },
					{ "box", 0, 0, 20, 88, 5, 45 },
					{ "box", 0, 0, 20, 88, 5, 90 },
					{ "box", 0, 0, 20, 88, 5, 135 },
				},
			},
			pale("disc", 0, 0, 13),
		},
	},
	friends = {
		"leaf",
		{
			pale("disc", 22, -20, 15),
			pale("poly", { 6, 34, 10, 8, 34, 8, 42, 34 }, 5),
			{ "disc", -14, -14, 19 },
			{ "blob", { -14, 8, 8, 14, 18, 38, 0, 43, -28, 43, -46, 38, -36, 14 } },
		},
	},
	trophy = {
		"gold",
		{
			{ "arc", -24, -18, 15, 80, 280, 5 },
			{ "arc", 24, -18, 15, -100, 100, 5 },
			{ "box", 0, 16, 14, 26, 2 },
			{ "blob", { -28, -42, 0, -43, 28, -42, 27, -14, 14, 8, 0, 12, -14, 8, -27, -14 } },
			pale("box", 0, 36, 52, 16, 6),
			gloss(-14, -28, -12, -14, 4),
		},
	},
	camera = {
		"steel",
		{
			{ "box", -2, -26, 34, 20, 6 },
			{ "box", 0, 8, 88, 58, 12 },
			pale("disc", 0, 8, 21),
			ink("disc", 0, 8, 11),
			gloss(-4, 3, -3, 2, 4),
			pale("disc", 33, -9, 4),
		},
	},
	music = {
		"grape",
		{
			{
				"union",
				{
					{ "disc", -24, 28, 14 },
					{ "disc", 26, 20, 14 },
					{ "box", -14, -4, 9, 62, 2 },
					{ "box", 36, -12, 9, 62, 2 },
					{ "poly", { -18, -36, 40, -46, 40, -28, -18, -18 }, 1 },
				},
			},
		},
	},
	note = {
		"grape",
		{
			{
				"union",
				{
					{ "disc", -10, 27, 17 },
					{ "box", 2, -8, 10, 72, 3 },
					{ "blob", { -2, -44, 10, -30, 30, -18, 32, 4, 24, 16, 22, -2, 8, -12, -2, -12 } },
				},
			},
		},
	},
	lock = {
		"gold",
		{
			pale("arc", 0, -14, 20, 180, 360, 7),
			pale("box", -20, -4, 14, 24, 1),
			pale("box", 20, -4, 14, 24, 1),
			{ "box", 0, 18, 72, 52, 11 },
			ink("disc", 0, 13, 8),
			ink("cap", 0, 14, 0, 27, 4),
		},
	},
	check = { "leaf", { { "line", { -32, 2, -10, 25, 33, -24 }, 13 } } },
	cross = {
		"red",
		{ { "union", { { "cap", -26, -26, 26, 26, 13 }, { "cap", 26, -26, -26, 26, 13 } } } },
	},
	plus = {
		"leaf",
		{ { "union", { { "cap", 0, -30, 0, 30, 13 }, { "cap", -30, 0, 30, 0, 13 } } } },
	},
	arrowUp = arrow(0),
	arrowRight = arrow(90),
	arrowDown = arrow(180),
	arrowLeft = arrow(270),
	ring = {
		"gold",
		{
			{ "disc", 0, 3, 40, cut = { "disc", 0, 3, 19 } },
			pale("poly", Shapes.star(4, 17, 6, 27, -27), 2),
		},
	},
	rocket = {
		"red",
		{
			{ "poly", { -16, 6, -36, 26, -30, 40, -10, 28 }, 4 },
			{ "poly", { 16, 6, 36, 26, 30, 40, 10, 28 }, 4 },
			{ "blob", { 0, 46, 10, 34, 8, 24, -8, 24, -10, 34 }, c = 2 },
			pale("blob", { 0, -48, 17, -28, 21, 0, 14, 28, 0, 30, -14, 28, -21, 0, -17, -28 }),
			{ "disc", 0, -8, 9 },
		},
	},
	bolt = { "gold", { { "poly", BOLT, 3 } } },
	cloud = {
		"white",
		{
			{
				"union",
				{
					{ "disc", -22, 8, 20 },
					{ "disc", 4, -8, 26 },
					{ "disc", 28, 10, 17 },
					{ "box", 2, 18, 62, 22, 10 },
				},
			},
		},
	},
	bubble = { "aqua", { { "disc", 0, 0, 40 }, { "arc", 0, 0, 27, 195, 255, 5, c = 2, line = false } } },
	flame = {
		"orange",
		{
			{
				"blob",
				{
					4,
					-48,
					12,
					-26,
					30,
					-8,
					34,
					18,
					20,
					40,
					0,
					45,
					-22,
					40,
					-34,
					18,
					-26,
					-8,
					-14,
					0,
					-10,
					-26,
				},
			},
			pale("blob", { 2, 0, 14, 18, 10, 34, 0, 38, -11, 34, -13, 20 }),
		},
	},
	snow = {
		"sky",
		{
			{
				"union",
				{
					{ "cap", 0, -36, 0, 36, 5.5 },
					{ "cap", -31, -18, 31, 18, 5.5 },
					{ "cap", -31, 18, 31, -18, 5.5 },
					{ "disc", 0, -36, 9 },
					{ "disc", 0, 36, 9 },
					{ "disc", 31, 18, 9 },
					{ "disc", -31, -18, 9 },
					{ "disc", 31, -18, 9 },
					{ "disc", -31, 18, 9 },
					{ "disc", 0, 0, 13 },
				},
			},
			{ "disc", 0, 0, 6, c = 2, line = false },
		},
	},
	drop = {
		"sky",
		{
			{ "blob", { 0, -46, 13, -22, 29, 4, 28, 28, 14, 42, 0, 45, -14, 42, -28, 28, -29, 4, -13, -22 } },
			{ "arc", 0, 16, 17, 100, 165, 4, c = 2, line = false },
		},
	},
	leaf = {
		"leaf",
		{
			{ "blob", { 38, -40, 42, -12, 30, 18, 4, 34, -20, 28, -30, 8, -22, -18, 4, -36 } },
			ink("line", { 20, -20, -14, 16, -38, 42 }, 4),
			ink("line", { 2, -1, 22, 4 }, 3),
			ink("line", { 2, -1, -2, -20 }, 3),
		},
	},
	hammer = {
		"red",
		{
			pale("cap", 6, -6, -30, 36, 8),
			{ "box", 12, -16, 68, 34, 8, 43 },
		},
	},
	lasso = {
		"clay",
		{
			{ "line", { 14, 8, 20, 24, 6, 36, -16, 32, -34, 44 }, 5 },
			{
				"blob",
				{ 0, -44, 32, -36, 42, -16, 28, 4, 0, 10, -28, 4, -42, -16, -32, -36 },
				cut = { "blob", { 0, -30, 22, -25, 27, -16, 20, -8, 0, -4, -20, -8, -27, -16, -22, -25 } },
			},
			pale("box", 13, 9, 14, 16, 5),
		},
	},
	magnet = {
		"red",
		{
			{
				"poly",
				{
					-40,
					-36,
					-14,
					-36,
					-14,
					4,
					-8,
					14,
					0,
					17,
					8,
					14,
					14,
					4,
					14,
					-36,
					40,
					-36,
					40,
					6,
					30,
					30,
					12,
					41,
					0,
					43,
					-12,
					41,
					-30,
					30,
					-40,
					6,
				},
				1,
			},
			pale("box", -27, -30, 28, 20, 2),
			pale("box", 27, -30, 28, 20, 2),
		},
	},
	twin = {
		"gold",
		{
			pale("poly", Shapes.star(5, 28, 14, 18, -14), 4),
			{ "poly", Shapes.star(5, 30, 15, -13, 13), 5 },
		},
	},
	copy = {
		"aqua",
		{
			pale("box", 12, -10, 56, 60, 9),
			{ "box", -11, 11, 56, 60, 9 },
			ink("disc", -20, 4, 5),
			ink("disc", -2, 4, 5),
			ink("arc", -11, 12, 12, 25, 155, 3.5),
		},
	},
	clock = {
		"sky",
		{ { "disc", 0, 0, 42 }, pale("disc", 0, 0, 29), ink("line", { 0, -18, 0, 0, 13, 9 }, 5) },
	},
	calendar = {
		"red",
		{
			pale("box", 0, 6, 80, 76, 9),
			{ "box", 0, -22, 80, 24, 9 },
			pale("cap", -20, -42, -20, -30, 5),
			pale("cap", 20, -42, 20, -30, 5),
			{ "poly", Shapes.star(5, 19, 9.5, 0, 18), 2 },
		},
	},
	crown = {
		"gold",
		{
			{ "poly", { -40, -22, -20, 0, 0, -34, 20, 0, 40, -22, 33, 32, -33, 32 }, 5 },
			pale("disc", 0, -36, 8),
			pale("disc", -41, -22, 7),
			pale("disc", 41, -22, 7),
			{ "disc", 0, 14, 7, c = 2, flat = true },
		},
	},
	home = {
		"red",
		{
			pale("box", 0, 16, 60, 52, 5),
			{ "poly", { 0, -40, 44, -2, -44, -2 }, 6 },
			{ "box", 0, 27, 18, 30, 5 },
		},
	},
	sound = {
		"sky",
		{
			{ "poly", { -38, -13, -20, -13, 2, -32, 2, 32, -20, 13, -38, 13 }, 6 },
			{ "arc", 4, 0, 19, -45, 45, 5, c = 2 },
			{ "arc", 4, 0, 37, -45, 45, 5, c = 2 },
		},
	},
	mute = {
		"steel",
		{
			{ "poly", { -38, -13, -20, -13, 2, -32, 2, 32, -20, 13, -38, 13 }, 6 },
			{ "union", { { "cap", 20, -12, 40, 12, 6 }, { "cap", 40, -12, 20, 12, 6 } }, c = 2 },
		},
	},
	hand = {
		"cream",
		{
			{
				"union",
				{
					{ "cap", -6, -36, -6, 8, 9 },
					{ "cap", 11, -4, 11, 12, 9 },
					{ "cap", 26, 2, 26, 16, 8 },
					{ "cap", -30, 6, -16, 24, 8 },
					{ "box", 7, 24, 48, 36, 14 },
				},
			},
			ink("cap", 3, -2, 3, 8, 2.5),
			ink("cap", 19, 2, 19, 11, 2.5),
		},
	},
	question = {
		"gold",
		{
			{
				"union",
				{
					{ "arc", 0, -18, 19, 180, 405, 10 },
					{ "cap", 11, -4, 0, 10, 10 },
				},
			},
			{ "disc", 0, 35, 11 },
		},
	},
	skip = {
		"leaf",
		{ { "poly", { -36, -28, -4, 0, -36, 28 }, 7 }, { "poly", { 0, -28, 32, 0, 0, 28 }, 7 } },
	},
	list = {
		"sky",
		{
			{ "cap", -14, -28, 36, -28, 8 },
			{ "cap", -14, 0, 36, 0, 8 },
			{ "cap", -14, 28, 36, 28, 8 },
			pale("disc", -37, -28, 8),
			pale("disc", -37, 0, 8),
			pale("disc", -37, 28, 8),
		},
	},
	rainbow = {
		"coral",
		{
			{ "arc", 0, 22, 36, 180, 360, 9 },
			{ "arc", 0, 22, 18, 180, 360, 9, c = 2 },
			pale("union", { { "disc", -36, 24, 11 }, { "disc", -22, 28, 9 } }),
			pale("union", { { "disc", 36, 24, 11 }, { "disc", 22, 28, 9 } }),
		},
	},
	gem = {
		"aqua",
		{
			{ "poly", { -24, -34, 24, -34, 44, -8, 0, 42, -44, -8 }, 4 },
			ink("line", { -42, -8, 42, -8 }, 3),
			ink("line", { -15, -8, 0, -32, 15, -8, 0, 38, -15, -8 }, 3),
			gloss(-28, -16, -21, -26, 4),
		},
	},
	comet = {
		"orange",
		{
			{ "poly", { -46, -30, 6, -14, -10, 14, -34, -44 }, 4 },
			{ "poly", { -46, 14, -4, 0, 12, 26 }, 4 },
			pale("poly", Shapes.star(5, 32, 16, 14, 12), 4),
		},
	},
	aurora = {
		"aqua",
		{
			{
				"blob",
				{ -42, -30, -20, -42, 4, -26, 26, -40, 44, -28, 44, 0, 24, -8, 4, 8, -20, -10, -42, 2 },
			},
			pale("blob", { -36, 16, -16, 4, 6, 20, 26, 8, 40, 18, 40, 38, 24, 30, 6, 42, -16, 26, -36, 36 }),
		},
	},
	candy = {
		"coral",
		{
			{ "cap", 0, 0, 24, 42, 5, c = 2 },
			{ "disc", -6, -12, 32 },
			{ "arc", -6, -12, 19, 0, 250, 5, c = 2, line = false },
			{ "disc", -6, -12, 6, c = 2, line = false },
		},
	},
}
