-- Flat pictures of the packed pets, seen from the side of all portraits (Critters/Picture): colours only, no light.
--   lune run labs/hud/outlines <out folder> [eyes] <line> [<line> ...]      see outlines.py; eyes: only where the eyes are, which is quick
-- Beside every picture <line>_<stage>.eyes: a row for each eye, "middle x, middle y, half width, half height", in pixels.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
local MockEncoding = require("../../scripts/runtime/MockEncoding")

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

local SIZE = 256
local sx, sy, sz = 0.52, 0.27, -1
local l = math.sqrt(sx * sx + sy * sy + sz * sz)
sx, sy, sz = sx / l, sy / l, sz / l
-- right = up x side, up = side x right (camera looks along -side)
local rx, ry, rz = sz, 0, -sx
local rl = math.sqrt(rx * rx + rz * rz)
rx, rz = rx / rl, rz / rl
local ux, uy, uz = sy * rz - sz * ry, sz * rx - sx * rz, sx * ry - sy * rx

local SHOWN = { openL = true, openR = true, mSmile = true }

local out = process.args[1]
local only = process.args[2] == "eyes"
for a = if only then 3 else 2, #process.args do
	local line = process.args[a]
	local rigs = luau.load(fs.readFile("content/pets/" .. line .. "/Rigs.luau"))()
	local names = fs.readDir("content/pets/" .. line)
	for stage = 1, 4 do
		local rig = rigs[tostring(stage)]
		local pieces = {}
		for _, name in names do
			if string.match(name, "^" .. stage .. "%-%d+%.txt$") then
				table.insert(
					pieces,
					{ Name = name, Value = fs.readFile("content/pets/" .. line .. "/" .. name) }
				)
			end
		end
		if #pieces == 0 or not rig then
			continue
		end
		local bones, eyes = {}, {}
		for row in string.gmatch(rig.bones, "[^;]+") do
			local word = string.split(row, " ")
			table.insert(bones, #word >= 11 and not SHOWN[word[1]])
			local which = string.match(word[1], "^open([LR])$") or string.match(word[1], "^iris([LR])$")
			if which then
				eyes[#bones] = which
			end
		end
		local data = Unpack.open(pieces)
		local parts = Unpack.parts(data, nil, 1)
		local lowX, lowY, highX, highY = 1e9, 1e9, -1e9, -1e9
		local list = {}
		for _, part in parts do
			local n = #part.places
			local px, py, pz, away = table.create(n), table.create(n), table.create(n), table.create(n)
			for i = 1, n do
				local p = part.places[i]
				local x, y, z = p.X, p.Y, p.Z
				px[i], py[i], pz[i] =
					x * rx + y * ry + z * rz, -(x * ux + y * uy + z * uz), x * sx + y * sy + z * sz
				local own = part.bones and part.bones[i]
				away[i] = own ~= nil and bones[own[1]] == true
				if not away[i] then
					lowX, highX = math.min(lowX, px[i]), math.max(highX, px[i])
					lowY, highY = math.min(lowY, py[i]), math.max(highY, py[i])
				end
			end
			table.insert(list, { part = part, x = px, y = py, z = pz, away = away })
		end
		local scale = (SIZE - 12) / math.max(highX - lowX, highY - lowY)
		local ox, oy = (SIZE - (highX - lowX) * scale) / 2 - lowX * scale, SIZE - 6 - highY * scale
		local seen: any = {}
		for _, one in list do
			for i, own in one.part.bones or {} do
				local which = eyes[own[1]]
				if which then
					seen[which] = seen[which] or { x = {}, y = {} }
					table.insert(seen[which].x, one.x[i] * scale + ox)
					table.insert(seen[which].y, one.y[i] * scale + oy)
				end
			end
		end
		local rows = {}
		for _, which in { "L", "R" } do
			local eye = seen[which]
			if eye then
				table.sort(eye.x)
				table.sort(eye.y)
				local x1, x2, y1, y2 = eye.x[1], eye.x[#eye.x], eye.y[1], eye.y[#eye.y]
				table.insert(
					rows,
					string.format(
						"%.1f %.1f %.1f %.1f",
						(x1 + x2) / 2,
						(y1 + y2) / 2,
						(x2 - x1) / 2,
						(y2 - y1) / 2
					)
				)
			end
		end
		fs.writeFile(string.format("%s/%s_%d.eyes", out, line, stage), table.concat(rows, "\n"))
		if only then
			print(line, stage, table.concat(rows, " | "))
			continue
		end
		local pixels, depth = buffer.create(SIZE * SIZE * 4), table.create(SIZE * SIZE, -1e9)
		for _, one in list do
			local part, x, y, z = one.part, one.x, one.y, one.z
			local width, uvs, tex = part.width, part.uvs, part.pixels
			for _, face in part.faces do
				local i, j, k = face[1], face[2], face[3]
				if one.away[i] or one.away[j] or one.away[k] then
					continue
				end
				local ax, ay = x[i] * scale + ox, y[i] * scale + oy
				local bx, by = x[j] * scale + ox, y[j] * scale + oy
				local cx, cy = x[k] * scale + ox, y[k] * scale + oy
				local area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
				if area >= -1e-9 then
					continue -- turned away from the camera
				end
				local uv1, uv2, uv3 = uvs[i], uvs[j], uvs[k]
				for row = math.max(0, math.floor(math.min(ay, by, cy))), math.min(SIZE - 1, math.ceil(math.max(ay, by, cy))) do
					for column = math.max(0, math.floor(math.min(ax, bx, cx))), math.min(SIZE - 1, math.ceil(math.max(ax, bx, cx))) do
						local qx, qy = column + 0.5, row + 0.5
						local w1 = ((bx - qx) * (cy - qy) - (by - qy) * (cx - qx)) / area
						local w2 = ((cx - qx) * (ay - qy) - (cy - qy) * (ax - qx)) / area
						local w3 = 1 - w1 - w2
						if w1 >= -0.001 and w2 >= -0.001 and w3 >= -0.001 then
							local far = z[i] * w1 + z[j] * w2 + z[k] * w3
							local at = row * SIZE + column
							if far > depth[at + 1] then
								depth[at + 1] = far
								local u = math.clamp(
									math.floor((uv1.X * w1 + uv2.X * w2 + uv3.X * w3) * width),
									0,
									width - 1
								)
								local v = math.clamp(
									math.floor((uv1.Y * w1 + uv2.Y * w2 + uv3.Y * w3) * width),
									0,
									width - 1
								)
								buffer.writeu32(pixels, at * 4, buffer.readu32(tex, (v * width + u) * 4))
							end
						end
					end
				end
			end
		end
		fs.writeFile(string.format("%s/%s_%d.raw", out, line, stage), buffer.tostring(pixels))
		print(line, stage, #parts)
	end
end
