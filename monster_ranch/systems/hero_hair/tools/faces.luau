--!native
--!optimize 2
--[[
	Painted faces side by side, in seconds and without a body: one PNG in build/shots.

		lune run systems/hero_hair/tools/faces <slot> <out> [columns]        every row of eyes, pupils, brows, mouth, marks, makeup
		lune run systems/hero_hair/tools/faces looks:<eyes>,<eyes>.. <out>   these eyes (or all) in all eleven looks
		lune run systems/hero_hair/tools/faces cross <out> [columns]         every eye with every brow, at rest (LOOK=)
		SIDE=256 LOOK=joy SKIN=3 PART=2/3                                    size of a face, its look, one skin for all,
		                                                                     only the second third of the list
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("../../hero/tools/png")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Face, Head = Wear.Face, Wear.Head

local SIDE = tonumber(process.env.SIDE) or 220
local SKINS = { 0xFFD9BE, 0x8D5230, 0xF2BE94, 0x5A3222, 0xC98A5A }
local EYES = {
	{ 0xF08A24, 0xFFD65A },
	{ 0x2F7FF0, 0x8FE0FF },
	{ 0x7A3FE0, 0xD9A8FF },
	{ 0x22A35A, 0xB8F07A },
	{ 0xE0306A, 0xFFB0C8 },
	{ 0x7A4420, 0xE0A860 },
	{ 0x14A8A0, 0xA0FFE8 },
}
local SLOT = {
	eyes = Face.EYES,
	pupils = Face.PUPILS,
	brows = Face.BROWS,
	mouth = Face.SMILES,
	marks = Face.MARKS,
	makeup = Face.MAKEUP,
}

local function sorted(rows: any): { string }
	local ids = {}
	for id in rows do
		table.insert(ids, id)
	end
	table.sort(ids, function(a, b)
		if rows[a].tier ~= rows[b].tier then
			return rows[a].tier < rows[b].tier
		end
		return a < b
	end)
	return ids
end

local word, out = process.args[1] or "eyes", process.args[2] or "faces"
local columns = tonumber(process.args[3])
local jobs = {}
if string.sub(word, 1, 6) == "looks:" then
	local ids = if word == "looks:all" then sorted(Face.EYES) else string.split(string.sub(word, 7), ",")
	columns = columns or #Face.LOOKS
	for _, id in ids do
		for _, look in Face.LOOKS do
			table.insert(jobs, { slot = "eyes", id = id, look = look, group = id })
		end
	end
elseif word == "cross" then
	columns = columns or 8
	for _, id in sorted(Face.EYES) do
		for _, brows in sorted(Face.BROWS) do
			table.insert(
				jobs,
				{ slot = "eyes", id = id, look = process.env.LOOK or "neutral", group = id, brows = brows }
			)
		end
	end
else
	for _, id in sorted(SLOT[word]) do
		table.insert(jobs, { slot = word, id = id, look = process.env.LOOK or "neutral" })
	end
end
columns = columns or 7
for i, job in jobs do
	job.number = i
end
if process.env.PART then
	local part, of = string.match(process.env.PART, "(%d+)/(%d+)")
	local rows = math.ceil(#jobs / columns)
	local each = math.ceil(rows / tonumber(of) :: number) * columns
	local from = (tonumber(part) :: number - 1) * each
	jobs = table.move(jobs, from + 1, math.min(from + each, #jobs), 1, {})
end

-- The head as one sees it from before: 0 beside it, 1 its line, 2 skin.
local shape = buffer.create(SIDE * SIDE)
local WIDE = 2.12
for y = 0, SIDE - 1 do
	for x = 0, SIDE - 1 do
		local u, v = (x + 0.5) / SIDE * WIDE - WIDE / 2, 1.02 - (y + 0.5) / SIDE * WIDE
		local z = Head.front(-u, v)
		buffer.writeu8(shape, y * SIDE + x, if z then 2 else 0)
	end
end
local rows = math.ceil(#jobs / columns)
local wide, tall = columns * SIDE, rows * SIDE
local sheet = buffer.create(wide * tall * 4)
buffer.fill(sheet, 0, 235)
local PAINT = math.ceil(SIDE * 1.76 / WIDE / 32) * 32
local began = os.clock()
local skin = tonumber(process.env.SKIN)
for i, job in jobs do
	local n = if job.group then 1 + (#job.group + string.byte(job.group)) % 7 else 1 + (job.number - 1) % 7
	local pair = EYES[n]
	local tone = SKINS[skin or (1 + (job.number - 1 + (job.number - 1) // columns) % #SKINS)]
	local face: any = { skin = tone, eye = pair[1], eye2 = pair[2], brow = 0x4A2A20, glow = 0x59F3FF }
	face[job.slot] = job.id
	face.brows = job.brows or face.brows
	if process.env.PUPILS then
		face.pupils = process.env.PUPILS
	end
	local picture = Face.paint(face, job.look, PAINT)
	local ox, oy = (i - 1) % columns * SIDE, (i - 1) // columns * SIDE
	local r, g, b = tone // 65536, tone // 256 % 256, tone % 256
	for y = 0, SIDE - 1 do
		for x = 0, SIDE - 1 do
			local kind = buffer.readu8(shape, y * SIDE + x)
			if kind == 0 then
				continue
			end
			local edge = x < 2
				or y < 2
				or x > SIDE - 3
				or y > SIDE - 3
				or buffer.readu8(shape, y * SIDE + x - 2) == 0
				or buffer.readu8(shape, y * SIDE + x + 2) == 0
				or buffer.readu8(shape, (y - 2) * SIDE + x) == 0
				or buffer.readu8(shape, (y + 2) * SIDE + x) == 0
			local at = ((oy + y) * wide + ox + x) * 4
			if edge then
				buffer.writeu8(sheet, at, 36)
				buffer.writeu8(sheet, at + 1, 19)
				buffer.writeu8(sheet, at + 2, 58)
				continue
			end
			local u, v = (x + 0.5) / SIDE * WIDE - WIDE / 2, 1.02 - (y + 0.5) / SIDE * WIDE
			local p, q = Face.uv(-u, v)
			local px, py = math.floor(p * PAINT), math.floor(q * PAINT)
			if px >= 0 and py >= 0 and px < PAINT and py < PAINT then
				buffer.copy(sheet, at, picture, (py * PAINT + px) * 4, 3)
			else
				buffer.writeu8(sheet, at, r)
				buffer.writeu8(sheet, at + 1, g)
				buffer.writeu8(sheet, at + 2, b)
			end
		end
	end
end
for i = 0, wide * tall - 1 do
	buffer.writeu8(sheet, i * 4 + 3, 255)
end
fs.writeDir("build/shots")
png("build/shots/" .. out .. ".png", sheet, wide, tall)
local names = {}
for i, job in jobs do
	names[i] = if job.group then job.id .. ":" .. job.look else job.id
end
print(string.format("%d faces in %.1f s: build/shots/%s.png", #jobs, os.clock() - began, out))
print(if #names > 60 then "" else table.concat(names, " "))
