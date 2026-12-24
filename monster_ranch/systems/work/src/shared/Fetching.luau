--[[
	Fetching, rules: what comes out of the fetching post, as far as both sides count it. The numbers: Config.

		Rules.hammock(x, y, z, scale) -> boolean     is she in the great hammock? x y z = her feet from its foot, in its own turn; scale =
		                                             how much larger than it was made it stands
]]
local Config = require(script.Parent.Config)

local Rules = {}

function Rules.hammock(x: number, y: number, z: number, scale: number): boolean
	local net = Config.HAMMOCK
	return math.abs(x) <= net.long * scale
		and math.abs(z) <= net.wide * scale
		and y >= net.low * scale
		and y <= net.high * scale
end

return Rules
