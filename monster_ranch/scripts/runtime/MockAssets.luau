--[[
	MockAssets: meshes and images made at run time, for RobloxMock.

	AssetService:CreateEditableMesh / CreateEditableImage and what they return remember everything that was
	built, so a picture can be drawn from it. CreateDataModelContentAsync bakes a copy that no later change
	reaches (bones and weights go with it: measured in Studio, 23 Dec 2026), CreateMeshPartAsync makes the part.

	records[part].extra.shape is what a MeshPart shows: { mesh = the EditableMesh's record } while it is live, or
	{ data = compiled } once baked. MockAssets.compile(record) gives the triangles:
	  { corners, positions, normals, uvs, colors (buffers, one entry a corner), min, max, skin?, bones? }
	or, after MockAssets.put(store, compiled), `at` = the places in the store instead of the buffers.
	An EditableImage's record keeps extra.width, extra.height and extra.pixels (RGBA).

	Limits the engine has and the mock keeps: 60,000 vertices, 20,000 triangles, 1024 × 1024 pixels, and on a client
	only MAX_LIVE meshes that were not baked or destroyed (the next CreateEditableMesh returns nil).
	Not done: FACS, IK, DrawImageProjected.
]]

local roblox = require("@lune/roblox")
local Heap = require("./Heap")
local MeshAssets = require("./MeshAssets")
local MockEncoding = require("./MockEncoding")

local Vector2, Vector3, Color3 = roblox.Vector2, roblox.Vector3, roblox.Color3
local CFrame = require("./FixedCFrame")

local MockAssets = {}

-- Do baked meshes and pictures keep their triangles and pixels? Only a dump looks at them (scripts/lib/scene_dump), and no game
-- code can read them back: the worker says no, and a spec that loads scene_dump says yes again.
MockAssets.Keep = true
-- Where a scene puts what is baked, at once: { put = function(self, data: buffer): number }. Then none of it stays in memory.
MockAssets.Store = nil :: any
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

-- extra of an EditableMesh. A body has tens of thousands of corners and faces, so nothing of them is a table: ids are numbers of
-- one row, each with ROW bytes in `row`, a face and the bones of a vertex have a place of their own.
--   row    kind (0 = nothing, removed), at VALUE what it holds: 3 f32 (place, normal, colour), 2 f32 (UV), the number of its
--          place in `face`; at FIRST, for a vertex: the normal, UV and colour it got first, which later faces use again
--   face   4 slots (vertex, normal, UV, colour) of 4 ids each, 0 = none
--   skin   how many bones, how many weights, 4 ids, 4 weights
local ROW, VALUE, COUNT, FIRST, SKIN = 32, 4, 1, 16, 28
local FACE, HANDS = 64, 56
local VERTEX, NORMAL, AUTOMATIC, UV, COLOR, FACET, BONE = 1, 2, 3, 4, 5, 6, 7
local readu8, writeu8, readu32, writeu32 = buffer.readu8, buffer.writeu8, buffer.readu32, buffer.writeu32
local readf32, writef32 = buffer.readf32, buffer.writef32

local function newMesh()
	return {
		next = 0,
		row = buffer.create(ROW * 64),
		face = buffer.create(FACE * 16),
		faces = 0, -- places used in `face`
		skin = buffer.create(0),
		hands = 0, -- places used in `skin`
		alpha = {}, -- colour id -> 0..1, when it is not 1
		bones = {}, -- [id] = { name, cframe, parent, virtual }
		vertices = 0,
		triangles = 0,
		version = 0,
	}
end

-- Buffers of meshes that are gone, two of a size: a body after the other is built, and each would grow its own from nothing.
local spare: { [number]: { buffer } } = {}
local function release(data: buffer)
	local size = buffer.len(data)
	local list = spare[size] or {}
	spare[size] = list
	if #list < 2 and size > 0 then
		table.insert(list, data)
	end
end

-- The buffer, twice as large when `size` bytes do not fit.
local function grown(data: buffer, size: number): buffer
	local length = buffer.len(data)
	if size <= length then
		return data
	end
	size = math.max(size, length * 2)
	local out = spare[size] and table.remove(spare[size])
	if out then
		buffer.fill(out, length, 0)
	else
		out = buffer.create(size)
	end
	buffer.copy(out, 0, data)
	release(data)
	return out
end

-- What an id is; an automatic normal is a normal too.
local function kindOf(mesh, id): number
	if type(id) ~= "number" or id < 1 or id > mesh.next or id % 1 ~= 0 then
		return 0
	end
	local kind = readu8(mesh.row, id * ROW - ROW)
	return if kind == AUTOMATIC then NORMAL else kind
end

local function vectorAt(row: buffer, id: number)
	local at = id * ROW - ROW + VALUE
	return Vector3.new(readf32(row, at), readf32(row, at + 4), readf32(row, at + 8))
end

local function sortedIds(mesh, kind: number)
	local out = {}
	for id = 1, mesh.next do
		if kindOf(mesh, id) == kind then
			table.insert(out, id)
		end
	end
	return out
end

local function bonesOf(mesh, ids: { number }): { any }?
	local bones = {}
	for i, id in ids do
		bones[i] = { name = mesh.bones[id].name, cframe = mesh.bones[id].cframe }
	end
	return if #ids > 0 then bones else nil
end

-- What compile gives without triangles: the box and the bones.
local function outline(mesh, boneIds: { number }, corners: number)
	local row, face = mesh.row, mesh.face
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	local met = buffer.create(mesh.next + 1)
	for id = 1, mesh.next do
		if readu8(row, id * ROW - ROW) == FACET then
			local f = readu32(row, id * ROW - ROW + VALUE) * FACE
			for i = 0, readu8(row, id * ROW - ROW + COUNT) - 1 do
				local v = readu32(face, f + i * 4)
				if readu8(met, v) == 0 then
					writeu8(met, v, 1)
					local place = vectorAt(row, v)
					low, high = low:Min(place), high:Max(place)
				end
			end
		end
	end
	mesh.compiled = {
		version = mesh.version,
		corners = corners,
		min = if corners > 0 then low else Vector3.zero,
		max = if corners > 0 then high else Vector3.zero,
		bones = bonesOf(mesh, boneIds),
	}
	return mesh.compiled
end

-- Hands the triangles to a store and lets go of them.
function MockAssets.put(store, data)
	data.at = {
		p = store:put(data.positions),
		nr = store:put(data.normals),
		uv = store:put(data.uvs),
		c = store:put(data.colors),
		sk = data.skin and store:put(data.skin),
	}
	data.positions, data.normals, data.uvs, data.colors, data.skin = nil, nil, nil, nil, nil
end

function MockAssets.compile(rec)
	local mesh = rec.extra
	local known = mesh.compiled
	if known and known.version == mesh.version and (known.positions or known.at or not MockAssets.Keep) then
		return known
	end
	local row, face, alphas = mesh.row, mesh.face, mesh.alpha
	-- Automatic normals: every face adds its own, weighted by its area, to the ids at its corners.
	local automatic = {}
	local corners = 0
	local boneIds, boneIndex = {}, {}
	for id = 1, mesh.next do
		local kind = readu8(row, id * ROW - ROW)
		if kind == FACET then
			local many = readu8(row, id * ROW - ROW + COUNT)
			local f = readu32(row, id * ROW - ROW + VALUE) * FACE
			corners += (many - 2) * 3
			for t = 3, many do
				local cross
				for turn = 1, 3 do
					local i = if turn == 1 then 1 elseif turn == 2 then t - 1 else t
					local n = readu32(face, f + 12 + i * 4)
					if n ~= 0 and readu8(row, n * ROW - ROW) == AUTOMATIC then
						if not cross then
							local a = vectorAt(row, readu32(face, f))
							local b = vectorAt(row, readu32(face, f + t * 4 - 8))
							cross = (b - a):Cross(vectorAt(row, readu32(face, f + t * 4 - 4)) - a)
						end
						automatic[n] = (automatic[n] or Vector3.zero) + cross
					end
				end
			end
		elseif kind == BONE then
			table.insert(boneIds, id)
			boneIndex[id] = #boneIds - 1
		end
	end
	for n, sum in automatic do
		automatic[n] = if sum.Magnitude > 0 then sum.Unit else Vector3.yAxis
	end
	if not MockAssets.Keep then
		return outline(mesh, boneIds, corners)
	end
	local positions, normals = buffer.create(corners * 12), buffer.create(corners * 12)
	local uvs, colors = buffer.create(corners * 8), buffer.create(corners * 4)
	local skin = if #boneIds > 0 then buffer.create(corners * 8) else nil
	local lx, ly, lz, hx, hy, hz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	local seeThrough = false
	local at = 0
	local function byte(share: number): number
		return math.clamp(math.round(share * 255), 0, 255)
	end
	for id = 1, mesh.next do
		if readu8(row, id * ROW - ROW) ~= FACET then
			continue
		end
		local f = readu32(row, id * ROW - ROW + VALUE) * FACE
		for t = 3, readu8(row, id * ROW - ROW + COUNT) do
			for turn = 1, 3 do
				local i = if turn == 1 then 0 elseif turn == 2 then t - 2 else t - 1
				local v = readu32(face, f + i * 4) * ROW - ROW
				local px, py, pz =
					readf32(row, v + VALUE), readf32(row, v + VALUE + 4), readf32(row, v + VALUE + 8)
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
				local normal = readu32(face, f + 16 + i * 4)
				local n = normal * ROW - ROW
				if normal ~= 0 and readu8(row, n) == NORMAL then
					buffer.copy(normals, at * 12, row, n + VALUE, 12)
				else
					local own = automatic[normal] or Vector3.yAxis
					writef32(normals, at * 12, own.X)
					writef32(normals, at * 12 + 4, own.Y)
					writef32(normals, at * 12 + 8, own.Z)
				end
				local uv = readu32(face, f + 32 + i * 4)
				if uv ~= 0 and readu8(row, uv * ROW - ROW) ~= 0 then
					buffer.copy(uvs, at * 8, row, uv * ROW - ROW + VALUE, 8)
				end
				local color = readu32(face, f + 48 + i * 4)
				local c = color * ROW - ROW
				if color ~= 0 and readu8(row, c) ~= 0 then
					local alpha = alphas[color] or 1
					seeThrough = seeThrough or alpha < 1
					writeu8(colors, at * 4, byte(readf32(row, c + VALUE)))
					writeu8(colors, at * 4 + 1, byte(readf32(row, c + VALUE + 4)))
					writeu8(colors, at * 4 + 2, byte(readf32(row, c + VALUE + 8)))
					writeu8(colors, at * 4 + 3, byte(alpha))
				else
					writeu32(colors, at * 4, 0xFFFFFFFF)
				end
				local hands = if skin then readu32(row, v + SKIN) else 0
				if skin and hands ~= 0 then
					local from = (hands - 1) * HANDS
					for k = 0, math.min(readu32(mesh.skin, from), readu32(mesh.skin, from + 4)) - 1 do
						writeu8(skin, at * 8 + k, boneIndex[readu32(mesh.skin, from + 8 + k * 4)] or 0)
						writeu8(skin, at * 8 + k + 4, byte(buffer.readf64(mesh.skin, from + 24 + k * 8)))
					end
				end
				at += 1
			end
		end
	end
	if corners == 0 then
		lx, ly, lz, hx, hy, hz = 0, 0, 0, 0, 0, 0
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
		bones = bonesOf(mesh, boneIds),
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
	local function add(mesh, kind: number, x: number?, y: number?, z: number?): number
		mesh.next += 1
		local id = mesh.next
		mesh.row = grown(mesh.row, id * ROW)
		local at = id * ROW - ROW
		writeu8(mesh.row, at, kind)
		if x then
			writef32(mesh.row, at + VALUE, x)
			writef32(mesh.row, at + VALUE + 4, y :: number)
			writef32(mesh.row, at + VALUE + 8, z or 0)
		end
		return id
	end
	local NAMES = { "vertex", "normal", "normal", "UV", "color", "face", "bone" }
	local function need(mesh, id, kind: number)
		if kindOf(mesh, id) ~= kind then
			error(string.format("%s is not a valid %s id", tostring(id), NAMES[kind]), 3)
		end
		return id
	end
	-- Three numbers out of what a kind of id takes.
	local function parts(kind: number, value): (number, number, number)
		local want = if kind == UV then "Vector2" elseif kind == COLOR then "Color3" else "Vector3"
		if typeof(value) ~= want then
			error(want .. " expected, got " .. typeof(value), 4)
		end
		if kind == UV then
			return value.X, value.Y, 0
		elseif kind == COLOR then
			return value.R, value.G, value.B
		end
		return value.X, value.Y, value.Z
	end
	local function set(mesh, id: number, value)
		local at = id * ROW - ROW
		local kind = readu8(mesh.row, at)
		local x, y, z = parts(kind, value)
		writef32(mesh.row, at + VALUE, x)
		writef32(mesh.row, at + VALUE + 4, y)
		writef32(mesh.row, at + VALUE + 8, z)
		if kind == AUTOMATIC then
			writeu8(mesh.row, at, NORMAL)
		end
	end
	local function reset(mesh, id: number) -- a normal that is worked out again
		if kindOf(mesh, id) == NORMAL then
			writeu8(mesh.row, id * ROW - ROW, AUTOMATIC)
		end
	end
	local function get(mesh, id): any
		local kind = if kindOf(mesh, id) == 0 then 0 else readu8(mesh.row, id * ROW - ROW)
		if kind == VERTEX or kind == NORMAL then
			return vectorAt(mesh.row, id)
		elseif kind == AUTOMATIC then
			return false
		elseif kind == UV or kind == COLOR then
			local at = id * ROW - ROW + VALUE
			local x, y, z = readf32(mesh.row, at), readf32(mesh.row, at + 4), readf32(mesh.row, at + 8)
			return if kind == UV then Vector2.new(x, y) else Color3.new(x, y, z)
		end
		return if kind == 0 then nil else true
	end
	local function addVertex(mesh, p)
		if mesh.vertices >= 60000 then
			error("EditableMesh cannot have more than 60000 vertices", 3)
		end
		mesh.vertices += 1
		return add(mesh, VERTEX, parts(VERTEX, p))
	end
	-- Slots of a face: where its four ids lie. FIRST has the same order without the vertices.
	local SLOT = { [VERTEX] = 0, [NORMAL] = 16, [UV] = 32, [COLOR] = 48 }
	local function placeOf(mesh, id: number): (number, number) -- of a face: where it lies, how many corners
		local at = id * ROW - ROW
		return readu32(mesh.row, at + VALUE) * FACE, readu8(mesh.row, at + COUNT)
	end
	local function slotOf(mesh, id: number, kind: number): { number }
		local at, many = placeOf(mesh, id)
		local out = {}
		for i = 1, many do
			local one = readu32(mesh.face, at + SLOT[kind] + i * 4 - 4)
			out[i] = if one ~= 0 then one else nil
		end
		return out
	end
	local function addFace(mesh, ids)
		if #ids ~= 3 and #ids ~= 4 then
			error("AddFace takes 3 or 4 vertex ids", 3)
		end
		mesh.triangles += #ids - 2
		if mesh.triangles > 20000 then
			error("EditableMesh cannot have more than 20000 triangles", 3)
		end
		local place = mesh.faces
		mesh.faces += 1
		mesh.face = grown(mesh.face, mesh.faces * FACE)
		for i, vertex in ids do
			local first = need(mesh, vertex, VERTEX) * ROW - ROW + FIRST
			if readu32(mesh.row, first) == 0 then
				local normal = add(mesh, AUTOMATIC) -- may move `row`
				writeu32(mesh.row, first, normal)
			end
			local at = place * FACE + i * 4 - 4
			writeu32(mesh.face, at, vertex)
			for slot = 0, 2 do
				writeu32(mesh.face, at + 16 + slot * 16, readu32(mesh.row, first + slot * 4))
			end
		end
		local id = add(mesh, FACET)
		writeu8(mesh.row, id * ROW - ROW + COUNT, #ids)
		writeu32(mesh.row, id * ROW - ROW + VALUE, place)
		return id
	end
	local function setFace(mesh, faceId, kind: number, ids)
		need(mesh, faceId, FACET)
		local place, many = placeOf(mesh, faceId)
		if type(ids) ~= "table" or #ids ~= many then
			error(string.format("expected %d ids for this face", many), 3)
		end
		local slot = SLOT[kind]
		for i, id in ids do
			need(mesh, id, kind)
			writeu32(mesh.face, place + slot + i * 4 - 4, id)
			if slot > 0 then
				local first = readu32(mesh.face, place + i * 4 - 4) * ROW - ROW + FIRST + slot // 4 - 4
				if kind ~= NORMAL or get(mesh, readu32(mesh.row, first)) == false then
					writeu32(mesh.row, first, id)
				end
			end
		end
	end
	local function neighbours(mesh, vertex, want: number)
		local seen, out = {}, {}
		for _, id in sortedIds(mesh, FACET) do
			local corners = slotOf(mesh, id, VERTEX)
			local i = table.find(corners, vertex)
			if i then
				local list = if want == FACET
					then { id }
					elseif want == VERTEX then corners
					else { slotOf(mesh, id, want)[i] }
				for _, one in list do
					if not seen[one] and one ~= vertex then
						seen[one] = true
						table.insert(out, one)
					end
				end
			end
		end
		return out
	end

	local ATTRIBUTE = { Vertex = VERTEX, Normal = NORMAL, UV = UV, Color = COLOR, Face = FACET }

	local methods = {
		Destroy = function(self)
			local rec = recOf(self)
			if not rec.destroyed then
				rec.destroyed = true
				rec.world.liveMeshes -= 1
				local mesh = rec.extra
				if not mesh.shown then -- nobody can ask for it any more
					release(mesh.row)
					release(mesh.face)
					release(mesh.skin)
					mesh.row, mesh.face, mesh.skin = nil, nil, nil
				end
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
			return if normal then add(mesh, NORMAL, parts(NORMAL, normal)) else add(mesh, AUTOMATIC)
		end,
		AddUV = function(self, uv)
			return add(meshOf(self), UV, parts(UV, uv))
		end,
		AddColor = function(self, color, alpha: number)
			local mesh = meshOf(self)
			if type(alpha) ~= "number" then
				error("AddColor(color: Color3, alpha: number)", 2)
			end
			local id = add(mesh, COLOR, parts(COLOR, color))
			mesh.alpha[id] = if alpha ~= 1 then alpha else nil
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
			need(mesh, id, FACET)
			mesh.triangles -= select(2, placeOf(mesh, id)) - 2
			writeu8(mesh.row, id * ROW - ROW, 0)
			touch(mesh)
		end,
		RemoveUnused = function(self)
			local mesh = meshOf(self)
			local used = {}
			for _, id in sortedIds(mesh, FACET) do
				local at = placeOf(mesh, id)
				for i = 0, FACE - 4, 4 do
					used[readu32(mesh.face, at + i)] = true
				end
			end
			local gone = {}
			for id = 1, mesh.next do
				local kind = kindOf(mesh, id)
				if kind ~= 0 and kind ~= FACET and kind ~= BONE and not used[id] then
					mesh.vertices -= if kind == VERTEX then 1 else 0
					writeu8(mesh.row, id * ROW - ROW, 0)
					table.insert(gone, id)
				end
			end
			touch(mesh)
			return gone
		end,
		GetVertices = function(self)
			return sortedIds(meshOf(self), VERTEX)
		end,
		GetFaces = function(self)
			return sortedIds(meshOf(self), FACET)
		end,
		GetNormals = function(self)
			return sortedIds(meshOf(self), NORMAL)
		end,
		GetUVs = function(self)
			return sortedIds(meshOf(self), UV)
		end,
		GetColors = function(self)
			return sortedIds(meshOf(self), COLOR)
		end,
		GetBones = function(self)
			return sortedIds(meshOf(self), BONE)
		end,
		GetPosition = function(self, id)
			local mesh = meshOf(self)
			return get(mesh, need(mesh, id, VERTEX))
		end,
		SetPosition = function(self, id, p)
			local mesh = meshOf(self)
			set(mesh, need(mesh, id, VERTEX), p)
			touch(mesh)
		end,
		GetNormal = function(self, id)
			local mesh = meshOf(self)
			return get(mesh, need(mesh, id, NORMAL)) or nil
		end,
		SetNormal = function(self, id, normal)
			local mesh = meshOf(self)
			set(mesh, need(mesh, id, NORMAL), normal)
			touch(mesh)
		end,
		ResetNormal = function(self, id)
			local mesh = meshOf(self)
			reset(mesh, need(mesh, id, NORMAL))
			touch(mesh)
		end,
		GetUV = function(self, id)
			local mesh = meshOf(self)
			return get(mesh, need(mesh, id, UV))
		end,
		SetUV = function(self, id, uv)
			local mesh = meshOf(self)
			set(mesh, need(mesh, id, UV), uv)
			touch(mesh)
		end,
		GetColor = function(self, id)
			local mesh = meshOf(self)
			return get(mesh, need(mesh, id, COLOR))
		end,
		SetColor = function(self, id, color)
			local mesh = meshOf(self)
			set(mesh, need(mesh, id, COLOR), color)
			touch(mesh)
		end,
		GetColorAlpha = function(self, id)
			local mesh = meshOf(self)
			return mesh.alpha[need(mesh, id, COLOR)] or 1
		end,
		SetColorAlpha = function(self, id, alpha: number)
			local mesh = meshOf(self)
			need(mesh, id, COLOR)
			mesh.alpha[id] = if alpha ~= 1 then alpha else nil
			touch(mesh)
		end,
		GetFaceVertices = function(self, id)
			local mesh = meshOf(self)
			return slotOf(mesh, need(mesh, id, FACET), VERTEX)
		end,
		GetAdjacentVertices = function(self, id)
			return neighbours(meshOf(self), id, VERTEX)
		end,
		GetVertexFaces = function(self, id)
			return neighbours(meshOf(self), id, FACET)
		end,
		GetVertexNormals = function(self, id)
			return neighbours(meshOf(self), id, NORMAL)
		end,
		GetVertexUVs = function(self, id)
			return neighbours(meshOf(self), id, UV)
		end,
		GetVertexColors = function(self, id)
			return neighbours(meshOf(self), id, COLOR)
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
			for i, one in values do
				if kind == FACET then
					ids[i] = addFace(mesh, one)
				elseif kind == VERTEX then
					ids[i] = addVertex(mesh, one)
				else
					ids[i] = add(mesh, kind, parts(kind, one))
					if alphas and kind == COLOR and alphas[i] ~= 1 then
						mesh.alpha[ids[i]] = alphas[i]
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
				values[i] = get(mesh, id)
				if kindOf(mesh, id) == COLOR then
					alphas = alphas or {}
					alphas[i] = mesh.alpha[id] or 1
				end
			end
			return values, alphas
		end,
		BatchSetValues = function(self, ids, values)
			local mesh = meshOf(self)
			for i, id in ids do
				if not SLOT[kindOf(mesh, id)] then
					error(tostring(id) .. " is not a valid id", 2)
				end
				if values then
					set(mesh, id, values[i])
				else
					reset(mesh, id)
				end
			end
			touch(mesh)
		end,
		BatchSetFaceAttributes = function(self, faceIds, lists)
			local mesh = meshOf(self)
			for i, faceId in faceIds do
				setFace(mesh, faceId, kindOf(mesh, lists[i][1]), lists[i])
			end
			touch(mesh)
		end,
		BatchGetFaceAttributes = function(self, attribute, faceIds)
			local mesh = meshOf(self)
			local out = {}
			for i, id in faceIds do
				out[i] = slotOf(mesh, need(mesh, id, FACET), ATTRIBUTE[attribute.Name])
			end
			return out
		end,
		-- Bones
		AddBone = function(self, bone)
			local mesh = meshOf(self)
			local id = add(mesh, BONE)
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
			mesh.bones[need(mesh, id, BONE)].cframe = cframe
			touch(mesh)
		end,
		SetVertexBones = function(self, vertex, ids)
			local mesh = meshOf(self)
			if #ids > 4 then
				error("Too many bone ids provided", 2)
			end
			local at = need(mesh, vertex, VERTEX) * ROW - ROW + SKIN
			if readu32(mesh.row, at) == 0 then
				mesh.hands += 1
				mesh.skin = grown(mesh.skin, mesh.hands * HANDS)
				writeu32(mesh.row, at, mesh.hands)
			end
			local from = (readu32(mesh.row, at) - 1) * HANDS
			writeu32(mesh.skin, from, #ids)
			writeu32(mesh.skin, from + 4, 0)
			for k, id in ids do
				writeu32(mesh.skin, from + 4 + k * 4, id)
			end
			touch(mesh)
		end,
		SetVertexBoneWeights = function(self, vertex, weights)
			local mesh = meshOf(self)
			local hands = readu32(mesh.row, need(mesh, vertex, VERTEX) * ROW - ROW + SKIN)
			local from = (hands - 1) * HANDS
			if hands == 0 or readu32(mesh.skin, from) ~= #weights then
				error("SetVertexBones must be called first, with as many bones as weights", 2)
			end
			writeu32(mesh.skin, from + 4, #weights)
			for k, weight in weights do
				buffer.writef64(mesh.skin, from + 16 + k * 8, weight)
			end
			touch(mesh)
		end,
	}
	for word, kind in { Normal = NORMAL, UV = UV, Color = COLOR } do
		methods["SetFace" .. word .. "s"] = function(self, faceId, ids)
			local mesh = meshOf(self)
			setFace(mesh, faceId, kind, ids)
			touch(mesh)
		end
		methods["GetFace" .. word .. "s"] = function(self, faceId)
			local mesh = meshOf(self)
			return slotOf(mesh, need(mesh, faceId, FACET), kind)
		end
		methods["SetVertexFace" .. word] = function(self, vertex, faceId, id)
			local mesh = meshOf(self)
			local corners = slotOf(mesh, need(mesh, faceId, FACET), VERTEX)
			local i = assert(table.find(corners, vertex), "the vertex is not part of the face")
			writeu32(mesh.face, placeOf(mesh, faceId) + SLOT[kind] + i * 4 - 4, need(mesh, id, kind))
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
				Heap.Pace()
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
				Heap.Pace()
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
			rec.extra.shown = true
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
				Heap.Pace()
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
				Heap.Pace()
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
				Heap.Pace()
				if not MockAssets.isContent(content) then
					error("CreateDataModelContentAsync expects Content.fromObject(...)", 2)
				end
				local object = content.Object
				local rec = mock.records[object]
				local baked
				if rec.class.Name == "EditableMesh" then
					baked = MockAssets.compile(rec) -- a finished table: later changes make a new one
					if MockAssets.Store and not baked.at then
						MockAssets.put(MockAssets.Store, baked)
					end
				else
					local copy = nil
					if MockAssets.Keep then
						copy = buffer.create(buffer.len(rec.extra.pixels))
						buffer.copy(copy, 0, rec.extra.pixels)
					end
					baked = {
						width = rec.extra.width,
						height = rec.extra.height,
						pixels = copy,
						version = 0,
						baked = true,
					}
					if MockAssets.Store then
						baked.at, baked.pixels = MockAssets.Store:put(copy), nil
					end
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
		return if baked.width then baked else nil
	end
	local rec = records[content.Object]
	return if rec and rec.extra.pixels then rec.extra else nil
end

MockAssets.white = Color3.new(1, 1, 1)

return MockAssets
