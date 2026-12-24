--[[
	The land of the game: a castle for the boss, platforms with grass, trees, clouds, hills, a flag nobody reached; the blocks of the
	floor, that burst when somebody knocks from below. Ground on y = 0, front +z.
]]
local Dot = require(script.Parent.Parent.Dot)

-- A wall of bricks as a picture: `wide` x `high` dots, its joints dark.
local function bricks(wide: number, high: number, one: string, joint: string): any
	local c = Dot.canvas(wide, high)
	c:Rect(1, 1, wide, high, one)
	c:Fill(function(x, y)
		local row = y // 4
		return y % 4 == 0 or (x + row % 2 * 4) % 8 == 0
	end, joint)
	return c
end

-- Four walls around y, 44 wide, 62 high; on top battlements, in front the gate. The boss stands on it.
local function castle(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = 0, 3 do
		local c = bricks(44, 60, "m", "M")
		c:Fill(function(x, y)
			return (x * 7 + y * 3) % 61 < 5
		end, "n", "m")
		if side % 2 == 0 then
			-- The gate, open, with a carpet that comes out of it.
			c:Fill(function(x, y)
				return y > 40
					and math.abs(x - 22.5) <= 9
					and ((x - 22.5) / 10) ^ 2 + ((math.min(y, 50) - 50) / 10) ^ 2 <= 1
			end, "k")
			c:Rect(17, 56, 28, 60, "r", "k")
			for x = 15, 30, 4 do
				c:Rect(x, 42, x, 46, "n", "k")
			end
		end
		for x = 9, 32, 23 do
			c:Rect(x, 18, x + 4, 28, "k")
			c:Rect(x + 1, 19, x + 3, 27, "y")
			c:Rect(x + 1, 23, x + 3, 23, "Y")
			c:Rect(x + 2, 19, x + 2, 27, "Y")
		end
		out:Add(Dot.sprite(Shape, c:Rows(), { deep = 2, back = false }):Move(0, 0, 21):Turn(0, side * 90, 0))
		local top = Dot.canvas(52, 11)
		top:Rect(1, 5, 52, 11, "n")
		top:Fill(function(x)
			return (x + 1) // 6 % 2 == 0
		end, "n")
		top:Rect(1, 10, 52, 11, "M")
		out:Add(Dot.sprite(Shape, top:Rows(), { deep = 4 }):Move(0, 58, 24):Turn(0, side * 90, 0))
	end
	out:Add(Dot.block(Shape, 48, 3, 48, Dot.PAL.R), 0, 62, 0)
	-- What it stands on: earth, with grass.
	out:Add(Dot.block(Shape, 76, 5, 76, Dot.PAL.g), 0, -2.5, 0)
	out:Add(Dot.block(Shape, 72, 9, 72, Dot.PAL.b), 0, -9, 0)
	out:Add(Dot.block(Shape, 56, 9, 56, Dot.PAL.B), 0, -18, 0)
	out:Add(Dot.block(Shape, 34, 10, 34, Dot.PAL.b), 0, -27, 0)
	Dot.lit(out)
	for i = 0, 3 do
		local x, z = (i % 2 * 2 - 1) * 24, (i // 2 * 2 - 1) * 24
		local flag = Dot.sprite(Shape, {
			"MM.........",
			"MMrrrrr....",
			"MMrrwrrrrr.",
			"MMrwwwrrrrr",
			"MMrrwrrrrr.",
			"MMrrrrr....",
			"MM.........",
			"MM.........",
			"MM.........",
			"MM.........",
			"MM.........",
			"MM.........",
		}, { deep = 2 })
		out:Add(Dot.lit(flag), x + 3, 68, z)
	end
	return Dot.with(make, out)
end

-- Grass on earth, 48 wide; its underside is a staircase.
local function ground(wide: number, high: number): any
	local c = Dot.canvas(wide, high)
	c:Fill(function(x, y)
		local left = math.floor(math.max(0, y - 9) / 4) * 4
		return x > left and x <= wide - left
	end, "b")
	c:Fill(function(x, y)
		return (x * 5 + y * 11) % 37 < 4
	end, "B", "b")
	c:Fill(function(x, y)
		return y <= 3 + (if x % 6 < 3 then 1 else 0)
	end, "g", "bB")
	c:Rect(1, 1, wide, 1, "l")
	c:Fill(function(x, y)
		return y == 4 + (if x % 6 < 3 then 1 else 0)
	end, "G", "bB")
	return c
end

local TREE = {
	".....gggggg.....",
	"...gglllgggggg..",
	"..gllllggggggGg.",
	".gglllggggrgggGg",
	".gllggggggrggGGg",
	"ggggggrggggggGGg",
	"gggggrgggggGGGGg",
	"gggggggggggGGGg.",
	".ggGGggGGGGGGG..",
	"..GGGGGGGGGG....",
	"......bbB.......",
	"......bbB.......",
	"......bbB.......",
	"......bbB.......",
	".....bbbBB......",
}

local GIFT = {
	"yyyyyyyyyyyy",
	"yhhhhhhhhhhY",
	"yhyyyyyyyyyY",
	"yyyrryyrryyY",
	"yyrrrrrrrryY",
	"yyrwrrrrrryY",
	"yyrrrrrrrryY",
	"yyyrrrrrryyY",
	"yyyyrrrryyyY",
	"yyyyyrryyyyY",
	"yyyyyyyyyyyY",
	"YYYYYYYYYYYY",
}

local function platform(make)
	local Shape = make.Shape
	local out = Shape.new()
	out:Add(Dot.sprite(Shape, ground(48, 22):Rows(), { deep = 20 }), 0, -22, 0)
	out:Add(Dot.sprite(Shape, TREE, { deep = 6, size = 1.4 }), -12, 0, -2)
	out:Add(Dot.sprite(Shape, GIFT, { deep = 12 }), 12, 22, 0)
	-- A flower, a fence, a small stone.
	out:Add(
		Dot.sprite(Shape, { ".w.w.", "wwyww", ".wyw.", "..g..", "g.g..", ".gg.." }, { deep = 2 }),
		3,
		0,
		5
	)
	out:Add(
		Dot.sprite(Shape, { "h.h.h.h", "hhhhhhh", "h.h.h.h", "hhhhhhh", "h.h.h.h" }, { deep = 1, size = 1.4 }),
		17,
		0,
		7
	)
	return Dot.with(make, Dot.lit(out))
end

-- The flag at the end of the level, on a pole 60 high; a paw is on it.
local function goal(make)
	local Shape = make.Shape
	local c = Dot.canvas(30, 62)
	c:Rect(14, 5, 16, 62, "n")
	c:Rect(16, 5, 16, 62, "m")
	c:Oval(15, 3.4, 3, 2.8, "y")
	c:Fill(function(x, y)
		return y >= 9 and y <= 27 and x > 16 and x <= 30 - math.abs(y - 18) * 0.2
	end, "r")
	c:Put({ ".ww.ww.", ".ww.ww.", "w.....w", "w.www.w", ".wwwww.", ".wwwww.", "..w.w.." }, 19, 15)
	local out = Dot.sprite(Shape, c:Rows(), { deep = 3 })
	out:Add(Dot.sprite(Shape, ground(22, 16):Rows(), { deep = 14 }), 0, -16, 0)
	return Dot.with(make, Dot.lit(out))
end

local function cloud(make)
	local Shape = make.Shape
	local c = Dot.canvas(40, 19)
	c:Oval(12, 12, 9, 6.6, "w")
	c:Oval(21, 9, 10, 8.4, "w")
	c:Oval(30, 12.4, 8.4, 6, "w")
	c:Rect(5, 13, 37, 18, "w")
	c:Fill(function(x, y)
		return y > 15 + 1.4 * math.sin(x * 0.7)
	end, "W", "w")
	-- It sleeps.
	c:Put({ "k..k....k..k", ".kk......kk." }, 15, 10)
	c:Put({ "p", "p" }, 14, 12)
	c:Put({ "p", "p" }, 28, 12)
	c:Put({ "kk" }, 20, 13)
	return Dot.with(make, Dot.lit(Dot.sprite(Shape, c:Rows(), { deep = 9 })))
end

-- Hills for the horizon, 96 wide, three greens and a road that leads to the top.
local function hill(make)
	local Shape = make.Shape
	local c = Dot.canvas(48, 40)
	c:Fill(function(x, y)
		return y > 40 - 38 * math.exp(-(((x - 20) / 13) ^ 2)) or y > 40 - 24 * math.exp(-(((x - 38) / 9) ^ 2))
	end, "g")
	c:Fill(function(x, y)
		return (x + y * 2) % 11 < 2 and x > 18
	end, "G", "g")
	c:Fill(function(x, y)
		return math.abs(x - 20 - 5 * math.sin(y * 0.34)) < 0.6 + y * 0.05 and y > 8
	end, "h", "gG")
	c:Rim("G")
	local out = Dot.sprite(Shape, c:Rows(), { deep = 7, size = 2 })
	out:Add(Dot.sprite(Shape, TREE, { deep = 4, size = 1.4 }), 30, 34, 0)
	out:Add(Dot.block(Shape, 78, 8, 14, Dot.PAL.b), 0, -4, 0)
	out:Add(Dot.block(Shape, 52, 8, 14, Dot.PAL.B), 0, -12, 0)
	return Dot.with(make, Dot.lit(out))
end

-- ─── The floor ──────────────────────────────────────────────────────────────────────

-- A block 40 wide that knows what is coming: it looks down, a little worried. Lies flat, its face to -y.
local function face(open: boolean): any
	local c = Dot.canvas(20, 20)
	c:Rect(1, 1, 20, 20, "y")
	c:Rect(1, 1, 20, 1, "h")
	c:Rect(1, 1, 1, 20, "h")
	c:Rect(20, 1, 20, 20, "Y")
	c:Rect(1, 20, 20, 20, "Y")
	for _, p in { { 3, 3 }, { 18, 3 }, { 3, 18 }, { 18, 18 } } do
		c:Rect(p[1], p[2], p[1], p[2], "Y")
	end
	if open then
		c:Fill(function(x, y)
			return math.max(math.abs(x - 10.5), math.abs(y - 10.5)) < 6.9 - ((x * 7 + y * 13) % 3) * 0.8
		end, ".")
	else
		c:Put({
			"kkk......kkk",
			"kwk......kwk",
			"kkk......kkk",
			"kkk......kkk",
			"............",
			"pp..kkkk..pp",
			"pp..kRRk..pp",
			"....kkkk....",
		}, 5, 7)
	end
	return c
end

local function lying(open: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Dot.sprite(Shape, face(open):Rows(), { deep = 4, size = 2 }):Move(0, -20, 0)
		-- Its face down, the head up for whoever flies here.
		return Dot.with(make, Dot.lit(out:Turn(90, 0, 0)))
	end
end

-- A row of bricks, 40 wide, for the gaps of the floor.
local function wall(make)
	local Shape = make.Shape
	local c = bricks(20, 12, "b", "B")
	return Dot.with(
		make,
		Dot.lit(Dot.sprite(Shape, c:Rows(), { deep = 4, size = 2 }):Move(0, -12, 0):Turn(90, 0, 0))
	)
end

return {
	["pixel/castle"] = { landmark = true, make = castle },
	["pixel/platform"] = { landmark = true, make = platform },
	["pixel/goal"] = goal,
	["pixel/cloud"] = cloud,
	["pixel/hill"] = { landmark = true, make = hill },
	["pixel/block"] = { landmark = true, make = lying(false) },
	["pixel/block_open"] = { landmark = true, make = lying(true) },
	["pixel/wall"] = { landmark = true, make = wall },
}
