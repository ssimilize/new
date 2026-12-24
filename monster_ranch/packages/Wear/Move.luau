--!native
--!optimize 2
--[[
	Move: wings, tails and packs that move in a way of their own. Pure numbers; design/HERO.md, 4. Sway calls feel and run.
	Written by the lane hero-wings.

	A piece makes its bones as always, w:Chain({ points, above, side?, ... }), and adds
		kind = "own"
		from = { 0, 1, 0, 3 }        the bone each one hangs on, 0 = the joint `above`; without it every bone on the one before
		move = function(i, s) -> CFrame      how bone i stands now: turned and shifted around its own point, in the axes of the
		                             body (+X her right, +Y up, +Z behind her); CFrame.identity = as it was modelled
	s, the same for all pieces of one hero, new every step:
		time dt          seconds                      phase        the beat of the pose, runs with its pace; sin(s.phase) = one stroke
		open             0 folded .. 1 spread         up sweep bend beat flat     the raw numbers of the pose (Poses: wings)
		air              Vector3, how the air streams past her, studs a second in her own axes (+Y = towards her head, a dive)
		speed            its strength, 0..40          turn         degrees a second she turns, + = to her left
		jolt             Vector3, how suddenly that changes, in her axes: what is loose swings against it
		high             Vector3, where the sky is, in her axes: what hangs looks the other way, what burns that way
		lift             0..1 awakening
		event since      what happened to her last (Mood.FEEL: "star" "bump" "launch" ...) and how many seconds ago; or nil, 99
		own              a table that stays, one for every chain: springs, how far a wheel has turned
		side             the chain's own: 1 right, -1 left
		warp, base       CFrame: what moves its joint, and the bone above this one, from the bind pose into the world. A thing
		                 in the hand asks it where up is
	Never a random number: two screens show the same hero.

		Move.new() -> s
		Move.feel(s, dt, { time, phase, wings, wind, lift, body = what moves the skin of the waist into the world })     once a step
		Move.run(s, chain, own, warp, warps)       chain: the row; own: the table that stays; warp: of its joint
	For the pieces:
		Move.spring(own, key, goal, quick, calm, dt) -> number       comes after, swings over (calm 0.2) or not (1)
		Move.beat(phase) -> number                 a stroke, -1..1: down is quick, up is slow
		Move.turn(x, y, z) -> CFrame               degrees: nod, turn, roll
		Move.level(s, own, quick, calm, swing) -> CFrame      whatever the hand does, this stays upright (a lantern, a balloon): comes
		                                           after, and leans with the air and with what is sudden, `swing` degrees at most
		Move.to(way) -> CFrame                     what stood upright points along `way`
		Move.wave(t, n) -> number                  uneven and restless, about -1..1, never the same twice in a row
]]

type Any = any

local Move = {}

local sin, exp, rad, clamp = math.sin, math.exp, math.rad, math.clamp
local MIDDLE = Vector3.new(0, 2.35, 0)
local UP: Vector3 = Vector3.yAxis

function Move.new(): Any
	return {
		time = 0,
		dt = 0,
		phase = 0,
		open = 0,
		up = 0,
		sweep = 0,
		bend = 0,
		beat = 0,
		flat = 0,
		air = Vector3.zero,
		speed = 0,
		turn = 0,
		high = Vector3.yAxis,
		jolt = Vector3.zero,
		lift = 0,
		since = 99,
		side = 1,
		body = CFrame.identity,
		warp = CFrame.identity,
		base = CFrame.identity,
		own = {},
	}
end

function Move.feel(s: Any, dt: number, o: Any)
	local wings, body: CFrame = o.wings, o.body
	s.time, s.dt, s.phase, s.lift = o.time, dt, o.phase, o.lift or 0
	s.event, s.since = o.event, o.since or 99
	s.up, s.sweep, s.bend, s.beat, s.flat = wings.up, wings.sweep, wings.bend, wings.beat, wings.flat or 0
	s.open = clamp((s.up + 20) / 32 + 0.75 * s.flat, 0, 1)
	local at, look = body * MIDDLE, body.LookVector
	local pace, turn = Vector3.zero, 0
	if s.at and dt > 0 then
		pace = (at - s.at) / dt
		local was: Vector3 = s.look
		if pace.Magnitude > 400 or was:Dot(look) < 0.5 then
			pace = Vector3.zero -- a jump, not a way
		else
			turn =
				clamp(math.deg(math.asin(clamp(was:Cross(look):Dot(body.UpVector), -1, 1))) / dt, -360, 360)
		end
	end
	s.at, s.look, s.body = at, look, body
	s.high = body:VectorToObjectSpace(Vector3.yAxis)
	local air = body:VectorToObjectSpace((o.wind or Vector3.zero) - pace)
	if air.Magnitude > 40 then
		air = air.Unit * 40
	end
	local share = 1 - exp(-dt * 9)
	local new = s.air:Lerp(air, share)
	s.jolt = if dt > 0 then (new - s.air) / dt else Vector3.zero
	s.air, s.speed = new, new.Magnitude
	s.turn += (turn - s.turn) * share
end

function Move.run(s: Any, chain: Any, own: Any, warp: CFrame, warps: { CFrame })
	s.own, s.side, s.warp = own, chain.side or 1, warp
	local from, points, bones, move = chain.from, chain.points, chain.bones, chain.move
	for i, id in bones do
		local p, above = points[i], if from then from[i] else i - 1
		local base = if above == 0 then warp else warps[bones[above]]
		s.base = base
		warps[id] = base * CFrame.new(p) * move(i, s) * CFrame.new(-p)
	end
end

function Move.spring(own: Any, key: any, goal: number, quick: number, calm: number, dt: number): number
	local one = own[key]
	if not one then
		one = { goal, 0 }
		own[key] = one
	end
	local steps = math.max(1, math.ceil(dt * 60))
	local h = dt / steps
	for _ = 1, steps do
		one[2] = (one[2] + (goal - one[1]) * quick * quick * h)
			/ (1 + 2 * calm * quick * h + quick * quick * h * h)
		one[1] += one[2] * h
	end
	return one[1]
end

function Move.level(s: Any, own: Any, quick: number, calm: number, swing: number): CFrame
	local body: CFrame, base: CFrame = s.body, s.base
	local dt = s.dt
	-- In the axes of her body the air comes from before her; what hangs or floats is left behind.
	local much = swing / 40
	local x = clamp(s.air.Z * much + s.jolt.Z * 0.03, -swing, swing)
	local z = clamp(-s.air.X * much - s.jolt.X * 0.03 + s.turn * 0.05, -swing, swing)
	x = Move.spring(own, "levelx", x, quick, calm, dt)
	z = Move.spring(own, "levelz", z, quick, calm, dt)
	local look = body.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	-- Head down or on her back there is no before: then the way her belly shows.
	if flat.Magnitude < 0.35 then
		local up = body.UpVector
		flat = Vector3.new(up.X, 0, up.Z)
	end
	local goal = CFrame.lookAt(Vector3.zero, flat.Unit) * CFrame.Angles(rad(x), 0, rad(z))
	return base.Rotation:Inverse() * goal
end

function Move.beat(phase: number): number
	return sin(phase) + 0.22 * sin(2 * phase)
end

function Move.turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(rad(x), rad(y), rad(z))
end

function Move.to(way: Vector3): CFrame
	local size = way.Magnitude
	if size < 1e-4 then
		return CFrame.identity
	end
	local goal = way / size
	local turn = clamp(goal.Y, -1, 1)
	if turn > 0.99999 then
		return CFrame.identity
	elseif turn < -0.99999 then
		return CFrame.Angles(math.pi, 0, 0)
	end
	return CFrame.fromAxisAngle(UP:Cross(goal).Unit, math.acos(turn))
end

function Move.wave(t: number, n: number): number
	return 0.5 * sin(t + n * 1.7) + 0.3 * sin(t * 1.73 + n * 2.9) + 0.2 * sin(t * 3.11 + n * 4.3)
end

return Move
