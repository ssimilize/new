--[[
	The sixteen pairs as numbers, without a picture:  lune run labs/ring/measure [height of the hill]
	share = height of the body on the screen (1 = the whole picture), x from -1 (left) to 1, top and bottom from -1 to 1.
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local source = fs.readFile("labs/ring/systems/ring_lab/src/shared/Places.luau")
local Places = luau.load(source, { environment = { Vector3 = roblox.Vector3 }, injectGlobals = true })()
Places.use(tonumber(process.args[1]) or 96)
for size = 1, 4 do
	print(string.format("size %d: %g studs, row at %.1f studs", size, Places.SIZES[size], Places.row(size)))
end
for a = 1, 4 do
	for b = 1, 4 do
		local me, it = Places.box("me", a, b, Places.PHONE), Places.box("it", a, b, Places.PHONE)
		local lens = Places.lens(a, b)
		local function say(box)
			return string.format(
				"%3d %% x %5.2f..%5.2f  y %5.2f..%5.2f",
				box.share * 100,
				box.left,
				box.right,
				box.bottom,
				box.top
			)
		end
		print(
			string.format(
				"%d against %d  lens y %4.1f up %4.1f | me %s | it %s",
				a,
				b,
				lens.y,
				lens.pitch,
				say(me),
				say(it)
			)
		)
	end
end
