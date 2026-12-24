--!native
--!optimize 2
--[[
	Eyes that move, side by side and without a body: rows of eyes, each looking around, blinking, with its pupil at work.
	  lune run systems/hero_hair/tools/gaze <out> [eyes,eyes..] [pupils,..] [look]        SIDE=256
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("../../hero/tools/png")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Face = Loader.get("Packages.Wear.Face")
local Gaze = Loader.get("Packages.Wear.Gaze")

local SIDE = tonumber(process.env.SIDE) or 256
local out = process.args[1] or "hh_gaze"
local eyes = string.split(process.args[2] or "star,round,bead,screen", ",")
local pupils = string.split(process.args[3] or "", ",")
local look = process.args[4] or "neutral"
local STATES = {
	{},
	{ x = -1 },
	{ x = 1 },
	{ y = 1 },
	{ y = -1 },
	{ x = 0.7, y = -0.7, sx = 1.3, sy = 1.3 },
	{ lid = 1, x = -0.6 },
	{ lid = 2 },
	{ sx = 0.7, sy = 0.7, turn = 0.6 },
	{ shine = 1, x = 0.3 },
	{ roll = 0.8 },
}
local CUT = math.floor(SIDE * 0.5)
local cells = {}
local spent, count, worst, made = 0, 0, 0, 0
for _, id in eyes do
	for _, pupil in pupils do
		local face = {
			skin = 0xFFD9BE,
			eye = 0xF08A24,
			eye2 = 0xFFD65A,
			eyes = id,
			pupils = if pupil ~= "" then pupil else nil,
		}
		local whole = Face.paint(face, look, SIDE)
		local began = os.clock()
		local both = { Gaze.new(face, look, SIDE, 1), Gaze.new(face, look, SIDE, 2) }
		made = math.max(made, os.clock() - began)
		print(both[1].wide, both[1].tall)
		for n, state in STATES do
			local picture = buffer.create(SIDE * SIDE * 4)
			buffer.copy(picture, 0, whole)
			for _, eye in both do
				if not eye.moves then
					continue
				end
				local a = os.clock()
				local pixels, x, y, wide, tall = eye:Write(state)
				local b = os.clock() - a
				spent, count, worst = spent + b, count + 1, math.max(worst, b)
				for row = 0, tall - 1 do
					buffer.copy(picture, ((y + row) * SIDE + x) * 4, pixels, row * wide * 4, wide * 4)
				end
			end
			if n == 1 then
				local most, many = 0, 0
				for i = 0, SIDE * SIDE * 4 - 1 do
					local d = math.abs(buffer.readu8(picture, i) - buffer.readu8(whole, i))
					if d > 6 then
						many += 1
					end
					most = math.max(most, d)
				end
				print(id, pupil, "at rest differs by at most", most, "bytes off by more than 6:", many)
			end
			table.insert(cells, picture)
		end
	end
end
print(
	string.format(
		"made in %.1f ms (both eyes), laid together in %.2f ms an eye, at worst %.2f",
		made * 1000,
		spent / count * 1000,
		worst * 1000
	)
)
local columns = #STATES
local rows = #cells // columns
local page = buffer.create(columns * SIDE * rows * CUT * 4)
for i, one in cells do
	local x, y = (i - 1) % columns * SIDE, (i - 1) // columns * CUT
	for row = 0, CUT - 1 do
		buffer.copy(page, ((y + row) * columns * SIDE + x) * 4, one, (row + SIDE // 4) * SIDE * 4, SIDE * 4)
	end
end
png("build/shots/" .. out .. ".png", page, columns * SIDE, rows * CUT)
