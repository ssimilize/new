--[[
	Phone: the real game on a small phone, a real monster under her, at a place: for the client specs.
		local phone = require("./Phone")(t)
		local r, c, h, p = phone(lights, x, z, all?)      r = Real, c = ClientHarness, h = server, p = player; all = every system there
		                                                  is in this version, on both sides
]]
local Layout = require("../../../scripts/lib/layout")
local Real = require("./Real")
local FRAME = 1 / 30

local function everything(t: any): ({ string }, { string })
	local Release = t.Content("Release")
	Release.choose("wild")
	local servers, clients = {}, {}
	for _, system in Layout.systems(t.Root) do
		local row = system :: any
		if not Release.Off[row.name] then
			if row.server then
				table.insert(servers, row.name)
			end
			if row.client then
				table.insert(clients, row.name)
			end
		end
	end
	return servers, clients
end

return function(t)
	return function(lights: number, x: number, z: number, all: boolean?)
		local servers, clients = Real.SERVER, Real.CLIENT
		if all then
			servers, clients = everything(t)
		end
		local h = t.TestKernel.new({ systems = servers })
		local p = h:Join()
		Real.ready(h, p)
		local c = t.ClientHarness.new(h, p, {
			clients = clients,
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(1, FRAME)
		local r = Real.new(h, c, p, lights)
		r:Go(x, z)
		c:Advance(1.5, FRAME)
		return r, c, h, p
	end
end
