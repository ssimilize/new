--!native
--!optimize 2
--[[
	The hero for Blender: body, face, hair and joints as numbers.
		lune run systems/hero_wear/atelier/mannequin <set>      -> build/tailor/<set>/mannequin.json, .bin, face.png
	She wears the shirt and shorts everybody has under their clothes, and the hair of the set. Every mesh is written twice: as she
	stands in the bind pose (arms out by 35 degrees) and as she stands in the drawn sheet (arms down).
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("../../hero/tools/png")
local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Palettes = Loader.get("Systems.HeroWings.Palettes")
local Figure = Wear.Figure

local set = process.args[1] or "surge"
local home = "build/tailor/" .. set
local look = table.clone(Palettes[set])
look.pieces, look.body = {}, {}
for _, folder in { "hero_hair", "hero_wings" } do
	local system = if folder == "hero_hair" then "HeroHair" else "HeroWings"
	for _, slot in { "hair", "ears", "horns", "hat", "halo" } do
		local at = "systems/" .. folder .. "/src/shared/Wear/" .. slot
		for _, file in if fs.isDir(at) then fs.readDir(at) else {} do
			local id = string.match(file, "^(%w+)%.luau$")
			if id then
				local fine, one = pcall(Loader.get, "Systems." .. system .. ".Wear." .. slot .. "." .. id)
				if fine and one.set == set then
					table.insert(look.pieces, one)
				end
			end
		end
	end
end
local hero = Wear.dress(look, nil, false)
for _, why in hero.failed do
	print("failed: " .. why)
end
local PLAINLY = { leftshoulder = V3.new(4, 0, -13), rightshoulder = V3.new(4, 0, 13) }
local now = Figure.solve(CFrame.new(0, Figure.FOOT, 0), PLAINLY, {})
local sway = Wear.Sway.new(hero.chains)
sway:Step(1 / 60, now, {})
local warps = table.clone(sway.warps)
local joints = {}
for i, joint in Figure.JOINTS do
	warps[i] = Figure.warp(now, CFrame.new(), i)
	joints[i] = {
		name = joint.name,
		at = { joint.at.X, joint.at.Y, joint.at.Z },
		bind = { Figure.bind(joint.name):GetComponents() },
		warp = { warps[i]:GetComponents() },
	}
end

local floats, meshes = {}, {}
local function put(list: { number }): number
	local at = #floats
	table.move(list, 1, #list, at + 1, floats)
	return at
end
for _, group in hero.groups do
	if group.core or group.ink then
		continue
	end
	local v, c = group.vertices, group.centre
	local bind, stand = {}, {}
	local rows = {}
	for id, warp in warps do
		rows[id] = { warp:GetComponents() }
	end
	for i = 1, #v // 3 do
		local x, y, z = v[i * 3 - 2] + c.X, v[i * 3 - 1] + c.Y, v[i * 3] + c.Z
		local ax, ay, az = 0, 0, 0
		for k, id in group.ids[i] do
			local m, s = rows[id], group.shares[i][k]
			ax += s * (m[1] + m[4] * x + m[5] * y + m[6] * z)
			ay += s * (m[2] + m[7] * x + m[8] * y + m[9] * z)
			az += s * (m[3] + m[10] * x + m[11] * y + m[12] * z)
		end
		table.insert(bind, x)
		table.insert(bind, y)
		table.insert(bind, z)
		table.insert(stand, ax)
		table.insert(stand, ay)
		table.insert(stand, az)
	end
	local uv, colours, picture = {}, {}, nil
	for k = 1, #group.face do
		local n = group.faceUv[k]
		uv[k * 2 - 1], uv[k * 2] = group.uvs[n * 2 - 1], group.uvs[n * 2]
	end
	for k = 1, #group.face, 3 do
		table.insert(colours, group.colours[group.faceColour[k]])
	end
	if group.name == "face" then
		picture = "face"
	elseif group.sheet then
		picture = group.sheet
	end
	table.insert(meshes, {
		name = group.key,
		picture = picture,
		count = #v // 3,
		faces = #group.face // 3,
		bind = put(bind),
		stand = put(stand),
		face = put(group.face),
		uv = put(uv),
		colour = put(colours),
	})
end
local data = buffer.create(#floats * 4)
for i, value in floats do
	buffer.writef32(data, i * 4 - 4, value)
end
fs.writeDir(home)
fs.writeFile(home .. "/mannequin.bin", data)
fs.writeFile(
	home .. "/mannequin.json",
	serde.encode("json", { joints = joints, meshes = meshes, colours = look.colours })
)
png(home .. "/face.png", Wear.Face.paint(hero.face, "neutral", 1024), 1024, 1024)
for name, sheet in hero.sheets do
	local one = sheet:Paint(function(value)
		return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
	end, function() end)
	local wide = math.sqrt(buffer.len(one) / 4) // 1
	png(home .. "/" .. name .. ".png", one, wide, wide)
end
print(#meshes, "meshes", #floats, "numbers", home)
