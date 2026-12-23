--!native
--!optimize 2
--[[
	Wear: the hero as numbers. Pieces of the body, hair and clothes are made here, get their bones, light and ink, and are
	fused into a few meshes. Pure: the same in a test, on the server and on a client. design/HERO.md has the whole plan.

		local w = Wear.new({ skin = 0xFFD9BE, main = ..., second = ..., accent = ..., glow = ..., hair = ..., tip = ... })
		w:Put(shape, options)      a finished piece                 w:Chain(options) -> chain      a row of own bones
		w:Cover(field)             the body under it is left out
		                           Nothing of her throws a shadow in the engine: with the sun behind her it would lie grey
		                           on her own face. The shade on her is drawn, the one on the ground painted (Core/Hero)
		w.hairShadow(x, y, z)      set by the hair: from the middle of the head, below 0 where the skin lies in its shade
		w.fringe                   { { points, widths } }: the shade of the locks, painted into the face
		w:Finish() -> hero         { groups = { group }, chains = { chain }, triangles }

	Put knows
	  on       nil: the shape stands in the space of the bind pose. "arm", "leg": it is cut for the right limb, hanging
	           straight down from its first joint; side = 1 right, -1 left, nil = both, the left one mirrored
	           any joint, "neck": its origin is that joint
	  pair     true: it is one half (her right one) and comes a second time mirrored
	  bind     "body" (default) by what is nearest; "half" the same for one half of a pair; "limb"; a joint = stiff; a chain; or a function of Bind
	  finish   a row of Finishes ("matt")                line    ink in studs, false = none
	  tones    { level, depth, shine, shade, tint } over those of the finish; false = none
	  calm     over that of the finish                   home    the joint its mesh travels with; pieces of one home and
	                                                             finish are one mesh
	  after    function(shape): the last touch, over the tones (a stripe of light, a pattern)
	  mesh     a word of its own: a mesh for itself (the face)   uv  function(x, y, z, nx, ny, nz) -> u, v

	A group: { key, home = joint, finish, name, vertices, normals, colours, uvs, face, faceNormal, faceColour, faceUv, bones =
	{ ids }, at = { Vector3 }, ids = { { bone } }, shares = { { share } }, centre, size, triangles }: see Fill.

	Chain { name, above = joint, points = { Vector3 } in the bind pose, stiff, damp, heavy, wind } -> the same with
	`bones` = their numbers. Bone i sits on point i and carries what lies up to point i + 1.
]]

local Shape = require(script.Parent.Shape)

local Bind = require(script.Bind)
local Brush = require(script.Brush)
local Body = require(script.Body)
local Cut = require(script.Cut)
local Field = require(script.Field)
local Face = require(script.Face)
local Figure = require(script.Figure)
local Finishes = require(script.Finishes)
local Hair = require(script.Hair)
local Head = require(script.Head)
local Lock = require(script.Lock)
local Loft = require(script.Loft)
local Patch = require(script.Patch)
local Poses = require(script.Poses)
local Skin = require(script.Skin)
local Thin = require(script.Thin)
local Sway = require(script.Sway)

type Any = any
local V3 = Vector3.new

local Wear = {
	Bind = Bind,
	Body = Body,
	Brush = Brush,
	Cut = Cut,
	Field = Field,
	Face = Face,
	Figure = Figure,
	Hair = Hair,
	Head = Head,
	Lock = Lock,
	Loft = Loft,
	Patch = Patch,
	Poses = Poses,
	Sway = Sway,
	Finishes = Finishes,
	Shape = Shape,
	Skin = Skin,
	INK = 0x241A3A,
	THIN = 0.01, -- studs the skin may move to save triangles
}

local Worker = {}
Worker.__index = Worker

-- Evened out light comes from here, nearly from above: so she is lit alike whichever way she looks. A limb turns its own
-- light with it, so it gets the direction that is above in the middle of how it is held.
local EVEN = V3(0, 0.96, -0.28)
local OF: { Vector3 } = {}
for index, joint in Figure.JOINTS do
	local side = if string.find(joint.name, "^right") then 1 else -1
	OF[index] = if string.find(joint.name, "shoulder$")
			or string.find(joint.name, "elbow$")
			or string.find(joint.name, "wrist$")
		then V3(-0.28 * side, 0.88, -0.38)
		elseif string.find(joint.name, "hip$") or string.find(joint.name, "knee$") then V3(
			0,
			0.93,
			-0.36
		)
		else EVEN
end
local JOINTS = #Figure.JOINTS

function Wear.new(colours: Any): Any
	local c = {}
	for key, value in colours or {} do
		c[key] = Shape.Colour.of(value)
	end
	return setmetatable({
		Shape = Shape,
		Field = Field,
		Skin = Skin,
		Cut = Cut,
		Bind = Bind,
		Figure = Figure,
		Hair = Hair,
		Head = Head,
		Lock = Lock,
		Loft = Loft,
		Patch = Patch,
		M = Figure.M,
		Colour = Shape.Colour,
		colours = c,
		ink = (colours :: Any).ink or Wear.INK,
		covers = {},
		pieces = {},
		inked = true,
		thin = Wear.THIN,
		soft = 0.12,
		_groups = {},
		_order = {},
		_chains = {},
		_bones = JOINTS,
		_fields = Body.fields,
		_even = table.clone(OF),
	}, Worker)
end

function Worker:Chain(options: Any): Any
	local chain = table.clone(options)
	local count = #chain.points - 1
	chain.bones = {}
	for i = 1, count do
		chain.bones[i] = self._bones + i
		-- A folded wing hangs, the outer part more than the inner one.
		local down = math.rad(8 + 6 * i)
		self._even[self._bones + i] = if chain.kind == "wing"
			then V3(-math.sin(down) * (chain.side or 1), math.cos(down), -0.15)
			else EVEN
	end
	self._bones += count
	chain.joint = chain.above or "neck"
	chain.above = Figure.INDEX[chain.joint]
	table.insert(self._chains, chain)
	return chain
end

function Worker:Cover(field: Any)
	table.insert(self.covers, field)
end

function Worker:_binding(bind: Any, limb: string?, side: number): (Any, string)
	if type(bind) == "function" then
		return bind, "waist"
	elseif type(bind) == "table" then
		return Bind.chain(bind, bind.up), bind.joint
	elseif bind == "limb" then
		return Bind.limb(limb or "arm", side, 0.5), "waist"
	elseif bind == "half" then
		return Bind.body(self._fields, side), "waist"
	elseif bind == nil or bind == "body" then
		self._body = self._body or Bind.body(self._fields)
		return self._body, "waist"
	end
	local name = if side < 0 then (string.gsub(bind, "^right", "left")) else bind
	return Bind.bone(Figure.INDEX[name]), if name == "neck" then "neck" else "waist"
end

local function small(shape: Any): boolean
	local low, high = math.huge, 0
	for _, list in { shape.x, shape.y, shape.z } do
		local a, b = math.huge, -math.huge
		for _, value in list do
			a, b = math.min(a, value), math.max(b, value)
		end
		low, high = math.min(low, b - a), math.max(high, b - a)
	end
	return high < 0.3
end

function Worker:Put(shape: Any, options: Any): Any
	options = options or {}
	if self.far and not options.uv and small(shape) then
		return shape -- a zip or a buckle is less than a point of light from there
	end
	local on = options.on
	local limb = if on == "arm" or on == "leg" then on else nil
	local finish = Finishes[options.finish or "matt"]
	assert(finish, "Wear: there is no finish called " .. tostring(options.finish))
	local line = if options.line == nil then finish.line else options.line
	local hull = if line and self.inked then self:_hull(shape, line) else nil
	if (limb or options.pair) and not options.side then
		local other = table.clone(options)
		other.side = -1
		self:_put(
			Cut.mirror(shape:Clone()),
			if hull then Cut.mirror(hull:Clone()) else nil,
			other,
			limb,
			finish
		)
		other = table.clone(options)
		other.side = 1
		return self:_put(shape, hull, other, limb, finish)
	end
	return self:_put(shape, hull, options, limb, finish)
end

local function placed(shape: Any, place: CFrame): Any
	local settled = shape._settled
	local out = Shape.new():Add(shape, place)
	if settled then
		out._settled = out.f
	end
	return out
end

function Worker:_put(shape: Any, hull: Any, options: Any, limb: string?, finish: Any): Any
	Shape.Rest()
	local on, side = options.on, options.side or 1
	if on then
		local first = if limb
			then (if side > 0 then "right" else "left") .. (if limb == "arm" then "shoulder" else "hip")
			else on
		shape = placed(shape, Figure.bind(first))
		hull = if hull then placed(hull, Figure.bind(first)) else nil
	end
	local bind, home = self:_binding(options.bind, limb, side)
	home = options.home or home
	if options.thin ~= false and self.thin > 0 then
		local much = self.thin * (options.thin or 1)
		shape = Thin.shape(shape, much, {
			bind = bind,
			soft = self.soft,
			most = if self.far then math.max(8, #shape.f // 3 * 0.3) else nil,
		})
		hull = if hull then Thin.shape(hull, much * 1.5, { bind = bind, soft = self.soft * 1.5 }) else nil
	end
	local base = if options.tones == nil then finish.tones else options.tones
	if base then
		local tones = table.clone(finish.tones or {})
		for key, value in base do
			tones[key] = value
		end
		tones.whole = self.far
		Cut.tones(shape, tones)
	end
	if options.after then
		options.after(shape)
	end
	local calm = if options.calm == nil then finish.calm else options.calm
	self:_add(shape, bind, home, options.finish or "matt", finish, calm, options)
	if hull then
		self:_add(hull, bind, home, "ink", Finishes.ink, 0, { mesh = "ink" })
	end
	table.insert(self.pieces, {
		name = options.name or options.finish or "matt",
		piece = self.piece,
		triangles = #shape.f // 3,
		ink = if hull then #hull.f // 3 else 0,
	})
	return shape
end

-- The ink: the same skin a little larger and inside out, of even thickness. All ink of the hero is a mesh of its own: it
-- throws no shadow on what it surrounds, and heroes far away do without it.
function Worker:_hull(plain: Any, line: Any): Any
	Shape.Rest()
	local even = type(line) == "number"
	local made = plain._hull and even
	if made then
		plain = plain._hull(line)
	end
	local x, y, z, f = plain.x, plain.y, plain.z, plain.f
	local nx, ny, nz
	if plain.u and (made or plain._settled) then
		nx, ny, nz = plain.u, plain.v, plain.w
	else
		nx, ny, nz = plain:Smooth()
	end
	local out = Shape.new()
	out.u, out.v, out.w = {}, {}, {}
	local kx, ky, kz
	for n = 1, #x do
		local thick = if made then 0 elseif even then line else line(x[n], y[n], z[n])
		local ax, ay, az = nx[n], ny[n], nz[n]
		if ax * ax + ay * ay + az * az < 0.01 then
			if not kx then
				kx, ky, kz = plain:Smooth()
			end
			ax, ay, az = kx[n], ky[n], kz[n]
		end
		local index = out:Vertex(x[n] + ax * thick, y[n] + ay * thick, z[n] + az * thick)
		out.u[index], out.v[index], out.w[index] = -ax, -ay, -az
	end
	for i = 1, #f, 3 do
		out:Triangle(f[i], f[i + 2], f[i + 1], self.ink, -1, -1)
	end
	out:Touch()
	out._settled = out.f
	return out
end

-- Appends a shape to the mesh of its group.
function Worker:_add(
	shape: Any,
	bind: Any,
	home: string,
	name: string,
	finish: Any,
	calm: number,
	options: Any
)
	local key = (options.mesh or name) .. " " .. home
	local group = self._groups[key]
	if not group then
		group = {
			key = key,
			name = options.mesh or name,
			finish = name,
			home = home,
			material = finish.material,
			light = finish.light,
			ink = finish.ink,
			base = options.over, -- what its picture is painted on
			transparency = finish.transparency or 0,
			reflectance = finish.reflectance or 0,
			vertices = {},
			normals = {},
			colours = {},
			uvs = { 0, 0 },
			face = {},
			faceNormal = {},
			faceColour = {},
			faceUv = {},
			ids = {},
			shares = {},
			_colour = {},
		}
		self._groups[key] = group
		table.insert(self._order, group)
	end
	local corners = shape:Corners()
	local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
	local id, nx, ny, nz = corners.id, corners.x, corners.y, corners.z
	local vertices, normals, uvs = group.vertices, group.normals, group.uvs
	local face, faceNormal, faceColour, faceUv = group.face, group.faceNormal, group.faceColour, group.faceUv
	local place, normal = table.create(#x, 0), table.create(#nx, 0)
	local even, ox, oy, oz = self._even, table.create(#x, 0), table.create(#x, 0), table.create(#x, 0)
	local out = table.create(16, 0)
	local uv, over = options.uv, options.over
	local at = #face
	local vertexCount, normalCount = #vertices // 3, #normals // 3
	for i = 1, #f do
		local n, m = f[i], id[i]
		local index = place[n]
		if index == 0 then
			vertexCount += 1
			index = vertexCount
			place[n] = index
			vertices[index * 3 - 2], vertices[index * 3 - 1], vertices[index * 3] = x[n], y[n], z[n]
			local ids, shares = Bind.pack(out, bind(x[n], y[n], z[n], out))
			group.ids[index], group.shares[index] = ids, shares
			local ex, ey, ez = 0, 0, 0
			for i, bone in ids do
				local way = even[bone]
				ex, ey, ez = ex + way.X * shares[i], ey + way.Y * shares[i], ez + way.Z * shares[i]
			end
			ox[n], oy[n], oz[n] = ex, ey, ez
		end
		local own = normal[m]
		if own == 0 then
			normalCount += 1
			own = normalCount
			normal[m] = own
			local a, b, d = nx[m], ny[m], nz[m]
			if calm > 0 then
				a, b, d = a + (ox[n] - a) * calm, b + (oy[n] - b) * calm, d + (oz[n] - d) * calm
				local size = math.max(math.sqrt(a * a + b * b + d * d), 1e-6)
				a, b, d = a / size, b / size, d / size
			end
			normals[own * 3 - 2], normals[own * 3 - 1], normals[own * 3] = a, b, d
		end
		local colour = c[i]
		local tint = group._colour[colour]
		if not tint then
			table.insert(group.colours, if over then Head.over(colour, over) else colour)
			tint = #group.colours
			group._colour[colour] = tint
		end
		face[at + i], faceNormal[at + i], faceColour[at + i] = index, own, tint
		if not uv then
			faceUv[at + i] = 1
		end
	end
	if uv then
		-- A triangle is either in the picture or not: asked with its middle.
		local known = {}
		for i = 1, #f, 3 do
			local a, b, d = f[i], f[i + 1], f[i + 2]
			local seen =
				uv((x[a] + x[b] + x[d]) / 3, (y[a] + y[b] + y[d]) / 3, (z[a] + z[b] + z[d]) / 3, true)
			for j = i, i + 2 do
				if seen then
					local n = f[j]
					local slot = known[n]
					if not slot then
						local u, v = uv(x[n], y[n], z[n])
						slot = #uvs // 2 + 1
						uvs[slot * 2 - 1], uvs[slot * 2] = u, v
						known[n] = slot
					end
					faceUv[at + j] = slot
				else
					faceUv[at + j] = 1
				end
			end
		end
	end
	Shape.Rest()
end

function Worker:Finish(): Any
	local triangles = 0
	for _, group in self._order do
		local v = group.vertices
		local ax, ay, az, bx, by, bz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
		for i = 1, #v, 3 do
			local x, y, z = v[i], v[i + 1], v[i + 2]
			ax, ay, az = math.min(ax, x), math.min(ay, y), math.min(az, z)
			bx, by, bz = math.max(bx, x), math.max(by, y), math.max(bz, z)
		end
		local mx, my, mz = (ax + bx) / 2, (ay + by) / 2, (az + bz) / 2
		for i = 1, #v, 3 do
			v[i] -= mx
			v[i + 1] -= my
			v[i + 2] -= mz
		end
		group.centre = Vector3.new(mx, my, mz)
		group.size = Vector3.new(bx - ax, by - ay, bz - az)
		group.triangles = #group.face // 3
		triangles += group.triangles
		-- The bones it needs. A mesh that hangs on its home alone needs none.
		local used, list = {}, {}
		for _, ids in group.ids do
			for _, id in ids do
				if not used[id] then
					used[id] = true
					table.insert(list, id)
				end
			end
		end
		table.sort(list)
		if #list == 1 and list[1] == Figure.INDEX[group.home] then
			list = {}
		end
		group.bones, group.at, group._colour = list, {}, nil
		for i, id in list do
			group.at[i] = self:_restOf(id)
		end
	end
	return {
		groups = self._order,
		chains = self._chains,
		triangles = triangles,
		bones = self._bones,
		pieces = self.pieces,
	}
end

-- Where a bone is in the bind pose.
function Worker:_restOf(id: number): Vector3
	if id <= JOINTS then
		return Figure.JOINTS[id].at
	end
	for _, chain in self._chains do
		local i = id - chain.bones[1] + 1
		if i >= 1 and i <= #chain.bones then
			return chain.points[i]
		end
	end
	error("Wear: there is no bone " .. id)
end

--[[
	A whole hero from a look: { colours, face = { eye, eye2, lash, brow, glow, eyes, mouth, marks }, pieces = { piece or
	id }, body = { suit, gloves, shoes }, head = { ears } }. find(id) -> piece, for looks that hold only names. far: for
	heroes of others, a sixth of the triangles and no ink.
]]
function Wear.dress(look: Any, find: ((string) -> Any)?, far: boolean?): Any
	local w = Wear.new(look.colours)
	if far then
		w.far, w.inked, w.thin, w.soft = true, false, 0.03, 0.6
	end
	w.awake = look.awake == true -- pieces may answer: feathers become light
	for _, piece in look.pieces or {} do
		if type(piece) == "string" then
			piece = (find :: any)(piece)
		end
		w.piece = piece.id
		piece.make(w, look)
	end
	w.piece = nil
	Body.make(w, look.body)
	Head.make(w, look.head)
	local hero = w:Finish()
	hero.face = table.clone(look.face or {})
	hero.face.skin, hero.face.fringe = w.colours.skin, w.fringe
	return hero
end

return Wear
