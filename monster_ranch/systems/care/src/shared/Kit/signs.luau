--[[
	Signs: what a giant dreams of when it needs something, seen from 400 studs: a cloud over its head with a picture in it, and what goes with it.
	All front +z. bubble: 60 wide, its middle at 0; puff: one of the small clouds that lead up to it.
]]
local Skin = require(game:GetService("ReplicatedStorage").Systems.Hills.Skin)
local Sweet = require(game:GetService("ReplicatedStorage").Systems.Dusk.Sweet)

type Any = any

local TAU = 2 * math.pi

local function bubble(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(52, 36, 11), 3):Paint(0xFFFFFF)
	for i = 0, 9 do
		local a = i * TAU / 10
		local r = 9.6 + (i * 3 % 4) * 0.8
		out:Add(
			Shape.ball(Vector3.new(r * 2, r * 1.9, 10.4), 2):Paint(0xFFFFFF),
			math.cos(a) * 21,
			math.sin(a) * 13.5,
			0
		)
	end
	out:Paint(function(x, y, _, _, _, nz)
		local rim = math.clamp(math.sqrt((x / 31) ^ 2 + (y / 24) ^ 2) * 2.4 - 1.45, 0, 1)
		return Shape.Colour.mix(0xFFFFFF, 0xC9C4F4, rim * math.clamp(1.2 - nz * 0.4, 0, 1))
	end)
	return Skin.toon(make, out, 40, 0.7)
end

local function puff(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(10, 9, 7), 2):Paint(0xFFFFFF)
	return Skin.toon(make, out, 16, 0.6)
end

-- A paw with something in it that does not belong there.
local function sore(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(20, 17, 9), 3):Paint(0xF4B8C8)
	for i, p in { { -10, 7 }, { -3.8, 11.4 }, { 3.8, 11.4 }, { 10, 7 } } do
		out:Add(
			Shape.ball(Vector3.new(6.6, 8, 6), 2):Paint(0xF4B8C8):Turn(0, 0, (2.5 - i) * 14),
			p[1],
			p[2],
			0
		)
	end
	local plain = out:Clone()
	local more = Shape.new()
	Sweet.on(plain, Sweet.disc(Shape, 12, 9, 0xE8688E, 18), 0, -1.4, more, 0.2)
	for i, p in { { -10, 7 }, { -3.8, 11.4 }, { 3.8, 11.4 }, { 10, 7 } } do
		more:Add(Sweet.disc(Shape, 3.6, 4.6, 0xE8688E, 12):Turn(0, 0, (2.5 - i) * 14), p[1], p[2], 3.3)
	end
	-- the thorn, and how it throbs
	more:Add(Shape.tube({ { 1, -2, 3 }, { 4, 1.6, 8 }, { 8, 6.4, 13 } }, function(t)
		return 0.3 + 1.6 * t
	end, { sides = 7, smooth = 1, colour = 0x6B4326 }))
	for i = 0, 4 do
		local a = -0.7 + i * 0.62
		more:Add(Shape.tube({
			{ math.cos(a) * 6 + 1, math.sin(a) * 6 - 2, 6.4 },
			{ math.cos(a) * 8.4 + 1, math.sin(a) * 8.4 - 2, 6.4 },
		}, 0.55, { sides = 5, colour = 0xFFD23F }))
	end
	return Skin.toon(make, out, 18, 0.5, more)
end

-- A tub with foam, and one dirty print beside it.
local function wash(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -7 }, { 7.6, -7 }, { 9.6, -4 }, { 11, 2 }, { 11.6, 2.6 }, { 10.4, 3.4 }, { 0, 3 } },
		{ sides = 22, smooth = 1, colour = 0x4FB6E8 }
	)
	for i = 0, 6 do
		local a = i * 2.4
		local r = 2 + (i % 3) * 3
		out:Add(
			Shape.ball(5 + (i % 3) * 1.4, 2):Paint(0xFFFFFF),
			math.cos(a) * r,
			4.6 + (i % 2) * 1.6,
			math.sin(a) * r
		)
	end
	local more = Shape.new()
	for _, p in { { -7.6, 10.4, 3.4 }, { 1.8, 12.4, 4.6 }, { 8.8, 9.6, 3 } } do
		more:Add(Shape.ball(p[3], 2):Paint(0xBDEBFF), p[1], p[2], 1)
		more:Add(
			Shape.ball(p[3] * 0.3, 1):Paint(0xFFFFFF),
			p[1] - p[3] * 0.16,
			p[2] + p[3] * 0.2,
			1 + p[3] * 0.42
		)
	end
	return Skin.toon(make, out, 16, 0.5, more)
end

return {
	["care/bubble"] = bubble,
	["care/puff"] = puff,
	["care/sore"] = sore,
	["care/wash"] = wash,
}
