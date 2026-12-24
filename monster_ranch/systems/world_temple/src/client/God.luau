--[[
	God: the hamster on his throne, and the thunder he makes of himself. The storm hangs over the tower and looks at the flyer. A
	moment may borrow it: then it comes down beside the way, opens like a door, and the hamster stands in it.

		God.Build(place, top, scale)     throne on the tower, storm over it
		God.Lend(place, { at, share, open, sunk, god })     for this frame: the storm at `at` (0 = home, 1 = there), its halves
		                                  open (0 to 1) and `sunk` studs lower, the hamster at `god` (nil = he sits at home)
		God.Step(place, beat)
]]

type Any = any

local C, A, rad = CFrame.new, CFrame.Angles, math.rad

local God = {}

local SEAT = 48.8 -- studs over the foot of the throne: the top of his cushions
local SMALL, TALL = 1.5, 5 -- his size at home, and in the storm
local STORM = 1.15
local HINGE = 58 -- studs from the middle of the storm to its outer edge

function God.Build(place: Any, top: CFrame, scale: number)
	place:Put("temple/throne", top, { scale = scale, shadow = false })
	local data: Any = { seat = top * C(0, SEAT * scale, 3 * scale), halves = {} }
	place.Data.god = data
	data.home = place:At(0.79, 0, 0)
	for index, name in { "storm_left", "storm_right" } do
		data.halves[index] = place:Put("temple/" .. name, data.home, { scale = STORM, shadow = false })
	end
	-- Two of him, one size each: only one can ever be seen.
	data.bodies = {}
	for index, size in { SMALL * scale, TALL } do
		data.bodies[index] = {
			size = size,
			body = place:Put("temple/hamster", data.seat, { scale = size, shadow = false }),
			arms = place:Put("temple/thunder", data.seat, { scale = size, shadow = false }),
		}
	end
	data.puff = place:Put("temple/puff", data.seat, { scale = 2.2, shadow = false })
end

function God.Lend(place: Any, lent: Any)
	if place.Data.god then
		place.Data.god.lent = lent
	end
end

local function toward(from: Vector3, to: Vector3): number
	return math.atan2(to.X - from.X, to.Z - from.Z)
end

function God.Step(place: Any, beat: number)
	local data = place.Data.god
	if not data then
		return
	end
	local lent = data.lent
	data.lent = nil
	local eye = place:Eye()
	local home = data.home * C(0, math.sin(beat * math.pi / 4) * 3, 0)
	-- At home it looks at whoever comes, a little from above.
	home = C(home.Position) * A(0, toward(home.Position, eye), 0) * A(rad(14), 0, 0)
	local storm = if lent then home:Lerp(lent.at, lent.share) else home
	local open = if lent then lent.open else 0
	local sunk = if lent then lent.sunk or 0 else 0
	for index, thing in data.halves do
		local side = if index == 1 then -1 else 1
		-- It opens like a door, hinged at its outer edge, and sinks: all the hot air goes out of it.
		local hinge = C(side * HINGE * STORM, 0, 0)
		thing:PivotTo(
			storm
				* C(side * 14 * open, -46 * STORM - 118 * open - sunk, -30 * open)
				* hinge
				* A(0, side * open * 0.9, side * open * -0.35)
				* hinge:Inverse()
		)
	end
	local away = C(0, 0, 40000)
	for index, one in data.bodies do
		local at
		if index == 1 then
			at = if lent and lent.god
				then away
				else data.seat * A(
					0,
					toward(data.seat.Position, eye) - toward(Vector3.zero, data.seat.LookVector * -1),
					0
				)
		else
			at = if lent and lent.god then lent.god else away
		end
		-- He stamps with both feet, and shakes his bolt.
		local hop = math.abs(math.sin(beat * math.pi)) * 0.6 * one.size
		at *= C(0, hop, 0)
		one.body:PivotTo(at * A(0, 0, math.sin(beat * math.pi) * 0.06))
		one.arms:PivotTo(at * C(0, 5.2 * one.size, 0) * A(0, 0, math.sin(beat * math.pi) * 0.14))
	end
	data.puff:PivotTo(if lent and lent.god then lent.god else away)
end

return God
