--!native
--!optimize 2
--[[
	All looks of a face as one picture, in seconds and without a browser:
		lune run systems/hero/tools/face            build/shots/hero_faces.png
		lune run systems/hero/tools/face neutral    one look, large
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("./png")

Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Face = Loader.get("Packages.Wear.Face")

local face =
	{ skin = 0xFFD9BE, eye = 0xF2673A, eye2 = 0xFFD257, lash = 0x24133A, brow = 0x3A2F6B, glow = 0x59F3FF }
local SIDE = 512
local names = if process.args[1] then { process.args[1] } else Face.LOOKS
local columns = math.min(#names, 4)
local rows = math.ceil(#names / columns)
local wide, tall = columns * SIDE, rows * SIDE
local sheet = buffer.create(wide * tall * 4)
local began = os.clock()
local ground = Face.ground(face, SIDE)
for i, name in names do
	local one = Face.paint(face, name, SIDE, ground)
	local x, y = (i - 1) % columns * SIDE, (i - 1) // columns * SIDE
	for row = 0, SIDE - 1 do
		buffer.copy(sheet, ((y + row) * wide + x) * 4, one, row * SIDE * 4, SIDE * 4)
	end
end
print(string.format("%d looks in %.2f s", #names, os.clock() - began))
png(
	if process.args[1] then `build/shots/hero_face_{names[1]}.png` else "build/shots/hero_faces.png",
	sheet,
	wide,
	tall
)
