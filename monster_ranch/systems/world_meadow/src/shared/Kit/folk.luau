--[[
	Who lives in the Block Meadow besides the round one, all of boxes with soft edges, on y = 0, front +z.
		cow                 16 high, 20 long: patches, a pink snout, a bell; made to be stacked, its back is flat
		hen                 7 high, and convinced that she is a cow
		lamb                a sheep as a sheep should be here: a cube. 13 high
		mole                with a lamp on his helmet; he comes out of the floor head first, so he looks well from below too
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Cube = require(script.Parent.Parent.Cube)

local INK = Cube.INK

local function cow(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function box(
		w: number,
		h: number,
		d: number,
		colour: any,
		x: number,
		y: number,
		z: number,
		round: number?
	)
		out:Add(Cube.box(Shape, w, h, d, colour, round), x, y, z)
	end
	box(13, 10, 19, 0xFFF8EC, 0, 10.4, -1, 1.5)
	-- Patches, a hair thicker than she is.
	box(6, 5.4, 7, 0x5A3E6E, 3.8, 12.9, -4, 0.8)
	box(5, 4.6, 5.6, 0x5A3E6E, -4.4, 8.4, 3.4, 0.8)
	box(5.4, 3.2, 4.4, 0x5A3E6E, -2.4, 14, -7.6, 0.6)
	for side = -1, 1, 2 do
		for z = -1, 1, 2 do
			box(4, 6.4, 4, 0xFFF8EC, side * 4.2, 3.6, z * 6 - 1, 0.6)
			box(4.3, 2.2, 4.3, INK, side * 4.2, 1.1, z * 6 - 1, 0.5)
		end
		-- Ears, horns.
		box(4.4, 2.4, 1.4, 0xFFF8EC, side * 7.6, 16.6, 10, 0.4)
		box(2.8, 1.2, 0.6, Cube.ROSE, side * 7.6, 16.5, 10.8, 0.2)
		box(1.8, 3.4, 1.8, 0xFFE0A0, side * 3.8, 20.6, 10, 0.4)
		box(3.4, 2.2, 0.7, 0xFFB0B0, side * 5, 12.6, 14.1, 0.25)
		Cube.eye(Shape, out, side * 2.9, 15.8, 14.1, 2.9, "open")
	end
	box(11, 9.6, 8.6, 0xFFF8EC, 0, 15, 10, 1.3)
	box(5.2, 5, 1, 0x5A3E6E, 3, 17, 13.9, 0.4)
	box(8.6, 4.6, 3.4, Cube.ROSE, 0, 11.4, 14.6, 1)
	for side = -1, 1, 2 do
		box(1.1, 1.3, 0.5, 0xC2506E, side * 2, 12, 16.4, 0.2)
	end
	box(3.6, 0.8, 0.5, 0xC2506E, 0, 10.2, 16.4, 0.2)
	-- A bell, a tail, an udder.
	box(3.4, 3.2, 2.4, Cube.WHEAT, 0, 7.4, 10.4, 0.6)
	box(8, 1.4, 1.8, Cube.RED, 0, 9.4, 9.8, 0.4)
	box(1.4, 7, 1.4, 0xFFF8EC, 0, 11, -11.4, 0.3)
	box(2.4, 2.8, 2.4, 0x5A3E6E, 0, 6.8, -11.6, 0.5)
	box(5, 2, 4.6, Cube.ROSE, 0, 4.8, -4.6, 0.6)
	return Cube.with(make, Cube.lit(out, { deep = 0.55 }))
end

local function hen(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function box(
		w: number,
		h: number,
		d: number,
		colour: any,
		x: number,
		y: number,
		z: number,
		round: number?
	)
		out:Add(Cube.box(Shape, w, h, d, colour, round), x, y, z)
	end
	box(5.4, 4.4, 6, 0xFFFFFF, 0, 3.8, -0.6, 0.8)
	box(4, 3, 2.4, 0xFFFFFF, 0, 5.4, -4, 0.5)
	box(4, 4.6, 3.6, 0xFFFFFF, 0, 7, 2, 0.7)
	box(1.8, 1.2, 1.6, 0xFFA62E, 0, 6.6, 4.4, 0.3)
	box(1.2, 1.5, 0.8, Cube.RED, 0, 5.4, 4.1, 0.25)
	for i = 0, 2 do
		box(1, 1.5 - math.abs(i - 1) * 0.4, 1, Cube.RED, 0, 9.9, 3 - i, 0.25)
	end
	for side = -1, 1, 2 do
		box(0.8, 2.6, 3.6, 0xF2E4F4, side * 3, 4, -0.8, 0.3)
		box(0.9, 1.6, 0.9, 0xFFA62E, side * 1.4, 0.8, 0, 0.2)
		box(1.4, 0.5, 1.8, 0xFFA62E, side * 1.4, 0.25, 0.5, 0.15)
		Cube.eye(Shape, out, side * 1.2, 7.6, 3.9, 1.05, "open")
	end
	-- Her patches are painted on.
	box(2.6, 2.4, 0.4, 0x5A3E6E, 1.2, 8.1, 3.75, 0.15)
	box(5.7, 2, 2.4, 0x5A3E6E, 0, 5, -1.6, 0.4)
	return Cube.with(make, Cube.lit(out, { deep = 0.55 }))
end

local function lamb(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function box(
		w: number,
		h: number,
		d: number,
		colour: any,
		x: number,
		y: number,
		z: number,
		round: number?
	)
		out:Add(Cube.box(Shape, w, h, d, colour, round), x, y, z)
	end
	box(12, 9.6, 12, Cube.WOOL, 0, 8, -1, 1.2)
	-- Tufts, laid out like tiles.
	for i = 0, 8 do
		box(
			3.4,
			1.4,
			3.4,
			if i % 2 == 0 then 0xFFFFFF else 0xF6E4D8,
			(i % 3 - 1) * 3.8,
			13,
			(i // 3 - 1) * 3.8 - 1,
			0.4
		)
	end
	for side = -1, 1, 2 do
		for i = 0, 3 do
			box(
				1.2,
				3.6,
				3.6,
				if i % 2 == 0 then 0xFFFFFF else 0xF6E4D8,
				side * 6.2,
				6.2 + i // 2 * 4,
				(i % 2) * 4.4 - 3.2,
				0.4
			)
		end
		for z = -1, 1, 2 do
			box(3, 4, 3, 0x7A4E4A, side * 3.6, 2, z * 3.8 - 1, 0.4)
		end
		box(3, 1.8, 1.4, 0xFFD2B0, side * 5.4, 10.4, 6.6, 0.4)
		box(2, 1.3, 0.5, 0xFF9AA0, side * 2.8, 7.4, 8.6, 0.2)
		Cube.eye(Shape, out, side * 1.9, 9.4, 8.6, 1.8, "open")
	end
	box(8, 7, 5, 0xFFD2B0, 0, 8.6, 6, 0.9)
	box(8.6, 2.4, 4, Cube.WOOL, 0, 12.6, 5.4, 0.6)
	box(2, 1.2, 0.6, 0xE8707A, 0, 7.8, 8.7, 0.2)
	box(2.6, 0.5, 0.5, INK, 0, 6.4, 8.6, 0.15)
	return Cube.with(make, Cube.lit(out, { deep = 0.55 }))
end

local function mole(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function box(
		w: number,
		h: number,
		d: number,
		colour: any,
		x: number,
		y: number,
		z: number,
		round: number?
	)
		out:Add(Cube.box(Shape, w, h, d, colour, round), x, y, z)
	end
	box(11, 12, 9, 0x7E6AA0, 0, 6.4, 0, 1.5)
	box(7.4, 7, 1.2, 0xCDBDE0, 0, 4.6, 4.4, 0.4)
	box(4.4, 3.4, 3, 0xFFC4C8, 0, 7.6, 5.4, 0.9)
	box(2, 1.6, 1, 0xF0607A, 0, 8.6, 7, 0.3)
	for side = -1, 1, 2 do
		-- Spades for hands.
		box(5, 3.4, 5.4, 0xFFC4C8, side * 7, 4.8, 2.6, 0.7)
		for i = -1, 1 do
			box(1, 1, 2.6, 0xFFF4E4, side * 7 + i * 1.6, 4.4, 5.8, 0.25)
		end
		box(3.4, 1.8, 4.6, 0xFFC4C8, side * 2.8, 0.9, 2.4, 0.5)
		Cube.eye(Shape, out, side * 2.9, 10.2, 4.5, 1.9, "open")
		box(1.3, 1.3, 0.4, 0xFFFFFF, side * 0.7, 5.8, 6.6, 0.1)
	end
	-- The helmet with its lamp.
	box(12, 3.4, 10, Cube.WHEAT, 0, 13.6, 0, 1)
	box(8, 2, 7, Cube.WHEAT, 0, 15.8, -0.4, 0.8)
	box(3.4, 3.4, 2, 0x5A4A78, 0, 14, 5.4, 0.5)
	box(2.4, 2.4, 0.8, 0xFFF9C8, 0, 14, 6.6, 0.3)
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

return Far.Recipes(
	{
		["meadow/cow"] = { landmark = true, make = cow },
		["meadow/hen"] = hen,
		["meadow/lamb"] = { landmark = true, make = lamb },
		["meadow/mole"] = mole,
	},
	{ "meadow/cow", "meadow/hen", "meadow/lamb", "meadow/mole" },
	{ ["meadow/cow"] = 0.005, ["meadow/lamb"] = 0.006, ["meadow/mole"] = 0.004 }
)
