--[[
	Bands: a body cut into slices from the feet up, for the second in which a bath changes what she is made of (Bath). Each slice is a
	mesh of its own, so the new body can come and the old one go with the water. Pure tables; Shapes and Recipes make the meshes.

		Bands.at(y, high, count) -> number                        in which slice a height lies, 1 = the feet
		Bands.groups(groups, high, count, whole) -> groups        the same for { { entries, .. } }, each with its `band`
		Bands.split(entries, high, count, whole) -> { [band] = { { part, faces, rigid } } }
		    entries = { { part = { places, .. }, faces, rigid? } }; whole(entry) = true: it stays in one piece (a face, a cloud)
		Bands.compact(part, faces) -> part                        only the corners these faces use
]]

local Bands = {}

local clamp, floor = math.clamp, math.floor

function Bands.at(y: number, high: number, count: number): number
	return clamp(floor(y / high * count) + 1, 1, count)
end

local function middle(part: any, face: { number }): number
	local places = part.places
	return (places[face[1]].Y + places[face[2]].Y + places[face[3]].Y) / 3
end

function Bands.split(
	entries: { any },
	high: number,
	count: number,
	whole: (any) -> boolean
): { [number]: { any } }
	local out: { [number]: { any } } = {}
	local function add(band: number, entry: any, faces: { any })
		local list = out[band]
		if not list then
			list = {}
			out[band] = list
		end
		table.insert(list, { part = entry.part, faces = faces, rigid = entry.rigid })
	end
	for _, entry in entries do
		local faces = entry.faces
		if #faces == 0 then
			continue
		elseif whole(entry) then
			local sum = 0
			for _, face in faces do
				sum += middle(entry.part, face)
			end
			add(Bands.at(sum / #faces, high, count), entry, faces)
		else
			local cut = {}
			for _, face in faces do
				local band = Bands.at(middle(entry.part, face), high, count)
				local list = cut[band]
				if not list then
					list = {}
					cut[band] = list
				end
				table.insert(list, face)
			end
			for band, list in cut do
				add(band, entry, list)
			end
		end
	end
	return out
end

function Bands.groups(groups: { any }, high: number, count: number, whole: (any) -> boolean): { any }
	local out = {}
	for _, group in groups do
		for band, entries in Bands.split(group.entries, high, count, whole) do
			local one = table.clone(group)
			one.entries, one.band = entries, band
			table.insert(out, one)
		end
	end
	return out
end

function Bands.compact(part: any, faces: { any }): any
	local made = table.clone(part)
	local places, normals, uvs = {}, {}, {}
	local bones, weights = part.bones and {}, part.weights and {}
	local to, list = {}, table.create(#faces)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for i, face in faces do
		local own = table.create(3)
		for c = 1, 3 do
			local v = face[c]
			local id = to[v]
			if not id then
				id = #places + 1
				to[v] = id
				local p = part.places[v]
				places[id], normals[id], uvs[id] = p, part.normals[v], part.uvs[v]
				if bones then
					bones[id], weights[id] = part.bones[v], part.weights[v]
				end
				low, high = low:Min(p), high:Max(p)
			end
			own[c] = id
		end
		list[i] = own
	end
	made.places, made.normals, made.uvs, made.faces = places, normals, uvs, list
	made.bones, made.weights, made.low, made.high = bones, weights, low, high
	return made
end

return Bands
