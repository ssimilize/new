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

local AssetService = game:GetService("AssetService") :: any
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)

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
				y = max(min(h, a, b, c, d) - sink, if h < 0 then -2 else -1e9)
			end
			low, high = min(low, y), max(high, y)
			local n = i * W + j + 1
			places[n] = Vector3.new(x - x0 - size / 2, y, z - z0 - size / 2)
			normals[n] = Vector3.new(a - b, 2 * step, c - d).Unit
			paints[n] = if sink > 0 and h < -1 then WET else Palette.Slots[slot][3]
		end
		rest()
	end
	local mesh = AssetService:CreateEditableMesh()
	assert(mesh, "no room for a live mesh")
	local Attribute = (Enum :: any).MeshAttribute
	local v = mesh:BatchAdd(Attribute.Vertex, places)
	rest()
	local n = mesh:BatchAdd(Attribute.Normal, normals)
	rest()
	local p = mesh:BatchAdd(Attribute.Color, paints, table.create(W * W, 1))
	rest()
	for i = 0, cells - 1 do
		local three, turned, painted = {}, {}, {}
		for j = 1, cells do
			local a, b = i * W + j, (i + 1) * W + j
			-- cut along the shorter diagonal: ridges stay ridges
			local across = abs(places[a].Y - places[b + 1].Y) <= abs(places[b].Y - places[a + 1].Y)
			local first = if across then { a, a + 1, b + 1 } else { a, a + 1, b }
			local second = if across then { a, b + 1, b } else { a + 1, b + 1, b }
			for _, t in { first, second } do
				table.insert(three, { v[t[1]], v[t[2]], v[t[3]] })
				table.insert(turned, { n[t[1]], n[t[2]], n[t[3]] })
				table.insert(painted, { p[t[1]], p[t[2]], p[t[3]] })
			end
		end
		local faces = mesh:BatchAdd(Attribute.Face, three)
		mesh:BatchSetFaceAttributes(faces, turned)
		mesh:BatchSetFaceAttributes(faces, painted)
		if i % 4 == 3 then
			rest()
		end
	end
	local result, content = AssetService:CreateDataModelContentAsync((Content :: any).fromObject(mesh))
	assert(result == (Enum :: any).CreateContentResult.Success, tostring(result))
	local part = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box })
	mesh:Destroy()
	part.Name = "Far"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1)
	part.Size = Vector3.new(size, max(high - low, 0.05), size)
	-- as in Packages.Craft.Bake: the pivot is the origin of the mesh, the part lies around the middle of its box
	local offset = CFrame.new(0, (high + low) / 2, 0)
	part.PivotOffset = offset:Inverse()
	part.CFrame = CFrame.new(x0 + size / 2, 0, z0 + size / 2) * offset
	return part
end

return Far
