--# selene: allow(mixed_table)
-- The icons of the studio, in the language of core/client/UI/Pictures. client/init puts them beside those of the kit.
local function ink(kind: string, ...: any)
	local part: any = { kind, ... }
	part.c, part.line = 3, false
	return part
end
local function pale(kind: string, ...: any)
	local part: any = { kind, ... }
	part.c = 2
	return part
end
local function gloss(x: number, y: number, x2: number, y2: number, r: number)
	return { "cap", x, y, x2, y2, r, c = 2, line = false, flat = true }
end

-- A star of four long points.
local function spark(r: number, x: number, y: number): { number }
	local out = {}
	for i = 0, 7 do
		local far, way = if i % 2 == 0 then r else r * 0.34, math.rad(i * 45 - 90)
		table.insert(out, x + far * math.cos(way))
		table.insert(out, y + far * math.sin(way))
	end
	return out
end

return {
	-- something new
	sparkle = { "gold", { { "poly", spark(40, -7, 5), 4 }, { "poly", spark(18, 28, -26), 3, c = 2 } } },
	-- a head with a lot of hair round a small face: the hair is the big coloured thing
	hair = {
		"orange",
		{
			{
				"blob",
				{
					-40,
					40,
					-45,
					2,
					-34,
					-30,
					-10,
					-44,
					18,
					-42,
					38,
					-24,
					45,
					4,
					40,
					40,
					26,
					42,
					21,
					20,
					0,
					36,
					-21,
					20,
					-26,
					42,
				},
			},
			pale("disc", 0, 8, 23),
			{ "blob", { -27, 6, -24, -18, -4, -28, 20, -22, 27, 6, 14, -4, 4, -12, -8, -2 } },
			gloss(-33, 8, -30, -12, 4),
			ink("disc", -9, 12, 4),
			ink("disc", 9, 12, 4),
		},
	},
	face = {
		"cream",
		{
			{ "disc", 0, 2, 42 },
			ink("cap", -15, -8, -15, 3, 6),
			ink("cap", 15, -8, 15, 3, 6),
			ink("arc", 0, 8, 17, 25, 155, 3.5),
			{ "disc", -29, 14, 6, c = 1, line = false },
			{ "disc", 29, 14, 6, c = 1, line = false },
		},
	},
	shirt = {
		"sky",
		{
			{
				"poly",
				{ -18, -38, 18, -38, 47, -14, 34, 6, 25, 0, 25, 40, -25, 40, -25, 0, -34, 6, -47, -14 },
				6,
			},
			pale("arc", 0, -40, 14, 0, 180, 5),
			pale("poly", { 0, -12, 5, -1, 16, 0, 8, 8, 10, 20, 0, 14, -10, 20, -8, 8, -16, 0, -5, -1 }, 2),
		},
	},
	-- a cloth, folded once, with stripes
	fabric = {
		"coral",
		{
			{ "poly", { -40, -22, 24, -38, 42, 14, -22, 32 }, 6 },
			pale("poly", { -29, -24, -17, -27, 1, 25, -11, 28 }, 2),
			pale("poly", { 1, -32, 13, -35, 31, 17, 19, 20 }, 2),
			{ "poly", { -40, -22, -22, 32, -30, 44, -46, -8 }, 5 },
			ink("line", { -40, -22, -22, 32 }, 3),
		},
	},
	trousers = {
		"grape",
		{
			{ "poly", { -28, -42, 28, -42, 36, 42, 8, 42, 0, 0, -8, 42, -36, 42 }, 6 },
			pale("box", 0, -34, 58, 13, 5),
		},
	},
	shoe = {
		"coral",
		{
			{ "blob", { -36, -34, -8, -36, 0, -10, 24, -2, 44, 10, 42, 26, -38, 26 } },
			pale("box", 2, 30, 86, 14, 7),
			ink("line", { 0, -12, 12, -20 }, 3),
			ink("line", { 11, -5, 22, -14 }, 3),
		},
	},
	scarf = {
		"red",
		{
			{ "poly", { 6, 0, 28, 0, 40, 42, 14, 44 }, 5 },
			{ "poly", { -14, 0, 8, 0, 6, 40, -18, 36 }, 5 },
			{ "box", 0, -12, 78, 26, 13 },
			pale("box", 14, -12, 10, 24, 3),
		},
	},
	hat = {
		"grape",
		{
			{ "blob", { -18, 18, -14, -20, 4, -46, 34, -36, 20, -22, 24, 18 } },
			{ "box", 0, 24, 92, 20, 10 },
			pale("box", 2, 10, 44, 10, 3),
		},
	},
	ears = {
		"clay",
		{
			{ "poly", { -40, 34, -38, -40, -4, 6, -4, 34 }, 7 },
			{ "poly", { 40, 34, 38, -40, 4, 6, 4, 34 }, 7 },
			pale("poly", { -30, 22, -29, -16, -13, 8, -13, 22 }, 4),
			pale("poly", { 30, 22, 29, -16, 13, 8, 13, 22 }, 4),
		},
	},
	horns = {
		"cream",
		{
			{ "blob", { -8, 36, -36, 30, -46, -4, -34, -42, -28, -8, -10, 8 } },
			{ "blob", { 8, 36, 36, 30, 46, -4, 34, -42, 28, -8, 10, 8 } },
			ink("line", { -38, 6, -28, 4 }, 3),
			ink("line", { 38, 6, 28, 4 }, 3),
		},
	},
	glasses = {
		"steel",
		{
			{ "cap", -12, -4, 12, -4, 5 },
			{ "disc", -23, 2, 22 },
			{ "disc", 23, 2, 22 },
			pale("disc", -23, 2, 12),
			pale("disc", 23, 2, 12),
		},
	},
	mask = {
		"red",
		{
			{
				"blob",
				{ -44, -20, -18, -14, 0, -20, 18, -14, 44, -20, 40, 10, 16, 32, 0, 24, -16, 32, -40, 10 },
			},
			ink("poly", { -32, -4, -10, 2, -14, 12, -28, 8 }, 3),
			ink("poly", { 32, -4, 10, 2, 14, 12, 28, 8 }, 3),
		},
	},
	wings = {
		"white",
		{
			{ "blob", { -4, 26, -4, -8, -24, -38, -46, -30, -44, -6, -34, 14, -18, 28 } },
			{ "blob", { 4, 26, 4, -8, 24, -38, 46, -30, 44, -6, 34, 14, 18, 28 } },
			ink("line", { -14, 14, -34, -12 }, 3),
			ink("line", { 14, 14, 34, -12 }, 3),
		},
	},
	tail = {
		"clay",
		{
			{ "blob", { -34, 40, -40, 20, -10, 14, 6, -6, -2, -34, 22, -46, 42, -20, 34, 16, 8, 38 } },
			pale("blob", { 2, -30, 22, -44, 38, -22, 22, -16 }),
		},
	},
	eye = {
		"white",
		{
			{ "blob", { -46, 4, -20, -26, 20, -26, 46, 4, 20, 28, -20, 28 } },
			{ "disc", 0, 1, 20, c = 3, line = false },
			{ "disc", -7, -7, 7, c = 2, line = false },
		},
	},
	brow = {
		"clay",
		{
			{ "blob", { -46, 4, -20, -26, 24, -24, 46, 2, 20, -4, -14, -4 } },
			ink("cap", 0, 22, 0, 30, 9),
		},
	},
	mouth = {
		"red",
		{
			{ "blob", { -44, -14, 0, -6, 44, -14, 32, 22, 0, 38, -32, 22 } },
			pale("poly", { -26, -8, 26, -8, 22, 4, -22, 4 }, 3),
		},
	},
	hanger = {
		"gold",
		{
			{ "arc", 0, -26, 11, 180, 90, 4 },
			{ "line", { 0, -12, -42, 22, 42, 22, 0, -12 }, 5 },
		},
	},
	friend = {
		"clay",
		{
			{ "disc", 0, 6, 36 },
			{ "poly", { -34, -8, -30, -44, -8, -26 }, 4 },
			{ "poly", { 34, -8, 30, -44, 8, -26 }, 4 },
			ink("disc", -13, 0, 6),
			ink("disc", 13, 0, 6),
			ink("cap", 0, 16, 0, 14, 5),
		},
	},
	dice = {
		"white",
		{
			{ "box", 0, 0, 74, 74, 16, 10 },
			ink("disc", -20, -17, 8),
			ink("disc", 17, 20, 8),
			ink("disc", 0, 0, 8),
			ink("disc", 22, -13, 8),
			ink("disc", -23, 15, 8),
		},
	},
	undo = {
		"sky",
		{
			{ "line", { 6, -20, 24, -16, 34, 2, 28, 22, 8, 32, -14, 30 }, 8 },
			{ "poly", { -40, -20, 2, -46, 2, 6 }, 5 },
		},
	},
	-- somebody who jumps like a star
	pose = {
		"leaf",
		{
			{
				"union",
				{
					{ "cap", 0, -8, -34, -26, 7 },
					{ "cap", 0, -8, 34, -26, 7 },
					{ "cap", 0, 8, -22, 40, 8 },
					{ "cap", 0, 8, 22, 40, 8 },
					{ "box", 0, 2, 26, 32, 10 },
				},
			},
			{ "disc", 0, -30, 14, c = 2 },
		},
	},
	-- a painter's board with its thumb hole: colour (a pot read as a bag)
	paint = {
		"sky",
		{
			{
				"blob",
				{
					-44,
					6,
					-36,
					-27,
					-8,
					-42,
					26,
					-37,
					46,
					-14,
					43,
					11,
					23,
					13,
					14,
					23,
					19,
					37,
					-4,
					44,
					-33,
					31,
				},
			},
			pale("disc", -25, -5, 9),
			ink("disc", -5, -22, 9),
			pale("disc", 20, -18, 9),
			ink("disc", -18, 20, 9),
		},
	},
	unlock = {
		"steel",
		{
			{ "arc", 12, -14, 18, 180, 340, 6 },
			{ "box", 0, 16, 62, 46, 9 },
			ink("disc", 0, 14, 7),
		},
	},
}
