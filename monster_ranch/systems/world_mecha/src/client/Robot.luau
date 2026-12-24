--[[
	Robot: the giant of the hangar, put together out of his pieces like a doll. There is only one of him: he stands in his tower with his
	eyes shut until somebody comes, and a moment tells him where he is and what he does.

		Robot.New(place, scale) -> robot
		Robot.Pose(robot, hips, pose)      hips: the middle of his hips, front +z. pose = { chest = CFrame, head = CFrame, both turned round
		                          their joint; left, right = { lift, out, twist, bend }, legs = { { lift, out, bend }, { ... } } in radians;
		                          look = "awake" "happy" "low"; jaw = 0 to 1; jets = 0 to 1; wings, tail = radians they are spread;
		                          rocket = { side, CFrame }: that forearm has left him and flies, its knuckles to -y }
		Robot.Reach(robot, pose, side) -> Vector3       where the knuckles of that hand are, seen from his hips
		Robot.STAND               how high his hips are over his soles, at scale 1
		Robot.Build(place, foot, scale)     the one who lives here       Robot.Step(place, beat)
		Robot.Lend(place, { hips, pose, share })      for this frame. share 0 = at home, 1 = there
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)

local Robot = {}
Robot.STAND = 57

local PIECES = {
	{ "head" },
	{ "jaw" },
	{ "awake" },
	{ "happy" },
	{ "low" },
	{ "chest" },
	{ "hips" },
	{ "tail" },
	{ "shoulder", 2 },
	{ "arm", 2 },
	{ "forearm", 2 },
	{ "thigh", 2 },
	{ "shin", 2 },
	{ "foot", 2 },
	{ "wing", 2 },
	{ "jet", 5 },
}

function Robot.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string): any
		local thing, life = place:Put(
			"mecha/robot_" .. name,
			at,
			{ scale = scale, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life }
	end
	local robot: Any = { scale = scale }
	for _, piece in PIECES do
		if piece[2] then
			robot[piece[1]] = {}
			for i = 1, piece[2] do
				robot[piece[1]][i] = put(piece[1])
			end
		else
			robot[piece[1]] = put(piece[1])
		end
	end
	robot.fist = { put("fist_left"), put("fist") }
	robot.pilot = put("pilot")
	return robot
end

-- What Life moves is told to Life; with reduced motion, or in a picture without one, the thing itself is moved.
local function move(one: any, cframe: CFrame, size: Vector3?)
	if one.life then
		one.life:Move(cframe)
		if size then
			one.life:Stretch(size)
		end
	else
		one.thing:PivotTo(cframe)
	end
end

local NONE = {}

-- Everything of him as CFrames: the joints, seen from his hips, at scale 1 times s.
local function joints(s: number, o: Any): Any
	local out: Any = {}
	local chest = C(0, 4 * s, 0) * (o.chest or CFrame.identity)
	out.chest = chest
	out.head = chest * C(0, 28.4 * s, 0) * (o.head or CFrame.identity)
	for side = 1, 2 do
		local x = if side == 1 then -1 else 1
		local own = (if side == 1 then o.left else o.right) or NONE
		local joint = chest * C(x * 19.6 * s, 19.6 * s, 0)
		-- x first forward and up, then away from the body.
		local arm = joint * A(-(own.lift or 0), 0, x * (own.out or 0.16)) * A(0, own.twist or 0, 0)
		local fore = arm * C(0, -14 * s, 0) * A(-(own.bend or 0.25), 0, 0)
		out[side] = {
			joint = joint * A(-(own.lift or 0) * 0.45, 0, x * math.min(1.2, (own.out or 0.16) * 0.7)),
			arm = arm,
			fore = fore,
			fist = fore * C(0, -20.8 * s, 0) * A(0, x * 0.5, 0),
		}
		local leg = (o.legs and o.legs[side]) or NONE
		local thigh = C(x * 7.6 * s, -4 * s, 0) * A(-(leg.lift or 0), 0, x * (leg.out or 0.07))
		local shin = thigh * C(0, -19 * s, 0) * A(leg.bend or 0, 0, 0)
		out[side].thigh, out[side].shin = thigh, shin
		out[side].foot = shin
			* C(0, -27 * s, 0)
			* A((leg.lift or 0) - (leg.bend or 0) + (leg.toe or 0), x * 0.16, -x * (leg.out or 0.07))
	end
	return out
end

function Robot.Reach(robot: Any, pose: Any, side: number): Vector3
	return (joints(robot.scale, pose)[side].fist * C(0, -11 * robot.scale, 0)).Position
end

local TURN = A(0, math.pi, 0)

function Robot.Pose(robot: Any, hips: CFrame, pose: Any)
	local s, o = robot.scale, pose
	local at = joints(s, o)
	move(robot.hips, hips)
	move(robot.tail, hips * C(0, 2 * s, -8 * s) * A(-(o.tail or 0), 0, 0))
	local chest, head = hips * at.chest, hips * at.head
	move(robot.chest, chest)
	move(robot.pilot, chest * C(0, 6.6 * s, 11.6 * s))
	move(robot.head, head)
	move(robot.jaw, head * C(0, 4.1 * s, 10.6 * s) * A((o.jaw or 0) * 0.5, 0, 0))
	for _, name in { "awake", "happy", "low" } do
		move(robot[name], if o.look == name then head else AWAY)
	end
	local fire = o.jets or 0
	move(
		robot.jet[5],
		if o.rocket then o.rocket[2] * C(0, 23 * s, 0) * A(math.pi, 0, 0) else AWAY,
		Vector3.new(1.5, 1.2, 1.5)
	)
	for side = 1, 2 do
		local x = if side == 1 then -1 else 1
		local own = at[side]
		local fore, fist = hips * own.fore, hips * own.fist
		if o.rocket and o.rocket[1] == side then
			fist = o.rocket[2]
			fore = fist * C(0, 20.8 * s, 0)
		end
		local turn = if side == 1 then TURN else CFrame.identity
		move(robot.shoulder[side], hips * own.joint * turn)
		move(robot.arm[side], hips * own.arm)
		move(robot.forearm[side], fore)
		move(robot.fist[side], fist)
		move(robot.thigh[side], hips * own.thigh)
		move(robot.shin[side], hips * own.shin)
		move(robot.foot[side], hips * own.foot)
		move(robot.wing[side], chest * C(x * 8 * s, 20 * s, -14 * s) * turn * A(0, 0, o.wings or 0))
		-- Fire out of the two bottles and out of his soles.
		local wide = 0.7 + 0.3 * fire
		local size = Vector3.new(wide, fire * 1.3, wide)
		move(robot.jet[side], if fire > 0.02 then chest * C(x * 6.4 * s, 1.4 * s, -12.6 * s) else AWAY, size)
		move(robot.jet[side + 2], if fire > 0.02 then hips * own.foot * C(0, -4 * s, 0) else AWAY, size)
	end
end

function Robot.Build(place: Any, foot: CFrame, scale: number)
	place.Data.robot = {
		robot = Robot.New(place, scale),
		hips = foot * C(0, Robot.STAND * scale, 0),
		lent = {},
	}
end

function Robot.Lend(place: Any, lent: Any)
	if place.Data.robot then
		table.insert(place.Data.robot.lent, lent)
	end
end

function Robot.Step(place: Any, beat: number)
	local data = place.Data.robot
	if not data then
		return
	end
	-- At home: at attention, asleep on his feet, his head on his chest; now and then the chick wakes him.
	local breath = math.sin(beat * math.pi / 4)
	local hips = data.hips
	local pose: Any = {
		look = "low",
		chest = A(0.05 + 0.015 * breath, 0, 0),
		head = A(0.2 + 0.04 * breath, 0, 0),
		left = { lift = 0.05, out = 0.2 },
		right = { lift = 0.05, out = 0.2 },
		wings = -0.5,
	}
	for _, lent in data.lent do
		hips = hips:Lerp(lent.hips, lent.share)
		if lent.share > 0.3 then
			pose = lent.pose
		end
	end
	table.clear(data.lent)
	Robot.Pose(data.robot, hips, pose)
end

return Robot
