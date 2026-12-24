--[[
	Reel: what Film City is wound on, 340 studs from the middle to the rim, five holes in it. In two of them roll eyes and look at
	whoever flies here. The film runs around the rim, a picture a beat, and those who live here ride on it.

	The way goes through the fifth hole. A countdown is stretched over it: three, two, one, by how long the flyer still has; then
	they are through, rags fly, the eyes blink, the film jumps. Two seconds later a new one hangs there, back at three.
	Kit/floor.luau holds the recipes; everything moves in twelve drawings a second, as the old film did.
]]

type Any = any

local TAU = 2 * math.pi
local V = Vector3.new
local SIZE = 2.6
local HOLE = 82 * SIZE -- from the hub to the middle of a hole
local EDGE = 122 * SIZE -- where the film runs
local REACH = 900 -- studs up and down in which it moves
local AGAIN = 2.2 -- seconds until the next countdown hangs there
local STRIPS = 8
local RIDERS = { "cat", "bulldog", "frog", "teapot", "postbox", "flower" }
local AWAY = CFrame.new(0, 0, 40000) -- aside, not below: who falls looks down, and what lies far below is still drawn

local Reel = {}

local function around(angle: number, radius: number, up: number): Vector3
	return V(math.sin(angle) * radius, up, math.cos(angle) * radius)
end

local function ground(place: Any): CFrame
	local own = place.Data.reel
	return CFrame.new(0, place.Floor, 0) * CFrame.Angles(0, own.yaw, 0) * CFrame.new(0, 0, own.off)
end

local function add(place: Any, name: string, scale: number, more: Any?): Any
	local options = more or {}
	options.scale, options.shadow = scale, false
	return place:Put(name, AWAY, options)
end

-- A jump, and then it stands: how a film goes from picture to picture.
local function notch(beat: number): number
	local share = beat % 1
	return math.floor(beat) + math.clamp(share / 0.18, 0, 1)
end

local function pose(place: Any, beat: number)
	local own = place.Data.reel
	local home = ground(place)
	local shake = if own.since then math.exp(-own.since * 3) * math.sin(own.since * 30) else 0
	local body = home * CFrame.new(0, 3 * shake, 0) * CFrame.Angles(0.012 * shake, 0, 0.012 * shake)
	own.wheel:PivotTo(body)
	-- The film: four pictures to a strip, one picture a beat.
	local run = notch(beat) / 4 / STRIPS * TAU
	for index, strip in own.strips do
		strip:PivotTo(body * CFrame.Angles(0, index / STRIPS * TAU + run, 0))
	end
	for index, rider in own.riders do
		local angle = (index + 0.5) / #own.riders * TAU + run
		local hop = math.abs(math.sin((beat + index * 0.5) * math.pi))
		rider:PivotTo(
			body
				* CFrame.new(around(angle, EDGE, 7 * SIZE + 9 * hop))
				-- They look outwards, or at the flyer.
				* CFrame.Angles(0, angle + 0.5 * math.sin(beat / 2 * TAU + index), 0)
				* CFrame.Angles(0, 0, 0.16 * math.sin(beat * math.pi + index))
		)
	end
	-- The eyes roll after whoever flies here.
	local eye = place:Eye()
	local shut = own.since ~= nil and own.since < 0.5 or beat % 12 > 11.7
	for index, one in own.eyes do
		local at = body * CFrame.new(around((index * 2 - 3) * TAU / 5, HOLE, 0))
		local away = eye - at.Position
		local look = if away.Magnitude > 1 then CFrame.lookAt(at.Position, at.Position - away) else at
		one.open:PivotTo(if shut then AWAY else look)
		one.shut:PivotTo(if shut then look else AWAY)
	end
	-- The countdown stands upright for whoever looks at it.
	local gate = body * CFrame.new(0, 0, HOLE)
	local up = place.Stage.Camera and own.up or V(0, 0, -1)
	local flat = V(up.X, 0, up.Z)
	flat = if flat.Magnitude > 0.05 then flat.Unit else V(0, 0, -1)
	local above = eye.Y > gate.Position.Y
	local face = CFrame.lookAt(gate.Position, gate.Position - V(0, if above then 1 else -1, 0), flat)
	for number = 1, 3 do
		local there = not own.since and own.count == number
		own.leads[number]:PivotTo(if there then face else AWAY)
	end
	own.rags:PivotTo(if own.since then face * CFrame.Angles(0, 0, 0.05 * math.sin(own.since * 9)) else AWAY)
end

function Reel.Build(place: Any)
	local own = {
		yaw = 0,
		off = 0,
		count = 3,
		wheel = add(place, "film/reel", SIZE),
		rags = add(place, "film/lead_torn", SIZE),
		leads = {},
		eyes = {},
		strips = {},
		riders = {},
	} :: Any
	for number = 1, 3 do
		own.leads[number] = add(place, "film/lead_" .. number, SIZE)
	end
	for index = 1, 2 do
		own.eyes[index] = {
			open = add(place, "film/eyeball", SIZE),
			shut = add(place, "film/eyeball_shut", SIZE),
		}
	end
	for index = 1, STRIPS do
		own.strips[index] = add(place, "film/strip", SIZE)
	end
	for index = 1, place:Few(#RIDERS) do
		own.riders[index] = add(place, "film/" .. RIDERS[index], 8)
	end
	place.Data.reel = own
	Reel.Gate(place, V(HOLE, 0, 0))
	own.built = true
end

-- It turns so that its fifth hole is under the way.
function Reel.Gate(place: Any, at: Vector3)
	local own = place.Data.reel
	own.yaw = math.pi / 2 - math.atan2(at.Z, at.X)
	own.off = math.clamp(math.sqrt(at.X * at.X + at.Z * at.Z), HOLE * 0.75, HOLE * 1.25) - HOLE
	pose(place, 0)
end

function Reel.Step(place: Any, beat: number, dt: number)
	local own = place.Data.reel
	if not (own and own.built) then
		return
	end
	local eye = place:Eye()
	local high = eye.Y - place.Floor
	-- How many seconds the flyer still has: by how fast the lens comes nearer.
	-- A camera that is put somewhere else has no speed.
	local step = if own.high then math.abs(own.high) - math.abs(high) else 1e3
	if math.abs(step) > 60 then
		own.speed = 0
	elseif dt > 0 then
		own.speed += (step / dt - own.speed) * math.min(1, dt * 8)
	end
	own.high = high
	if math.abs(high) > REACH then
		own.count = 3
		return
	end
	local camera = workspace.CurrentCamera
	own.up = camera and camera.CFrame.UpVector
	if own.since then
		own.since += dt
		if own.since > AGAIN then
			own.since, own.count = nil, 3
		end
	else
		local left = if own.speed > 20 then math.abs(high) / own.speed else 9
		local count = if left < 0.45 then 1 elseif left < 0.95 then 2 else 3
		if count ~= own.count then
			if count < own.count and place.Stage.Sound then
				place.Stage.Sound:Play(
					"toggle",
					{ at = V(eye.X, place.Floor, eye.Z), pitch = 0.7 + 0.2 * (3 - count) }
				)
			end
			own.count = count
		end
	end
	-- Twelve drawings a second; the eyes would stutter less than that.
	local drawing = math.floor(beat * 6)
	if drawing ~= own.drawing or own.since then
		own.drawing = drawing
		pose(place, beat)
	end
end

function Reel.Burst(place: Any, cframe: CFrame, up: boolean)
	local own = place.Data.reel
	local fx, sound = place.Stage.Fx, place.Stage.Sound
	if own and own.built then
		own.since = 0
	end
	fx:Burst(
		"impact",
		cframe.Position,
		{ size = if up then 7 else 5, colour = Color3.fromRGB(244, 239, 226) }
	)
	fx:Flash(Color3.fromRGB(255, 244, 214), 0.16, 0.35)
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	if sound then
		sound:Play("rip", { at = cframe.Position, volume = 1 })
	end
end

return Reel
