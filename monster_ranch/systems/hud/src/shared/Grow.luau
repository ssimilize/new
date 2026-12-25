--[[
	Grow: when a finger of light may show her the next body on the ladder. It is a hint, not a sign that stands there: once,
	for SHOW seconds, at a moment when it helps (she has the light, stands free, nothing else is asked of her), then not for
	REST seconds, never at home, never while somebody talks, builds or fights, and never again once she has grown LEARNED
	times.

		local grow = Grow.new(show)                 show(size) -> take back
		grow(dt, size | nil, facts | nil)           size: the story would like it now; nil: it would not
			facts = { light, home, busy, done }     busy: anything else holds her or the screen; done: how often she has grown
]]

local Grow = {}
Grow.SHOW, Grow.REST, Grow.LEARNED = 6, 300, 3

function Grow.new(show: (number) -> () -> ()): (dt: number, size: number?, facts: any) -> ()
	local rest, left = 0, 0
	local back: (() -> ())? = nil
	return function(dt: number, size: number?, facts: any)
		rest = math.max(rest - dt, 0)
		local may = size ~= nil
			and facts ~= nil
			and facts.light
			and not facts.home
			and not facts.busy
			and facts.done < Grow.LEARNED
		if back then
			left -= dt
			if left <= 0 or not may then
				back()
				back = nil
			end
		elseif may and rest == 0 then
			back, left, rest = show(size :: number), Grow.SHOW, Grow.REST
		end
	end
end

return Grow
