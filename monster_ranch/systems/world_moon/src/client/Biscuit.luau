--[[
	Biscuit: the ground of the Moon, 690 studs of it (Kit/floor.luau). Whoever comes from below sees a golden biscuit with a moon
	pressed into it, legs of hares who fell in and kick, and in the hole under the way a round lid with a face. The lid sees them
	coming, gets a fright and breaks; two seconds later the hares have baked a new one.

	From above it is the Moon as everybody knows it, asleep. It wakes when somebody falls towards it, and turns its face so that
	they see it the right way up.
]]
local Flag = require(script.Parent.Flag)

type Any = any

local TAU = 2 * math.pi
local V = Vector3.new
local SIZE = 2.6
local HOLE = 82 * SIZE -- from the middle to the middle of the hole
local REACH = 1000 -- studs up and down in which it moves
local WAKES = 620 -- studs over it
local FRIGHT = 1.1 -- seconds before the flyer is there
local AGAIN = 2.2 -- seconds until the next lid lies there
local CRUMBS = 7
local LEGS = { 1.9, 2.75, 3.7, 4.5 } -- where hares fell in, radians from the hole
local AWAY = CFrame.new(0, 0, 40000) -- aside, not below: who falls looks down, and what lies far below is still drawn

local Biscuit = {}

local function around(angle: number, radius: number, up: number): Vector3
	return V(math.sin(angle) * radius, up, math.cos(angle) * radius)
end

local function ground(place: Any): CFrame
	local own = place.Data.biscuit
	return CFrame.new(0, place.Floor, 0) * CFrame.Angles(0, own.yaw, 0) * CFrame.new(0, 0, own.off)
end

local function add(place: Any, name: string, scale: number): Any
	return place:Put(name, AWAY, { scale = scale, shadow = false })
end

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function pose(place: Any, beat: number)
	local own = place.Data.biscuit
	local home = ground(place)
	local shake = if own.since then math.exp(-own.since * 3) * math.sin(own.since * 26) else 0
	local body = home * CFrame.new(0, 4 * shake, 0) * CFrame.Angles(0.014 * shake, 0, 0.01 * shake)
	own.wheel:PivotTo(body)
	for index, leg in own.legs do
		-- They kick, one after the other, faster when somebody comes.
		local fast = if own.near then 1 else 0.5
		local kick = math.sin((beat * fast + index * 0.37) * TAU)
		leg:PivotTo(
			body
				* CFrame.new(around(LEGS[index], 96 * SIZE, 2))
				* CFrame.Angles(0, LEGS[index] + index, 0)
				* CFrame.Angles(0.16 * kick, 0, 0.1 * math.cos(beat * fast * TAU + index))
		)
	end
	-- Its face: asleep it breathes, awake it rocks with laughter.
	local breath = 2.5 * math.sin(beat / 8 * TAU)
	local face = body
		* CFrame.new(0, 3 * SIZE + breath, -34 * SIZE)
		* CFrame.Angles(0, own.turn, 0)
		* CFrame.Angles(0, if own.awake then 0.05 * math.sin(beat / 2 * TAU) else 0, 0)
	own.nap:PivotTo(if own.awake then AWAY else face)
	own.wake:PivotTo(if own.awake then face else AWAY)
	-- The lid stands upright for whoever looks at it, and shakes when it has seen them.
	local gate = body * CFrame.new(0, -4 * SIZE, HOLE)
	local eye = place:Eye()
	local up = own.up or V(0, 0, -1)
	local flat = V(up.X, 0, up.Z)
	flat = if flat.Magnitude > 0.05 then flat.Unit else V(0, 0, -1)
	local above = eye.Y > gate.Position.Y
	local look = CFrame.lookAt(gate.Position, gate.Position - V(0, if above then 1 else -1, 0), flat)
	if own.since then
		-- The new one comes from above and settles.
		local new = soft((own.since - AGAIN + 0.5) / 0.5)
		own.calm:PivotTo(if new > 0 then look + V(0, 160 * (1 - new), 0) else AWAY)
		own.oh:PivotTo(AWAY)
		for index, crumb in own.crumbs do
			local t = own.since
			local a = index / CRUMBS * TAU
			local far = 30 + 190 * t * math.exp(-t * 0.5)
			local fall = own.way * (120 * t - 60 * t * t)
			crumb:PivotTo(
				if t < 1.8
					then gate * CFrame.new(around(a, far, fall + 14 * math.sin(index * 2))) * CFrame.Angles(
						t * 3 + index,
						a,
						t * 2.4
					)
					else AWAY
			)
		end
	else
		local jitter = if own.scared then 0.05 * math.sin(beat * 9 * TAU) else 0.02 * math.sin(beat / 2 * TAU)
		own.calm:PivotTo(if own.scared then AWAY else look * CFrame.Angles(0, 0, jitter))
		own.oh:PivotTo(if own.scared then look * CFrame.Angles(0, 0, jitter) else AWAY)
		for _, crumb in own.crumbs do
			crumb:PivotTo(AWAY)
		end
	end
end

function Biscuit.Build(place: Any)
	local own = {
		yaw = 0,
		off = 0,
		turn = 0,
		way = 1,
		awake = false,
		wheel = add(place, "moon/biscuit", SIZE),
		nap = add(place, "moon/face_nap", SIZE),
		wake = add(place, "moon/face_wake", SIZE),
		calm = add(place, "moon/lid", SIZE),
		oh = add(place, "moon/lid_oh", SIZE),
		legs = {},
		crumbs = {},
	} :: Any
	for index = 1, place:Few(#LEGS) do
		own.legs[index] = add(place, "moon/stuck", 5)
	end
	for index = 1, CRUMBS do
		own.crumbs[index] = add(place, "moon/crumb", 2.4)
	end
	place.Data.biscuit = own
	Biscuit.Gate(place, V(HOLE, 0, 0))
	own.built = true
end

-- It turns so that its hole is under the way. Beside it the flag goes up.
function Biscuit.Gate(place: Any, at: Vector3)
	local own = place.Data.biscuit
	own.yaw = math.pi / 2 - math.atan2(at.Z, at.X)
	own.off = math.clamp(math.sqrt(at.X * at.X + at.Z * at.Z), HOLE * 0.75, HOLE * 1.25) - HOLE
	pose(place, 0)
	if own.built then
		Flag.Raise(place, ground(place) * CFrame.new(-62 * SIZE, 2, 62 * SIZE))
	end
end

function Biscuit.Step(place: Any, beat: number, dt: number)
	local own = place.Data.biscuit
	if not (own and own.built) then
		return
	end
	local eye = place:Eye()
	local high = eye.Y - place.Floor
	-- A camera that is put somewhere else has no speed.
	local step = if own.high then math.abs(own.high) - math.abs(high) else 1e3
	if math.abs(step) > 60 then
		own.speed = 0
	elseif dt > 0 then
		own.speed += (step / dt - own.speed) * math.min(1, dt * 8)
	end
	own.high = high
	if math.abs(high) > REACH then
		own.scared, own.awake = false, false
		return
	end
	own.near = math.abs(high) < 500
	local camera = workspace.CurrentCamera
	local up = camera and camera.CFrame.UpVector
	own.up = up
	if own.since then
		own.since += dt
		if own.since > AGAIN then
			own.since, own.scared = nil, false
		end
	elseif not own.scared and own.speed > 20 and math.abs(high) / own.speed < FRIGHT then
		own.scared = true
		if place.Stage.Sound then
			place.Stage.Sound:Play(
				"surprised",
				{ at = V(eye.X, place.Floor, eye.Z), volume = 0.9, pitch = 0.9 }
			)
		end
	elseif own.scared and own.speed < 5 then
		own.scared = false -- they went another way
	end
	-- Somebody falls towards it from above.
	local wakes = high > 30 and high < WAKES and own.speed > 20 or own.awake and high > 30 and high < WAKES
	if wakes and not own.awake then
		-- Its forehead is where the flyer has theirs.
		if up then
			local flat = ground(place):VectorToObjectSpace(V(up.X, 0, up.Z))
			if flat.Magnitude > 0.05 then
				own.turn = math.atan2(-flat.X, -flat.Z)
			end
		end
		if place.Stage.Sound then
			place.Stage.Sound:Play("surprised", { at = V(0, place.Floor, 0), volume = 1, pitch = 0.5 })
		end
	end
	own.awake = wakes
	pose(place, beat)
end

function Biscuit.Burst(place: Any, cframe: CFrame, up: boolean)
	local own = place.Data.biscuit
	local fx, sound = place.Stage.Fx, place.Stage.Sound
	if own and own.built then
		own.since, own.way = 0, if up then 1 else -1
	end
	local crust = Color3.fromRGB(243, 180, 94)
	fx:Burst("shatter", cframe.Position, { colour = crust, size = if up then 5 else 3 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	if sound then
		sound:Play("wood", { at = cframe.Position, volume = 1, pitch = 1.2 })
	end
end

return Biscuit
