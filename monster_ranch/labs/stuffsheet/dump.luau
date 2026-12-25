-- For sheet.py: the bodies of the recipes as numbers, one file each in build/stuffsheet/. No Studio, no picture slot.
--		lune run labs/stuffsheet/dump -- ink plush jelly [--form 3] [--line staticat] [--side 256] [--coat golden] [--part 1/3]   (the stuff "none" = as she comes)
-- A file: "SHEET1", triangles (u32), then for each triangle 3 x { place, normal, uv } as f32, picture and group as i32; pictures
-- { width u32, RGBA }; groups { see-through f32, neon u32, red green blue f32 }; the
-- box of the face, 6 x f32. The face is the everyday one: open eyes, smile.
local fs = require("@lune/fs")
local process = require("@lune/process")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
local Loader = require("../../scripts/runtime/Loader")
local Native = require("./native")
Loader.init(ROOT)
Native.load(Loader, {
	"core/client/Critters/Stuffs/Form.luau",
	"core/client/Critters/Stuffs/Recipes.luau",
	"core/client/Critters/Unpack.luau",
})
local TestKernel = require("../../scripts/runtime/TestKernel")
local ClientHarness = require("../../scripts/runtime/ClientHarness")

local stuffs: { string }, form, only, side, part, parts = {}, "3", nil, 256, 1, 1
local coat: string? = nil
local words = process.args
local skip = false
for i, word in words do
	if skip then
		skip = false
	elseif string.sub(word, 1, 2) == "--" then
		skip = #word > 2
		local value = words[i + 1]
		if word == "--form" then
			form = value
		elseif word == "--line" then
			only = value
		elseif word == "--coat" then
			coat = value
		elseif word == "--side" then
			side = tonumber(value) :: number
		elseif word == "--part" then
			local a, b = string.match(value, "(%d+)/(%d+)")
			part, parts = tonumber(a) :: number, tonumber(b) :: number
		end
	else
		table.insert(stuffs, word)
	end
end

local h = TestKernel.new({ systems = {} })
local c: any = ClientHarness.new(h, h:Join(), { noBoot = true })
local Critters = c.core.Critters
local Shapes = c:require(Critters.Shapes)
local Recipes = c:require(Critters.Stuffs.Recipes)
local Form = c:require(Critters.Stuffs.Form)
local Lines = c.world.game:GetService("ReplicatedStorage").Content.Lines
local Kept = c:require(Critters.Kept)
local Looks = c:require(Critters.Looks)
local Coats = c:require(c.world.game:GetService("ReplicatedStorage").Content.Coats)
Recipes.Side = side
local rigOf = Shapes.rig
Shapes.rig = function(...)
	local rig = rigOf(...)
	return rig and Native.convert(rig)
end
Recipes.Of.none = { -- as she comes from the workshop, to compare
	tint = function(colour)
		return colour
	end,
	look = {},
}

local function none() end
local function everyday(name: string): boolean
	return not Form.isDrawing(name)
		or name == "mSmile"
		or string.match(name, "^(%a-)[LR]?$") == "open"
		or string.match(name, "^iris") ~= nil
		or string.match(name, "^brow") ~= nil
end

local function dump(line: string, stuff: string)
	local shape = Recipes.shape(line, form, stuff, false, none)
	local recipe, bones = shape.recipe, shape.rig.bones
	shape.k.frame = 1
	local shade = recipe.shade and recipe.shade(shape.k)
	for _, all in if shade then { shape.body.skins, shape.body.patches } else {} do
		for _, skin in all do
			Form.paint(skin, shade, recipe.tint, none)
		end
	end
	for _, all in { shape.inner.skins, shape.inner.patches } do
		for _, skin in all do
			Form.paint(skin, shade, nil, none)
		end
	end
	if coat then -- as Skins lays it over the whole picture
		local look = Looks.skin(Coats.ById[coat])
		local own = Kept.new(shape.k.main.part.pixels, shape.k.main.part.width, {}, 512, none)
		local ramp = Kept.ramp(look, own.middle, own.spread)
		local seen = {}
		for _, group in ipairs(shape.groups) do
			for _, entry in group.entries do
				local one = entry.part.like or entry.part
				if not seen[one] and one.pixels then
					seen[one] = true
					local bare = {}
					if Shapes.BARE[one.name] then
						local skin = Shapes.skin(one, shape.parts, shape.rig, none)
						bare[1] = { x = 0, y = 0, side = one.width, skin = skin }
					end
					one.pixels = Kept.paint(Kept.new(one.pixels, one.width, bare, 512, none), ramp, none)
				end
			end
		end
	end
	local pictures, index, rows, groups = {}, {}, {}, {}
	for g, group in ipairs(shape.groups) do
		if group.name == "burr" then
			group.entries = {} -- all her fur on end: only while she is cross (Puppet, STIFF)
		end
		local look = group.look or {}
		local red, green, blue = 1, 1, 1
		if group.alone and group.entries[1] then
			local tint = Recipes.middle(group.entries[1].part.pixels)
			red, green, blue = tint.R, tint.G, tint.B
		end
		local material = tostring(look.Material)
		groups[g] = {
			look.Transparency or 0,
			if string.find(material, "Neon") then 1 elseif string.find(material, "ForceField") then 2 else 0,
			red,
			green,
			blue,
		}
		for _, entry in group.entries do
			local source = entry.part.like or entry.part
			if not index[source] then
				if
					recipe.drawing
					and source.uvs
					and not string.find(source.name, "+", 1, true)
					and not group.alone
				then
					Form.wash(source, recipe.drawing, none)
				end
				table.insert(pictures, source)
				index[source] = #pictures - 1
			end
			for _, f in entry.faces do
				if entry.whole and not everyday(bones[entry.part.bones[f[1]][1]].name) then
					continue
				end
				table.insert(rows, { entry.part, f, if group.alone then -1 else index[source], g - 1 })
			end
		end
	end
	local low, high = vector.create(9, 9, 9), vector.create(-9, -9, -9)
	for _, draw in shape.body.draws do
		for _, f in draw.faces do
			if everyday(bones[draw.part.bones[f[1]][1]].name) then
				for corner = 1, 3 do
					low = vector.min(low, draw.part.places[f[corner]])
					high = vector.max(high, draw.part.places[f[corner]])
				end
			end
		end
	end
	local size = 6 + 4 + #rows * (96 + 8) + 4 + 4 + #groups * 20 + 24
	for _, one in pictures do
		size += 4 + one.width * one.width * 4
	end
	local out, at = buffer.create(size), 0
	local function u32(value: number)
		buffer.writeu32(out, at, value)
		at += 4
	end
	local function f32(value: number)
		buffer.writef32(out, at, value)
		at += 4
	end
	buffer.writestring(out, 0, "SHEET1")
	at = 6
	u32(#rows)
	for _, row in rows do
		local one, f = row[1], row[2]
		for corner = 1, 3 do
			local v = f[corner]
			local p, n, uv = one.places[v], one.normals[v], one.uvs[v]
			f32(p.X)
			f32(p.Y)
			f32(p.Z)
			f32(n.X)
			f32(n.Y)
			f32(n.Z)
			f32(uv.X)
			f32(uv.Y)
		end
		buffer.writei32(out, at, row[3])
		buffer.writei32(out, at + 4, row[4])
		at += 8
	end
	u32(#pictures)
	for _, one in pictures do
		u32(one.width)
		buffer.copy(out, at, one.pixels, 0, one.width * one.width * 4)
		at += one.width * one.width * 4
	end
	u32(#groups)
	for _, one in groups do
		f32(one[1])
		u32(one[2])
		f32(one[3])
		f32(one[4])
		f32(one[5])
	end
	for _, corner in { low, high } do
		f32(corner.x)
		f32(corner.y)
		f32(corner.z)
	end
	fs.writeFile("build/stuffsheet/" .. line .. "_" .. form .. "_" .. stuff .. ".bin", out)
end

if not fs.isDir("build/stuffsheet") then
	fs.writeDir("build/stuffsheet")
end
local number = 0
for _, row in c:require(Lines).List do
	if only and row.id ~= only or not Shapes.has(row.id) or not Shapes.rig(row.id, form) then
		continue
	end
	number += 1
	if number % parts ~= part % parts then
		continue
	end
	for _, stuff in stuffs do
		local since = os.clock()
		local fine, problem = pcall(dump, row.id, stuff)
		print(
			row.id,
			stuff,
			if fine then string.format("%.1f s", os.clock() - since) else "BROKEN " .. tostring(problem)
		)
	end
end
