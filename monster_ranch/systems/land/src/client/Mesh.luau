--!native
--!optimize 2
--[[
	Mesh: makes a part from numbers while the game runs. Nobody touches it, nothing is stopped by it, it throws no shadow.

		Mesh.make({ places, normals, paints, faces = { { a, b, c } }, low, high }, rest, skin?) -> MeshPart
		      skin = { the name of its material, how much stronger its paint has to be under it }: SmoothPlastic and 1
		      one normal and one colour for each place; low and high: its box; rest is called now and then: lets a frame pass.
		      Seen from afar it keeps every corner: the ground made simpler by the engine rises out of the real one in steps.
		      The part stands so that a place (x, y, z) of the numbers is there in the world. The numbers go in around the middle of
		      their box, as Shape.Finish does it: the engine keeps the origin of a live mesh, and the ground hung at twice its height
]]

local AssetService = game:GetService("AssetService") :: any

local PIECE = 256 -- faces at a time

local Mesh = {}

-- Stronger, as far as the colour stays the same colour: cream times 1.2 would be white.
local function stronger(paints: { Color3 }, light: number): { Color3 }
	local out = table.create(#paints)
	for i, one in paints do
		local by = math.clamp(1 / math.max(one.R, one.G, one.B, 0.01), 1, light)
		out[i] = Color3.new(one.R * by, one.G * by, one.B * by)
	end
	return out
end

function Mesh.make(it: any, rest: () -> (), skin: { any }?): MeshPart
	local mesh = AssetService:CreateEditableMesh()
	assert(mesh, "no room for a live mesh")
	-- There are about eight of them on a client: one that stays behind after an error is gone for good.
	local ok, part = pcall(Mesh._fill, mesh, it, rest, skin)
	mesh:Destroy()
	if not ok then
		error(part, 0)
	end
	return part
end

function Mesh._fill(mesh: any, it: any, rest: () -> (), skin: { any }?): MeshPart
	local Attribute = (Enum :: any).MeshAttribute
	local middle = (it.high + it.low) / 2
	local places = table.create(#it.places)
	for i, place in it.places do
		places[i] = place - middle
	end
	rest()
	local v = mesh:BatchAdd(Attribute.Vertex, places)
	rest()
	local n = mesh:BatchAdd(Attribute.Normal, it.normals)
	rest()
	local p = mesh:BatchAdd(
		Attribute.Color,
		if skin and skin[2] > 1 then stronger(it.paints, skin[2]) else it.paints,
		table.create(#it.places, 1)
	)
	rest()
	for from = 1, #it.faces, PIECE do
		local three, turned, painted = {}, {}, {}
		for i = from, math.min(from + PIECE - 1, #it.faces) do
			local t = it.faces[i]
			table.insert(three, { v[t[1]], v[t[2]], v[t[3]] })
			table.insert(turned, { n[t[1]], n[t[2]], n[t[3]] })
			table.insert(painted, { p[t[1]], p[t[2]], p[t[3]] })
		end
		local faces = mesh:BatchAdd(Attribute.Face, three)
		mesh:BatchSetFaceAttributes(faces, turned)
		mesh:BatchSetFaceAttributes(faces, painted)
		rest()
	end
	local result, content = AssetService:CreateDataModelContentAsync((Content :: any).fromObject(mesh))
	assert(result == (Enum :: any).CreateContentResult.Success, tostring(result))
	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
	})
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Material = if skin then (Enum.Material :: any)[skin[1]] else Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1)
	part.Size = (it.high - it.low):Max(Vector3.one * 0.05)
	-- as in Packages.Craft.Bake: the pivot is the origin of the mesh, the part lies around the middle of its box
	local offset = CFrame.new(middle)
	part.PivotOffset = offset:Inverse()
	part.CFrame = offset
	return part
end

return Mesh
