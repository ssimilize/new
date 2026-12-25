--!native
--[[
	Shapes: the bodies that tools/pets.py packed, made into parts. Meshes asks here for every form that has data in
	Content.pets; nothing is uploaded, all of it is built on this client, a little per frame.

		Shapes.has(line) -> boolean             there is data for this line
		Shapes.rig(line, stage) -> table?       what Rigs.luau says about a form
		Shapes.make(line, stage, far, rest, slices?) -> template      yields; rest() lets a frame pass when this one had its share;
		                                        slices: the body cut from the feet up, each piece with its `band` (Stuffs/Bands)
		    template = { parts = { piece }, frames = { picture }, picture, side, triangles, kept = { Kept }?, Destroy() }
		             kept: each picture once more for the looks (Skins); not when the body is in slices
		    piece    = { name, part, mid, size, rigid, clear, pictured, bones = { number of a rig bone } }   1 = body height
		Shapes.paint(pixels, side) -> content   a baked picture
		Shapes.raw(line, stage, far) -> data    the packed parts of a copy as Unpack.parts wants them; yields (Stuffs)
		Shapes.fetch(line, stage, far)          sends for them, so that they lie here when somebody makes her

		Shapes.Ask = fn(line, copy, from) -> { data, of }?   how to get shapes the server keeps (system bodies); yields

	A form has two copies (tools/pets.py): one for near, and a light one with few drawings on its face for far away.

	Everything that bends is one mesh with one picture ("skin"), so a pet is one skinned part and one or two stiff
	ones (her cloud); lines that glow ("volt") are a mesh of their own, in neon, and so is glass: what the rig calls
	clear = { gel = 0.88 } has one colour and that much Transparency, the goldfish behind it is seen. A mesh is baked,
	which frees the memory for editing. Where a bake loses the bones the editable mesh stays; a client holds only few of those, so
	`Shapes.Live` counts them.
]]

local AssetService = game:GetService("AssetService") :: any
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kept = require(script.Parent.Kept)
local Lines = require(script.Parent.Kit.Lines)
local Bands = require(script.Parent.Stuffs.Bands)
local Form = require(script.Parent.Stuffs.Form)
local Unpack = require(script.Parent.Unpack)

local Shapes = {}

Shapes.Live = 0 -- editable meshes that had to stay
Shapes.Bakes = nil :: boolean? -- does a baked mesh keep its bones? Found out with the first one
Shapes.Ask = nil :: ((string, string, number) -> any)?
Shapes.Fetched = 0 -- bytes that came from the server

local CHUNK = 900 -- corners or triangles handed over at a time: about a millisecond
local MOST = 1024 -- pixels, the largest picture there is
local GLOWS = { volt = true }
Shapes.BARE = { face = true, cloud = true } -- parts whose picture no look touches

-- The light a pet has of its own, by her look. The workshop, where she was painted, gives her that: cloth and hair let light
-- through, jelly is bright inside, an old film is its own lamp. Here she has one plain picture in the shade of the day, so it
-- goes into her colours. Ink stays black, and the pets of the plastic world look right as they are.
local LIFT = { plush = 1.25, fluff = 1.3, jelly = 1.4, film = 1.3, clay = 1.25, painted = 1.2, foil = 1.12 }

-- Cloth has no shine. Plaster is matt and keeps the picture; Fabric was measured almost black (design/engine-facts.md, section 8).
Shapes.CLOTH = Enum.Material.Plaster
local MATT = { plush = Shapes.CLOTH }

local function store(): any
	local content = ReplicatedStorage:FindFirstChild("Content")
	return content and content:FindFirstChild("pets")
end

function Shapes.has(line: string): boolean
	local all = store()
	local folder = all and all:FindFirstChild(line)
	return folder ~= nil and folder:FindFirstChild("Rigs") ~= nil
end

-- "name parent x y z x y z ..;" -> what the workshop's solver reads (tools/pets.py, threads)
local function bones(text: string): { any }
	local list = {}
	for row in string.gmatch(text, "[^;]+") do
		local word = string.split(row, " ")
		local function three(i: number): { number }?
			if not word[i] then
				return nil
			end
			return {
				tonumber(word[i]) :: number / 10000,
				tonumber(word[i + 1]) :: number / 10000,
				tonumber(word[i + 2]) :: number / 10000,
			}
		end
		local above = list[tonumber(word[2]) :: number]
		table.insert(list, {
			name = word[1],
			parent = above and above.name,
			at = three(3),
			tip = three(6),
			hide = three(9),
		})
	end
	return list
end

function Shapes.rig(line: string, stage: string): any
	local rig = if Shapes.has(line) then (require(store()[line].Rigs) :: any)[stage] else nil
	if rig and type(rig.bones) == "string" then
		rig.bones = bones(rig.bones)
	end
	return rig
end

local function pieces(line: string, stem: string): { any }
	local out = {}
	for _, piece in store()[line]:GetChildren() do
		if string.match(piece.Name, "^(.+)%-%d+$") == stem then
			table.insert(out, piece)
		end
	end
	return out
end

-- What came from the server lately: a coat needs the same shapes again a moment later.
local RECENT = 6
local recent: { { any } } = {}

local function ask(line: string, copy: string): buffer?
	if not Shapes.Ask then
		return nil
	end
	local key = line .. "/" .. copy
	for i, one in recent do
		if one[1] == key then
			table.insert(recent, table.remove(recent, i) :: any)
			return one[2]
		end
	end
	local list, of, size, misses = {}, 1, 0, 0
	while #list < of do
		local answer = Shapes.Ask(line, copy, #list + 1)
		if answer then
			table.insert(list, answer.data)
			of = answer.of
			size += buffer.len(answer.data)
		else
			misses += 1
			if misses > 5 then
				error("the server did not send " .. key, 0)
			end
			task.wait(0.4 * misses)
		end
	end
	local whole, at = buffer.create(size), 0
	for _, data in list do
		buffer.copy(whole, at, data)
		at += buffer.len(data)
	end
	Shapes.Fetched += size
	table.insert(recent, { key, whole })
	if #recent > RECENT then
		table.remove(recent, 1)
	end
	return whole
end

function Shapes.raw(line: string, stage: string, far: boolean): any
	local found = if far then pieces(line, stage .. "_far") else {}
	if #found == 0 then
		found = pieces(line, stage)
	end
	if #found > 0 then
		return Unpack.open(found)
	end
	local packed = ask(line, if far and stage ~= "egg" then stage .. "_far" else stage)
	if not packed then
		error("there are no shapes of " .. line .. "/" .. stage, 0)
	end
	return Unpack.inflate(packed)
end

function Shapes.fetch(line: string, stage: string, far: boolean)
	if #pieces(line, stage) == 0 then
		ask(line, if far and stage ~= "egg" then stage .. "_far" else stage)
	end
end

-- Hands over `count` things in chunks and gives all their ids.
local function hand(count: number, rest: () -> (), add: (number, number) -> { number }): { number }
	local ids = table.create(count)
	for from = 1, count, CHUNK do
		table.move(add(from, math.min(from + CHUNK - 1, count)), 1, CHUNK, from, ids)
		rest()
	end
	return ids
end

-- Several unpacked parts -> one editable mesh around its middle, and which bones it has. at: name -> { x, y, share } in
-- the picture they all have in common.
local function fill(
	mesh: any,
	list: { any },
	rig: any,
	at: any,
	rest: () -> ()
): (Vector3, Vector3, { number })
	local low, high = list[1].low, list[1].high
	for _, one in list do
		low, high = low:Min(one.low), high:Max(one.high)
	end
	local mid = (low + high) / 2
	local Attribute = Enum.MeshAttribute :: any
	local ids, used = {}, {}
	for _, one in list do
		if one.bones then
			for _, bones in one.bones do
				for _, bone in bones do
					if not ids[bone] then
						ids[bone] = true
						table.insert(used, bone)
					end
				end
			end
		end
	end
	table.sort(used)
	for _, bone in used do
		local x = rig.bones[bone]
		ids[bone] = mesh:AddBone({
			Name = x.name,
			CFrame = CFrame.new(Vector3.new(x.at[1], x.at[2], x.at[3]) - mid),
			Virtual = false,
		})
	end
	for _, one in list do
		local place = at[one.name]
		local places, normals, uvs, faces = one.places, one.normals, one.uvs, one.faces
		local count = #places
		local vertex = hand(count, rest, function(a, b)
			local out = table.create(b - a + 1)
			for i = a, b do
				out[i - a + 1] = places[i] - mid
			end
			return mesh:BatchAdd(Attribute.Vertex, out)
		end)
		local normal = hand(count, rest, function(a, b)
			return mesh:BatchAdd(Attribute.Normal, table.move(normals, a, b, 1, table.create(b - a + 1)))
		end)
		local uv = hand(count, rest, function(a, b)
			local out = table.create(b - a + 1)
			for i = a, b do
				out[i - a + 1] =
					Vector2.new(place.x + uvs[i].X * place.share, place.y + uvs[i].Y * place.share)
			end
			return mesh:BatchAdd(Attribute.UV, out)
		end)
		local function corners(of: { number }, a: number, b: number)
			local out = table.create(b - a + 1)
			for i = a, b do
				local face = faces[i]
				out[i - a + 1] = { of[face[1]], of[face[2]], of[face[3]] }
			end
			return out
		end
		hand(#faces, rest, function(a, b)
			local made = mesh:BatchAdd(Attribute.Face, corners(vertex, a, b))
			mesh:BatchSetFaceAttributes(made, corners(normal, a, b))
			mesh:BatchSetFaceAttributes(made, corners(uv, a, b))
			return made
		end)
		if one.bones then
			for i = 1, count do
				local bones = one.bones[i]
				local own = table.create(#bones)
				for n, bone in bones do
					own[n] = ids[bone]
				end
				mesh:SetVertexBones(vertex[i], own)
				mesh:SetVertexBoneWeights(vertex[i], one.weights[i])
				if i % 300 == 0 then
					rest()
				end
			end
		end
	end
	return mid, high - low, used
end

local OPTIONS = {
	CollisionFidelity = Enum.CollisionFidelity.Box,
	RenderFidelity = Enum.RenderFidelity.Automatic,
}

local function bake(object: any): any
	local result, content = AssetService:CreateDataModelContentAsync((Content :: any).fromObject(object))
	if result ~= (Enum :: any).CreateContentResult.Success then
		error("the bake gave " .. tostring(result), 0)
	end
	return content
end

-- One mesh of the pet. live: the list the editable mesh goes into when it has to stay.
local function piece(name: string, list: { any }, rig: any, at: any, live: { any }, rest: () -> ()): any
	local mesh = AssetService:CreateEditableMesh()
	if not mesh then
		error("no memory left for editable meshes", 0)
	end
	local kept = false
	local fine, result = pcall(function()
		local mid, size, bones = fill(mesh, list, rig, at, rest)
		local part
		if #bones == 0 or Shapes.Bakes ~= false then
			part = AssetService:CreateMeshPartAsync(bake(mesh), OPTIONS)
			if #bones > 0 then
				Shapes.Bakes = part.HasSkinnedMesh
				if not Shapes.Bakes then
					part:Destroy()
					part = nil
				end
			end
		end
		if not part then
			part = AssetService:CreateMeshPartAsync((Content :: any).fromObject(mesh), OPTIONS)
			kept = true
			Shapes.Live += 1
			table.insert(live, mesh)
		end
		part.Name = name
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.new(1, 1, 1)
		part.Size = size
		return { name = name, part = part, mid = mid, size = size, rigid = list[1].rigid, bones = bones }
	end)
	if not kept then
		mesh:Destroy()
	end
	if not fine then
		error(result, 0)
	end
	rest()
	return result
end

-- Every second pixel of the largest pictures: these are flat colours, nothing is lost that is seen.
local function halve(order: { any })
	local width = order[1].width
	for _, one in order do
		if one.width == width then
			local half = width // 2
			local small = buffer.create(half * half * 4)
			for y = 0, half - 1 do
				for x = 0, half - 1 do
					buffer.writeu32(
						small,
						(y * half + x) * 4,
						buffer.readu32(one.pixels, (y * 2 * width + x * 2) * 4)
					)
				end
			end
			one.pixels, one.width = small, half
		end
	end
end

-- Where each square picture lies in the common one: largest first, in rows.
local function lay(parts: { any }): (any, number)
	local order = {}
	for _, one in parts do
		if not GLOWS[one.name] and not one.clear then
			table.insert(order, one)
		end
	end
	table.sort(order, function(a, b)
		return if a.width == b.width then a.name < b.name else a.width > b.width
	end)
	local side = order[1].width
	while true do
		local at, x, y, row = {}, 0, 0, 0
		for _, one in order do
			if x + one.width > side then
				x, y, row = 0, y + row, 0
			end
			at[one.name] = { x = x, y = y, width = one.width }
			x += one.width
			row = math.max(row, one.width)
		end
		if y + row <= side then
			return at, side
		end
		side *= 2
		if side > MOST then
			halve(order)
			side = order[1].width
		end
	end
end

local function paint(pixels: buffer, side: number): any
	local image = AssetService:CreateEditableImage({ Size = Vector2.new(side, side) })
	if not image then
		error("no memory left for editable pictures", 0)
	end
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(side, side), pixels)
	local fine, content = pcall(bake, image)
	image:Destroy()
	if not fine then
		error(content, 0)
	end
	return content
end
Shapes.paint = paint

-- The middle colour of a picture: what shines has no picture of its own in the game.
local function middle(pixels: buffer): Color3
	local r, g, b, n = 0, 0, 0, 0
	for i = 0, buffer.len(pixels) - 4, 4 * 37 do
		r += buffer.readu8(pixels, i)
		g += buffer.readu8(pixels, i + 1)
		b += buffer.readu8(pixels, i + 2)
		n += 255
	end
	return Color3.new(r / n, g / n, b / n)
end

-- Where a look may touch the picture of a face (Kept.skin).
function Shapes.skin(one: any, parts: { any }, rig: any, rest: () -> ()): buffer?
	local body
	for _, other in parts do
		body = if other.name == "body" then other else body
	end
	if one.name ~= "face" or not body or not rig then
		return nil
	end
	return Kept.skin(one, body, function(bone)
		local name = rig.bones[bone].name
		return Form.isDrawing(name) or name == "tongue"
	end, rest)
end

-- The parts of a copy with all their pictures in one; at[name] = where a part's own picture lies in it, as shares.
local function open(
	line: string,
	stage: string,
	far: boolean,
	rest: () -> ()
): ({ any }, any, buffer, number, { any })
	local data = Shapes.raw(line, stage, far)
	rest()
	local kind = Lines.get(line)
	-- The fourth body is a hill of 96 studs, and one rides on it: its line is half as thick, or it is as thick as a person there.
	local thin = if stage == "4" and not far then 0.5 else 1
	local parts = Unpack.parts(data, rest, kind and LIFT[kind.look] or 1, thin)
	local rig = Shapes.rig(line, stage)
	for _, one in parts do
		one.clear = rig and rig.clear and rig.clear[one.name]
	end
	local at, side = lay(parts)
	local pixels = buffer.create(side * side * 4)
	local bare = {}
	for _, one in parts do
		local place = at[one.name]
		if place then
			local row = one.width * 4
			for y = 0, one.width - 1 do
				buffer.copy(pixels, ((place.y + y) * side + place.x) * 4, one.pixels, y * row, row)
			end
			one.pixels = nil
			if Shapes.BARE[one.name] then
				local skin = Shapes.skin(one, parts, rig, rest)
				table.insert(bare, { x = place.x, y = place.y, side = place.width, skin = skin })
			end
			place.x, place.y, place.share = place.x / side, place.y / side, place.width / side
			rest()
		else
			at[one.name] = { x = 0, y = 0, share = 1 }
			one.tint = middle(one.pixels)
		end
	end
	return parts, at, pixels, side, bare
end

-- What stays in one piece when a body is cut.
local function whole(entry: any): boolean
	return entry.rigid or entry.part.name == "face"
end

function Shapes.make(line: string, stage: string, far: boolean, rest: () -> (), slices: number?): any
	local rig = Shapes.rig(line, stage)
	assert(rig, "Critters: there is no packed body " .. line .. "/" .. stage)
	local parts, at, pixels, side, bare = open(line, stage, far, rest)
	local template: any = { parts = {}, side = side, triangles = 0, live = {} }
	local kind = Lines.get(line)
	local matt = kind and MATT[kind.look]
	local groups: { { any } } = { {} }
	for _, one in parts do
		template.triangles += one.triangles
		if one.rigid or GLOWS[one.name] or one.clear then
			table.insert(groups, { one })
		else
			table.insert(groups[1], one)
		end
	end
	function template.Destroy()
		for _, one in template.parts do
			one.part:Destroy()
		end
		for _, mesh in template.live do
			mesh:Destroy()
			Shapes.Live -= 1
		end
		table.clear(template.live)
	end
	local fine, problem = pcall(function()
		template.picture = paint(pixels, side)
		template.frames = { template.picture }
		rest()
		if not slices then
			local most = if far then Kept.Most.far else Kept.Most.near
			template.kept = { Kept.new(pixels, side, bare, most, rest) }
		end
		template.high = rig.bodyHigh and rig.bodyHigh[2] or 1
		local function add(group: { any }, name: string, band: number?)
			if #group > 0 then
				local one = piece(name, group, rig, at, template.live, rest)
				one.band = band
				table.insert(template.parts, one)
				if GLOWS[name] then
					one.part.Material = Enum.Material.Neon
					one.tint = group[1].tint
				elseif group[1].clear then
					one.clear = group[1].clear
					one.part.Color, one.part.Transparency = group[1].tint, one.clear
					one.part.CastShadow = false
				else
					one.part.TextureContent, one.pictured = template.picture, true
					one.part.Material = matt or one.part.Material
				end
			end
		end
		for _, group in groups do
			local name = if group == groups[1] then "skin" else group[1].name
			if slices then
				local entries = {}
				for _, one in group do
					table.insert(entries, { part = one, faces = one.faces, rigid = one.rigid })
				end
				for band, list in Bands.split(entries, template.high, slices, whole) do
					local cut = {}
					for _, entry in list do
						table.insert(cut, Bands.compact(entry.part, entry.faces))
					end
					rest()
					add(cut, name, band)
				end
			else
				add(group, name)
			end
		end
	end)
	if not fine then
		template.Destroy()
		error(problem, 0)
	end
	return template
end

return Shapes
