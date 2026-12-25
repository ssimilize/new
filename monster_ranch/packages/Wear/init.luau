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
		w:Make(piece, look)        a piece of clothing (systems/hero*/src/shared/Wear/<slot>/<id>), as the game makes it
		w:Spot(name, on, at, bone?)      a place an effect of this piece holds on to: the tip of a lock, the wick of a candle.
		                           on: a joint or a chain (its last bone, or that one), at: in the bind pose. A piece says what
		                           lives there: live = { budget, start, step, stop }, an effect as those of hero:Effect
		                           (core/client/Hero/Kit: kit:Where(spot)). hero.spots, hero.lives
		w:Finish() -> hero         { groups = { group }, chains = { chain }, triangles }

	Put knows
	  on       nil: the shape stands in the space of the bind pose. "arm", "leg": it is cut for the right limb, hanging
	           straight down from its first joint; side = 1 right, -1 left, nil = both, the left one mirrored
	           any joint, "neck": its origin is that joint
	  at       CFrame: its place in that space (a hand that is turned on its arm)
	  pair     true: it is one half (her right one) and comes a second time mirrored
	  bind     "body" (default) by what is nearest; "skin" the same for what lies close around both legs (tights): it parts
	           below the crotch; "half" the same for one half of a pair; "limb"; a joint = stiff; a chain; or a function of Bind
	  finish   a row of Finishes ("matt")                line    ink in studs, false = none
	  tones    { level, depth, shine, shade, tint } over those of the finish; false = none
	  calm     over that of the finish                   home    the joint its mesh travels with; pieces of one home and
	                                                             finish are one mesh
	  after    function(shape): the last touch, over the tones (a stripe of light, a pattern)
	  mesh     a word of its own: a mesh for itself (the face)   uv  function(x, y, z, nx, ny, nz) -> u, v
	  far      seen from afar: true = there however small it is, false = without a line (thin cloth, what lies under others)
	  sheet    false: a piece of clothing whose colours stay on its corners (small flat ones); the rest is painted (Sheet)
		  base, open   of a painted blade: see Sheet:Chart

	A group: { key, home = joint, finish, name, vertices, normals, colours, uvs, face, faceNormal, faceColour, faceUv, bones =
	{ ids }, at = { Vector3 }, ids = { { bone } }, shares = { { share } }, centre, size, triangles, sheet = its picture }: see
	Fill. hero.sheets = { [name] = Sheet }, packed; whoever makes the parts lets them paint.

	Chain { name, above = joint, points = { Vector3 } in the bind pose, stiff, damp, heavy, wind } -> the same with
	`bones` = their numbers. Bone i sits on point i and carries what lies up to point i + 1. More: side, kind = "hair" "cloth"
	"tail" "wing" "own" (says itself how it moves: from, move, see Move), even = { Vector3 } where the light of each bone comes
	from in the bind pose (above, seen by the piece as it is held most of the time).
]]

local Shape = require(script.Parent.Shape)

local Apart = require(script.Apart)
local Bind = require(script.Bind)
local Brush = require(script.Brush)
local Body = require(script.Body)
local Cut = require(script.Cut)
local Field = require(script.Field)
local Face = require(script.Face)
local Figure = require(script.Figure)
local Finishes = require(script.Finishes)
local Front = require(script.Front)
local Gaze = require(script.Gaze)
local Hair = require(script.Hair)
local Hand = require(script.Hand)
local Hands = require(script.Hands)
local Head = require(script.Head)
local Lock = require(script.Lock)
local Loft = require(script.Loft)
local Mood = require(script.Mood)
local Move = require(script.Move)
local Patch = require(script.Patch)
local Poses = require(script.Poses)
local Reach = require(script.Reach)
local Seat = require(script.Seat)
local Sheet = require(script.Sheet)
local Skin = require(script.Skin)
local Thin = require(script.Thin)
local Suit = require(script.Suit)
local Stuff = require(script.Stuff)
local Sway = require(script.Sway)
local Wrist = require(script.Wrist)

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
	Hand = Hand,
	Hands = Hands,
	Head = Head,
	Lock = Lock,
	Mood = Mood,
	Move = Move,
	Loft = Loft,
	Patch = Patch,
	Poses = Poses,
	Reach = Reach,
	Sheet = Sheet,
	Apart = Apart,
	Seat = Seat,
	Stuff = Stuff,
	Suit = Suit,
	Sway = Sway,
	Finishes = Finishes,
	Front = Front,
	Gaze = Gaze,
	Shape = Shape,
	Skin = Skin,
	INK = 0x241A3A,
	THIN = 0.008, -- studs the skin may move to save triangles
	NET = 0.84, -- of the cells a piece asks for: round outlines come from here, Thin takes back what is flat
}
local SOFT = 0.12

local Worker = {}
Worker.__index = Worker

-- Only for finishes the world lights (gold; everything if Finishes.PAINT is SmoothPlastic). Evened out light comes from here,
-- nearly from above: so she is lit alike whichever way she looks. A limb turns its own light with it, so it gets the
-- direction that is above in the middle of how it is held.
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
Wear.EVEN = OF -- per joint, in its own axes: where its light comes from
local JOINTS = #Figure.JOINTS
-- Pieces of these slots are painted (Sheet): one picture for all clothes, one for all that grows or hangs behind.
-- What a fabric (Stuff) is laid on: cloth. A gold buckle stays a gold buckle, and light stays light.
local STUFFED = { matt = true, satin = true }
local CLOTHES = {
	top = true,
	bottom = true,
	shoes = true,
	gloves = true,
	neck = true,
	hat = true,
	cape = true,
	pack = true,
}
local BODY: { [string]: boolean } = { top = true, bottom = true, shoes = true } -- never in the colour of her skin
local SHEETS: { [string]: string } = {
	top = "cloth",
	bottom = "cloth",
	shoes = "cloth",
	gloves = "cloth",
	neck = "cloth",
	back = "cloth",
	hat = "cloth",
	mask = "cloth",
	ears = "cloth",
	horns = "cloth",
	hair = "hair",
	wings = "wings",
	tail = "wings",
	cape = "wings",
	pack = "wings",
	hand = "wings",
	friend = "wings",
}

function Wear.new(colours: Any): Any
	local c = {}
	for key, value in colours or {} do
		c[key] = Shape.Colour.of(value)
	end
	local self
	self = setmetatable({
		Shape = Shape,
		Field = Field,
		-- The net over a form as fine as this hero needs it: small near the camera, wide far away.
		Skin = setmetatable({
			over = function(field: any, box: any, cell: number, options: any): Any
				return Skin.over(field, box, cell * (options and options.net or self.net), options)
			end,
		}, { __index = Skin }),
		net = Wear.NET,
		Cut = Cut,
		Bind = Bind,
		Figure = Figure,
		Hair = Hair,
		Hand = Hand,
		Head = Head,
		Lock = Lock,
		Move = Move,
		Loft = Loft,
		Patch = Patch,
		M = Figure.M,
		Colour = Shape.Colour,
		colours = c,
		ink = (colours :: Any).ink or Wear.INK,
		covers = {},
		pieces = {},
		spots = {},
		inked = true,
		thin = Wear.THIN,
		soft = SOFT,
		_groups = {},
		_order = {},
		_chains = {},
		_sheets = {},
		side = 512, -- texels of a picture
		_bones = JOINTS,
		_fields = Body.fields,
		_even = table.clone(OF),
	}, Worker)
	return self
end

function Worker:Chain(options: Any): Any
	local chain = table.clone(options)
	local count = #chain.points - 1
	chain.bones = {}
	for i = 1, count do
		chain.bones[i] = self._bones + i
		-- A folded wing hangs, the outer part more than the inner one.
		local down = math.rad(8 + 6 * i)
		self._even[self._bones + i] = if chain.even
			then chain.even[i]
			elseif chain.kind == "wing" then V3(
				-math.sin(down) * (chain.side or 1),
				math.cos(down),
				-0.15
			)
			else EVEN
	end
	self._bones += count
	chain.joint = chain.above or "neck"
	chain.above = Figure.INDEX[chain.joint]
	table.insert(self._chains, chain)
	return chain
end

function Worker:Spot(name: string, on: any, at: Vector3, bone: number?)
	local id = if type(on) == "table" then on.bones[bone or #on.bones] else Figure.INDEX[on]
	local list = self.spots[name] or {}
	self.spots[name] = list
	table.insert(list, { bone = id, at = at })
end

function Worker:Cover(field: Any)
	table.insert(self.covers, field)
end

function Worker:_binding(bind: Any, limb: string?, side: number): (Any, string)
	if type(bind) == "function" then
		return bind, "waist"
	elseif type(bind) == "table" then
		local rigid = bind.rigid
		bind = if bind.pair then bind[side] else bind
		if rigid then
			return Bind.bone(bind.bones[1]), bind.joint
		end
		return Bind.chain(bind, bind.up), bind.joint
	elseif bind == "limb" then
		return Bind.limb(limb or "arm", side, 0.5), "waist"
	elseif bind == "half" then
		return Bind.body(self._fields, side), "waist"
	elseif bind == "skin" then
		return Bind.body(self._fields, nil, true), "waist"
	elseif bind == nil or bind == "body" then
		self._body = self._body or Bind.body(self._fields)
		return self._body, "waist"
	end
	if bind == "neck" and self.loose then
		return self.loose, "neck" -- a hat that sits loosely: all of it hangs on a bone of its own
	end
	local name = if side < 0 then (string.gsub(bind, "^right", "left")) else bind
	return Bind.bone(Figure.INDEX[name]), if name == "neck" then "neck" else "waist"
end

-- Whether nothing of it is longer than that.
local function small(shape: Any, most: number?): boolean
	local high = 0
	for _, list in { shape.x, shape.y, shape.z } do
		local a, b = math.huge, -math.huge
		for _, value in list do
			a, b = math.min(a, value), math.max(b, value)
		end
		high = math.max(high, b - a)
	end
	return high < (most or 0.3)
end

function Worker:Put(shape: Any, options: Any): Any
	options = options or {}
	if self.far and not options.uv and not options.far and small(shape) then
		return shape -- a zip or a buckle is less than a point of light from there
	end
	local on = options.on
	local limb = if on == "arm" or on == "leg" then on else nil
	if self.seat and options.name == "trousers" then
		Seat.on(self, shape, options.base)
	end
	Wrist.see(self, shape, options)
	local finish = Finishes[options.finish or "matt"]
	assert(finish, "Wear: there is no finish called " .. tostring(options.finish))
	local painted = self.sheet
		and finish.sheet
		and options.sheet ~= false
		and (shape.rules or not small(shape))
	if shape.rules and not painted then
		Cut.play(shape)
	end
	local line = if options.line == nil then finish.line else options.line
	-- From afar only what is large has a line, and a bolder one: it is less than a point of light otherwise.
	local inked = line
		and self.inked
		and not (self.far and (options.far == false or type(line) ~= "number" or small(shape, 0.62)))
	local hull: any = nil
	if inked then
		hull = if not self.far
			then self:_hull(shape, line)
			elseif finish.crown then finish.crown
			else line * 1.6
		-- (a number or a function: made later, over the few triangles left)
	end
	if painted then
		return self:_paint(shape, hull, options, limb, finish)
	end
	if (limb or options.pair) and not options.side then
		local other = table.clone(options)
		other.side = -1
		self:_put(
			Cut.mirror(shape:Clone()),
			if type(hull) == "table" then Cut.mirror(hull:Clone()) else hull,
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
	-- Where a corner is on a swept blade stays with it.
	out.p, out.q, out.h, out.long = shape.p, shape.q, shape.h, shape.long
	return out
end

-- A place seen in the mirror, left to right.
local function mirrored(place: CFrame): CFrame
	local x, y, z, a, b, c, d, e, f, g, h, i = place:GetComponents()
	return CFrame.new(-x, y, z, a, -b, -c, -d, e, f, -g, h, i)
end

function Worker:_put(shape: Any, hull: Any, options: Any, limb: string?, finish: Any): Any
	Shape.Rest()
	local on, side = options.on, options.side or 1
	if on then
		local first = if limb
			then (if side > 0 then "right" else "left") .. (if limb == "arm" then "shoulder" else "hip")
			else on
		local at = Figure.bind(first)
		if options.at then
			at *= if side < 0 and (limb or options.pair) then mirrored(options.at) else options.at
		end
		shape = placed(shape, at)
		hull = if type(hull) == "table" then placed(hull, at) else hull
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
		if type(hull) == "table" then
			hull = Thin.shape(hull, much * 1.5, { bind = bind, soft = self.soft * 1.5 })
		end
	end
	if hull and type(hull) ~= "table" then
		hull = self:_hull(shape, hull)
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

-- A painted piece. Both halves of a pair are one painting: the left one is the mirror image of the right one.
function Worker:_paint(shape: Any, hull: Any, options: Any, limb: string?, finish: Any): Any
	Shape.Rest()
	local rules, side = shape.rules, options.side or 1
	local at: CFrame? = nil
	if options.on then
		local first = if limb
			then (if side > 0 then "right" else "left") .. (if limb == "arm" then "shoulder" else "hip")
			else options.on
		at = Figure.bind(first) * (options.at or CFrame.identity)
		shape = placed(shape, at :: CFrame)
		hull = if type(hull) == "table" then placed(hull, at :: CFrame) else hull
	end
	local bind, home = self:_binding(options.bind, limb, side)
	home = options.home or home
	if options.thin ~= false and self.thin > 0 then
		local much = self.thin * (options.thin or 1)
		local small = { bind = bind, soft = self.soft, most = nil :: number? }
		if self.far then
			small.most = math.max(8, #shape.f // 3 * 0.3)
		end
		shape = Thin.shape(shape, much, small)
		if type(hull) == "table" then
			hull = Thin.shape(hull, much * 1.5, { bind = bind, soft = self.soft * 1.5 })
		end
	end
	if hull and type(hull) ~= "table" then
		hull = self:_hull(shape, hull)
	end
	local tones: Any = false
	if options.tones ~= false and finish.tones then
		tones = table.clone(finish.tones)
		for key, value in options.tones or {} do
			tones[key] = value
		end
	end
	local sheet = self:_sheet(self.sheet)
	local late
	if options.after then
		shape.rules = nil
		options.after(shape)
		late = shape.rules
	end
	local chart = sheet:Chart(shape, {
		rules = rules,
		late = late,
		base = options.base,
		open = options.open,
		kind = options.finish or "matt",
		back = if at then (at :: CFrame):Inverse() else nil,
		tones = tones,
		stuff = if STUFFED[options.finish or "matt"] then self.stuff else nil,
	})
	local calm = if options.calm == nil then finish.calm else options.calm
	local both = (limb or options.pair) and not options.side
	for turn = 1, if both then 2 else 1 do
		if turn == 2 then
			shape, hull = Cut.mirror(shape:Clone()), if hull then Cut.mirror(hull:Clone()) else nil
			bind = self:_binding(options.bind, limb, -1)
		end
		self:_add(shape, bind, home, options.finish or "matt", finish, calm, {
			mesh = options.mesh,
			sheet = sheet,
			chart = chart,
			mirrored = turn == 2,
		})
		if hull then
			self:_add(hull, bind, home, "ink", Finishes.ink, 0, { mesh = "ink" })
		end
		table.insert(self.pieces, {
			name = options.name or options.finish or "matt",
			piece = self.piece,
			triangles = #shape.f // 3,
			ink = if hull then #hull.f // 3 else 0,
		})
	end
	return shape
end

-- The ink: the same skin a little larger and inside out, of even thickness. All ink of the hero is a mesh of its own: it
-- throws no shadow on what it surrounds.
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
		local thick = if made then 0 elseif even then line else line(x[n], y[n], z[n], nx[n], ny[n], nz[n])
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

function Worker:_sheet(name: string): Any
	local sheet = self._sheets[name]
	if not sheet then
		sheet = Sheet.new(name)
		self._sheets[name] = sheet
	end
	return sheet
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
	-- An ear, a buckle: painted by its corners. On a hero each of its colours gets a field in a sheet, and it glows as they do.
	local sheet, chart = options.sheet, options.chart
	if not sheet and self.flat and finish.painted and not options.uv then
		sheet = self:_sheet(self.flat)
	end
	local key = (options.mesh or name) .. " " .. home .. (if sheet then " " .. sheet.name else "")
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
			painted = finish.painted,
			base = options.over, -- what its picture is painted on
			sheet = nil,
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
	local spots, flats = {}, {}
	if sheet then
		group.sheet = sheet.name
	end
	local at = #face
	local vertexCount, normalCount = #vertices // 3, #normals // 3
	for i = 1, #f do
		if i % 768 == 0 then
			Shape.Rest()
		end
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
		local inside = chart ~= nil and chart.island[(i + 2) // 3] > 0
		local colour = if sheet then Sheet.WHITE else c[i]
		local tint = group._colour[colour]
		if not tint then
			table.insert(group.colours, if over then Head.over(colour, over) else colour)
			tint = #group.colours
			group._colour[colour] = tint
		end
		face[at + i], faceNormal[at + i], faceColour[at + i] = index, own, tint
		if inside then
			faceUv[at + i] = sheet:Slot(chart, i, uvs, spots, options.mirrored)
		elseif sheet then
			-- One colour for the whole triangle: between two fields lie all the others.
			local first = c[i - (i - 1) % 3]
			if self.stuff and first ~= Sheet.WHITE and STUFFED[name] then
				first = self.stuff.flat(first)
			end
			faceUv[at + i] = if first == Sheet.WHITE then 1 else sheet:Flat(first, name, uvs, flats)
		elseif not uv then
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
					faceUv[at + j] = Front.flat(group, c[i])
				end
			end
		end
	end
	Shape.Rest()
end

-- For a hero somebody else plays: a wide net, few triangles, a bold line around what is large. fine: all but her hair (a small picture
-- of her head: thin hair becomes a few blades).
function Worker:Far(fine: boolean?)
	self.far, self.thin, self.soft, self.net, self.fine = true, 0.03, 0.6, 1.15, fine
end

function Worker:_hair(piece: any, look: any, back: any)
	if not self.fine then
		Hair.style(self, piece, back, look)
		return
	end
	self.far, self.thin, self.soft, self.net = nil, Wear.THIN, SOFT, nil
	local fine, why = pcall(Hair.style, self, piece, back, look)
	self:Far(true)
	if not fine then
		error(why, 0)
	end
end

-- One piece of a look, painted when its slot is. back: a second hairstyle, whose back half goes with the front of this one.
function Worker:Make(piece: Any, look: Any, back: Any?)
	self.holds = self.holds or piece.slot == "hand" -- her right hand stays closed around it
	self.friend = self.friend or piece.slot == "friend" -- somebody floats beside her
	self.piece, self.sheet = piece.id, SHEETS[piece.slot]
	self.seat = piece.slot == "bottom" and piece.seat ~= "own"
	self.Cut = if self.sheet then Cut.record else Cut
	if piece.front then
		self:_hair(piece, look, back or piece)
	else
		piece.make(self, look)
	end
	self.piece, self.sheet, self.seat, self.Cut, self.loose = nil, nil, nil, Cut, nil
end

function Worker:Finish(): Any
	local triangles = 0
	for _, sheet in self._sheets do
		sheet:Pack(self.side)
	end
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
		sheets = self._sheets,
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
	A whole hero from a look: { colours, paints = { [slot] = { main?, second?, accent? } } or nil: a piece in colours of its own, face = { eye, eye2, lash, brow, glow, eyes, mouth, marks }, pieces = { piece or
	id, of hair also "hair/<id>:front" and "hair/<id>:back" }, body = { gloves, shoes }, head = { ears } }. find(id) -> piece, for looks that hold only names. far: for
	heroes of others, a sixth of the triangles and no ink. A piece that fails is left out and stands in hero.failed = { why }:
	she then wears what everybody has under their clothes (Suit), never nothing.
	rest: called every few milliseconds, may wait for the next frame. A hero is half a second of work on a PC: a game always
	gives one. Several may be made at the same time, each thread with a rest of its own.
]]
local resting: { [thread]: () -> () } = setmetatable({}, { __mode = "k" }) :: any
local before: () -> () = Shape.Rest
local function pause()
	local rest = resting[coroutine.running()]
	if rest then
		rest()
	else
		before()
	end
end
-- Craft.Bake puts a function of its own there whenever it begins: this one goes in front of it again.
local function listen()
	if Shape.Rest ~= pause then
		before, Shape.Rest = Shape.Rest, pause
	end
end

-- The same colours, some of them others: what is darker or lighter of them in a piece follows by itself.
function Wear.over(colours: Any, own: Any): Any
	local out = table.clone(colours)
	for key, value in own do
		if key ~= "fabric" then
			out[key] = Shape.Colour.of(value)
		end
	end
	return out
end

-- far: true, or "card": far, with the hair of the near one.
local function sew(look: Any, find: ((string) -> Any)?, far: (boolean | string)?, side: number?): Any
	local w = Wear.new(look.colours)
	if far then
		w:Far(far == "card")
	end
	w.side = side or (if far then 256 else 1024)
	w.awake = look.awake == true -- pieces may answer: feathers become light
	w.flat = "cloth"
	-- "hair/spark:front" and "hair/starfall:back" are two halves of one head of hair; one alone brings its other half.
	local halves: Any = {}
	local failed: { string } = {}
	local lives: { Any } = {}
	local whole = w.colours
	local shod: boolean? = nil -- wears shoes that were made: no bare foot inside them; a pair that failed leaves the foot
	local paused = resting[coroutine.running()] ~= nil
	local function try(work: () -> ())
		if paused then
			listen()
			pause()
		end
		local covers = #w.covers
		local fine, why = pcall(work)
		if not fine then
			table.insert(failed, tostring(why))
			w.piece, w.sheet, w.Cut, w.loose = nil, nil, Cut, nil
			while #w.covers > covers do
				table.remove(w.covers)
			end
		end
	end
	local function wear(piece: any)
		local half: string? = nil
		if type(piece) == "string" then
			local path, part = string.match(piece, "^([^:]+):?(%a*)$")
			piece, half = (find :: any)(path), part
			-- A piece may have colours of its own, and be made of something else than the rest.
			local slot = string.match(path, "^%w+")
			local own = look.paints and look.paints[slot]
			if own then
				w.colours = Wear.over(whole, own)
			end
			if BODY[slot] then
				w.colours = Apart.of(w.colours)
			end
			local fabric = if own then own.fabric elseif CLOTHES[slot] then look.fabric else nil
			w.stuff = fabric and Stuff.new(fabric, w.colours)
		end
		if piece.live and not table.find(lives, piece.live) then
			table.insert(lives, piece.live)
		end
		if piece.front then
			if half ~= "back" then
				halves.front = piece
			end
			if half ~= "front" then
				halves.back = piece
			end
		elseif piece.slot == "shoes" then
			shod = false
			w:Make(piece, look)
			shod = true
		else
			w:Make(piece, look)
		end
	end
	for _, piece in look.pieces or {} do
		try(function()
			wear(piece)
		end)
		w.colours, w.stuff = whole, nil
	end
	if halves.front or halves.back then
		try(function()
			w:Make(halves.front or halves.back, look, halves.back or halves.front)
		end)
	end
	w.piece, w.sheet, w.Cut = nil, "cloth", Cut.record
	local body = table.clone(look.body or {})
	if shod ~= nil then
		body.shoes = shod
	end
	Body.make(w, body)
	w.sheet, w.Cut = nil, Cut
	local head = look.head
	if halves.back and halves.back.cap and halves.back.cap.ears == false then
		head = table.clone(head or {})
		head.ears = false
	end
	Head.make(w, head)
	local hero = w:Finish()
	hero.failed, hero.lives, hero.spots = failed, lives, w.spots
	hero.friend = w.friend
	hero.holds = w.holds -- she has something in her right hand (Poses: mover.Hold)
	hero.hands = Wrist.of(w)
	hero.face = table.clone(look.face or {})
	hero.face.skin, hero.face.fringe = w.colours.skin, w.fringe
	return hero
end

function Wear.dress(
	look: Any,
	find: ((string) -> Any)?,
	far: (boolean | string)?,
	side: number?,
	rest: (() -> ())?
): Any
	if not rest then
		return sew(look, find, far, side)
	end
	return Wear.paced(rest, sew, look, find, far, side)
end

-- Any long work of these packages in slices, in this thread: gives what `work` gives.
function Wear.paced(rest: () -> (), work: (...any) -> any, ...: any): any
	local thread = coroutine.running()
	resting[thread] = rest
	listen()
	local fine, made = pcall(work, ...)
	resting[thread] = nil
	if not fine then
		error(made, 0)
	end
	return made
end

return Wear
