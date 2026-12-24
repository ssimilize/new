--[[
	Who lives in Pixel Land besides the boss.
		snake_head, snake_ouch    the snake of an old telephone, 11 cubes wide, front +z towards its next step; ouch = it has met its own tail
		snake_link, snake_tail    a link, 10 long along z
		slime                     a blob of dots with nothing to do; the two frames of its hop are slime and slime_flat
		bat                       two frames as well: bat, bat_down
		thumb                     not from here: a real thumb, soft and round, 60 long, its pad to -y, its nail up, the hand at +z
		button                    what it presses: red, 34 across, on y = 0
		pad                       what the button sits in: a piece of the grey case of the game itself, 70 wide
]]
local Dot = require(script.Parent.Parent.Dot)

local HEAD = {
	".lllllllll.",
	"lllllllllll",
	"lwwwlllwwwl",
	"lwkkgggwkkl",
	"gwkkgggwkkg",
	"ggggggggggg",
	"gpgggggggpg",
	"ggkkkkkkkgg",
	"gggkrrrkggg",
	".gggpppggg.",
}
local OUCH = {
	".lllllllll.",
	"lllllllllll",
	"lklklllklkl",
	"llklgggkkll",
	"gklkgggklkg",
	"gggggggggcc",
	"gkkkkkkkgcw",
	"gkwRRRwkgcc",
	"gkRRRRRkgg.",
	".kkkkkkkgg.",
}

-- A cube with its face in front, a comb of three dots on top and a dark line round its foot.
local function snake(rows: { string }, tongue: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Dot.sprite(Shape, rows, { deep = 10 }):Move(0, -5, 0)
		for i = -1, 1 do
			out:Add(Dot.block(Shape, 2, 2, 2, Dot.PAL.y), 0, 6, i * 3)
		end
		if tongue then
			out:Add(Dot.block(Shape, 1.6, 0.8, 4, Dot.PAL.r), 0, -3, 6.6)
			for side = -1, 1, 2 do
				out:Add(Dot.block(Shape, 0.9, 0.8, 1.6, Dot.PAL.r), side * 0.8, -3, 9)
			end
		end
		return Dot.with(make, Dot.lit(out))
	end
end

local function link(make)
	local Shape = make.Shape
	local side = {
		"llllllllll",
		"lgggllgggl",
		"ggyyggggyg",
		"gyyyyggyyy",
		"ggyyggggyg",
		"gggggggggg",
		"gggggggggg",
		"hhhhhhhhhh",
		"hhhhhhhhhh",
	}
	local out = Dot.sprite(Shape, side, { deep = 9 }):Move(0, -4.5, 0):Turn(0, 90, 0)
	out:Add(Dot.block(Shape, 2, 1.6, 3, Dot.PAL.y), 0, 5.2, 0)
	return Dot.with(make, Dot.lit(out))
end

local function tail(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 3 do
		out:Add(
			Dot.block(Shape, 9 - i * 2, 8 - i * 2, 3, if i % 2 == 0 then Dot.PAL.g else Dot.PAL.l),
			0,
			-0.5 - i * 0.4,
			3.5 - i * 3
		)
	end
	out:Add(Dot.block(Shape, 4, 4, 3, Dot.PAL.y), 0, -1.4, -8.4)
	return Dot.with(make, Dot.lit(out))
end

local SLIME = {
	"...kkkkkkkk...",
	"..kcwwccccck..",
	".kcwwccccccck.",
	".kcwcccccccck.",
	"kccckcccckccck",
	"kccckcccckccCk",
	"kcpccckkcccpCk",
	"kcccccccccccCk",
	"kccccccccccCCk",
	".kCCCCCCCCCCk.",
	"..kkkkkkkkkk..",
}
local FLAT = {
	"....kkkkkkkk....",
	"..kkcwwcccccckk.",
	".kccwcccccccccck",
	"kcccckcccckccCCk",
	"kcpccckkkccpcCCk",
	"kccccccccccccCCk",
	".kCCCCCCCCCCCCk.",
	"..kkkkkkkkkkkk..",
}
local BAT = {
	"kk..........kk",
	"kvkk.k..k.kkvk",
	"kvvvkvkkvkvvvk",
	".kvvvvvvvvvvk.",
	"..kvywvvywvk..",
	"..kvykvvykvk..",
	"...kvvvvvvk...",
	"....kvwwvk....",
	".....kkkk.....",
}
local BATDOWN = {
	".....k..k.....",
	"....kvkkvk....",
	"..kkvvvvvvkk..",
	".kvvywvvywvvk.",
	"kvvvykvvykvvvk",
	"kvvkvvvvvvkvvk",
	"kvk.kvwwvk.kvk",
	"kk...kkkk...kk",
}

local function plain(rows: { string }, deep: number, size: number)
	return function(make)
		return Dot.with(make, Dot.lit(Dot.sprite(make.Shape, rows, { deep = deep, size = size })))
	end
end

-- The only round thing far and wide.
local function thumb(make)
	local Shape = make.Shape
	local SKIN, WARM, DEEP = 0xF6B58E, 0xF08C74, 0xC9664E
	-- From the tip (z = -30) back to the ball of the hand.
	local out = Shape.lathe({
		{ 0, 30 },
		{ 5.4, 29 },
		{ 10.2, 25.4 },
		{ 12.4, 19 },
		{ 12.7, 12 },
		{ 11.4, 4 },
		{ 10.9, -2 },
		{ 12.2, -9 },
		{ 13, -16 },
		{ 14.6, -26 },
		{ 18.5, -38 },
		{ 21, -50 },
		{ 0, -52, true },
	}, { sides = 30, smooth = 3, colour = SKIN })
	out:Turn(-90, 0, 0)
	out:Warp(function(x, y, z)
		-- The pad swells below, the back is flatter; the first joint bends back a little.
		local pad = math.exp(-(((z + 17) / 11) ^ 2))
		y = if y < 0 then y * (1 + 0.16 * pad) else y * (0.88 - 0.1 * pad)
		local bend = math.max(0, -z - 2) / 28
		return x, y + 5 * bend * bend, z
	end)
	out:Paint(function(x, y, z, _, ny, _)
		local tip = math.clamp((-z - 8) / 22, 0, 1)
		local colour = Shape.Colour.mix(SKIN, WARM, tip * 0.6 * math.clamp(0.6 - ny, 0, 1))
		-- The folds over the joint.
		for i = -1, 1 do
			if y > 6 and math.abs(z - 1 - i * 2.6 + x * x * 0.012) < 0.55 then
				colour = DEEP
			end
		end
		return Shape.Colour.mix(colour, DEEP, math.clamp(-ny - 0.35, 0, 1) * 0.35)
	end):Calm(0.9)
	-- The nail, with its moon and a plaster further back.
	local nail =
		Shape.slab(Shape.Outline.rect(13, 15, 5.4), 1.2, { puff = 0.8, rings = 2, colour = 0xFFD9CC })
	nail:Paint(function(_, y)
		return if y < -4.6 then 0xFFF1EA elseif y > 5.8 then 0xFFF7F0 else 0xFFC9BA
	end)
	out:Add(nail:Turn(-90, 0, 0):Turn(-13, 0, 0), 0, 11.4, -19)
	local band = Shape.lathe({ { 11.9, -4 }, { 12.6, -3.6 }, { 13, 0 }, { 12.9, 4 }, { 12.2, 4.4 } }, {
		sides = 30,
		colour = 0x5BB8F0,
		open = true,
	})
	band:Paint(function(x, y, z)
		-- Small white stars on it.
		local a = math.atan2(z, x) * 5 / math.pi
		local dx, dy = (a % 1 - 0.5) * 7, y
		return if dx * dx + dy * dy < 2.4 then 0xFFFFFF else 0x5BB8F0
	end)
	out:Add(band:Turn(-90, 0, 0), 0, 0, 13)
	-- The cuff of a jumper.
	local cuff = Shape.lathe({ { 0, 40 }, { 21, 40 }, { 24, 42 }, { 24.6, 50 }, { 24, 60 }, { 0, 62 } }, {
		sides = 32,
		colour = 0xF25C6A,
		wave = function(angle: number)
			return 1 + 0.03 * math.cos(angle * 16)
		end,
	})
	cuff:Paint(function(_, y)
		return if y > 46 and y < 51 then 0xFFF3E0 else 0xF25C6A
	end)
	out:Add(cuff:Turn(90, 0, 0), 0, 0, 0)
	return { make.Craft.piece(out, "Plaster", { tile = false }) }
end

local LETTER = { ".www.", "ww.ww", "ww.ww", "wwwww", "ww.ww", "ww.ww" }

local function button(make)
	local Shape = make.Shape
	local out = Dot.ring(Shape, 17, 9, 2, 5, function(_, far, _, y)
		return if far < 1 then "k" elseif far < 2 then "R" elseif y < 6 then "p" else "r"
	end)
	out:Turn(-90, 0, 0):Move(0, 5, 0)
	out:Add(
		Dot.sprite(Shape, LETTER, { deep = 0.8, size = 2.4, back = false }):Move(0, -7.2, 0):Turn(-90, 0, 0),
		0,
		11,
		0
	)
	return Dot.with(make, Dot.lit(out))
end

-- Rounded steps at the corners, a dark well for the button, four holes of the loudspeaker.
local function pad(make)
	local Shape = make.Shape
	local c = Dot.canvas(35, 26)
	c:Rect(1, 1, 35, 26, "n")
	c:Fill(function(x, y)
		local dx, dy = math.min(x - 1, 35 - x), math.min(y - 1, 26 - y)
		return dx + dy < 3
	end, ".")
	c:Rect(1, 24, 35, 26, "m", "n")
	c:Oval(18, 13, 10.6, 10.6, "k", "n")
	c:Oval(18, 13, 9.6, 9.6, "M", "k")
	for i = 0, 2 do
		c:Rect(31, 6 + i * 5, 32, 8 + i * 5, "k", "n")
		c:Rect(4, 6 + i * 5, 5, 8 + i * 5, "k", "n")
	end
	local out =
		Dot.sprite(Shape, c:Rows(), { deep = 4, size = 2 }):Move(0, -26, 0):Turn(-90, 0, 0):Move(0, -4, 0)
	return Dot.with(make, Dot.lit(out))
end

return {
	["pixel/snake_head"] = snake(HEAD, true),
	["pixel/snake_ouch"] = snake(OUCH, false),
	["pixel/snake_link"] = link,
	["pixel/snake_tail"] = tail,
	["pixel/slime"] = plain(SLIME, 7, 1),
	["pixel/slime_flat"] = plain(FLAT, 7, 1),
	["pixel/bat"] = plain(BAT, 3, 1),
	["pixel/bat_down"] = plain(BATDOWN, 3, 1),
	["pixel/thumb"] = { landmark = true, make = thumb },
	["pixel/button"] = button,
	["pixel/pad"] = pad,
	["pixel/heart"] = plain({
		".kk...kk.",
		"krrk.krrk",
		"krwrkrrrk",
		"krwrrrrrk",
		"krrrrrrrk",
		".krrrrrk.",
		"..krrrk..",
		"...krk...",
		"....k....",
	}, 3, 1),
}
