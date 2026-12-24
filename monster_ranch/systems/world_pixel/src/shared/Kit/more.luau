--[[
	What else there is in an old game, ground on y = 0, front +z:
		shop         a cat behind her counter, under stripes of red and white. She has one sword and has never sold it
		camp         where one saves: a fire, a log, a small knight who has been asleep there since he last pressed "pause"
		ship         a galley under a balloon, two propellers, three slimes for a crew; 74 long, its middle at 0, flying to +x
		village      four houses and a mill on an island with a waterfall, 96 wide, for the horizon
		coins        five coins in a bow, 40 across: whoever knows the way has put them there
]]
local Dot = require(script.Parent.Parent.Dot)

-- Grass on earth like that of a platform, for things that bring their own ground.
local function ground(wide: number, high: number): any
	local c = Dot.canvas(wide, high)
	c:Fill(function(x, y)
		local left = math.floor(math.max(0, y - 7) / 3) * 4
		return x > left and x <= wide - left
	end, "b")
	c:Fill(function(x, y)
		return (x * 5 + y * 11) % 37 < 4
	end, "B", "b")
	c:Fill(function(x, y)
		return y <= 3 + (if x % 6 < 3 then 1 else 0)
	end, "g", "bB")
	c:Rect(1, 1, wide, 1, "l", "g")
	return c
end

local CAT = {
	"..kk..........kk..",
	".kook........kook.",
	".kopok......kopok.",
	".kooookkkkkkooook.",
	"kooooYooYYooYooook",
	"kooooooooooooooook",
	"kookkoooooooookkok",
	"kokwkkooooookwkkok",
	"kokkkkooooookkkkok",
	"kookkoookkoookkook",
	"kppooowwkkwwoooppk",
	".kooowwkwwkwwoook.",
	"..koowwwkkwwwook..",
	"...kkkwwwwwwkkk...",
	"..kookttttttkook..",
	".koooktttttt.kook.",
	".kooktttttttt.kok.",
}

local SWORD = {
	"......kk......",
	".....kwnk.....",
	".....kwnk.....",
	".....kwnk.....",
	".....kwnk.....",
	".....kwnk.....",
	".....kwnk.....",
	"..kkkkwnkkkk..",
	"..kyyyyyyyYk..",
	"..kkkkbBkkkk..",
	".....kbBk.....",
	".....kyYk.....",
	"......kk......",
}

local function shop(make)
	local Shape = make.Shape
	local out = Shape.new()
	-- The wall behind, with a shelf: two bottles, a shield, a gap.
	local wall = Dot.canvas(46, 34)
	wall:Rect(2, 1, 45, 34, "B")
	wall:Fill(function(_, y)
		return y % 6 == 0
	end, "b", "B")
	wall:Rect(4, 15, 14, 16, "y")
	wall:Rect(33, 15, 43, 16, "y")
	wall:Put({ ".kk.", ".nn.", "rrrr", "rprr", "rrrr" }, 5, 10)
	wall:Put({ ".kk.", ".nn.", "cccc", "cwcc", "cccc" }, 10, 10)
	wall:Put({ "uuuuuu", "uvwwvu", "uvwwvu", "uvvvvu", ".uvvu.", "..uu.." }, 36, 9)
	out:Add(Dot.sprite(Shape, wall:Rows(), { deep = 2 }), 0, 0, -8)
	out:Add(Dot.sprite(Shape, CAT, { deep = 6, size = 1.2 }), 0, 9, -2)
	-- The counter, and on it, on a red cushion, the sword.
	local desk = Dot.canvas(46, 13)
	desk:Rect(1, 1, 46, 13, "b")
	desk:Rect(1, 1, 46, 2, "h")
	desk:Fill(function(x)
		return x % 9 == 0
	end, "B", "b")
	desk:Put({ ".yyyy.", "yhhhhy", "yhyyhY", "yhyyhY", "yhyyhY", "yhhhhY", ".YYYY." }, 20, 5)
	out:Add(Dot.sprite(Shape, desk:Rows(), { deep = 6 }), 0, 0, 6)
	out:Add(Dot.block(Shape, 12, 2.4, 5, Dot.PAL.r), 15, 14.2, 6)
	out:Add(Dot.sprite(Shape, SWORD, { deep = 2 }), 15, 15, 6)
	-- Posts and an awning in stripes, its lower edge in steps.
	for side = -1, 1, 2 do
		out:Add(Dot.block(Shape, 2.4, 36, 2.4, Dot.PAL.b), side * 22, 18, 8)
	end
	local roof = Dot.canvas(54, 12)
	roof:Fill(function(x, y)
		return y <= 9 + (if (x - 1) % 9 > 1 and (x - 1) % 9 < 7 then 2 else 0)
	end, "w")
	roof:Fill(function(x)
		return (x - 1) // 9 % 2 == 0
	end, "r", "w")
	roof:Fill(function(_, y)
		return y == 1
	end, "h", "wr")
	out:Add(Dot.sprite(Shape, roof:Rows(), { deep = 4 }), 0, 30, 11)
	out:Add(Dot.sprite(Shape, roof:Rows(), { deep = 14 }):Scale(0.94, 0.7, 1), 0, 36, 2)
	-- On top a coin as large as a wheel: this is a shop.
	out:Add(
		Dot.ring(Shape, 13, 13, 1.1, 3, function(_, far)
			return if far > 11.6 then "Y" elseif far > 9.8 then "h" else "y"
		end),
		0,
		52,
		4
	)
	out:Add(Dot.block(Shape, 2.6, 7, 4.6, Dot.PAL.Y), 0, 52, 4)
	out:Add(Dot.sprite(Shape, ground(60, 18):Rows(), { deep = 30 }), 0, -18, 0)
	return Dot.with(make, Dot.lit(out))
end

local KNIGHT = {
	"......rrr...........",
	".....rrrrr..........",
	"....rrkkkkkk........",
	"....rknnnnnmk.......",
	"....knwnnnnnmk......",
	"....knwnnnnnmk......",
	"....knkkkkkkkk......",
	"....kksskkskkk......",
	"....knssssssmk......",
	".....knmmmmmk.......",
	"....kkkkkkkkkkk.....",
	"...kcckmnnnmkcck....",
	"...kcckmnnnmkcckkkk.",
	"...kCckmmmmmkcCkbbbk",
	"....kkkCCCCCkkkkBBBk",
	"......kkkkkkk..kkkkk",
}

local function camp(make)
	local Shape = make.Shape
	local out = Dot.sprite(Shape, ground(52, 18):Rows(), { deep = 26 }):Move(0, -18, 0)
	-- A log, and against it the knight. His shield lies beside him, a heart on it.
	out:Add(Dot.block(Shape, 24, 6, 6, Dot.PAL.B), -12, 3, -4)
	out:Add(Dot.block(Shape, 1.4, 4.4, 4.4, Dot.PAL.h), 0.4, 3, -4)
	out:Add(Dot.sprite(Shape, KNIGHT, { deep = 6, size = 1.1 }), -12, 0, 2)
	out:Add(
		Dot.sprite(Shape, {
			".kkkkkkk.",
			"kCCCCCCCk",
			"kCrrCrrCk",
			"kCrrrrrCk",
			"kCCrrrCCk",
			".kCCrCCk.",
			"..kCCCk..",
			"...kkk...",
		}, { deep = 2, size = 1.1 }):Turn(-16, 0, 0),
		1,
		0,
		8
	)
	-- Three letters rise from him; everybody knows what they mean.
	for i, size in { 0.6, 0.8, 1.1 } do
		out:Add(
			Dot.sprite(Shape, { "wwwww", "...ww", "..ww.", ".ww..", "wwwww" }, { deep = 1.6, size = size }),
			-14 - i * 3.4 + i * i * 0.3,
			17 + i * 4.6,
			2
		)
	end
	-- The fire: stones, two logs, flames in three colours, drawn crosswise so that it burns from every side.
	local flame = Dot.canvas(13, 19)
	flame:Poly({
		{ 0.5, 19.5 },
		{ 0.5, 12 },
		{ 3.5, 7 },
		{ 4.5, 10 },
		{ 7, 0.5 },
		{ 9.6, 9 },
		{ 11, 6.6 },
		{ 13.5, 13 },
		{ 13.5, 19.5 },
	}, "r")
	flame:Poly(
		{ { 2.5, 19.5 }, { 2.5, 13 }, { 5, 11 }, { 7, 5 }, { 9.4, 12 }, { 11.5, 13 }, { 11.5, 19.5 } },
		"o"
	)
	flame:Poly({ { 4.5, 19.5 }, { 4.5, 15 }, { 7, 10 }, { 9.5, 15 }, { 9.5, 19.5 } }, "h")
	for k = 0, 1 do
		out:Add(Dot.sprite(Shape, flame:Rows(), { deep = 2 }):Turn(0, k * 90 + 30, 0), 15, 2, 2)
	end
	for i = 0, 5 do
		local a = i / 6 * 2 * math.pi
		out:Add(
			Dot.block(Shape, 4, 3, 4, if i % 2 == 0 then Dot.PAL.m else Dot.PAL.n),
			15 + math.cos(a) * 8,
			1.5,
			2 + math.sin(a) * 7
		)
	end
	return Dot.with(make, Dot.lit(out))
end

local CREW = {
	"...kkkkkk...",
	"..kwwrrwwk..",
	".kkkkkkkkkk.",
	".kttttttttk.",
	"ktwkttttwktk",
	"ktkkttttkktk",
	"kttttkkttttk",
	"kTttttttttTk",
	".kkkkkkkkkk.",
}

local function ship(make)
	local Shape = make.Shape
	local out = Shape.new()
	-- The balloon: three slabs, the middle one the largest, so that it is round in steps.
	for i, row in { { 74, 28, 10 }, { 66, 24, 18 }, { 52, 17, 25 } } do
		local wide, high = row[1], row[2]
		local c = Dot.canvas(wide, high)
		local mx, my = wide / 2 + 0.5, high / 2 + 0.5
		c:Oval(mx, my, wide / 2, high / 2, "w")
		c:Fill(function(x)
			return math.floor((x - mx) / 9 + 100.5) % 2 == 0
		end, "o", "w")
		c:Fill(function(x, y)
			return y > my + high * 0.28 and x > 0
		end, "Y", "o")
		c:Fill(function(x, y)
			return y > my + high * 0.28 and x > 0
		end, "W", "w")
		if i == 3 then
			-- It has a face as well: brave, with a plaster.
			c:Put(
				{ "kkk....kkk", "kwk....kwk", "kkk....kkk", "kkk....kkk", "..........", "...kkkk..." },
				34,
				5
			)
			c:Put({ "ss.ss", "sssss", "ss.ss" }, 14, 7)
		end
		out:Add(Dot.sprite(Shape, c:Rows(), { deep = row[3] }), 0, 22 - high / 2, 0)
	end
	-- A fin at the back.
	out:Add(
		Dot.sprite(
			Shape,
			{ "rrrrrr....", "rrrrrrrr..", ".rrrrrrrrr", ".rrrrrrrrr", "rrrrrrrr..", "rrrrrr...." },
			{ deep = 3, size = 2 }
		),
		-38,
		16,
		0
	)
	-- The hull, its bow raised; planks, a row of round windows with light.
	local hull = Dot.canvas(58, 20)
	hull:Poly({
		{ 2, 3 },
		{ 10, 3 },
		{ 10, 7 },
		{ 44, 7 },
		{ 50, 1 },
		{ 58.5, 1 },
		{ 50, 15 },
		{ 44, 20.5 },
		{ 12, 20.5 },
		{ 5, 14 },
	}, "b")
	hull:Fill(function(x, y)
		return y == 11 or y == 16 or (x + y // 5 * 5) % 13 == 0
	end, "B", "b")
	hull:Fill(function(_, y)
		return y == 8 or y == 9
	end, "y", "bB")
	for x = 14, 42, 7 do
		hull:Rect(x, 12, x + 2, 14, "h")
	end
	out:Add(Dot.sprite(Shape, hull:Rows(), { deep = 14 }), 0, -30, 0)
	-- Ropes, the crew, two propellers.
	for _, x in { -20, -4, 14 } do
		for side = -1, 1, 2 do
			out:Add(Dot.block(Shape, 0.9, 16, 0.9, Dot.PAL.B), x, -9, side * 6)
		end
	end
	for i, x in { -13, 3, 20 } do
		out:Add(
			Dot.sprite(Shape, CREW, { deep = 7, size = if i == 3 then 0.95 else 0.8 }),
			x,
			-17.4,
			if i == 2 then -1 else 1
		)
	end
	for side = -1, 1, 2 do
		out:Add(Dot.block(Shape, 6, 2, 2, Dot.PAL.m), -30, -20, side * 5)
		out:Add(Dot.block(Shape, 1.2, 15, 2.6, Dot.PAL.y), -33, -20, side * 5)
		out:Add(Dot.block(Shape, 1.2, 2.6, 15, Dot.PAL.y), -33, -20, side * 5)
	end
	return Dot.with(make, Dot.lit(out))
end

-- A house of dots: `roof` is a letter, its shade the capital one.
local function house(wide: number, high: number, roof: string, shade: string): { string }
	local top = wide // 2 + 1
	local c = Dot.canvas(wide + 4, high + top)
	c:Rect(3, top, wide + 2, high + top, "w")
	c:Fill(function(_, y)
		return y == high + top - 3
	end, "W", "w")
	c:Fill(function(x, y)
		local mx = (wide + 4) / 2 + 0.5
		return y <= top + 1 and math.abs(x - mx) <= y + 0.5
	end, roof)
	c:Fill(function(x, y)
		return (x + y * 2) % 7 < 2 and x > (wide + 4) / 2
	end, shade, roof)
	local mid = (wide + 4) // 2
	c:Rect(mid - 1, high + top - 5, mid + 2, high + top, "B")
	c:Rect(mid - 6, top + 4, mid - 4, top + 6, "y")
	c:Rect(mid + 5, top + 4, mid + 7, top + 6, "y")
	return c:Rows()
end

local function village(make)
	local Shape = make.Shape
	local out = Dot.sprite(Shape, ground(48, 16):Rows(), { deep = 14, size = 2 }):Move(0, -32, 0)
	for _, h in
		{
			{ -32, -4, 14, 10, "r", "R", 1.2 },
			{ -12, 4, 16, 9, "C", "V", 1.1 },
			{ 10, -5, 14, 14, "o", "Y", 1.2 },
			{ 30, 5, 13, 9, "r", "R", 1.05 },
		} :: { any }
	do
		out:Add(Dot.sprite(Shape, house(h[3], h[4], h[5], h[6]), { deep = 9, size = h[7] }), h[1], 0, h[2])
	end
	-- The mill, taller than all of them, its sails a cross of dots.
	out:Add(Dot.sprite(Shape, house(11, 24, "t", "T"), { deep = 9, size = 1.2 }), -52 + 30, 0, -12)
	for k = 0, 3 do
		local sail = Dot.sprite(
			Shape,
			{ "wbw", "wbw", "bbb", "wbw", "wbw", "bbb", "wbw", "wbw", ".b.", ".b." },
			{ deep = 1, size = 1.7 }
		)
		out:Add(sail:Turn(0, 0, k * 90 + 20), -22, 34, -5)
	end
	-- A stream that leaves the island and falls in steps.
	for i = 0, 4 do
		out:Add(
			Dot.block(Shape, 7 - i * 0.8, 10, 4, if i % 2 == 0 then Dot.PAL.c else Dot.PAL.C),
			44,
			-3 - i * 9,
			12 + i * 1.6
		)
	end
	out:Add(Dot.block(Shape, 7, 1, 16, Dot.PAL.c), 44, 0.4, 4)
	return Dot.with(make, Dot.lit(out))
end

local COIN = {
	"..yyyy..",
	".yhhyyY.",
	"yhyyyYYY",
	"yhyYyyYY",
	"yhyYyyYY",
	"yyyYyyYY",
	".yyyyYY.",
	"..YYYY..",
}

local function coins(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = -2, 2 do
		out:Add(Dot.sprite(Shape, COIN, { deep = 1.6, size = 0.9 }), i * 9, 9 - i * i * 2.6, 0)
	end
	return Dot.with(make, Dot.lit(out))
end

return {
	["pixel/shop"] = { landmark = true, make = shop },
	["pixel/camp"] = { landmark = true, make = camp },
	["pixel/ship"] = { landmark = true, make = ship },
	["pixel/village"] = { landmark = true, make = village },
	["pixel/coins"] = coins,
}
