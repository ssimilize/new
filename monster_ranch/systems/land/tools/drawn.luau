--[[
	Drawn from above, 256 x 256 studs: on the left the terrain as the engine colours it, on the right with shared/Drawn over it.

		lune run systems/land/tools/drawn -- toon -60 -40 build/labs/drawn.ppm      the middle, from the middle of the land
]]
local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
if table.find(process.args, "nine") then -- also those that are folded in this build
	Lands.choose()
end
local Ground = Loader.get("Systems.Land.Ground")
local Drawn = Loader.get("Systems.Land.Drawn")
local Palette = Loader.get("Systems.Land.Palette")

local args = {}
for _, arg in process.args do
	if arg ~= "--" then
		table.insert(args, arg)
	end
end
local land = Lands.ById[args[1] or "toon"]
local Color3 = require("@lune/roblox").Color3
local STUDS, PX = 256, 3
local x0 = land.x + (tonumber(args[2]) or 0) - STUDS / 2
local z0 = land.z + (tonumber(args[3]) or 0) - STUDS / 2
local wide = STUDS * PX
local left, right = buffer.create(wide * wide * 3), buffer.create(wide * wide * 3)
local depth = buffer.create(wide * wide * 4)

local function put(target: buffer, at: number, colour: Color3, light: number)
	buffer.writeu8(target, at * 3, math.clamp(colour.R * 255 * light, 0, 255))
	buffer.writeu8(target, at * 3 + 1, math.clamp(colour.G * 255 * light, 0, 255))
	buffer.writeu8(target, at * 3 + 2, math.clamp(colour.B * 255 * light, 0, 255))
end

-- The terrain: corners in the middle of the voxels, each triangle has the colour of its nearest corner.
local STEP = 4
local i0, j0 = math.floor((x0 - 2) / STEP), math.floor((z0 - 2) / STEP)
local many = STUDS / STEP + 3
local h, look = {}, {}
for i = -1, many + 1 do
	for j = -1, many + 1 do
		local a, b, c = Ground.Fine((i0 + i) * STEP + 2, (j0 + j) * STEP + 2)
		h[i * 1000 + j] = { a, b, c }
	end
end
for i = 0, many do
	for j = 0, many do
		local dx = (h[(i + 1) * 1000 + j][1] - h[(i - 1) * 1000 + j][1]) / 8
		local dz = (h[i * 1000 + j + 1][1] - h[i * 1000 + j - 1][1]) / 8
		local me = h[i * 1000 + j]
		local slot = Ground.Look(
			(i0 + i) * STEP + 2,
			(j0 + j) * STEP + 2,
			me[1],
			math.max(math.abs(dx), math.abs(dz)),
			me[2]
		)
		look[i * 1000 + j] = { Palette.Slots[slot][3], 0.93 - 0.28 * (dx * 0.6 + dz * 0.4), me[1] }
	end
end
for py = 0, wide - 1 do
	for px = 0, wide - 1 do
		local u, v = (x0 + px / PX - 2) / STEP - i0, (z0 + py / PX - 2) / STEP - j0
		local i, j = math.floor(u), math.floor(v)
		u -= i
		v -= j
		local a, b, c, d =
			look[i * 1000 + j], look[(i + 1) * 1000 + j], look[i * 1000 + j + 1], look[(i + 1) * 1000 + j + 1]
		local near = if u + v < 1
			then (if u > 0.5 then b elseif v > 0.5 then c else a)
			else (if u < 0.5 then c elseif v < 0.5 then b else d)
		local y = (a[3] * (1 - u) + b[3] * u) * (1 - v) + (c[3] * (1 - u) + d[3] * u) * v
		local light = (a[2] * (1 - u) + b[2] * u) * (1 - v) + (c[2] * (1 - u) + d[2] * u) * v
		local at = py * wide + px
		local colour = if y < 0 then near[1]:Lerp(Color3.fromRGB(60, 196, 236), 0.7) else near[1]
		put(left, at, colour, light)
		put(right, at, colour, light)
		buffer.writef32(depth, at * 4, math.max(y, 0))
	end
end

local began, tiles, triangles, corners = os.clock(), 0, 0, 0
for cx = math.floor(x0 / Drawn.SIZE), math.floor((x0 + STUDS) / Drawn.SIZE) do
	for cz = math.floor(z0 / Drawn.SIZE), math.floor((z0 + STUDS) / Drawn.SIZE) do
		local tile = Drawn.tile(cx, cz)
		tiles += if tile then 1 else 0
		for _, tile in if tile then { tile, tile.sewn } else {} do
			triangles += #tile.faces
			corners += #tile.places
			local ox, oz =
				cx * Drawn.SIZE + 2 + Drawn.SIZE / 2 - x0, cz * Drawn.SIZE + 2 + Drawn.SIZE / 2 - z0
			for _, f in tile.faces do
				local a, b, c = tile.places[f[1]], tile.places[f[2]], tile.places[f[3]]
				local ax, ay, bx, by, qx, qy =
					(a.X + ox) * PX,
					(a.Z + oz) * PX,
					(b.X + ox) * PX,
					(b.Z + oz) * PX,
					(c.X + ox) * PX,
					(c.Z + oz) * PX
				local area = (bx - ax) * (qy - ay) - (by - ay) * (qx - ax)
				if area < 0 then -- seen from above
					for py = math.max(0, math.ceil(math.min(ay, by, qy))), math.min(wide - 1, math.floor(math.max(ay, by, qy))) do
						for px = math.max(0, math.ceil(math.min(ax, bx, qx))), math.min(wide - 1, math.floor(math.max(ax, bx, qx))) do
							local w1 = ((bx - px) * (qy - py) - (by - py) * (qx - px)) / area
							local w2 = ((qx - px) * (ay - py) - (qy - py) * (ax - px)) / area
							local w3 = 1 - w1 - w2
							if w1 >= 0 and w2 >= 0 and w3 >= 0 then
								local at = py * wide + px
								local y = a.Y * w1 + b.Y * w2 + c.Y * w3
								if y > buffer.readf32(depth, at * 4) then
									buffer.writef32(depth, at * 4, y)
									local up = tile.normals[f[1]]
									local paint = tile.paints[f[1]]
										:Lerp(tile.paints[f[2]], w2 / math.max(w1 + w2, 1e-6))
										:Lerp(tile.paints[f[3]], w3)
									put(
										right,
										at,
										paint,
										0.93 + 0.28 * (up.X * 0.6 + up.Z * 0.4) / math.max(up.Y, 0.2)
									)
								end
							end
						end
					end
				end
			end
		end
	end
end
local rows = {}
for py = 0, wide - 1 do
	table.insert(rows, buffer.readstring(left, py * wide * 3, wide * 3))
	table.insert(rows, buffer.readstring(right, py * wide * 3, wide * 3))
end
fs.writeFile(
	args[4] or "build/labs/drawn.ppm",
	string.format("P6\n%d %d\n255\n", wide * 2, wide) .. table.concat(rows)
)
print(
	string.format(
		"%d tiles, %d triangles, %d corners, %.0f ms a tile with drawing",
		tiles,
		triangles,
		corners,
		(os.clock() - began) * 1000 / math.max(tiles, 1)
	)
)
