--[[
	Guard: a knight with a lance, and what is roasted on its tip.

		Guard.New(place, kind, scale, long) -> guard       kind "cat" "bunny"; long = scale of the lance
		Guard.Pose(guard, cframe, lance, hop)               lance = CFrame about his paw
		Guard.Toast(guard, done)                            raw or roasted      Guard.Drop(place, guard)
]]

type Any = any

local C = CFrame.new
local AWAY = C(0, 0, 40000)

local Guard = {}

function Guard.New(place: Any, kind: string, scale: number, long: number, food: number?): Any
	local at = place:At(0.5, 0, 0)
	return {
		scale = scale,
		long = long,
		done = false,
		body = place:Put("castle/knight_" .. kind, at, { scale = scale, shadow = false, stay = true }),
		lance = place:Put("castle/lance", at, { scale = long, shadow = false, stay = true }),
		raw = place:Put("castle/mallow", at, { scale = food or scale, shadow = false, stay = true }),
		roasted = place:Put("castle/mallow_done", at, { scale = food or scale, shadow = false, stay = true }),
	}
end

function Guard.Pose(guard: Any, cframe: CFrame, lance: CFrame, hop: number?)
	local s = guard.scale
	cframe *= C(0, (hop or 0) * s, 0)
	guard.body:PivotTo(cframe)
	local held = cframe * C(4.1 * s, 6.4 * s, 2.6 * s) * lance
	guard.lance:PivotTo(held)
	-- The marshmallow looks where its knight looks.
	local tip = held * C(0, 15.6 * guard.long, 0)
	guard.raw:PivotTo(if guard.done then AWAY else tip)
	guard.roasted:PivotTo(if guard.done then tip else AWAY)
end

function Guard.Drop(place: Any, guard: Any)
	for _, thing in { guard.body, guard.lance, guard.raw, guard.roasted } do
		place:Drop(thing)
	end
end

function Guard.Toast(guard: Any, done: boolean)
	guard.done = done
end

return Guard
