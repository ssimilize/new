--!strict
--[[
	Print: three cords of the footprint, a thread, a lace and a rope. All three out at the same time draw it shut like a bag. Friends who stand
	beside a cord of their size take it in the mouth as soon as somebody pulls one.

	  Print.helpers(standing, taken) -> { [cord] = body }     standing = { { key, size, x, z } }; taken = { [cord] = true }
	  Print.shut(cords) -> boolean                            cords = { [id] = state of Pull }
]]

local Config = require(script.Parent.Config)

local Print = { CORDS = { "print_1", "print_2", "print_3" }, NEAR = 16 }

function Print.helpers(standing: { any }, taken: { [string]: boolean }): { [string]: any }
	local found, used = {}, {}
	for _, id in Print.CORDS do
		local row, best, most = Config.ById[id], nil, Print.NEAR
		if not taken[id] then
			for _, body in standing do
				local force = Config.FORCE[body.size + 1]
				local far = math.sqrt((body.x - row.x) ^ 2 + (body.z - row.z) ^ 2)
				if not used[body.key] and force >= row.need and force <= row.most and far <= most then
					best, most = body, far
				end
			end
		end
		if best then
			found[id], used[best.key] = best, true
		end
	end
	return found
end

function Print.shut(cords: { [string]: any }): boolean
	for _, id in Print.CORDS do
		if not cords[id] or cords[id].out < 0.95 then
			return false
		end
	end
	return true
end

return Print
