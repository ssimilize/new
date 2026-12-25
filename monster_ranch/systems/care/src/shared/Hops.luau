--[[
	Hops: who has just come down from a jump. The server hears five times a second how high somebody's feet are; that is enough for a landing.

		local mem = {}                                       one table for one game
		Hops.landed(mem, id, up) -> studs | nil         how high the jump was, in the step in which she is down again
]]
local Hops = {}

local UP, DOWN = 3.5, 1.6 -- studs over the ground: she is in the air, she is down

function Hops.landed(mem: any, id: any, up: number): number?
	local peak = mem[id]
	if up > UP then
		mem[id] = math.max(peak or 0, up)
	elseif peak and up < DOWN then
		mem[id] = nil
		return peak
	end
	return nil
end

return Hops
