--[[
	Paints the sky of a world and writes down its pixels. tools/sky.py calls it and makes the pictures.

		lune run scripts/sky -- <world id | world id:zone> <side of a face> <out folder>

	Writes <out>/pano.rgba (the canvas), <out>/<Face>.rgba and <out>/sun_<layer>.rgba, and prints what they are and how
	long everything took.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("./runtime/Loader")

local args = process.args
local WHAT, SIDE, OUT = args[#args - 2], tonumber(args[#args - 1]) :: number, args[#args]
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))

local ClientHarness = require("./runtime/ClientHarness")
local MockAssets = require("./runtime/MockAssets")
local RobloxMock = require("./runtime/RobloxMock")
local TestKernel = require("./runtime/TestKernel")

local server = TestKernel.new({ systems = {} })
local c = ClientHarness.new(server, server:Join(), { noBoot = true })
local stage = c.core.Stage
local Looks = c:require(stage.Looks)
local Sky = c:require(stage.Sky)

local id, zone = string.match(WHAT, "^([%w_]+):?(%d*)$")
local look = if zone ~= ""
	then Looks.Deep(id, tonumber(zone))
	else Looks[id] or (id == "night" and Looks.Night)
assert(look, "there is no look " .. WHAT)

local started = os.clock()
local canvas = Sky.Paint(look, SIDE)
local painted = os.clock()
local faces = canvas:Faces(SIDE)
local folded = os.clock()

fs.writeFile(OUT .. "/pano.rgba", buffer.tostring(canvas:Pixels()))
for name, pixels in faces do
	fs.writeFile(OUT .. "/" .. name .. ".rgba", buffer.tostring(pixels))
end
print(string.format("#size %d %d", canvas.Wide, SIDE))
print(
	string.format("#time paint %.0f ms, fold %.0f ms", (painted - started) * 1000, (folded - painted) * 1000)
)

local sun = Sky.Sun(look)
print("#sun " .. sun.Size)
for index, layer in sun.Layers do
	local at = layer.At or { 0, 0 }
	for name, content in { [layer.Name] = layer.Content, [layer.Name .. "_laugh"] = layer.Laugh } do
		local image = MockAssets.pixels(RobloxMock.records, content)
		fs.writeFile(OUT .. "/sun_" .. name .. ".rgba", buffer.tostring(image.pixels))
		print(
			string.format(
				"#layer %d %s %d %.3f %.3f %.3f %.3f %.1f %s",
				index,
				name,
				image.width,
				layer.Size,
				at[1],
				at[2],
				layer.Clear or 0,
				layer.Tilt or 0,
				if layer.Fever then "fever" else "always"
			)
		)
	end
end
print(string.format("#time sun %.0f ms", (os.clock() - folded) * 1000))
