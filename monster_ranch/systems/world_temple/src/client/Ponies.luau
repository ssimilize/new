--[[
	Ponies: a body and two wings. They gallop on air, one leap a beat.

		Ponies.New(place, scale) -> pony       Ponies.Step(pony, cframe, beat)      its front (+z) runs ahead
		Ponies.Herd(place, count)              some of them run around the tower      Ponies.Run(place, beat)
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local TAU = 2 * math.pi

local Ponies = {}

function Ponies.New(place: Any, scale: number): Any
	local pony: Any = { scale = scale }
	local at = place:At(0.5, 0, 0)
	pony.body = place:Put("temple/pony", at, { scale = scale, shadow = false })
	pony.right = place:Put("temple/wing", at, { scale = scale * 1.15, shadow = false })
	pony.left = place:Put("temple/wing", at, { scale = scale * 1.15, shadow = false })
	return pony
end

function Ponies.Step(pony: Any, cframe: CFrame, beat: number)
	local s = pony.scale
	local leap = math.sin(beat * TAU)
	local at = cframe * C(0, leap * 1.2 * s, 0) * A(-0.16 * math.cos(beat * TAU), 0, 0)
	pony.body:PivotTo(at)
	local flap = 0.5 - 0.55 * math.cos(beat * TAU + 0.8)
	pony.right:PivotTo(at * C(1.5 * s, 1.9 * s, 0.4 * s) * A(0, 0, flap))
	-- The left one is the right one turned over: its feathers still point behind.
	pony.left:PivotTo(at * C(-1.5 * s, 1.9 * s, 0.4 * s) * A(0, 0, math.pi - flap))
end

function Ponies.Herd(place: Any, count: number)
	place.Data.herd = {}
	for index = 1, count do
		place.Data.herd[index] = { pony = Ponies.New(place, 2.4 - 0.28 * index), index = index }
	end
end

-- Round the tower and a little up and down, one behind the other, the way the flyer goes.
function Ponies.Run(place: Any, beat: number)
	for _, one in place.Data.herd or {} do
		local a = beat / 40 * TAU - one.index * 0.24
		local r = 118 + 9 * (one.index % 2)
		local y = place.Floor + place.Height * (0.36 + 0.05 * math.sin(beat / 9 + one.index))
		local spot = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
		local ahead = Vector3.new(-math.sin(a), 0, math.cos(a))
		Ponies.Step(one.pony, CFrame.lookAt(spot, spot - ahead), beat + one.index * 0.3)
	end
end

return Ponies
