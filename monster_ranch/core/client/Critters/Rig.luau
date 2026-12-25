--[[
	Rig: a body from Bodies, made ready for moving. Once per form, shared by every pet of that form.

		Rig.get(form)            -> Rig                 cached
		Rig.formOf(line, form)   -> "voltpanther"       form 1 to 4; a mega (4) has the adult's body
		Rig.of(form, body)             -> Rig                 a body that is not in the list (tests, new pets)

	All lengths are in the mesh's own space: 1 = the body's height, feet at y = 0, face towards -z. A turn of a
	bone is written as a vector in the axes of the whole pet (x = nose up, y = to her left, z = leaning to her
	left; its length is the angle), whatever way the bone itself points. `bx by bz` turn that into the bone's axes.

	A line that came from the workshop (data in Content.pets, see Shapes) has a rig of another kind: the same fields for
	marks, sizes and names, nothing for Moves, and `kit`. Its forms are called "staticat/1" to "staticat/4".

	Some forms miss single bones, so Moves asks for roles (hips, head, legs, ears ...) and takes nil for an answer.
]]

local Lines = require(game:GetService("ReplicatedStorage").Content.Lines)
local Here = require(script.Parent.Here)
local Puppet = require(script.Parent.Puppet)
local Shapes = require(script.Parent.Shapes)

local Rig = {}

export type Leg = {
	bone: number,
	paw: number?, -- the bone that keeps the foot flat
	parent: number,
	side: number, -- -1 her left, 1 her right
	front: boolean,
	phase: number, -- where in the step she puts it down
	gallop: number,
	joint: Vector3,
	sole: Vector3, -- where the foot stands
	reach: Vector3, -- sole - joint
	long: number,
}
-- A bone that is not moved but swings after: ears, tail, whiskers, the scarf's ends.
export type Soft = { bone: number, dir: Vector3, flex: number, class: number }
export type Mark = { bone: number, at: Vector3, dir: Vector3 }

export type Rig = {
	form: string,
	kind: string,
	body: any,
	n: number,
	names: { string },
	parent: { number },
	index: { [string]: number },
	p: { Vector3 }, -- where the joint is
	d: { Vector3 }, -- from the parent's joint (a top bone: from the middle of the mesh)
	dir: { Vector3 }, -- where the bone points
	bx: { Vector3 },
	by: { Vector3 },
	bz: { Vector3 },
	rest: { CFrame }, -- in the parent bone, lengths still 1 tall
	low: Vector3,
	high: Vector3,
	size: Vector3,
	centre: Vector3,
	tall: number, -- height above the ground, times `scale`: what bodyStuds is spread over
	scale: number,
	hover: number, -- how far above the ground she floats
	hips: number,
	chest: number?,
	neck: number?,
	head: number,
	stiff: { { bone: number, most: number } }, -- bones whose skin would tear (tools/bodies.py)
	lean: number, -- how much the body does of what a stiff head cannot
	headRoom: number, -- how much of a turn of the head is done, 1 = all
	legs: { Leg },
	legLong: number,
	arms: { { bone: number, tip: number?, side: number } },
	wings: { { bone: number, tip: number?, side: number } },
	ears: { { bone: number, tip: number?, side: number } },
	tail: { number },
	soft: { Soft },
	core: { number }, -- bones whose place in the body is worked out: what holds legs, face and outfit
	marks: { [string]: Mark },
	neckHalf: Vector2,
	eyes: { { at: Vector3, out: Vector3, half: Vector2 } }?,
	lid: Color3,
}

local FLEX = { -- how much a part gives way, and how slowly (class 1 ears, 2 tails, 3 heads)
	ear = { 0.85, 1 },
	antenna = { 1.1, 1 },
	stalk = { 0.6, 1 },
	tail = { 0.55, 2 },
	stinger = { 0.3, 2 },
	leg = { 0.7, 1 }, -- of the ones that float; walking legs are placed
}

-- Where a bone is, not what it is called: some bodies were modelled with left and right swapped.
local function sideOf(at: Vector3, name: string): number
	return if math.abs(at.X) > 0.01 then math.sign(at.X) elseif string.find(name, "%.L") then -1 else 1
end

local function vector(list: { number }, at: number): Vector3
	return Vector3.new(list[at], list[at + 1], list[at + 2])
end

function Rig.of(form: string, body: any): Rig
	local bones, bounds = body.bones, body.bounds
	local low, high = vector(bounds, 1), vector(bounds, 4)
	local centre = (low + high) / 2
	local n = #bones
	local rig = {
		form = form,
		kind = body.kind,
		body = body,
		n = n,
		names = table.create(n),
		parent = table.create(n),
		index = {},
		p = table.create(n),
		d = table.create(n),
		dir = table.create(n),
		bx = table.create(n),
		by = table.create(n),
		bz = table.create(n),
		rest = table.create(n),
		low = low,
		high = high,
		size = high - low,
		centre = centre,
		scale = body.scale or 1,
		tall = high.Y - low.Y,
		hover = low.Y,
		legs = {},
		legLong = 0,
		headRoom = 1,
		lean = 0,
		stiff = {},
		arms = {},
		wings = {},
		ears = {},
		tail = {},
		soft = {},
		core = {},
		marks = {},
	} :: any
	local frames = table.create(n)
	for i, bone in bones do
		local cf = CFrame.new(bone[3], bone[4], bone[5], bone[6], bone[7], bone[8], bone[9])
		local turn = cf.Rotation
		local parent = bone[2]
		frames[i] = cf
		rig.names[i], rig.parent[i], rig.index[bone[1]] = bone[1], parent, i
		rig.p[i] = cf.Position
		rig.d[i] = cf.Position - (if parent > 0 then rig.p[parent] else centre)
		rig.dir[i] = turn:VectorToWorldSpace(Vector3.yAxis)
		-- What a vector in the pet's axes is in the bone's: the columns of the inverse turn.
		rig.bx[i] = turn:VectorToObjectSpace(Vector3.xAxis)
		rig.by[i] = turn:VectorToObjectSpace(Vector3.yAxis)
		rig.bz[i] = turn:VectorToObjectSpace(Vector3.zAxis)
		rig.rest[i] = if parent > 0 then frames[parent]:Inverse() * cf else CFrame.new(-centre) * cf
	end

	local index = rig.index
	rig.hips = index.hips or index.body or 1
	rig.chest, rig.neck = index.chest, index.neck
	rig.head = index.head or index.top or index.body or 1
	-- The bone that carries the face is the head, whatever it is called (some old bodies hang it on the chest).
	local holds = body.holds or {}
	if holds.eyes and holds.eyes[2] > 0.5 then
		local face = index[holds.eyes[1]]
		rig.head = if face == rig.neck then rig.head else face
	end

	-- Pairs with one or two joints: arm.L.1 + arm.L.2, or arm.L alone.
	local function pairs2(list, stem: string)
		for _, side in { "L", "R" } do
			local bone = index[stem .. "." .. side .. ".1"] or index[stem .. "." .. side]
			if bone then
				table.insert(list, {
					bone = bone,
					tip = index[stem .. "." .. side .. ".2"],
					side = sideOf(rig.p[bone], "." .. side),
				})
			end
		end
	end
	pairs2(rig.arms, "arm")
	pairs2(rig.arms, "fin")
	pairs2(rig.wings, "wing")
	pairs2(rig.ears, "ear")
	pairs2(rig.ears, "stalk")
	pairs2(rig.ears, "antenna")
	for _, stem in { "tail", "tail.1", "tail.2", "tail.3" } do
		if index[stem] then
			table.insert(rig.tail, index[stem])
		end
	end

	local function leg(name: string, paw: string?, front: boolean, phase: number, gallop: number)
		local bone = index[name]
		if not bone then
			return
		end
		local joint = rig.p[bone]
		local foot = if paw and index[paw] then rig.p[index[paw]] else joint
		local sole = Vector3.new(foot.X, low.Y, foot.Z)
		table.insert(rig.legs, {
			bone = bone,
			paw = paw and index[paw],
			parent = rig.parent[bone],
			side = sideOf(joint, name),
			front = front,
			phase = phase,
			gallop = gallop,
			joint = joint,
			sole = sole,
			reach = sole - joint,
			long = math.max(0.03, (sole - joint).Magnitude),
		})
	end
	if rig.hover < 0.05 then
		leg("upperarm.L", "forearm.L", true, 0, 0)
		leg("upperarm.R", "forearm.R", true, 0.5, 0.12)
		leg("thigh.L", "shin.L", false, 0.5, 0.52)
		leg("thigh.R", "shin.R", false, 0, 0.64)
		for number = 1, 3 do
			local odd = number % 2 == 1
			leg("leg.L." .. number, nil, number == 1, if odd then 0 else 0.5, number * 0.3)
			leg("leg.R." .. number, nil, number == 1, if odd then 0.5 else 0, number * 0.3 + 0.1)
		end
		for _, stem in { "leg", "foot" } do
			leg(stem .. ".L", nil, false, 0, 0)
			leg(stem .. ".R", nil, false, 0.5, 0)
		end
	end
	for _, one in rig.legs do
		rig.legLong += one.long / #rig.legs
	end

	-- No head of its own (bugs): what turns the head turns the whole body over its feet, so it turns less.
	rig.headRoom = if rig.head == index.body and rig.hover < 0.05 then 0.4 else 1

	for name, most in body.stiff or {} do
		table.insert(rig.stiff, { bone = index[name], most = most })
	end

	local walks: { [number]: boolean } = {}
	for _, one in rig.legs do
		walks[one.bone] = true
	end
	for i, name in rig.names do
		local flex = FLEX[string.match(name, "^%a+") or ""]
		if flex and not walks[i] then
			local amount = flex[1]
			if string.find(name, "%.[23]$") then
				amount *= 1.25 -- the tip gives way more than the root
			end
			-- A slug's tail is half of her: it follows heavily. A tail that lies on the ground does not go into it.
			local heavy = rig.kind == "slug" and flex[2] == 2
			table.insert(rig.soft, {
				bone = i,
				dir = rig.dir[i],
				flex = if heavy then amount * 0.45 else amount,
				limit = if heavy then 0.4 else 0.9,
				class = flex[2],
				low = flex[2] == 2 and rig.hover < 0.05 and rig.p[i].Y < 0.45,
			})
		end
	end

	-- ─── Where things are held ───────────────────────────────────────────────────────

	local headAt, chestBone = rig.p[rig.head], rig.chest or rig.hips
	-- held = what the skin at this place hangs on: bone, share, bone, share ...
	local function mark(name: string, bone: number, at: Vector3, dir: Vector3, held: { any }?)
		local bones, shares = {}, {}
		for i = 1, held and #held or 0, 2 do
			table.insert(bones, index[(held :: any)[i]])
			table.insert(shares, (held :: any)[i + 1])
		end
		if #bones == 0 then
			bones, shares = { bone }, { 1 }
		end
		rig.marks[name] = { bones = bones, shares = shares, at = at, dir = dir.Unit }
	end
	local crown = if body.crown then vector(body.crown, 1) else Vector3.new(0, high.Y, headAt.Z)
	local mouth = if body.mouth then vector(body.mouth, 1) else Vector3.new(0, headAt.Y + 0.05, low.Z + 0.05)
	mark("head", rig.head, crown, Vector3.yAxis, holds.crown)
	mark("mouth", rig.head, mouth, -Vector3.zAxis, holds.mouth)
	mark("feet", 0, Vector3.new(0, 0, 0), Vector3.yAxis)
	if body.neck then
		mark("neck", chestBone, vector(body.neck, 1), vector(body.neck, 4), holds.neck)
		rig.neckHalf = Vector2.new(body.neck[7], body.neck[8])
	else
		mark("neck", chestBone, Vector3.new(0, mouth.Y - 0.08, headAt.Z), Vector3.yAxis)
		rig.neckHalf = Vector2.new(0.2, 0.2)
	end
	if body.back then
		mark("back", chestBone, vector(body.back, 1), vector(body.back, 4), holds.back)
	else
		local top = rig.p[chestBone]
		mark("back", chestBone, Vector3.new(0, top.Y + 0.15, top.Z + 0.1), Vector3.yAxis)
	end
	if body.eyes then
		rig.eyes = {}
		for _, eye in body.eyes do
			table.insert(
				rig.eyes,
				{ at = vector(eye, 1), out = vector(eye, 4).Unit, half = Vector2.new(eye[7], eye[8]) }
			)
		end
		mark("eyes", rig.head, (rig.eyes[1].at + rig.eyes[2].at) / 2, -Vector3.zAxis, holds.eyes)
	end
	rig.lid = if body.lid then Color3.fromRGB(body.lid[1], body.lid[2], body.lid[3]) else Color3.new(1, 1, 1)

	local needed: { [number]: boolean } = {}
	local function need(bone: number)
		while bone > 0 do
			needed[bone] = true
			bone = rig.parent[bone]
		end
	end
	need(rig.head)
	need(chestBone)
	for _, one in rig.marks do
		for _, bone in one.bones do
			need(bone)
		end
	end
	for _, one in rig.legs do
		need(one.parent)
	end
	for i = 1, n do -- parents come before their children in the list
		if needed[i] then
			table.insert(rig.core, i)
		end
	end
	-- How much of a look the head cannot do because its skin would tear: the whole body leans instead.
	for _, one in rig.stiff do
		if one.bone == rig.head then
			rig.lean = 0.8 / (0.8 + one.most)
		end
	end
	return rig
end

local cache: { [string]: Rig } = {}

function Rig.get(form: string): Rig
	local rig = cache[form]
	if not rig then
		local line, stage = string.match(form, "^(.+)/(%d)$")
		if line then
			rig = Puppet.rig(line, tonumber(stage) :: number)
			assert(rig, "Critters: there is no packed body " .. form)
			cache[form] = rig
			return rig
		end
		-- The meshes from before the workshop: no line wears one any more, so a built place comes without them (scripts/project).
		local old = script.Parent:FindFirstChild("Bodies")
		local body = old and (require :: any)(old)[form]
		assert(body, "Critters: there is no body called " .. tostring(form))
		rig = Rig.of(form, body)
		cache[form] = rig
	end
	return rig
end

function Rig.formOf(line: string, form: number): string
	local row = Lines.ById[line]
	assert(row, "Critters: there is no line called " .. tostring(line))
	form = math.clamp(form, 1, 4)
	line = if Here.of(line) then line else Here.STAND
	-- A line of the workshop without a mega of its own shows its adult there, not the old body.
	for _, own in if form == 4 then { 4, 3 } else { form } do
		if Shapes.rig(line, tostring(own)) then
			return line .. "/" .. own
		end
	end
	return (string.gsub(string.lower(row.names[math.clamp(form, 1, 3)]), " ", ""))
end

return Rig
