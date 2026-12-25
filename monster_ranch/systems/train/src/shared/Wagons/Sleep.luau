--!strict
--[[
	Sleep: the guards snore on both sides, and the floor between them is laid out in four pieces. Thin boards creak under a horse (a kitten tiptoes);
	where rubber ducks stand close together a kitten squeaks at every step (a horse steps over them). A guard who wakes hugs whoever it was for his
	pillow and puts it down at the beginning of that piece.
]]

local Strips = require(script.Parent.Strips)

local Sleep = { FIRST = 7, LONG = 7, GAP = 2 }

function Sleep.new(rng: any): any
	local rows, size = {}, rng:Int(0, 1)
	for n = 1, 4 do
		local from = Sleep.FIRST + (n - 1) * (Sleep.LONG + Sleep.GAP)
		rows[n] = { from = from, to = from + Sleep.LONG, size = size }
		size = if n == 3 or rng:Chance(0.75) then 1 - size else size -- never four alike
	end
	return Strips.new(rows)
end

function Sleep.step(state: any, bodies: { any }, now: number, _world: any): { any }
	return Strips.step(state, bodies, now)
end

Sleep.hint = Strips.hint

return Sleep
