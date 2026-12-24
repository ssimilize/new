--!native
--!optimize 2
--[[
	Far: the shape of the land as a mesh, from the same numbers as the terrain. A weak machine draws terrain only some hundred
	studs far; this lies a little below it and shows where it ends.

		Far.tile(x0, z0, size, cells, { sink, rest }) -> MeshPart
		      size   studs, at most 2,048        cells   so many from side to side (at most 99)
		      sink   so much below the ground, so that the real one covers it (0 for pictures without terrain)
		      rest   called now and then: lets a frame pass
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)
local Mesh = require(script.Parent.Mesh)

local WET = Color3.fromRGB(58, 184, 226)
local min, max, abs = math.min, math.max, math.abs

local Far = {}

function Far.tile(x0: number, z0: number, size: number, cells: number, options: any?): MeshPart
	local o = options or {}
	local sink, rest = o.sink or 0, o.rest or function() end
	local step, W = size / cells, cells + 1
	local fine = if o.sink == nil then Ground.Floor else Ground.Fine
	local places, normals, paints = table.create(W * W), table.create(W * W), table.create(W * W)
	local heights, ways = table.create((W + 2) * (W + 2)), {}
	for i = -1, W do
		for j = -1, W do
			local h, road = fine(x0 + i * step, z0 + j * step)
			heights[(i + 1) * (W + 2) + j + 2], ways[(i + 1) * (W + 2) + j + 2] = h, road or 0
		end
		rest()
	end
	local low, high = math.huge, -math.huge
	for i = 0, W - 1 do
		for j = 0, W - 1 do
			local at = (i + 1) * (W + 2) + j + 2
			local h = heights[at]
			local a, b, c, d = heights[at - W - 2], heights[at + W + 2], heights[at - 1], heights[at + 1]
			local x, z = x0 + i * step, z0 + j * step
			local road = if o.sink == nil then Ground.Road(x, z) else ways[at]
			local slot = Ground.Look(x, z, h, max(abs(a - b), abs(c - d)) / (2 * step), road)
			local y = h
			if sink > 0 then -- the lowest of the neighbours: a cliff never sticks out of the real ground
				y = min(h, a, b, c, d) - sink -- and it lies under the bed of a lake: the water is clear
			end
			low, high = min(low, y), max(high, y)
			local n = i * W + j + 1
			places[n] = Vector3.new(x - x0 - size / 2, y, z - z0 - size / 2)
			normals[n] = Vector3.new(a - b, 2 * step, c - d).Unit
			paints[n] = if sink > 0 and h < -1 then WET else Palette.Slots[slot][3]
		end
		rest()
	end
	local faces = table.create(cells * cells * 2)
	for i = 0, cells - 1 do
		for j = 1, cells do
			local a, b = i * W + j, (i + 1) * W + j
			-- cut along the shorter diagonal: ridges stay ridges
			local across = abs(places[a].Y - places[b + 1].Y) <= abs(places[b].Y - places[a + 1].Y)
			table.insert(faces, if across then { a, a + 1, b + 1 } else { a, a + 1, b })
			table.insert(faces, if across then { a, b + 1, b } else { a + 1, b + 1, b })
		end
	end
	rest()
	local part = Mesh.make({
		places = places,
		normals = normals,
		paints = paints,
		faces = faces,
		low = Vector3.new(-size / 2, low, -size / 2),
		high = Vector3.new(size / 2, high, size / 2),
	}, rest)
	part.Name = "Far"
	part.CFrame += Vector3.new(x0 + size / 2, 0, z0 + size / 2)
	return part
end

return Far
