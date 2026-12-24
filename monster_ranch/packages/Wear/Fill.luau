--[[
	Fill: from the numbers of Wear to MeshParts with bones. Yields; `rest()` is called often and lets a frame pass when this
	one had its share. Works on the server and on a client (engine facts: design/HERO.md, section 3).

		Fill.part(group, rest, exact?) -> MeshPart     baked; its bones hang in it, named "b<number>", without a turn of their own.
		                                       exact: for a small picture, its paint is not made for the sun of the game
		Fill.picture(pixels, side, rest) -> content     a baked picture, RGBA
		Fill.colour(group) -> Color3           what the paint is multiplied with (Neon is dimmed)
		Fill.tone(colour, finish) -> r, g, b   a colour as it is painted into a picture that glows by itself (core/client/Hero/Live)
		Fill.lit(colour, finish) -> r, g, b    the same for a baked picture. The engine lights it like plastic, whatever the
		                                       material says: there it is painted nearly in full
		Fill.exact(colour) -> r, g, b          as it is, for a small picture (ViewportFrame): its lamp is white and mild

	A part stands where its home joint is: part.CFrame = Figure.warp(now, world, home) * CFrame.new(group.centre).
	A bone moves by Transform = CFrame.new(-at) * (home's warp):Inverse() * (its own warp) * CFrame.new(at).
]]

local AssetService = game:GetService("AssetService") :: any

local Glow = require(script.Parent.Parent.Craft.Glow)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Fill = {}

local dim: (number) -> number

local CHUNK = 900 -- things handed over at a time: about a millisecond

local function hand(count: number, rest: () -> (), add: (number, number) -> { number }): { number }
	local ids = table.create(count)
	for from = 1, count, CHUNK do
		table.move(add(from, math.min(from + CHUNK - 1, count)), 1, CHUNK, from, ids)
		rest()
	end
	return ids
end

local function vectors(numbers: { number }, a: number, b: number): { Vector3 }
	local out = table.create(b - a + 1)
	for i = a, b do
		out[i - a + 1] = Vector3.new(numbers[i * 3 - 2], numbers[i * 3 - 1], numbers[i * 3])
	end
	return out
end

--[[
	The sun of the game is stronger than 1: what is painted as pale skin or cream would burn out to white. Pale colours are
	handed over a little darker, deep ones as they are, and in the light they look as they were painted.
]]
local dimmed: { [number]: number } = {}
dim = function(value: number): number
	local share = dimmed[value]
	if not share then
		local r, g, b = value // 65536, value // 256 % 256, value % 256
		local bright = math.clamp(((0.3 * r + 0.6 * g + 0.1 * b) / 255 - 0.35) / 0.6, 0, 1)
		share = 1 - 0.14 * bright * bright * (3 - 2 * bright)
		dimmed[value] = share
	end
	return share
end

function Fill.tone(value: number, kind: string?): (number, number, number)
	-- Neon looks as painted at 0.56 and has a soft shine at 0.64 (Craft.Glow), and so does a surface with a glow map of
	-- strength 3. Between them white stays white, and what is drawn on it can be read.
	local share = (if kind == "shine" then 0.6 else Glow.PAINT) / 255
	return value // 65536 * share, value // 256 % 256 * share, value % 256 * share
end

-- The light from above is a little blue: white would look like ice and skin grey. Paint takes it out again.
function Fill.lit(value: number, kind: string?): (number, number, number)
	local r, g, b = value // 65536, value // 256 % 256, value % 256
	local share = dim(value)
	if kind == "skin" then
		share = (0.5 + share * 0.5) / 255
		return r * share, g * share * 0.965, b * share * 0.88
	end
	share /= 255
	return r * share, g * share * 0.985, b * share * 0.93
end

function Fill.exact(value: number): (number, number, number)
	return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
end

local function fill(mesh: Any, group: Any, rest: () -> (), exact: boolean?)
	-- Painted on Neon: the paint is as it is, and so is what shines by itself in every light (finish "night": white lost a
	-- seventh). Only over a picture (a face) is it made for the light: under a glowing surface it counts for nothing, and
	-- without one the engine lights the picture.
	local neon = (group.painted or group.finish == "night") and group.material == "Neon" and not group.base
	local plain = not group.light and not neon and not exact
	-- The skin of a face is in its picture, and a part with a picture does not listen to its own Color: paint does.
	local all = if group.base then dim(group.base) else nil
	local Attribute = Enum.MeshAttribute :: any
	local skin = group.base ~= nil or group.finish == "skin"
	local green, blue = if skin then 0.965 else 0.985, if skin then 0.88 else 0.93
	local vertices = hand(#group.vertices // 3, rest, function(a, b)
		return mesh:BatchAdd(Attribute.Vertex, vectors(group.vertices, a, b))
	end)
	local normals = hand(#group.normals // 3, rest, function(a, b)
		return mesh:BatchAdd(Attribute.Normal, vectors(group.normals, a, b))
	end)
	local uvs = hand(#group.uvs // 2, rest, function(a, b)
		local out = table.create(b - a + 1)
		for i = a, b do
			out[i - a + 1] = Vector2.new(group.uvs[i * 2 - 1], group.uvs[i * 2])
		end
		return mesh:BatchAdd(Attribute.UV, out)
	end)
	local colours = hand(#group.colours, rest, function(a, b)
		local out, solid = table.create(b - a + 1), table.create(b - a + 1, 1)
		for i = a, b do
			local value = group.colours[i]
			local colour = if value < 0 then Color3.new(1, 1, 1) else Shape.Colour.color3(value)
			if plain and value >= 0 then
				local share = all or dim(value)
				share = if skin then 0.5 + share * 0.5 else share
				colour = Color3.new(colour.R * share, colour.G * share * green, colour.B * share * blue)
			end
			out[i - a + 1] = colour
		end
		return mesh:BatchAdd(Attribute.Color, out, solid)
	end)
	local function corners(ids: { number }, of: { number }, a: number, b: number)
		local out = table.create(b - a + 1)
		for t = a, b do
			out[t - a + 1] = { ids[of[t * 3 - 2]], ids[of[t * 3 - 1]], ids[of[t * 3]] }
		end
		return out
	end
	hand(group.triangles, rest, function(a, b)
		local faces = mesh:BatchAdd(Attribute.Face, corners(vertices, group.face, a, b))
		mesh:BatchSetFaceAttributes(faces, corners(normals, group.faceNormal, a, b))
		mesh:BatchSetFaceAttributes(faces, corners(uvs, group.faceUv, a, b))
		mesh:BatchSetFaceAttributes(faces, corners(colours, group.faceColour, a, b))
		return faces
	end)
	if #group.bones > 0 then
		local made = {}
		for i, id in group.bones do
			made[id] = mesh:AddBone({
				Name = "b" .. id,
				CFrame = CFrame.new(group.at[i] - group.centre),
				Virtual = false,
			})
		end
		for i, vertex in vertices do
			local ids = group.ids[i]
			local own = table.create(#ids)
			for n, id in ids do
				own[n] = made[id]
			end
			mesh:SetVertexBones(vertex, own)
			mesh:SetVertexBoneWeights(vertex, group.shares[i])
			if i % 300 == 0 then
				rest()
			end
		end
	end
end

local function bake(object: Any): Any
	local result, content = AssetService:CreateDataModelContentAsync((Content :: any).fromObject(object))
	if result ~= (Enum :: any).CreateContentResult.Success then
		error("the bake gave " .. tostring(result), 0)
	end
	return content
end

function Fill.colour(group: Any): Color3
	local share = Glow.of(group.material, group.light)
	return Color3.new(share, share, share)
end

function Fill.part(group: Any, rest: () -> (), exact: boolean?): MeshPart
	local mesh = AssetService:CreateEditableMesh()
	if not mesh then
		error("no memory left for editable meshes", 0)
	end
	local fine, content = pcall(function()
		fill(mesh, group, rest, exact)
		return bake(mesh)
	end)
	mesh:Destroy()
	if not fine then
		error(content, 0)
	end
	rest()
	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
	})
	rest()
	part.Name = group.name
	part.Anchored, part.Massless = true, true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Material = (Enum.Material :: any)[group.material]
	part.Color = Fill.colour(group)
	part.Transparency, part.Reflectance = group.transparency, group.reflectance
	part.CastShadow = false
	part.Size = group.size
	for i, id in group.bones do
		local bone = Instance.new("Bone")
		bone.Name = "b" .. id
		bone.CFrame = CFrame.new(group.at[i] - group.centre)
		bone.Parent = part
	end
	return part
end

function Fill.picture(pixels: buffer, side: number, rest: () -> ()): Any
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
	rest()
	return content
end

return Fill
