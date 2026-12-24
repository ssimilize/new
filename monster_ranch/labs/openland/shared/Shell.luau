--!native
--!optimize 2
--[[
	Shell: the far land, made on the client from the same numbers, a little below the real ground so that the real one
	covers it wherever it is there.

		Shell.build(land, { tile = 2048, cell = 64, sink = 8 }) -> folder, report
]]
local AssetService = game:GetService("AssetService") :: any
local Land = require(script.Parent.Land)

local Shell = {}

local function tint(land: any, x: number, z: number, slope: number, h: number): Color3
	local first = 23 + (land.Zone(x, z) - 1) * 4
	local slot = if slope > 1.15
		then first + 2
		elseif h < 2 then 35
		elseif land.Path(x, z) > 0.5 then first + 3
		elseif land.Patch(x, z) then first + 1
		else first
	return Land.Slots[slot][3]
end

function Shell.build(land: any, options: any?): (Folder, any)
	local o = options or {}
	local tile, cell, sink = o.tile or 2048, o.cell or 64, o.sink or 8
	local folder = Instance.new("Folder")
	folder.Name = "Shell"
	folder.Parent = workspace
	local began, worst, tris, tiles = os.clock(), 0, 0, 0
	local half, n = land.size / 2, tile // cell
	for tx = -half, half - 1, tile do
		for tz = -half, half - 1, tile do
			local start = os.clock()
			local mesh = AssetService:CreateEditableMesh()
			assert(mesh, "no room for a live mesh")
			local ids = {}
			for i = 0, n do
				ids[i] = {}
				for j = 0, n do
					local x, z = tx + i * cell, tz + j * cell
					-- the lowest of the neighbourhood: a cliff never sticks out of the real ground
					local h = land.Height(x, z)
					for _, d in { { cell / 2, 0 }, { -cell / 2, 0 }, { 0, cell / 2 }, { 0, -cell / 2 } } do
						h = math.min(h, land.Height(x + d[1], z + d[2]))
					end
					ids[i][j] = mesh:AddVertex(
						Vector3.new(x - tx - tile / 2, math.max(h - sink, -4), z - tz - tile / 2)
					)
				end
			end
			for i = 0, n - 1 do
				for j = 0, n - 1 do
					local x, z = tx + (i + 0.5) * cell, tz + (j + 0.5) * cell
					local h = land.Height(x, z)
					local slope = math.max(
						math.abs(land.Height(x + 8, z) - land.Height(x - 8, z)),
						math.abs(land.Height(x, z + 8) - land.Height(x, z - 8))
					) / 16
					local paint = if h < 0 then Color3.fromRGB(70, 160, 220) else tint(land, x, z, slope, h)
					local colour = mesh:AddColor(paint, 1)
					local a, b, c, d = ids[i][j], ids[i + 1][j], ids[i + 1][j + 1], ids[i][j + 1]
					local f = mesh:AddTriangle(a, c, b)
					mesh:SetFaceColors(f, { colour, colour, colour })
					f = mesh:AddTriangle(a, d, c)
					mesh:SetFaceColors(f, { colour, colour, colour })
					tris += 2
				end
			end
			worst = math.max(worst, os.clock() - start)
			local result, content =
				AssetService:CreateDataModelContentAsync((Content :: any).fromObject(mesh))
			assert(result == (Enum :: any).CreateContentResult.Success, tostring(result))
			local part =
				AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box })
			mesh:Destroy()
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
				true, false, false, false, false
			part.Material = Enum.Material.SmoothPlastic
			part.Color = Color3.new(1, 1, 1) -- the colours of the mesh are multiplied by it
			-- a mesh made at run time keeps its own origin, it is not centred on its box
			part.Position = Vector3.new(tx + tile / 2, 0, tz + tile / 2)
			part.Name = "Far"
			part.Parent = folder
			tiles += 1
		end
	end
	return folder, { seconds = os.clock() - began, worstSlice = worst, triangles = tris, tiles = tiles }
end

return Shell
