--[[
	What a headless run holds in memory. A hundred of them wait in one queue on this PC, so what every world costs is felt by all.
	Before: a spec with a client took 0.9 to 1.2 GB, a scene 1.8.
]]
local Dump = require("../../scripts/lib/scene_dump")
local Live = require("../../scripts/lib/scene_live")
local MockAssets = require("../../scripts/runtime/MockAssets")
local RobloxMock = require("../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function world()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		return c, c.globals, c.globals.game:GetService("AssetService")
	end

	-- A strip of `count` triangles on one bone, baked and in a part.
	local function strip(g, assets, count: number)
		local mesh = assets:CreateEditableMesh()
		local bone = mesh:AddBone({ Name = "Root", CFrame = g.CFrame.new(0, 1, 0) })
		local color = mesh:AddColor(g.Color3.new(1, 0, 0), 1)
		local last = { mesh:AddVertex(g.Vector3.new(0, 0, 0)), mesh:AddVertex(g.Vector3.new(0, 1, 0)) }
		for i = 1, count do
			local new = mesh:AddVertex(g.Vector3.new(i, i % 2, 0))
			local face = mesh:AddTriangle(last[1], last[2], new)
			mesh:SetFaceColors(face, { color, color, color })
			mesh:SetVertexBones(new, { bone })
			mesh:SetVertexBoneWeights(new, { 1 })
			last = { last[2], new }
		end
		return mesh
	end

	local function show(g, assets, mesh)
		local _, baked = assets:CreateDataModelContentAsync(g.Content.fromObject(mesh))
		local part = assets:CreateMeshPartAsync(baked)
		part.Parent = g.workspace
		return part
	end

	describe("Headless memory", function()
		it("keeps sources and packed bodies where the garbage collector does not count them", function()
			local path = t.Root .. "/core/client/Steps.luau"
			expect(t.Loader.has(path)).toBe(true)
			expect(#t.Loader.files[path] > 100).toBe(true)
			expect(rawget(t.Loader.files, path)).toBeNil() -- made anew each time, nobody keeps it
			t.Loader.texts()
			local count = 0
			for at, names in t.Loader.dirs do
				for _, name in names do
					if count < 5 and string.match(name, "%.txt$") then
						count += 1
						local text = t.Loader.text(at .. "/" .. name)
						expect(type(text)).toBe("userdata")
						expect(#text.Value > 0).toBe(true)
					end
				end
			end
			expect(count).toBe(5)
		end)

		it("lets go of a world when the next one runs the same files", function()
			local path = t.Root .. "/build/headless_memory.luau" -- only a name
			t.Loader.setSource(
				path,
				"local own = {} local function read() return own, workspace end return read"
			)
			local alive = setmetatable({}, { __mode = "k" })
			for _ = 1, 4 do
				local workspace = {}
				alive[workspace] = true
				local read = t.Loader.chunk(path, { workspace = workspace })()
				expect(select(2, read())).toBe(workspace)
			end
			t.Collect()
			expect(next(alive)).toBeNil()
		end)

		it("loads a file once for all worlds: machine code is never given back", function()
			local path = t.Root .. "/core/client/Steps.luau"
			local env = { os = os, script = nil, game = nil }
			t.Loader.chunk(path, env)
			local before = gcinfo()
			local chunks = {}
			for i = 1, 200 do
				chunks[i] = t.Loader.chunk(path, env)
			end
			expect(gcinfo() - before < 200).toBe(true) -- KB; the file alone is more than one
		end)

		it("builds a mesh in buffers: under 700 bytes for a vertex with its triangle", function()
			local _, g, assets = world()
			t.Collect()
			local before = gcinfo()
			local mesh = strip(g, assets, 20000)
			t.Collect()
			local grown = (gcinfo() - before) * 1024 / 20000
			expect(#mesh:GetFaces()).toBe(20000)
			if grown > 700 then -- buffers grow by doubling, two of a size wait for the next mesh
				error(string.format("%.0f bytes for each", grown))
			end
		end)

		it("knows the size and the bones of a baked mesh without its triangles", function()
			local sizes = {}
			for _, keep in { true, false } do
				MockAssets.Keep = keep
				local _, g, assets = world()
				local part = show(g, assets, strip(g, assets, 50))
				table.insert(sizes, { part.MeshSize, #part:GetChildren() })
			end
			MockAssets.Keep = true
			expect(tostring(sizes[1][1])).toBe(tostring(sizes[2][1]))
			expect(sizes[1][1].X).toBe(50)
			expect(sizes[1][2]).toBe(sizes[2][2])
		end)

		it("hands triangles to a store piece by piece, the same bytes as in one buffer", function()
			local c, g, assets = world()
			local part = show(g, assets, strip(g, assets, 50))
			show(g, assets, strip(g, assets, 7))
			local whole = Dump.new(c.world, RobloxMock.records, Live.new(c.world, RobloxMock.records))
			whole:Shot()
			local files, blob = whole:Finish()
			local pieces, length = {}, 0
			local store = {}
			function store:put(data: buffer): number
				table.insert(pieces, buffer.tostring(data))
				length += buffer.len(data)
				return length - buffer.len(data)
			end
			function store:rest() end
			local lean = Dump.new(c.world, RobloxMock.records, Live.new(c.world, RobloxMock.records), store)
			local first = lean:Shot()
			expect(table.concat(pieces) == buffer.tostring(blob)).toBe(true)
			expect(lean.meshes).toEqual(files.meshes)
			-- The triangles are gone then; another shot of the same world still finds them, and so does another part.
			part:Clone().Parent = g.workspace
			local second = lean:Shot()
			expect(#lean.meshes).toBe(#files.meshes)
			expect(#second.parts).toBe(#first.parts + 1)
		end)
	end)
end
