--[[
	Who lives in Pixel Land besides the boss.
		snake_head, snake_ouch    the snake of an old telephone, 11 cubes wide, front +z towards its next step; ouch = it has met its own tail
		snake_link, snake_tail    a link, 10 long along z
		slime                     a blob of dots with nothing to do; the two frames of its hop are slime and slime_flat
		bat                       two frames as well: bat, bat_down
		pad, pad_two              what one plays with, 23 wide: his own, and the one for a friend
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

-- What one plays with: a cross at the left, a heart at the right. His own is violet, the one for a friend has never been touched.
local PAD = {
	"....kkkk.......kkkk....",
	"..kkwwnnkkkkkkknnnnkk..",
	".kwwnnnnnnnnnnnnnnnnmk.",
	".kwnnnkknnnnnnnnnnnnmk.",
	"kwnnnnkknnnnnnnrrnrrnmk",
	"knnnkkkkkknmnmnrrrrrnmk",
	"knnnkkkkkknnnnnnrrrnnmk",
	"knnnnnkknnnnnnnnnrnnnmk",
	"knnnnnkknnnnnnnnnnnnmmk",
	"kmnnnnnnnkkkkkknnnnnmmk",
	"kmnnnnmkk......kkmnnmmk",
	".kmmmmk.........kmmmmk.",
	"..kkkk...........kkkk..",
}
local function pad(light: number, body: number, shade: number)
	return function(make)
		local colours = { w = light, n = body, m = shade }
		return Dot.with(make, Dot.lit(Dot.sprite(make.Shape, PAD, { deep = 4, pal = colours })))
	end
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
	["pixel/pad"] = pad(0xE2C8FF, 0x9A5CEB, 0x5E2CA8),
	["pixel/pad_two"] = pad(0xFFFFFF, 0xFFD23C, 0xE08A0C),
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
