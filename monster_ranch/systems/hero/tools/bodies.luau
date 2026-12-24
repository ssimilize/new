--!native
--[[
	The packed monsters without the game: triangles, bones and marks, for tools that measure or draw them.

		local Bodies = require("./bodies")          after Loader.init
		Bodies.lines() -> { name }
		Bodies.rig(line, stage) -> rig              as Shapes.rig, with .hidden[number of a bone] = its drawing is not shown at rest
		Bodies.parts(line, stage, far?) -> { part } as Unpack.parts; part.skin = how many of its faces are no ink
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local MockEncoding = require("../../../scripts/runtime/MockEncoding")

local Bodies = {}

local source = fs.readFile("core/client/Critters/Unpack.luau")
source = string.gsub(source, 'game:GetService%("EncodingService"%) :: any', "Encoding", 1)
source = string.gsub(source, "triangles = skin %+ inked,", "triangles = skin + inked, skin = skin,", 1)
local Unpack = luau.load(source, {
	environment = {
		Encoding = {
			Base64Decode = function(_, input: buffer): buffer
				return MockEncoding.unbase64(input)
			end,
			DecompressBuffer = function(_, input: buffer): buffer
				return buffer.fromstring(MockEncoding.unzstd(buffer.tostring(input)))
			end,
		},
		Enum = roblox.Enum,
		Vector3 = roblox.Vector3,
		Vector2 = roblox.Vector2,
	},
	injectGlobals = true,
	codegenEnabled = true,
})()

local ROOT = "content/pets/"

function Bodies.lines(): { string }
	local list = {}
	for _, name in fs.readDir(ROOT) do
		if fs.isFile(ROOT .. name .. "/Rigs.luau") then
			table.insert(list, name)
		end
	end
	table.sort(list)
	return list
end

-- Drawings of a face that wait inside the head: all but the open eyes and the smile.
local SHOWN = { openL = true, openR = true, irisL = true, irisR = true, mSmile = true }

local rigs = {}
function Bodies.rig(line: string, stage: number): any
	rigs[line] = rigs[line] or luau.load(fs.readFile(ROOT .. line .. "/Rigs.luau"))()
	local rig = rigs[line][tostring(stage)]
	if rig and type(rig.bones) == "string" then
		local list, hidden = {}, {}
		for row in string.gmatch(rig.bones, "[^;]+") do
			local word = string.split(row, " ")
			local function three(i: number): any
				if not word[i] then
					return nil
				end
				return {
					tonumber(word[i]) :: number / 10000,
					tonumber(word[i + 1]) :: number / 10000,
					tonumber(word[i + 2]) :: number / 10000,
				}
			end
			local above = list[tonumber(word[2]) :: number]
			table.insert(list, {
				name = word[1],
				parent = above and above.name,
				at = three(3),
				tip = three(6),
				hide = three(9),
			})
			hidden[#list] = word[9] ~= nil and not SHOWN[word[1]]
		end
		rig.bones, rig.hidden = list, hidden
	end
	return rig
end

function Bodies.parts(line: string, stage: number, far: boolean?): { any }
	local pieces = {}
	local stem = stage .. (if far then "_far" else "")
	for _, name in fs.readDir(ROOT .. line) do
		if string.match(name, "^(.+)%-%d+%.txt$") == stem then
			table.insert(pieces, { Name = name, Value = fs.readFile(ROOT .. line .. "/" .. name) })
		end
	end
	return Unpack.parts(Unpack.open(pieces), nil, 1)
end

return Bodies
