--[[
	Owl: the professor, giant of the Star Academy. At home he sits on his books and sleeps through his own lesson, a bubble at his beak.
	There is only one of him; a moment tells him where he is and how he feels.

		Owl.New(place, scale) -> owl
		Owl.Pose(owl, foot, { look, turn, nod, wings, bubble, hat, teapot })       foot: where he stands, front +z. look = "sleep" "wide";
		                          turn = radians his head is turned, any number of times; nod = how far it has sunk forward; wings = 0
		                          hanging, 1 = spread; bubble = its size, 0 none; hat = how high it hops; teapot = true: he is one
		Owl.Build(place, foot, scale)          the one who lives here       Owl.Step(place, beat)
		Owl.Lend(place, { foot, share, ... })  for this frame, with everything Pose knows. share 0 = at home, 1 = there
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)
local TAU = 2 * math.pi

local Owl = {}

function Owl.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string): any
		local thing, life = place:Put(
			"academy/" .. name,
			at,
			{ scale = scale, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life }
	end
	return {
		scale = scale,
		body = put("owl"),
		head = put("owl_head"),
		sleep = put("owl_sleep"),
		wide = put("owl_wide"),
		hat = put("owl_hat"),
		glasses = put("owl_glasses"),
		left = put("owl_wing"),
		right = put("owl_wing"),
		bubble = put("bubble"),
		teapot = put("teapot"),
	}
end

-- What Life moves is told to Life; with reduced motion, or in a picture without one, the thing itself is moved.
local function move(one: any, cframe: CFrame, size: Vector3?)
	if one.life then
		one.life:Move(cframe)
		one.life:Stretch(size or Vector3.one)
	else
		one.thing:PivotTo(cframe)
	end
end

function Owl.Pose(owl: Any, foot: CFrame, options: Any)
	local s, o = owl.scale, options
	local pot = o.teapot == true
	move(owl.teapot, if pot then foot * A(0, 0, o.tilt or 0) else AWAY)
	local body = if pot then AWAY else foot
	move(owl.body, body)
	local nod = o.nod or 0
	local head = if pot
		then AWAY
		else foot * C(0, (26 - nod * 1.6) * s, (0.4 + nod * 3) * s) * A(0, o.turn or 0, 0) * A(
			nod * 0.34,
			0,
			nod * 0.16
		)
	move(owl.head, head)
	move(owl.sleep, if o.look == "sleep" then head else AWAY)
	move(owl.wide, if o.look == "wide" then head else AWAY)
	move(owl.glasses, head * C(0, 6.4 * s, 15.4 * s) * A(-0.12, 0, 0.05))
	move(
		owl.hat,
		head * C(0, (20.6 + (o.hat or 0) * 10) * s, -1.6 * s) * A(-0.1, 0, -0.12 - (o.hat or 0) * 0.3)
	)
	local size = o.bubble or 0
	move(
		owl.bubble,
		if size > 0.03 and not pot then head * C(1.6 * s, 5.4 * s, (16.6 + 5 * size) * s) else AWAY,
		Vector3.one * math.max(0.05, size)
	)
	for side = -1, 1, 2 do
		local spread = o.wings or 0
		local shoulder = body
			* C(side * 11.4 * s, 21.6 * s, 0.6 * s)
			* A(0, if side < 0 then math.pi else 0, 0)
			* A(0, 0, 0.16 + spread * 1.5)
		move(if side > 0 then owl.left else owl.right, shoulder)
	end
end

function Owl.Build(place: Any, foot: CFrame, scale: number)
	place.Data.owl = { owl = Owl.New(place, scale), foot = foot, lent = {} }
end

function Owl.Lend(place: Any, lent: Any)
	if place.Data.owl then
		table.insert(place.Data.owl.lent, lent)
	end
end

function Owl.Step(place: Any, beat: number)
	local data = place.Data.owl
	if not data then
		return
	end
	local to = (place:Eye() - data.foot.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % TAU - math.pi, -0.03, 0.03)
		else turn
	local foot = C(data.foot.Position) * A(0, data.turn, 0)
	-- At home he sleeps: the bubble comes and goes with his breath.
	local breath = 0.5 - 0.5 * math.cos(beat * math.pi / 2)
	local pose: Any = { look = "sleep", nod = 0.7 + 0.3 * breath, bubble = 0.4 + 0.7 * breath }
	for _, lent in data.lent do
		foot = foot:Lerp(lent.foot, lent.share)
		if lent.share > 0.3 then
			pose = lent
		end
	end
	table.clear(data.lent)
	Owl.Pose(data.owl, foot, pose)
end

return Owl
