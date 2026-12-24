--[[
	The final boss: a king of demons, violet, horned, in a red cape. He has practised his laugh for years, but nobody ever got this far.
	Pieces for client/Boss.luau, each in dots of 1 stud, front +z:
		boss_body                       cape, shoulders with thorns, a belt with a heart; feet on y = 0. 44 wide, 26 high
		boss_head                       horns, crown and mane; y = 0 is his neck. 50 wide, 36 high
		boss_mean, boss_joy, boss_shut  what he makes of his face, laid on the head
		boss_hand                       a claw; y = 0 is its middle
		hearts                          his bar of life: five hearts in a frame, 40 wide
		umbrella                        for the way down; y = 0 is its handle
]]
local Dot = require(script.Parent.Parent.Dot)

local function body(make)
	local Shape = make.Shape
	-- The cape lies behind him, with a zigzag hem.
	local cape = Dot.canvas(46, 27)
	cape:Poly({ { 10, 1 }, { 37, 1 }, { 46, 26 }, { 1, 26 } }, "r")
	cape:Fill(function(x, y)
		return y > 21 and (x + y) % 6 < y - 20
	end, ".")
	cape:Fill(function(x, y)
		return math.abs(x - 23.5) > 8 + y * 0.24 and (x + y // 5) % 5 == 0
	end, "R", "r")
	cape:Rect(1, 1, 46, 3, "h", "rR"):Rim("k")
	local c = Dot.canvas(42, 26)
	-- Trunk, belt, legs.
	c:Oval(21.5, 11, 10, 9.4, "V")
	c:Rect(13, 10, 30, 20, "V")
	c:Oval(18, 8, 5, 5, "v", "V")
	c:Rect(12, 15, 31, 17, "y")
	c:Rect(12, 17, 31, 17, "Y", "y")
	c:Rect(13, 20, 19, 25, "V")
	c:Rect(12, 23, 19, 25, "k")
	-- Shoulders: stone, with thorns.
	c:Oval(8, 7, 6.4, 5, "m")
	c:Oval(7, 5.4, 4, 2.4, "n", "m")
	c:Oval(8, 10, 6, 2, "M", "m")
	c:Poly({ { 4, 4 }, { 6.6, 4 }, { 4, -1 } }, "h")
	c:Poly({ { 9, 3.4 }, { 12, 3.4 }, { 10, -1 } }, "h")
	c:Mirror():Rim("k")
	local heart = { ".kk.kk.", "krrkrrk", "krwrrrk", "krrrrrk", ".krrrk.", "..krk..", "...k..." }
	return Dot.with(
		make,
		Dot.lit(Dot.layers(Shape, {
			{ cape:Rows(), -4, 1 },
			{ c:Rows(), 0, 6 },
			{ heart, 3.6, 1, false },
		})):Add(Dot.lit(Dot.sprite(Shape, heart, { deep = 1, back = false })), 0, 6, 3.8)
	)
end

local function head(make)
	local Shape = make.Shape
	local back = Dot.canvas(52, 36)
	-- A mane of white flames, behind.
	back:Oval(26.5, 23, 17, 12, "w")
	for i = 0, 8 do
		local x = 8 + i * 4.6
		back:Poly({ { x - 4, 24 }, { x + 4, 24 }, { x + (i - 4) * 1.2, 35 } }, "w")
	end
	back:Fill(function(x, y)
		return (x * 2 + y) % 7 < 2 and y > 14
	end, "W", "w")
	back:Mirror():Rim("k")
	local c = Dot.canvas(52, 36)
	-- Horns: out, up, and in again.
	c:Fill(function(x, y)
		local t = (18 - y) / 17
		if t < 0 or t > 1 then
			return false
		end
		local middle = 11.5 - 9 * math.sin(t * math.pi * 0.62) + 5.6 * t * t
		return math.abs(x - middle) <= 3.6 * (1 - t) ^ 0.7 + 0.35
	end, "h")
	c:Fill(function(_, y)
		return y % 4 == 0
	end, "y", "h")
	-- Ears, face.
	c:Poly({ { 11, 20 }, { 3, 16 }, { 5, 23 }, { 11, 27 } }, "v")
	c:Poly({ { 10, 21 }, { 5, 18.4 }, { 7, 22.4 } }, "p")
	c:Oval(26.5, 22.5, 16, 12.6, "v")
	c:Oval(26.5, 31, 13, 4.6, "V", "v")
	c:Oval(17, 14.6, 5, 2.6, "u", "v")
	-- Cheeks of a man who eats well.
	c:Oval(15, 26, 3, 2, "p", "v")
	c:Mirror()
	-- A small crown, a little to one side.
	c:Put({
		"y...y...y",
		"yy.yyy.yy",
		"yyyyyyyyy",
		"yryycyyry",
		"YYYYYYYYY",
	}, 24, 5)
	c:Rim("k")
	local nose = { ".kk.", "kuvk", "kvvk", ".kk." }
	return Dot.with(
		make,
		Dot.lit(Dot.layers(Shape, { { back:Rows(), -4, 3 }, { c:Rows(), 0, 9 } }))
			:Add(Dot.lit(Dot.sprite(Shape, nose, { deep = 2 })), 0, 10, 5.4)
	)
end

-- What lies on the front of his head, 4.7 in front of its middle.
local function face(rows: { { any } })
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, row in rows do
			local one = Dot.sprite(Shape, row[1], { deep = row[4] or 1, back = false })
			out:Add(one, row[2], row[3], 5)
			if row[5] then
				out:Add(
					Dot.sprite(Shape, row[1], { deep = row[4] or 1, back = false }):Mirror("x"),
					-row[2],
					row[3],
					5
				)
			end
		end
		return Dot.with(make, Dot.lit(out))
	end
end

local MEAN = {
	"kk......",
	"kkkk....",
	"kkkkkk..",
	".whkkkkk",
	".whhrkkk",
	".wwhrrh.",
	"..whhh..",
}
local GRIN = {
	"kkkkkkkkkkkkkkkkkk",
	"kwwkkwwkkwwkkwwkkk",
	"kwwkkwwkkwwkkwwkkk",
	".kRRwRRRRRRRRwRRk.",
	"..kRRRRppppRRRRk..",
	"...kkkkkkkkkkkk...",
}
local HAPPY = {
	"..kkkk..",
	".kkkkkk.",
	"kkk..kkk",
	"kk....kk",
	"cc....cc",
	"cw....wc",
}
local LAUGH = {
	"kkkkkkkkkkkkkkkk",
	"kwwkRRRRRRRRkwwk",
	"kwwkRRRRRRRRkwwk",
	"kRRRRRRRRRRRRRRk",
	"kRRRRppppppRRRRk",
	".kRRppppppppRRk.",
	"..kkppppppppkk..",
	"....kkkkkkkk....",
}
local TEARS = { "cw", "cc", "cw", "cc", "cc", "wc", "cc", "cC" }
local SHUT = { "kk....kk", ".kk..kk.", "..kkkk.." }
local SMALL = { "k..kk..k", ".kk..kk." }

local function hand(make)
	local Shape = make.Shape
	local c = Dot.canvas(17, 16)
	c:Oval(9, 8, 6.4, 5, "v")
	c:Oval(7.6, 6.4, 3, 2, "u", "v")
	for i = 0, 3 do
		c:Rect(3 + i * 3.4, 10, 4.6 + i * 3.4, 13, "v")
		c:Rect(3 + i * 3.4, 13, 4.6 + i * 3.4, 14.6, "h")
	end
	c:Rect(3, 3, 14, 4.6, "y")
	c:Rim("k")
	return Dot.with(make, Dot.lit(Dot.sprite(Shape, c:Rows(), { deep = 5 }):Move(0, -8, 0)))
end

local function hearts(make)
	local Shape = make.Shape
	local c = Dot.canvas(42, 11)
	c:Rect(2, 2, 41, 10, "k")
	c:Rect(3, 3, 40, 9, "V")
	for i = 0, 4 do
		c:Put({ ".rr.rr.", "rwrrrrr", "rrrrrrr", ".rrrrr.", "..rrr..", "...r..." }, 4 + i * 7.4 // 1, 4)
	end
	return Dot.with(make, Dot.lit(Dot.sprite(Shape, c:Rows(), { deep = 2 })))
end

local function umbrella(make)
	local Shape = make.Shape
	local c = Dot.canvas(46, 38)
	c:Fill(function(x, y)
		return ((x - 23.5) / 22) ^ 2 + ((y - 19) / 17) ^ 2 <= 1
			and y <= 18 - 2.4 * math.abs(math.sin((x - 1.5) / 44 * math.pi * 4))
	end, "r")
	c:Fill(function(x)
		return math.floor((x - 1.5) / 11) % 2 == 1
	end, "w", "r")
	c:Oval(14, 7, 5, 2, "p", "r")
	c:Rect(23, 18, 24, 36, "b")
	c:Rect(18, 35, 24, 36, "b")
	c:Rect(18, 33, 19, 36, "b")
	c:Rect(23, 0, 24, 2, "y")
	c:Rim("k")
	return Dot.with(make, Dot.lit(Dot.sprite(Shape, c:Rows(), { deep = 7 })))
end

return {
	["pixel/boss_body"] = { landmark = true, make = body },
	["pixel/boss_head"] = { landmark = true, make = head },
	["pixel/boss_mean"] = face({ { MEAN, -7.4, 11, 1, true }, { GRIN, 0, 1.6, 1 } }),
	["pixel/boss_joy"] = face({
		{ HAPPY, -7.4, 10.4, 1, true },
		{ LAUGH, 0, 0.6, 1 },
		{ TEARS, -10.6, 2.6, 2, true },
	}),
	["pixel/boss_shut"] = face({ { SHUT, -7.4, 11.6, 1, true }, { SMALL, 0, 5, 1 } }),
	["pixel/boss_hand"] = hand,
	["pixel/hearts"] = hearts,
	["pixel/umbrella"] = umbrella,
}
