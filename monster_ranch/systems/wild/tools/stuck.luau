-- Everything stuck.py needs: the far copy of each body as triangles with colours, its marks, and the three pieces. See stuck.py.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
local MockEncoding = require("../../../scripts/runtime/MockEncoding")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local source = fs.readFile("core/client/Critters/Unpack.luau")
source = string.gsub(source, 'game:GetService%("EncodingService"%) :: any', "Encoding", 1)
local luau = require("@lune/luau")
local encoding = {
	Base64Decode = function(_, input: buffer): buffer
		return MockEncoding.unbase64(input)
	end,
	DecompressBuffer = function(_, input: buffer): buffer
		return buffer.fromstring(MockEncoding.unzstd(buffer.tostring(input)))
	end,
}
local Unpack = luau.load(source, {
	environment = {
		Encoding = encoding,
		Enum = require("@lune/roblox").Enum,
		Vector3 = require("@lune/roblox").Vector3,
		Vector2 = require("@lune/roblox").Vector2,
	},
	injectGlobals = true,
	codegenEnabled = true,
})()

local round = math.round
local function pack(name, list, size)
	local b = buffer.create(#list * 4)
	for i, v in list do
		buffer.writef32(b, i * 4 - 4, v)
	end
	fs.writeFile("build/labs/stuck/" .. name, b)
end
local SHOWN = { openL = true, openR = true, irisL = true, irisR = true, mSmile = true }
local rows = {}
for _, line in fs.readDir("content/pets") do
	local rigs = luau.load(fs.readFile("content/pets/" .. line .. "/Rigs.luau"))()
	for stage = 1, 4 do
		local rig = rigs[tostring(stage)]
		local pieces = {}
		for _, name in fs.readDir("content/pets/" .. line) do
			if string.match(name, "^" .. stage .. "_far%-%d+%.txt$") then
				table.insert(
					pieces,
					{ Name = name, Value = fs.readFile("content/pets/" .. line .. "/" .. name) }
				)
			end
		end
		if #pieces == 0 or not rig then
			continue
		end
		local hide = {}
		for row in string.gmatch(rig.bones, "[^;]+") do
			local word = string.split(row, " ")
			table.insert(hide, #word >= 11 and not SHOWN[word[1]])
		end
		local ok, why = pcall(function()
			local parts = Unpack.parts(Unpack.open(pieces), nil, 1)
			local tri = {}
			for _, part in parts do
				local w = part.width
				for _, f in part.faces do
					local own = part.bones and part.bones[f[1]]
					if own and hide[own[1]] then
						continue
					end
					local u, v = 0, 0
					for n = 1, 3 do
						local p = part.places[f[n]]
						table.insert(tri, p.X)
						table.insert(tri, p.Y)
						table.insert(tri, p.Z)
						u += part.uvs[f[n]].X / 3
						v += part.uvs[f[n]].Y / 3
					end
					local px = buffer.readu32(
						part.pixels,
						(math.clamp(v * w // 1, 0, w - 1) * w + math.clamp(u * w // 1, 0, w - 1)) * 4
					)
					table.insert(tri, px % 256)
					table.insert(tri, px // 256 % 256)
					table.insert(tri, px // 65536 % 256)
				end
			end
			pack(line .. "_" .. stage .. ".f32", tri)
			local m = rig.marks
			local e = {}
			for _, eye in m.eyes or {} do
				table.insert(e, table.concat(eye, ","))
			end
			print("ROW", line, stage, table.concat(m.crown, ","), table.concat(e, "/"))
		end)
		if not ok then
			print("BAD", line, stage, why)
		end
	end
end

local Recipes = Loader.get("Packages.Craft.Recipes")
local kit = {}
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	if string.match(entry.name, "^wild/mark_") then
		local pieces = {}
		for _, one in Recipes.compute(entry).pieces do
			local s = one.shape
			table.insert(pieces, { x = s.x, y = s.y, z = s.z, f = s.f, c = s.c })
		end
		kit[entry.name] = pieces
	end
end
fs.writeFile("build/labs/stuck/kit.json", require("@lune/serde").encode("json", kit))
