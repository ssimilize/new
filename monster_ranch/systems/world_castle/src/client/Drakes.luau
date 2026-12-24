--[[
	Drakes: baby dragons. A body, and the wings of the large one, small.

		Drakes.New(place, scale) -> drake      Drakes.Step(drake, cframe, beat)      its front (+z) flies ahead
		Drakes.Flock(place, count)             some of them play tag around the tower      Drakes.Run(place, beat)
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local TAU = 2 * math.pi
local WING = 0.17 -- of the large one's

local Drakes = {}

function Drakes.New(place: Any, scale: number): Any
	local drake: Any = { scale = scale, wings = {} }
	local at = place:At(0.5, 0, 0)
	drake.body = place:Put("castle/baby", at, { scale = scale, shadow = false, stay = true })
	for side = 1, 2 do
		drake.wings[side] = {
			arm = place:Put("castle/dragon_arm", at, { scale = scale * WING, shadow = false, stay = true }),
			hand = place:Put("castle/dragon_hand", at, { scale = scale * WING, shadow = false, stay = true }),
		}
	end
	return drake
end

function Drakes.Step(drake: Any, cframe: CFrame, beat: number)
	local s, wave = drake.scale, beat * TAU
	local at = cframe * C(0, math.sin(wave) * 0.9 * s, 0) * A(-0.25, 0, math.sin(wave / 2) * 0.12)
	drake.body:PivotTo(at)
	local arm, hand = 0.35 + 0.6 * math.sin(wave + 0.9), -0.1 + 0.5 * math.sin(wave)
	for side, wing in drake.wings do
		local root = at * C((if side == 1 then 1.6 else -1.6) * s, 1.4 * s, 0.2 * s)
		local bone = root * A(0, 0, if side == 1 then arm else math.pi - arm)
		wing.arm:PivotTo(bone)
		wing.hand:PivotTo(bone * C(22 * WING * s, 0, 0) * A(0, 0, if side == 1 then hand else -hand))
	end
end

function Drakes.Flock(place: Any, count: number)
	place.Data.flock = {}
	for index = 1, count do
		place.Data.flock[index] = { drake = Drakes.New(place, 3.2 - 0.35 * index), index = index }
	end
end

-- Round the tower and up and down, one behind the other, the way the flyer goes.
function Drakes.Run(place: Any, beat: number)
	for _, one in place.Data.flock or {} do
		local a = beat / 36 * TAU - one.index * 0.27
		local r = 124 + 10 * (one.index % 2)
		local y = place.Floor + place.Height * (0.3 + 0.07 * math.sin(beat / 8 + one.index))
		local spot = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
		local ahead = Vector3.new(-math.sin(a), 0, math.cos(a))
		Drakes.Step(one.drake, CFrame.lookAt(spot, spot - ahead), beat * 1.5 + one.index * 0.3)
	end
end

return Drakes
