--[[
	Riders: teddy and robot with their one arm that does something, and mice in paper planes.

		Riders.New(place, kind, scale) -> rider           kind "teddy" "robot"
		Riders.Pose(rider, cframe, arm)                   arm = angle in degrees, 0 = straight up, or "hush": a paw before the mouth
		Riders.Drop(place, rider)
		Riders.Flock(place, count)      Riders.Fly(place, beat)      paper planes that circle through the room
]]

type Any = any

local C, A, rad = CFrame.new, CFrame.Angles, math.rad
local TAU = 2 * math.pi
-- Where the arm begins, and which way it lies before the mouth.
local ARMS = {
	teddy = { spot = C(3, 6, 0.6), hush = C(2.9, 3.3, 3.5) * A(rad(17), 0, rad(29)) },
	robot = { spot = C(3.5, 7, 0), hush = C(3.6, 5.2, 3.2) * A(rad(4), 0, rad(38)) },
}

local Riders = {}

function Riders.New(place: Any, kind: string, scale: number): Any
	local at = place:At(0.5, 0, 0)
	return {
		scale = scale,
		kind = kind,
		body = place:Put("toys/" .. kind, at, { scale = scale, shadow = false, stay = true }),
		arm = place:Put("toys/" .. kind .. "_arm", at, { scale = scale, shadow = false, stay = true }),
	}
end

local function sized(cframe: CFrame, scale: number): CFrame
	return cframe.Rotation + cframe.Position * scale
end

function Riders.Pose(rider: Any, cframe: CFrame, arm: any)
	local own = ARMS[rider.kind]
	rider.body:PivotTo(cframe)
	rider.arm:PivotTo(
		cframe
			* (
				if arm == "hush"
					then sized(own.hush, rider.scale)
					else sized(own.spot, rider.scale) * A(0, 0, -rad(arm))
			)
	)
end

function Riders.Drop(place: Any, rider: Any)
	place:Drop(rider.body)
	place:Drop(rider.arm)
end

function Riders.Flock(place: Any, count: number)
	place.Data.planes = {}
	for index = 1, count do
		place.Data.planes[index] = place:Put(
			"toys/plane",
			place:At(0.5, 0, 0),
			{ scale = 2.2 - 0.2 * index, shadow = false, stay = true }
		)
	end
end

function Riders.Fly(place: Any, beat: number)
	for index, plane in place.Data.planes or {} do
		local a = beat / 30 * TAU - index * 0.4
		local r = 150 + 12 * (index % 2)
		local y = place.Floor + place.Height * (0.5 + 0.1 * math.sin(beat / 7 + index * 1.7))
		local spot = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
		local ahead = Vector3.new(-math.sin(a), 0.16 * math.cos(beat / 7 + index * 1.7), math.cos(a))
		plane:PivotTo(CFrame.lookAt(spot, spot - ahead) * A(0, 0, -0.35 + 0.1 * math.sin(beat / 2 + index)))
	end
end

return Riders
