--[[
	MockAssets: meshes and images made at run time, for RobloxMock.

	AssetService:CreateEditableMesh / CreateEditableImage and what they return remember everything that was
	built, so a picture can be drawn from it. CreateDataModelContentAsync bakes a copy that no later change
	reaches (bones and weights go with it: measured in Studio, 23 Dec 2026), CreateMeshPartAsync makes the part.

	records[part].extra.shape is what a MeshPart shows: { mesh = the EditableMesh's record } while it is live, or
	{ data = compiled } once baked. MockAssets.compile(record) gives the triangles:
	  { corners, positions, normals, uvs, colors (buffers, one entry a corner), min, max, skin?, bones? }
	An EditableImage's record keeps extra.width, extra.height and extra.pixels (RGBA).

	Limits the engine has and the mock keeps: 60,000 vertices, 20,000 triangles, 1024 × 1024 pixels, and on a client
	only MAX_LIVE meshes that were not baked or destroyed (the next CreateEditableMesh returns nil).
	Not done: FACS, IK, DrawImageProjected.
]]

local roblox = require("@lune/roblox")
local MeshAssets = require("./MeshAssets")
local MockEncoding = require("./MockEncoding")

local Vector2, Vector3, Color3 = roblox.Vector2, roblox.Vector3, roblox.Color3
local CFrame = require("./FixedCFrame")

local MockAssets = {}

MockAssets.MAX_LIVE = 8
MockAssets.MAX_PIXELS = 20 * 1048576 -- of live pictures: 80 MB, as on this PC; world.maxPixels for a smaller device

-- ─── Content that holds an object ───────────────────────────────────────────────────

local contentMeta = {}
contentMeta.__index = function(self, key)
	local value = rawget(self, "_" .. key)
	if value == nil and key ~= "Uri" and key ~= "Object" and key ~= "Opaque" then
		error(tostring(key) .. " is not a valid member of Content", 2)
	end
	return value
end
contentMeta.__eq = function(a, b)
	return rawget(a, "_Object") == rawget(b, "_Object") and rawget(a, "_baked") == rawget(b, "_baked")
end

function MockAssets.isContent(value): boolean
	return type(value) == "table" and getmetatable(value) == contentMeta
end

local function objectContent(object, baked)
	return setmetatable({
		_SourceType = roblox.Enum.ContentSourceType.Object,
		_Object = object,
		_baked = baked,
	}, contentMeta)
end

-- The library `Content` that game code sees.
function MockAssets.contentLibrary(isInstance)
	return {
		none = roblox.Content.none,
		fromUri = roblox.Content.fromUri,
		fromAssetId = (roblox.Content :: any).fromAssetId,
		fromObject = function(object)
			if not isInstance(object) then
				error("Content.fromObject expects an Object", 2)
			end
			return objectContent(object, nil)
		end,
	}
end

-- ─── Triangles ──────────────────────────────────────────────────────────────────────

-- extra of an EditableMesh: ids are numbers of one row; kind[id] says what they are.
local function newMesh()
	return {
		next = 0,
		kind = {}, -- [id] = "v" | "n" | "u" | "c" | "f" | "b"
		value = {}, -- vertex Vector3, normal Vector3 | false (automatic), uv Vector2, colour Color3
		alpha = {}, -- colour id -> 0..1
		faces = {}, -- [id] = { v = { ids }, n = { ids }, u = { ids }, c = { ids } }
		corner = { n = {}, u = {}, c = {} }, -- the attribute a vertex got first, reused by later faces
		bones = {}, -- [id] = { name, cframe, parent, virtual }
		skin = {}, -- vertex id -> { bones = { ids }, weights = { numbers } }
		vertices = 0,
		triangles = 0,
		version = 0,
	}
end

local function sortedIds(mesh, kind: string)
	local out = {}
	for id = 1, mesh.next do
		if mesh.kind[id] == kind then
			table.insert(out, id)
		end
	end
	return out
end

function MockAssets.compile(rec)
	local mesh = rec.extra
	if mesh.compiled and mesh.compiled.version == mesh.version then
		return mesh.compiled
	end
	local value, faces = mesh.value, mesh.faces
	local faceIds = sortedIds(mesh, "f")
	-- Automatic normals: every face adds its own, weighted by its area, to the ids at its corners.
	local automatic = {}
	for _, id in faceIds do
		local face = faces[id]
		local v = face.v
		for t = 3, #v do
			local a, b, c = value[v[1]], value[v[t - 1]], value[v[t]]
			local cross = (b - a):Cross(c - a)
			for _, i in { 1, t - 1, t } do
				local n = face.n[i]
				if n and value[n] == false then
					automatic[n] = (automatic[n] or Vector3.zero) + cross
				end
			end
		end
	end
	local corners = 0
	for _, id in faceIds do
		corners += (#faces[id].v - 2) * 3
	end
	local positions, normals = buffer.create(corners * 12), buffer.create(corners * 12)
	local uvs, colors = buffer.create(corners * 8), buffer.create(corners * 4)
	local boneIds = sortedIds(mesh, "b")
	local skin = if #boneIds > 0 then buffer.create(corners * 8) else nil
	local boneIndex = {}
	for i, id in boneIds do
		boneIndex[id] = i - 1
	end
	local lx, ly, lz, hx, hy, hz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	local seeThrough = false
	local at = 0
	local writef32, writeu8 = buffer.writef32, buffer.writeu8
	for _, id in faceIds do
		local face = faces[id]
		local v = face.v
		for t = 3, #v do
			for _, i in { 1, t - 1, t } do
				local p = value[v[i]]
				local px, py, pz = p.X, p.Y, p.Z
				writef32(positions, at * 12, px)
				writef32(positions, at * 12 + 4, py)
				writef32(positions, at * 12 + 8, pz)
				if px < lx then
					lx = px
				end
				if py < ly then
					ly = py
				end
				if pz < lz then
					lz = pz
				end
				if px > hx then
					hx = px
				end
				if py > hy then
					hy = py
				end
				if pz > hz then
					hz = pz
				end
				local normalId = face.n[i]
				local n = value[normalId] or automatic[normalId] or Vector3.yAxis
				if value[normalId] == false then
					n = if n.Magnitude > 0 then n.Unit else Vector3.yAxis
				end
				writef32(normals, at * 12, n.X)
				writef32(normals, at * 12 + 4, n.Y)
				writef32(normals, at * 12 + 8, n.Z)
				local uv = face.u[i] and value[face.u[i]]
				if uv then
					writef32(uvs, at * 8, uv.X)
					writef32(uvs, at * 8 + 4, uv.Y)
				end
				local colorId = face.c[i]
				local color = colorId and value[colorId]
				if color then
					local alpha = mesh.alpha[colorId] or 1
					seeThrough = seeThrough or alpha < 1
					writeu8(colors, at * 4, math.clamp(math.round(color.R * 255), 0, 255))
					writeu8(colors, at * 4 + 1, math.clamp(math.round(color.G * 255), 0, 255))
					writeu8(colors, at * 4 + 2, math.clamp(math.round(color.B * 255), 0, 255))
					writeu8(colors, at * 4 + 3, math.clamp(math.round(alpha * 255), 0, 255))
				else
					buffer.writeu32(colors, at * 4, 0xFFFFFFFF)
				end
				local weights = skin and mesh.skin[v[i]]
				if skin and weights then
					for k = 1, 4 do
						local bone, weight = weights.bones[k], weights.weights[k]
						if bone and weight then
							writeu8(skin, at * 8 + k - 1, boneIndex[bone] or 0)
							writeu8(skin, at * 8 + k + 3, math.clamp(math.round(weight * 255), 0, 255))
						end
					end
				end
				at += 1
			end
		end
	end
	if corners == 0 then
		lx, ly, lz, hx, hy, hz = 0, 0, 0, 0, 0, 0
	end
	local bones = nil
	if skin then
		bones = {}
		for i, id in boneIds do
			local bone = mesh.bones[id]
			bones[i] = { name = bone.name, cframe = bone.cframe }
		end
	end
	local data = {
		version = mesh.version,
		corners = corners,
		positions = positions,
		normals = normals,
		uvs = uvs,
		colors = colors,
		seeThrough = seeThrough,
		min = Vector3.new(lx, ly, lz),
		max = Vector3.new(hx, hy, hz),
		skin = skin,
		bones = bones,
	}
	mesh.compiled = data
	return data
end

-- ─── The classes ────────────────────────────────────────────────────────────────────

-- mock: what RobloxMock hands its extensions (define, recOf, records, newInstance, isInstance, rawSet).
function MockAssets.install(mock)
	local define, recOf, newInstance = mock.define, mock.recOf, mock.newInstance
	MockEncoding.install(mock)

	local function meshOf(self)
		local rec = recOf(self)
		if rec.destroyed then
			error("The EditableMesh was destroyed", 3)
		end
		return rec.extra
	end
	local function touch(mesh)
		mesh.version += 1
	end
	local function add(mesh, kind: string, value): number
		mesh.next += 1
		mesh.kind[mesh.next] = kind
		mesh.value[mesh.next] = value
		return mesh.next
	end
	local KINDS = { v = "vertex", n = "normal", u = "UV", c = "color", f = "face", b = "bone" }
	local function need(mesh, id, kind: string)
		if type(id) ~= "number" or mesh.kind[id] ~= kind then
			error(string.format("%s is not a valid %s id", tostring(id), KINDS[kind]), 3)
		end
		return id
	end
	local function vector3(value)
		if typeof(value) ~= "Vector3" then
			error("Vector3 expected, got " .. typeof(value), 3)
		end
		return value
	end
	local function addVertex(mesh, p)
		if mesh.vertices >= 60000 then
			error("EditableMesh cannot have more than 60000 vertices", 3)
		end
		mesh.vertices += 1
		return add(mesh, "v", vector3(p))
	end
	local function addFace(mesh, ids)
		if #ids ~= 3 and #ids ~= 4 then
			error("AddFace takes 3 or 4 vertex ids", 3)
		end
		mesh.triangles += #ids - 2
		if mesh.triangles > 20000 then
			error("EditableMesh cannot have more than 20000 triangles", 3)
		end
		local face = { v = table.clone(ids), n = {}, u = {}, c = {} }
		for i, vertex in ids do
			need(mesh, vertex, "v")
			local normal = mesh.corner.n[vertex]
			if not normal then
				normal = add(mesh, "n", false)
				mesh.corner.n[vertex] = normal
			end
			face.n[i] = normal
			face.u[i] = mesh.corner.u[vertex]
			face.c[i] = mesh.corner.c[vertex]
		end
		local id = add(mesh, "f", true)
		mesh.faces[id] = face
		return id
	end
	local function setFace(mesh, faceId, slot: string, ids)
		need(mesh, faceId, "f")
		local face = mesh.faces[faceId]
		if type(ids) ~= "table" or #ids ~= #face.v then
			error(string.format("expected %d ids for this face", #face.v), 3)
		end
		for i, id in ids do
			need(mesh, id, slot)
			face[slot][i] = id
			local shared = mesh.corner[slot]
			if shared and (slot ~= "n" or mesh.value[shared[face.v[i]]] == false) then
				shared[face.v[i]] = id
			end
		end
	end
	local function neighbours(mesh, vertex, want: string)
		local seen, out = {}, {}
		for _, id in sortedIds(mesh, "f") do
			local face = mesh.faces[id]
			local i = table.find(face.v, vertex)
			if i then
				local list = if want == "f" then { id } elseif want == "v" then face.v else { face[want][i] }
				for _, value in list do
					if not seen[value] and value ~= vertex then
						seen[value] = true
						table.insert(out, value)
					end
				end
			end
		end
		return out
	end

	local ATTRIBUTE = { Vertex = "v", Normal = "n", UV = "u", Color = "c", Face = "f" }
	local setValue = {
		v = vector3,
		n = vector3,
		u = function(value)
			if typeof(value) ~= "Vector2" then
				error("Vector2 expected, got " .. typeof(value), 3)
			end
			return value
		end,
		c = function(value)
			if typeof(value) ~= "Color3" then
				error("Color3 expected, got " .. typeof(value), 3)
			end
			return value
		end,
	}

	local methods = {
		Destroy = function(self)
			local rec = recOf(self)
			if not rec.destroyed then
				rec.destroyed = true
				rec.world.liveMeshes -= 1
			end
		end,
		Clear = function(self)
			local rec = recOf(self)
			local version = rec.extra.version
			for key, value in newMesh() do
				rec.extra[key] = value
			end
			rec.extra.version = version + 1
		end,
		AddVertex = function(self, p)
			local mesh = meshOf(self)
			touch(mesh)
			return addVertex(mesh, p)
		end,
		AddNormal = function(self, normal)
			local mesh = meshOf(self)
			touch(mesh)
			return add(mesh, "n", if normal then vector3(normal) else false)
		end,
		AddUV = function(self, uv)
			return add(meshOf(self), "u", setValue.u(uv))
		end,
		AddColor = function(self, color, alpha: number)
			local mesh = meshOf(self)
			if type(alpha) ~= "number" then
				error("AddColor(color: Color3, alpha: number)", 2)
			end
			local id = add(mesh, "c", setValue.c(color))
			mesh.alpha[id] = alpha
			return id
		end,
		AddTriangle = function(self, a, b, c)
			local mesh = meshOf(self)
			touch(mesh)
			return addFace(mesh, { a, b, c })
		end,
		AddFace = function(self, ...)
			local mesh = meshOf(self)
			touch(mesh)
			return addFace(mesh, { ... })
		end,
		RemoveFace = function(self, id)
			local mesh = meshOf(self)
			need(mesh, id, "f")
			mesh.triangles -= #mesh.faces[id].v - 2
			mesh.faces[id], mesh.kind[id] = nil, nil
			touch(mesh)
		end,
		RemoveUnused = function(self)
			local mesh = meshOf(self)
			local used = {}
			for _, face in mesh.faces do
				for _, slot in { "v", "n", "u", "c" } do
					for _, id in face[slot] do
						used[id] = true
					end
				end
			end
			local gone = {}
			for id = 1, mesh.next do
				local kind = mesh.kind[id]
				if kind and kind ~= "f" and kind ~= "b" and not used[id] then
					mesh.vertices -= if kind == "v" then 1 else 0
					mesh.kind[id], mesh.value[id] = nil, nil
					table.insert(gone, id)
				end
			end
			touch(mesh)
			return gone
		end,
		GetVertices = function(self)
			return sortedIds(meshOf(self), "v")
		end,
		GetFaces = function(self)
			return sortedIds(meshOf(self), "f")
		end,
		GetNormals = function(self)
			return sortedIds(meshOf(self), "n")
		end,
		GetUVs = function(self)
			return sortedIds(meshOf(self), "u")
		end,
		GetColors = function(self)
			return sortedIds(meshOf(self), "c")
		end,
		GetBones = function(self)
			return sortedIds(meshOf(self), "b")
		end,
		GetPosition = function(self, id)
			local mesh = meshOf(self)
			return mesh.value[need(mesh, id, "v")]
		end,
		SetPosition = function(self, id, p)
			local mesh = meshOf(self)
			mesh.value[need(mesh, id, "v")] = vector3(p)
			touch(mesh)
		end,
		GetNormal = function(self, id)
			local mesh = meshOf(self)
			return mesh.value[need(mesh, id, "n")] or nil
		end,
		SetNormal = function(self, id, normal)
			local mesh = meshOf(self)
			mesh.value[need(mesh, id, "n")] = vector3(normal)
			touch(mesh)
		end,
		ResetNormal = function(self, id)
			local mesh = meshOf(self)
			mesh.value[need(mesh, id, "n")] = false
			touch(mesh)
		end,
		GetUV = function(self, id)
			local mesh = meshOf(self)
			return mesh.value[need(mesh, id, "u")]
		end,
		SetUV = function(self, id, uv)
			local mesh = meshOf(self)
			mesh.value[need(mesh, id, "u")] = setValue.u(uv)
			touch(mesh)
		end,
		GetColor = function(self, id)
			local mesh = meshOf(self)
			return mesh.value[need(mesh, id, "c")]
		end,
		SetColor = function(self, id, color)
			local mesh = meshOf(self)
			mesh.value[need(mesh, id, "c")] = setValue.c(color)
			touch(mesh)
		end,
		GetColorAlpha = function(self, id)
			local mesh = meshOf(self)
			return mesh.alpha[need(mesh, id, "c")]
		end,
		SetColorAlpha = function(self, id, alpha: number)
			local mesh = meshOf(self)
			mesh.alpha[need(mesh, id, "c")] = alpha
			touch(mesh)
		end,
		GetFaceVertices = function(self, id)
			local mesh = meshOf(self)
			need(mesh, id, "f")
			return table.clone(mesh.faces[id].v)
		end,
		GetAdjacentVertices = function(self, id)
			return neighbours(meshOf(self), id, "v")
		end,
		GetVertexFaces = function(self, id)
			return neighbours(meshOf(self), id, "f")
		end,
		GetVertexNormals = function(self, id)
			return neighbours(meshOf(self), id, "n")
		end,
		GetVertexUVs = function(self, id)
			return neighbours(meshOf(self), id, "u")
		end,
		GetVertexColors = function(self, id)
			return neighbours(meshOf(self), id, "c")
		end,
		GetSize = function(self)
			local data = MockAssets.compile(recOf(self))
			return data.max - data.min
		end,
		GetCenter = function(self)
			local data = MockAssets.compile(recOf(self))
			return (data.max + data.min) / 2
		end,
		-- Batches
		BatchAdd = function(self, attribute, values, alphas)
			local mesh = meshOf(self)
			local kind = ATTRIBUTE[attribute.Name]
			local ids = table.create(#values)
			for i, value in values do
				if kind == "f" then
					ids[i] = addFace(mesh, value)
				elseif kind == "v" then
					ids[i] = addVertex(mesh, value)
				else
					ids[i] = add(mesh, kind, setValue[kind](value))
					if kind == "c" then
						mesh.alpha[ids[i]] = if alphas then alphas[i] else 1
					end
				end
			end
			touch(mesh)
			return ids
		end,
		BatchRemove = function(self, ids)
			for _, id in ids do
				self:RemoveFace(id)
			end
		end,
		BatchGetValues = function(self, ids)
			local mesh = meshOf(self)
			local values, alphas = {}, nil
			for i, id in ids do
				values[i] = mesh.value[id]
				if mesh.kind[id] == "c" then
					alphas = alphas or {}
					alphas[i] = mesh.alpha[id]
				end
			end
			return values, alphas
		end,
		BatchSetValues = function(self, ids, values)
			local mesh = meshOf(self)
			for i, id in ids do
				local kind = mesh.kind[id]
				if not setValue[kind] then
					error(tostring(id) .. " is not a valid id", 2)
				end
				mesh.value[id] = if values then setValue[kind](values[i]) else false
			end
			touch(mesh)
		end,
		BatchSetFaceAttributes = function(self, faceIds, lists)
			local mesh = meshOf(self)
			for i, faceId in faceIds do
				setFace(mesh, faceId, mesh.kind[lists[i][1]], lists[i])
			end
			touch(mesh)
		end,
		BatchGetFaceAttributes = function(self, attribute, faceIds)
			local mesh = meshOf(self)
			local out = {}
			for i, id in faceIds do
				out[i] = table.clone(mesh.faces[need(mesh, id, "f")][ATTRIBUTE[attribute.Name]])
			end
			return out
		end,
		-- Bones
		AddBone = function(self, bone)
			local mesh = meshOf(self)
			local id = add(mesh, "b", true)
			mesh.bones[id] = {
				name = bone.Name,
				cframe = bone.CFrame or CFrame.identity,
				parent = bone.ParentId or 0,
				virtual = bone.Virtual == true,
			}
			touch(mesh)
			return id
		end,
		GetBoneByName = function(self, name: string)
			for id, bone in meshOf(self).bones do
				if bone.name == name then
					return id
				end
			end
			error("no bone named " .. tostring(name), 2)
		end,
		GetBoneName = function(self, id)
			return meshOf(self).bones[id].name
		end,
		GetBoneCFrame = function(self, id)
			return meshOf(self).bones[id].cframe
		end,
		GetBoneParent = function(self, id)
			return meshOf(self).bones[id].parent
		end,
		SetBoneCFrame = function(self, id, cframe)
			local mesh = meshOf(self)
			mesh.bones[need(mesh, id, "b")].cframe = cframe
			touch(mesh)
		end,
		SetVertexBones = function(self, vertex, ids)
			local mesh = meshOf(self)
			if #ids > 4 then
				error("Too many bone ids provided", 2)
			end
			mesh.skin[need(mesh, vertex, "v")] = { bones = table.clone(ids), weights = {} }
			touch(mesh)
		end,
		SetVertexBoneWeights = function(self, vertex, weights)
			local mesh = meshOf(self)
			local skin = mesh.skin[need(mesh, vertex, "v")]
			if not skin or #skin.bones ~= #weights then
				error("SetVertexBones must be called first, with as many bones as weights", 2)
			end
			skin.weights = table.clone(weights)
			touch(mesh)
		end,
	}
	for word, slot in { Normal = "n", UV = "u", Color = "c" } do
		methods["SetFace" .. word .. "s"] = function(self, faceId, ids)
			local mesh = meshOf(self)
			setFace(mesh, faceId, slot, ids)
			touch(mesh)
		end
		methods["GetFace" .. word .. "s"] = function(self, faceId)
			local mesh = meshOf(self)
			return table.clone(mesh.faces[need(mesh, faceId, "f")][slot])
		end
		methods["SetVertexFace" .. word] = function(self, vertex, faceId, id)
			local mesh = meshOf(self)
			local face = mesh.faces[need(mesh, faceId, "f")]
			face[slot][assert(table.find(face.v, vertex), "the vertex is not part of the face")] =
				need(mesh, id, slot)
			touch(mesh)
		end
	end
	define("EditableMesh", { methods = methods })

	-- ── Images ──────────────────────────────────────────────────────────────────────

	local function imageOf(self)
		local rec = recOf(self)
		if rec.destroyed then
			error("The EditableImage was destroyed", 3)
		end
		rec.extra.version += 1
		return rec.extra
	end

	-- One pixel: source over what is there. Colours 0..255, alpha 0..1.
	local function put(image, x: number, y: number, r, g, b, a: number, mode: string)
		if x < 0 or y < 0 or x >= image.width or y >= image.height then
			return
		end
		local at = (y * image.width + x) * 4
		local px = image.pixels
		if mode == "Overwrite" then
			buffer.writeu8(px, at, r)
			buffer.writeu8(px, at + 1, g)
			buffer.writeu8(px, at + 2, b)
			buffer.writeu8(px, at + 3, math.round(a * 255))
			return
		end
		local dr, dg, db = buffer.readu8(px, at), buffer.readu8(px, at + 1), buffer.readu8(px, at + 2)
		local da = buffer.readu8(px, at + 3) / 255
		local or_, og, ob, oa
		if mode == "Add" then
			or_, og, ob, oa = dr + r * a, dg + g * a, db + b * a, da
		elseif mode == "Multiply" then
			or_, og, ob, oa = dr * r / 255, dg * g / 255, db * b / 255, da
		else
			if mode == "Screen" then
				r, g, b =
					255 - (255 - r) * (255 - dr) / 255,
					255 - (255 - g) * (255 - dg) / 255,
					255 - (255 - b) * (255 - db) / 255
			elseif mode == "Darken" then
				r, g, b = math.min(r, dr), math.min(g, dg), math.min(b, db)
			elseif mode == "Lighten" then
				r, g, b = math.max(r, dr), math.max(g, dg), math.max(b, db)
			end
			oa = a + da * (1 - a)
			local k = if oa > 0 then a / oa else 0
			or_, og, ob = dr + (r - dr) * k, dg + (g - dg) * k, db + (b - db) * k
		end
		buffer.writeu8(px, at, math.clamp(math.round(or_), 0, 255))
		buffer.writeu8(px, at + 1, math.clamp(math.round(og), 0, 255))
		buffer.writeu8(px, at + 2, math.clamp(math.round(ob), 0, 255))
		buffer.writeu8(px, at + 3, math.clamp(math.round(oa * 255), 0, 255))
	end

	-- Fills where cover(x, y) (0..1, at pixel centres) is above zero.
	local function shape(image, x0, y0, x1, y1, color, transparency, mode, cover)
		local r, g, b = math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255)
		local a = 1 - (transparency or 0)
		mode = if mode then mode.Name else "Overwrite"
		for y = math.max(0, math.floor(y0)), math.min(image.height - 1, math.ceil(y1)) do
			for x = math.max(0, math.floor(x0)), math.min(image.width - 1, math.ceil(x1)) do
				local c = cover(x + 0.5, y + 0.5)
				if c > 0 then
					-- A soft edge always blends, or it would cut a dark ring.
					put(
						image,
						x,
						y,
						r,
						g,
						b,
						a * c,
						if c < 1 and mode == "Overwrite" then "AlphaBlend" else mode
					)
				end
			end
		end
	end
	local function soft(antiAliasing): boolean
		return antiAliasing == nil or antiAliasing.Name ~= "Disabled"
	end

	local function sample(image, x: number, y: number, pixelated: boolean)
		local function at(ix, iy)
			if ix < 0 or iy < 0 or ix >= image.width or iy >= image.height then
				return 0, 0, 0, 0
			end
			local o = (iy * image.width + ix) * 4
			return buffer.readu8(image.pixels, o),
				buffer.readu8(image.pixels, o + 1),
				buffer.readu8(image.pixels, o + 2),
				buffer.readu8(image.pixels, o + 3) / 255
		end
		if pixelated then
			return at(math.floor(x), math.floor(y))
		end
		local fx, fy = x - 0.5, y - 0.5
		local ix, iy = math.floor(fx), math.floor(fy)
		fx -= ix
		fy -= iy
		local r, g, b, a = 0, 0, 0, 0
		for dy = 0, 1 do
			for dx = 0, 1 do
				local w = (if dx == 0 then 1 - fx else fx) * (if dy == 0 then 1 - fy else fy)
				local sr, sg, sb, sa = at(ix + dx, iy + dy)
				r += sr * sa * w
				g += sg * sa * w
				b += sb * sa * w
				a += sa * w
			end
		end
		if a <= 0 then
			return 0, 0, 0, 0
		end
		return r / a, g / a, b / a, a
	end

	define("EditableImage", {
		get = {
			Size = function(rec)
				return Vector2.new(rec.extra.width, rec.extra.height)
			end,
		},
		methods = {
			Destroy = function(self)
				local rec = recOf(self)
				if not rec.destroyed then
					rec.destroyed = true
					rec.world.livePictures -= 1
					rec.world.livePixels -= rec.extra.width * rec.extra.height
				end
			end,
			ReadPixelsBuffer = function(self, position, size)
				local image = recOf(self).extra
				local w, h = size.X, size.Y
				local out = buffer.create(w * h * 4)
				for y = 0, h - 1 do
					local from = ((position.Y + y) * image.width + position.X) * 4
					buffer.copy(out, y * w * 4, image.pixels, from, w * 4)
				end
				return out
			end,
			WritePixelsBuffer = function(self, position, size, pixels)
				local image = imageOf(self)
				local w, h = size.X, size.Y
				if buffer.len(pixels) ~= w * h * 4 then
					error("the buffer must hold Size.X * Size.Y * 4 bytes", 2)
				end
				if
					position.X < 0
					or position.Y < 0
					or position.X + w > image.width
					or position.Y + h > image.height
				then
					error("the region must lie inside the image", 2)
				end
				for y = 0, h - 1 do
					local to = ((position.Y + y) * image.width + position.X) * 4
					buffer.copy(image.pixels, to, pixels, y * w * 4, w * 4)
				end
			end,
			DrawRectangle = function(self, position, size, color, transparency, combine)
				shape(
					imageOf(self),
					position.X,
					position.Y,
					position.X + size.X - 1,
					position.Y + size.Y - 1,
					color,
					transparency,
					combine,
					function(x, y)
						return if x < position.X + size.X and y < position.Y + size.Y then 1 else 0
					end
				)
			end,
			DrawCircle = function(self, center, radius, color, transparency, combine, antiAliasing)
				local edge = soft(antiAliasing)
				shape(
					imageOf(self),
					center.X - radius - 1,
					center.Y - radius - 1,
					center.X + radius + 1,
					center.Y + radius + 1,
					color,
					transparency,
					combine,
					function(x, y)
						local d = radius - math.sqrt((x - center.X) ^ 2 + (y - center.Y) ^ 2)
						return if edge then math.clamp(d + 0.5, 0, 1) elseif d >= 0 then 1 else 0
					end
				)
			end,
			DrawLine = function(self, p1, p2, color, transparency, combine, antiAliasing)
				local edge = soft(antiAliasing)
				local dx, dy = p2.X - p1.X, p2.Y - p1.Y
				local length = math.max(dx * dx + dy * dy, 1e-9)
				shape(
					imageOf(self),
					math.min(p1.X, p2.X) - 1,
					math.min(p1.Y, p2.Y) - 1,
					math.max(p1.X, p2.X) + 1,
					math.max(p1.Y, p2.Y) + 1,
					color,
					transparency,
					combine,
					function(x, y)
						local t = math.clamp(((x - 0.5 - p1.X) * dx + (y - 0.5 - p1.Y) * dy) / length, 0, 1)
						local d = math.sqrt((x - 0.5 - p1.X - dx * t) ^ 2 + (y - 0.5 - p1.Y - dy * t) ^ 2)
						return if edge then math.clamp(1 - d, 0, 1) elseif d <= 0.5 then 1 else 0
					end
				)
			end,
			DrawImage = function(self, position, other, combine)
				local image, source = imageOf(self), recOf(other).extra
				local mode = if combine then combine.Name else "AlphaBlend"
				for y = 0, source.height - 1 do
					for x = 0, source.width - 1 do
						local r, g, b, a = sample(source, x + 0.5, y + 0.5, true)
						put(image, math.floor(position.X) + x, math.floor(position.Y) + y, r, g, b, a, mode)
					end
				end
			end,
			DrawImageTransformed = function(self, position, scale, rotation: number, other, options)
				local image, source = imageOf(self), recOf(other).extra
				options = options or {}
				local mode = if options.CombineType then options.CombineType.Name else "AlphaBlend"
				local pixelated = options.SamplingMode ~= nil and options.SamplingMode.Name == "Pixelated"
				local pivot = options.PivotPoint or Vector2.new(source.width / 2, source.height / 2)
				local cos, sin = math.cos(math.rad(rotation)), math.sin(math.rad(rotation))
				local reach = math.max(source.width, source.height)
					* math.max(math.abs(scale.X), math.abs(scale.Y))
					* 1.5
				for y = math.max(0, math.floor(position.Y - reach)), math.min(image.height - 1, math.ceil(position.Y + reach)) do
					for x = math.max(0, math.floor(position.X - reach)), math.min(image.width - 1, math.ceil(position.X + reach)) do
						local dx, dy = x + 0.5 - position.X, y + 0.5 - position.Y
						local sx = (dx * cos + dy * sin) / scale.X + pivot.X
						local sy = (-dx * sin + dy * cos) / scale.Y + pivot.Y
						if sx > -1 and sy > -1 and sx < source.width + 1 and sy < source.height + 1 then
							local r, g, b, a = sample(source, sx, sy, pixelated)
							if a > 0 then
								put(image, x, y, r, g, b, a, mode)
							end
						end
					end
				end
			end,
		},
	})

	-- ── AssetService ────────────────────────────────────────────────────────────────

	local function shapeOf(content)
		if MockAssets.isContent(content) then
			local baked = rawget(content, "_baked")
			if baked then
				return { data = baked }
			end
			local object = content.Object
			local rec = mock.records[object]
			if rec.class.Name ~= "EditableMesh" then
				error("the content is not a mesh", 3)
			end
			return { mesh = rec }
		end
		local uri = if typeof(content) == "Content" then content.Uri else content
		return { uri = uri, asset = MeshAssets[string.match(uri or "", "%d+$") or ""] }
	end

	local function sizeOf(shape)
		if shape.mesh or shape.data then
			local data = shape.data or MockAssets.compile(shape.mesh)
			return data.max - data.min
		elseif shape.asset then
			local b = shape.asset
			return Vector3.new(b[5] - b[2], b[6] - b[3], b[7] - b[4])
		end
		return Vector3.new(1, 1, 1)
	end

	define("AssetService", {
		methods = {
			CreateEditableMesh = function(self)
				local world = recOf(self).world
				if world.liveMeshes >= MockAssets.MAX_LIVE and not world.server then
					return nil
				end
				world.liveMeshes += 1
				local mesh, rec = newInstance(world, "EditableMesh")
				rec.extra = newMesh()
				return mesh
			end,
			CreateEditableImage = function(self, options)
				local size = options and options.Size or Vector2.new(512, 512)
				if size.X < 1 or size.Y < 1 or size.X > 1024 or size.Y > 1024 then
					error("EditableImage size must be between 1 and 1024 pixels", 2)
				end
				local world = recOf(self).world
				local many = math.floor(size.X) * math.floor(size.Y)
				if
					world.livePixels + many > (world.maxPixels or MockAssets.MAX_PIXELS) and not world.server
				then
					return nil
				end
				world.livePictures += 1
				world.livePixels += many
				local image, rec = newInstance(world, "EditableImage")
				rec.extra = {
					width = math.floor(size.X),
					height = math.floor(size.Y),
					pixels = buffer.create(math.floor(size.X) * math.floor(size.Y) * 4),
					version = 0,
				}
				return image
			end,
			CreateDataModelContentAsync = function(_, content)
				if not MockAssets.isContent(content) then
					error("CreateDataModelContentAsync expects Content.fromObject(...)", 2)
				end
				local object = content.Object
				local rec = mock.records[object]
				local baked
				if rec.class.Name == "EditableMesh" then
					baked = MockAssets.compile(rec) -- a finished table: later changes make a new one
				else
					local copy = buffer.create(buffer.len(rec.extra.pixels))
					buffer.copy(copy, 0, rec.extra.pixels)
					baked = { width = rec.extra.width, height = rec.extra.height, pixels = copy, version = 0 }
				end
				return roblox.Enum.CreateContentResult.Success, objectContent(nil, baked)
			end,
			-- Baked maps are refused in live games (design/engine-facts.md), so they are here.
			CreateSurfaceAppearanceAsync = function(self, maps)
				local surface, rec = newInstance(recOf(self).world, "SurfaceAppearance")
				for _, map in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap", "EmissiveMask" } do
					local content = maps[map]
					if content ~= nil then
						if not MockAssets.isContent(content) or rawget(content, "_baked") then
							error("a live game takes only Content.fromObject(EditableImage) for " .. map, 2)
						end
						rec.props[map .. "Content"] = content
					end
				end
				if maps.AlphaMode then
					rec.props.AlphaMode = maps.AlphaMode
				end
				return surface
			end,
			CreateMeshPartAsync = function(self, content, _options)
				local shape = shapeOf(content)
				local part, rec = newInstance(recOf(self).world, "MeshPart")
				rec.extra.shape = shape
				local size = sizeOf(shape)
				rec.props.Size = size
				rec.props.MeshSize = size
				if shape.uri then
					rec.props.MeshId = shape.uri
				end
				rec.props.HasSkinnedMesh = (shape.mesh ~= nil and next(shape.mesh.extra.bones) ~= nil)
					or (shape.data ~= nil and shape.data.bones ~= nil)
					or shape.asset ~= nil
				return part
			end,
		},
	})
	define("MeshPart", {
		methods = {
			ApplyMesh = function(self, other)
				local rec, from = recOf(self), recOf(other)
				rec.extra.shape = from.extra.shape
				for _, key in { "MeshSize", "MeshId", "HasSkinnedMesh" } do
					rec.props[key] = from.props[key]
				end
			end,
		},
	})
end

-- The pixels an image property shows: an EditableImage's record extra, a baked copy, or nil for a file.
function MockAssets.pixels(records, content)
	if not MockAssets.isContent(content) then
		return nil
	end
	local baked = rawget(content, "_baked")
	if baked then
		return if baked.pixels then baked else nil
	end
	local rec = records[content.Object]
	return if rec and rec.extra.pixels then rec.extra else nil
end

MockAssets.white = Color3.new(1, 1, 1)

return MockAssets
