--[[
	Kitten: the giant in the middle of the room. She sits on her cushion and sleeps. Once awake she follows the flyer with her eyes, and
	with her head as well: her body simply grows as long as it has to. There is only one of her; a moment tells her where her head is.

		Kitten.New(place, scale) -> kitten
		Kitten.Pose(kitten, foot, head, { look, meow, left, right })     foot: where she sits, front +z. head: its middle, front +z. look =
		                          "shut" "slit" "big". left, right = CFrames of her wrists (toes +z, beans -y), or nil: they hang down
		Kitten.Build(place, foot, scale)     the one who lives here       Kitten.Step(place, beat)
		Kitten.Wake(place, awake)            she stays so until the next call
		Kitten.Lend(place, { head, share, look, meow, left, right, reach })     for this frame. share 0 = at home, 1 = there; reach = the same
		                          for her paws. Lent twice, the second one takes her on from where the first one has her
		Kitten.Lend(place, { up, look })     she stays on her cushion, only her face turns to the flyer (up = 0 to 1)
		place.Data.kitten.head               where her head is now
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)
local LINKS, LEGS = 14, 3
local SEAT = 0.95 -- what she sits on, against the rest of her

local Kitten = {}

function Kitten.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string, size: number?): any
		return place:Put(
			"toys/kitten_" .. name,
			at,
			{ scale = (size or 1) * scale, shadow = false, stay = true }
		)
	end
	local kitten: Any = { scale = scale, links = {}, legs = {}, paws = {}, looks = {} }
	kitten.base, kitten.tail, kitten.head = put("base", SEAT), put("tail", SEAT), put("head")
	for i = 1, LINKS do
		local t = (i - 1) / (LINKS - 1)
		kitten.links[i] = put(if i % 3 == 2 then "patch" else "link", 1.12 - 0.26 * t)
	end
	for side = 1, 2 do
		kitten.legs[side] = {}
		for i = 1, LEGS do
			kitten.legs[side][i] = put("leg", 0.92)
		end
		kitten.paws[side] = put("paw", 1.12)
	end
	for _, name in { "slit", "big", "shut", "meow" } do
		kitten.looks[name] = put(name)
	end
	return kitten
end

local function hermite(p0: Vector3, m0: Vector3, p1: Vector3, m1: Vector3, t: number): (Vector3, Vector3)
	local t2, t3 = t * t, t * t * t
	return p0 * (2 * t3 - 3 * t2 + 1) + m0 * (t3 - 2 * t2 + t) + p1 * (3 * t2 - 2 * t3) + m1 * (t3 - t2),
		p0 * (6 * t2 - 6 * t) + m0 * (3 * t2 - 4 * t + 1) + p1 * (6 * t - 6 * t2) + m1 * (3 * t2 - 2 * t)
end

-- A frame at `spot` whose y goes along `up`, its z as near to `front` as it can be.
local function stand(spot: Vector3, up: Vector3, front: Vector3): CFrame
	local y = up.Unit
	local x = y:Cross(front)
	if x.Magnitude < 1e-3 then
		x = Vector3.new(1, 0, 0)
	end
	x = x.Unit
	return CFrame.fromMatrix(spot, x, y, x:Cross(y))
end

function Kitten.Pose(kitten: Any, foot: CFrame, head: CFrame, options: Any)
	local s, o = kitten.scale, options
	kitten.base:PivotTo(foot)
	kitten.tail:PivotTo(foot)
	kitten.head:PivotTo(head)
	for name, thing in kitten.looks do
		thing:PivotTo(if name == o.look or (name == "meow" and o.meow) then head else AWAY)
	end

	-- Her body: up out of the cushion, and into the back of her head from below.
	local from, to = (foot * C(0, 30 * s * SEAT, 0)).Position, (head * C(0, -9 * s, -4 * s)).Position
	local long = (to - from).Magnitude
	local m0, m1 = foot.YVector * long, (head.YVector * 0.75 + (to - from).Unit * 0.5) * long
	local chest
	for i, link in kitten.links do
		local t = (i - 1) / (LINKS - 1)
		local spot, way = hermite(from, m0, to, m1, t)
		-- She faces the way her cushion does below, and the way her head does above.
		local frame = stand(spot, way, foot.ZVector:Lerp(head.ZVector, t))
		link:PivotTo(frame)
		if i == LINKS - 2 then
			chest = frame
		end
	end

	for side = 1, 2 do
		local x = if side == 1 then -1 else 1
		local shoulder = chest * C(x * 9.5 * s, 0, 5 * s)
		local wrist = if side == 1 then o.left else o.right
		if not wrist then
			-- They stand before her on the cushion; when she is long they hang down, the toes a little up.
			local rest = shoulder * A(math.rad(86), x * 0.06, 0) * C(0, 0, 27 * s)
			local high = foot:PointToObjectSpace(rest.Position).Y / s
			wrist = (foot * C(x * 8.5 * s, 5.5 * s, 24 * s)):Lerp(
				rest * A(-0.42, 0, 0),
				math.clamp((high - 14) / 14, 0, 1)
			)
		end
		local gone = wrist.Position - shoulder.Position
		local step = math.max(0, gone.Magnitude - 27 * s) / math.max(1, LEGS - 1)
		local along = CFrame.lookAt(shoulder.Position, shoulder.Position - gone, chest.YVector)
		for i, leg in kitten.legs[side] do
			leg:PivotTo(along * C(0, 0, (i - 1) * step))
		end
		kitten.paws[side]:PivotTo(wrist)
	end
end

function Kitten.Build(place: Any, foot: CFrame, scale: number)
	place.Data.kitten = { kitten = Kitten.New(place, scale), foot = foot, lent = {}, awake = 0 }
end

function Kitten.Wake(place: Any, awake: boolean)
	if place.Data.kitten then
		place.Data.kitten.waking = awake
	end
end

function Kitten.Lend(place: Any, lent: Any)
	if place.Data.kitten then
		table.insert(place.Data.kitten.lent, lent)
	end
end

function Kitten.Step(place: Any, beat: number)
	local data = place.Data.kitten
	if not data then
		return
	end
	local s, eye = data.kitten.scale, place:Eye()
	data.awake = math.clamp(data.awake + (if data.waking then 0.05 else -0.02), 0, 1)
	-- She turns on her cushion towards whoever comes.
	local to = (eye - data.foot.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % (2 * math.pi) - math.pi, -0.03, 0.03)
		else turn
	local foot = C(data.foot.Position) * A(0, data.turn, 0)
	local breath = math.sin(beat * math.pi / 4)
	local sleeping = foot * C(0, (48 + breath * 1.2) * s, 8 * s) * A(0.32 + breath * 0.04, 0, 0.14)
	local neck = foot * C(0, 58 * s, 7 * s)
	local watching = neck:Lerp(CFrame.lookAt(neck.Position, neck.Position * 2 - eye), 0.8)
	local head = sleeping:Lerp(watching, data.awake)
	local look, meow = if data.awake > 0.5 then "slit" else "shut", false
	local left, right
	for _, lent in data.lent do
		if lent.up then -- she stays where she is, and only her face turns to the flyer
			local at = head.Position + Vector3.new(0, 10 * s, 0)
			head = head:Lerp(CFrame.lookAt(at, at * 2 - eye), lent.up)
			look = lent.look or look
			continue
		end
		head = head:Lerp(lent.head, lent.share)
		if lent.share > 0.3 then
			look, meow = lent.look or look, lent.meow or false
		end
		local reach = lent.reach or lent.share
		if reach > 0.02 then
			-- From where they hang.
			local hang = head * C(0, -44 * s, 6 * s) * A(math.rad(62), 0, 0)
			left = if lent.left then (left or hang * C(-9 * s, 0, 0)):Lerp(lent.left, reach) else left
			right = if lent.right then (right or hang * C(9 * s, 0, 0)):Lerp(lent.right, reach) else right
		end
	end
	table.clear(data.lent)
	data.head = head
	Kitten.Pose(data.kitten, foot, head, { look = look, meow = meow, left = left, right = right })
end

return Kitten
