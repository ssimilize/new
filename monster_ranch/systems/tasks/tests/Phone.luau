--[[
	Phone: the real game on a small phone, a real monster under her, at a place: for the client specs.
		local phone = require("./Phone")(t)
		local r, c, h, p = phone(lights, x, z)      r = Real, c = ClientHarness, h = server, p = player
]]
local Real = require("./Real")
local FRAME = 1 / 30

return function(t)
	return function(lights: number, x: number, z: number)
		local h = t.TestKernel.new({ systems = Real.SERVER })
		local p = h:Join()
		Real.ready(h, p)
		local c = t.ClientHarness.new(h, p, {
			clients = Real.CLIENT,
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(1, FRAME)
		local r = Real.new(h, c, p, lights)
		r:Go(x, z)
		c:Advance(1.5, FRAME)
		return r, c, h, p
	end
end
