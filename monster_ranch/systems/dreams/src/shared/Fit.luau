--[[
	Fit: how large a finished piece is put up. Never measured on the piece itself: one that has not arrived yet is an empty model.

	  Fit.of(name, studs, most?) -> scale, low        `studs` high, but never wider than `most` (1.8 times the height when nobody says);
	                                                  low = how far its lowest point then lies under its origin (studs, 0 or less)
	  Fit.size(name) -> wide, high, long              as it was made
]]

local Sizes = require(script.Parent.Sizes)

local Fit = {}

function Fit.size(name: string): (number, number, number)
	local row = Sizes[name]
	assert(row, "no size of " .. name .. ": lune run systems/dreams/tools/measure")
	return math.max(row[1], 0.5), math.max(row[2], 0.5), math.max(row[3], 0.5)
end

function Fit.of(name: string, studs: number, most: number?): (number, number)
	local wide, high, long = Fit.size(name)
	local scale = math.min(studs / high, (most or studs * 1.8) / math.max(wide, long))
	return scale, math.min(Sizes[name][4], 0) * scale
end

return Fit
