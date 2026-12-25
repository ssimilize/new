--[[
	Hops: who has just come down from a jump. The server hears five times a second how high somebody's feet are; that is enough for a landing.

		local mem = {}                                       one table for one game
		Hops.landed(mem, id, up) -> studs | nil         how high the jump was, in the step in which she is down again
]]
local Hops = {}

local UP, DOWN = 3.5, 1.6 -- studs over the ground: she is in the air, she is down

function Hops.landed(mem: any, id: any, up: number): number?
	local jump = mem[id]
	if not jump then
		if up > UP then
			mem[id] = { peak = up, low = up }
		end
		return nil
	end
	local peak = jump.peak
	if up < DOWN then
		mem[id] = nil
		return peak
	elseif up > jump.low + 1.5 and jump.low < peak * 0.7 then
		-- she rises again after falling: whoever jumps without a pause is on the ground between two of the five messages
		mem[id] = { peak = up, low = up }
		return peak
	elseif up > peak then
		jump.peak, jump.low = up, up
	else
		jump.low = math.min(jump.low, up)
	end
	return nil
end

return Hops
