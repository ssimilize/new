--[[
	Wheel: the ground of Clay Canyon is a potter's wheel as big as a town, ropes of clay in two rings, and with it turns
	everybody who sits on it or hangs below it. It does not turn by the clock but by the height of whoever comes: that way it
	stands exactly right when he arrives, however fast he is. It moves on twos, twelve pictures a second, like all clay.

	Where the way goes through, somebody has his mouth open. He is as surprised as you are.
]]

type Any = any

local TAU = 2 * math.pi
local OUTER, INNER = { radius = 242, count = 12 }, { radius = 114, count = 8 }
local TURN = 0.0013 -- radians for each stud of height
local REACH = 640 -- studs up and down in which it turns
local PICTURE = 1 / 12

-- Who rides: name, angle in turns, radius, height, scale, yaw in degrees, below = hanging head down.
local BELOW = {
	{ "clay/llama", 0.085, 205, 3.1, 90 },
	{ "clay/goat", 0.17, 268, 4, 0 },
	{ "clay/worm", 0.235, 236, 4.6, 40 },
	{ "clay/tortoise", 0.33, 262, 3.4, 60 },
	{ "clay/owl", 0.41, 212, 4.2, -20 },
	{ "clay/worm", 0.5, 262, 5.6, 200 },
	{ "clay/dillo", 0.585, 230, 4, 100 },
	{ "clay/llama", 0.68, 266, 3.6, -40 },
	{ "clay/goat", 0.76, 212, 3.4, 60 },
	{ "clay/worm", 0.835, 250, 4.8, 0 },
	{ "clay/owl", 0.92, 262, 4.6, 80 },
	{ "clay/worm", 0.2, 116, 3.6, 0 },
	{ "clay/tortoise", 0.62, 118, 3, 0 },
}
local ABOVE = {
	{ "clay/print", 0.12, 236, 1.5, 0 },
	{ "clay/print", 0.61, 244, 1.7, 90 },
	{ "clay/tree", 0.21, 292, 3.6, 0 },
	{ "clay/tree", 0.245, 270, 2.6, 0 },
	{ "clay/cactus", 0.33, 285, 4.4, 180 },
	{ "clay/pots", 0.42, 262, 4.6, 0 },
	{ "clay/tree", 0.71, 288, 4, 0 },
	{ "clay/cactus", 0.79, 260, 3.6, 180 },
	{ "clay/hoodoo", 0.88, 282, 2.1, 0 },
	{ "clay/pots", 0.12, 108, 3.4, 0 },
	{ "clay/cactus", 0.52, 112, 3, 180 },
}

local Wheel = {}

local function place_(place: Any, one: Any): CFrame
	local a = (one.angle + place.Data.wheel.turn) * TAU
	return CFrame.new(math.cos(a) * one.radius, place.Floor + one.dy, math.sin(a) * one.radius)
		* CFrame.Angles(0, math.pi / 2 - a, 0)
		* one.turn
end

local function add(place: Any, name: string, one: Any, scale: number?): Any
	local wheel = place.Data.wheel
	one.thing = place:Put(name, place_(place, one), { scale = scale or 1, shadow = false })
	table.insert(wheel.riders, one)
	return one
end

local function turnAll(place: Any)
	for _, one in place.Data.wheel.riders do
		one.thing:PivotTo(place_(place, one))
	end
end

function Wheel.Build(place: Any)
	place.Data.wheel = { turn = 0, base = 0, riders = {}, wait = 0, shown = 0 }
	for index = 1, OUTER.count do
		local one = add(place, if index == 1 then "clay/wheel_face" else "clay/wheel", {
			angle = (index - 1) / OUTER.count,
			radius = OUTER.radius,
			dy = 0,
			turn = CFrame.identity,
		})
		if index == 1 then
			place.Data.wheel.face = one
		end
	end
	for index = 1, INNER.count do
		add(place, "clay/wheel_in", {
			angle = (index - 1) / INNER.count,
			radius = INNER.radius,
			dy = 0,
			turn = CFrame.identity,
		})
	end
	for below, list in { ABOVE, BELOW } do
		for index = 1, place:Few(#list) do
			local row = list[index]
			local turn = CFrame.Angles(0, math.rad(row[5]), 0)
			add(place, row[1], {
				angle = row[2],
				radius = row[3],
				dy = if below == 2 then -10 else 10,
				turn = if below == 2 then CFrame.Angles(math.pi, 0, 0) * turn else turn,
			}, row[4])
		end
	end
end

-- He with the open mouth sits where the way goes through.
function Wheel.Gate(place: Any, at: Vector3)
	place.Data.wheel.base = math.atan2(at.Z, at.X) / TAU
	Wheel.Step(place, 0, 1)
end

function Wheel.Step(place: Any, _beat: number, dt: number)
	local wheel = place.Data.wheel
	if not wheel then
		return
	end
	wheel.wait += dt
	if wheel.wait < PICTURE then
		return
	end
	wheel.wait = if dt >= PICTURE then 0 else wheel.wait - PICTURE
	local away = math.clamp(place:Eye().Y - place.Floor, -REACH, REACH)
	local turn = wheel.base + away * TURN / TAU
	if math.abs(turn - wheel.turn) > 0.00005 then
		wheel.turn = turn
		turnAll(place)
	end
end

function Wheel.Burst(place: Any, cframe: CFrame, up: boolean)
	local wheel = place.Data.wheel
	local face = wheel and wheel.face
	if face and face.thing.Name == "clay/wheel_face" then
		face.thing = place:Swap(face.thing, "clay/wheel_hole")
	end
	place.Stage.Sound:Play("splat", { at = cframe.Position })
	local fx = place.Stage.Fx
	for index, colour in { place.Colours.base, place.Colours.third, place.Colours.accent } do
		if up or index == 1 then
			fx:Burst("shatter", cframe.Position, { colour = colour, size = if up then 3 + index else 2.5 })
		end
	end
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Wheel
