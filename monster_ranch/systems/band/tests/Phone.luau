--[[
	Phone: a server with players and pets for the band, and the phone of the first of them.
		local Phone = require("./Phone")(t)
		local h, players, c = Phone.world(2, { localeId = "es-mx" }?)     Phone.button(c, "Conduct")     Phone.run(c, fn)
]]
return function(t)
	local Cast = t.Shared("Band", "Cast")
	local Phone = { FRAME = 1 / 30 }

	function Phone.world(count: number, options: any?)
		local h = t.TestKernel.new({ systems = Cast.SYSTEMS, startTime = 1798891200 + 60 })
		local players = {}
		for index = 1, count do
			players[index] = h:Join()
			Cast.fill(h, players[index], index, t.Content("Laws"))
		end
		h:Advance(1)
		local all: any = options or {}
		all.clients = { "pets", "flight", "ranch", "together", "band" }
		all.viewport = t.Roblox.Vector2.new(568, 320)
		local c = t.ClientHarness.new(h, players[1], all)
		c:Advance(1.5, Phone.FRAME)
		return h, players, c
	end

	function Phone.button(c, name: string)
		for _, button in c:Buttons() do
			if button.Name == name then
				return button
			end
		end
		return nil
	end

	function Phone.click(c, name: string)
		local button = Phone.button(c, name)
		assert(button, "no button " .. name)
		c:Click(button)
		c:Advance(0.5, Phone.FRAME)
	end

	function Phone.run(c, fn)
		local out
		c.world:Run(function()
			out = fn(c.kernel:Get("Band"):_parts())
		end)
		return out
	end

	return Phone
end
