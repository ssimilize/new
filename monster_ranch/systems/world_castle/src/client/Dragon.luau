--[[
	Dragon: he sits on his castle and looks at whoever comes. There is only one of him: a moment borrows him, then he flies there,
	and back again. He is told where his body and his head are; neck, tail, wings and legs follow by themselves.

		Dragon.New(place, scale) -> dragon
		Dragon.Pose(dragon, body, head, beat, { open, angry, flap, fold, coil })    body, head: CFrames, front +z. open = how far his
		                          mouth is open (0 to 1), angry = his brows, flap = how hard the wings beat, fold = wings half
		                          closed as when he sits, coil = { cframe, radius, drop }: his tail lies around a tower
		Dragon.Build(place, top, scale)     the one who lives here       Dragon.Step(place, beat)
		Dragon.Lend(place, { body, head, share, open, angry, flap })     for this frame. share 0 = at home, 1 = there. Lent twice, the
		                          second one takes him on from where the first one has him
]]

type Any = any

local C, A, rad = CFrame.new, CFrame.Angles, math.rad
local TAU = 2 * math.pi

local Dragon = {}

local NECK, TAIL = 9, 16
local FAT = 1.34 -- the body against the head: he likes marshmallows
local WIDE = 1.5 -- the wings
local AWAY = C(0, -6000, 0)

function Dragon.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string, size: number): any
		return place:Put("castle/dragon_" .. name, at, { scale = size * scale, shadow = false, stay = true })
	end
	local dragon: Any = { scale = scale, neck = {}, tail = {}, legs = {}, wings = {}, brows = {} }
	dragon.body, dragon.head, dragon.jaw, dragon.tip =
		put("body", FAT), put("head", 1), put("jaw", 1), put("tip", 1.1)
	for i = 1, NECK do
		-- Thick where it leaves the body, thin behind the head.
		dragon.neck[i] = put("link", 1.52 - 0.56 * ((i - 1) / (NECK - 1)) ^ 0.8)
	end
	for i = 1, TAIL do
		dragon.tail[i] = put("link", 1.3 - 1.06 * ((i - 1) / (TAIL - 1)) ^ 0.85)
	end
	for i = 1, 4 do
		dragon.legs[i] = put("leg", if i <= 2 then 1.1 else 1.4)
	end
	for i = 1, 2 do
		dragon.wings[i] = { arm = put("arm", WIDE), hand = put("hand", WIDE) }
		dragon.brows[i] = put("brow", 0.92)
	end
	return dragon
end

local function hermite(p0: Vector3, m0: Vector3, p1: Vector3, m1: Vector3, t: number): (Vector3, Vector3)
	local t2, t3 = t * t, t * t * t
	return p0 * (2 * t3 - 3 * t2 + 1) + m0 * (t3 - 2 * t2 + t) + p1 * (3 * t2 - 2 * t3) + m1 * (t3 - t2),
		p0 * (6 * t2 - 6 * t) + m0 * (3 * t2 - 4 * t + 1) + p1 * (6 * t - 6 * t2) + m1 * (3 * t2 - 2 * t)
end

-- A frame at `spot` whose +z is `ahead`, its y as near to `up` as it can be.
local function along(spot: Vector3, ahead: Vector3, up: Vector3): CFrame
	local z = ahead.Unit
	local x = up:Cross(z)
	if x.Magnitude < 1e-3 then
		x = Vector3.new(1, 0, 0):Cross(z)
	end
	x = x.Unit
	return CFrame.fromMatrix(spot, x, z:Cross(x), z)
end

function Dragon.Pose(dragon: Any, body: CFrame, head: CFrame, beat: number, options: Any)
	local s, o = dragon.scale, options
	local b = s * FAT -- what grows out of the body
	local flap = o.flap or 0
	local wave = beat * TAU
	-- With every beat of his wings he is lifted a little.
	body *= C(0, math.sin(wave - 0.6) * 1.1 * s * flap, 0)
	dragon.body:PivotTo(body)
	dragon.head:PivotTo(head)
	local open, angry = o.open or 0, o.angry or 0
	dragon.jaw:PivotTo(head * C(0, -0.1 * s, 1.8 * s) * A(open * 0.72, 0, 0))
	for i, thing in dragon.brows do
		local side = if i == 1 then -1 else 1
		thing:PivotTo(
			head
				* C(side * 2.5 * s, (7.6 - 0.55 * angry) * s, 5.1 * s)
				* A(-0.35, side * 0.3, side * (0.5 * angry - 0.22 * (1 - angry)))
		)
	end

	local from, to = (body * C(0, 2 * b, 6.6 * b)).Position, (head * C(0, 2.4 * s, -0.6 * s)).Position
	local far = (to - from).Magnitude * 1.1
	local out, into = body.ZVector * far + body.YVector * far * 0.35, head.ZVector * far * 0.9
	for i, thing in dragon.neck do
		local t = (i - 0.5) / NECK
		local spot, way = hermite(from, out, to, into, t)
		thing:PivotTo(along(spot, way, body.YVector:Lerp(head.YVector, t)))
	end

	-- The tail: behind him it swings like a rope; at home it lies around the tower.
	local coil = o.coil
	local last, before = nil, (body * C(0, 0.2 * b, -8.4 * b)).Position
	local step = 0
	for i = 1, TAIL + 1 do
		local size = 1.3 - 1.06 * ((math.min(i, TAIL) - 1) / (TAIL - 1)) ^ 0.85
		step += 3.5 * size
		local t = i / TAIL
		local swing = math.sin(wave / 2 - t * 3.4) * 9 * t
		local spot = body
			* C(swing * s, (-3.5 * t + math.sin(wave / 2 - t * 3) * 2.5 * t) * s, -8.4 * b - step * s)
		local place = spot.Position
		if coil and coil.share < 1 then
			local a = coil.from + step * s / coil.radius
			local lies = coil.cframe
				* C(
					math.cos(a) * coil.radius,
					-coil.drop * math.min(1, step * s / coil.radius / TAU * 1.2)
						+ (if i > TAIL - 2 then math.sin(wave / 2) * 1.5 * s else 0),
					math.sin(a) * coil.radius
				)
			local lie = math.clamp(t * 4, 0, 1) * (1 - coil.share)
			place = place:Lerp(lies.Position, lie)
		end
		local thing = if i <= TAIL then dragon.tail[i] else dragon.tip
		local ahead = before - place
		if ahead.Magnitude > 0.01 then
			last = along(if i <= TAIL then place else before, ahead, body.YVector)
			thing:PivotTo(last)
		end
		before = place
	end

	for i, thing in dragon.legs do
		local side = if i % 2 == 1 then -1 else 1
		local front = i <= 2
		local kick = math.sin(wave + i) * 0.12 * flap
		thing:PivotTo(
			body
				* C(
					side * (if front then 4 else 4.6) * b,
					(if front then -1.6 else -2.4) * b,
					(if front then 4.8 else -6.2) * b
				)
				* A((if front then -0.5 else 0.5) * (1 - (o.fold or 0)) + kick, side * 0.2, side * 0.32)
		)
	end

	local fold = o.fold or 0
	local down = math.sin(wave)
	local arm = (0.22 + 0.5 * down * flap) * (1 - fold) + 0.85 * fold
	local hand = (-0.06 + 0.42 * math.sin(wave - 0.9) * flap) * (1 - fold) - 1.15 * fold
	for i, wing in dragon.wings do
		-- tuck = { left, right }: how far one wing alone is folded.
		local own = if o.tuck then o.tuck[i] * (1 - fold) else 0
		local arm, hand = arm + (0.95 - arm) * own, hand + (-1.35 - hand) * own
		local root = body * C((if i == 1 then 4 else -4) * b, 3.4 * b, 4 * b)
		local bone = if i == 1 then root * A(0, 0, arm) else root * A(0, 0, math.pi - arm)
		wing.arm:PivotTo(bone)
		wing.hand:PivotTo(bone * C(22 * WIDE * s, 0, 0) * A(0, 0, if i == 1 then hand else -hand))
	end
end

function Dragon.Hide(dragon: Any)
	Dragon.Pose(dragon, AWAY, AWAY * C(0, 10, 20), 0, {})
end

-- ─── The one who lives here ─────────────────────────────────────────────────────────

function Dragon.Build(place: Any, top: CFrame, scale: number)
	local data: Any = { top = top, dragon = Dragon.New(place, scale), lent = {} }
	place.Data.dragon = data
end

function Dragon.Lend(place: Any, lent: Any)
	if place.Data.dragon then
		table.insert(place.Data.dragon.lent, lent)
	end
end

function Dragon.Step(place: Any, beat: number)
	local data = place.Data.dragon
	if not data then
		return
	end
	local s = data.dragon.scale
	local eye = place:Eye()
	local top = data.top
	-- At home: upright on the highest storey, his chest to whoever comes.
	local to = (eye - top.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % TAU - math.pi, -0.03, 0.03)
		else turn
	local seat = C(top.Position) * A(0, data.turn, 0)
	local body = seat * C(0, 10 * s + math.sin(beat * math.pi / 2) * 0.2 * s, 0) * A(rad(-58), 0, 0)
	local neck = seat * C(0, 29 * s, 9 * s)
	local face = CFrame.lookAt(neck.Position, neck.Position * 2 - eye)
	local head = neck:Lerp(face, 0.75) * A(0, 0, math.sin(beat * math.pi / 4) * 0.08)
	local open, angry, flap, away = 0, 0.2, 0, 0
	local tuck
	for _, lent in data.lent do
		local share = lent.share
		body, head = body:Lerp(lent.body, share), head:Lerp(lent.head, share)
		open += ((lent.open or 0) - open) * share
		angry += ((lent.angry or 0) - angry) * share
		flap += ((lent.flap or 1) - flap) * math.min(1, share * 3)
		away = math.max(away, share)
		tuck = lent.tuck or tuck
	end
	table.clear(data.lent)
	Dragon.Pose(data.dragon, body, head, beat, {
		open = open,
		angry = angry,
		flap = flap,
		fold = 1 - math.min(1, away * 3),
		tuck = tuck,
		coil = {
			cframe = top,
			radius = data.radius or 40,
			drop = 16 * s,
			from = -data.turn - math.pi / 2,
			share = math.min(1, away * 2.5),
		},
	})
end

return Dragon
