--[[
	Phones: a server with players and pets for rides, and a phone for each of the first ones.
		local Phones = require("./Phones")(t)
		local h, players, phones = Phones.world(2, 2, { localeId = "es-mx" }?)
		Phones.press(c, "Ride")     Phones.run(c, fn(parts))     Phones.stand(c, cframe)     Phones.wish(c, Vector3)
]]
return function(t)
	local Cast = t.Shared("Rides", "Cast")
	local Phones = { FRAME = 1 / 30 }

	function Phones.world(count: number, phones: number, options: any?)
		local h = t.TestKernel.new({ systems = Cast.SYSTEMS, startTime = 1798891200 + 60 })
		local players, out = {}, {}
		for index = 1, count do
			players[index] = h:Join()
			Cast.fill(h, players[index], index, t.Content("Laws"))
		end
		h:Advance(2)
		for index = 1, phones do
			local all: any = table.clone(options or {})
			all.clients = Cast.CLIENTS
			all.viewport = t.Roblox.Vector2.new(568, 320)
			out[index] = t.ClientHarness.new(h, players[index], all)
		end
		out[1]:Advance(1.5, Phones.FRAME)
		return h, players, out
	end

	function Phones.button(c, name: string): any
		for _, button in c:Buttons() do
			if button.Name == name then
				return button
			end
		end
		return nil
	end

	function Phones.press(c, name: string)
		local button = Phones.button(c, name)
		assert(button, "no button " .. name)
		c:Click(button)
	end

	function Phones.run(c, fn: (any) -> any): any
		local out
		c.world:Run(function()
			out = fn(c.kernel:Get("Rides"):_parts())
		end)
		return out
	end

	function Phones.stand(c, at: any)
		c.character:PivotTo(at)
	end

	function Phones.wish(c, way: any)
		Phones.run(c, function(parts)
			parts.world.wish = function()
				return way
			end
		end)
	end

	-- Words that hang in the world (`HasText` looks at the screen only).
	function Phones.says(c, text: string): boolean
		for _, thing in c.world.workspace:FindFirstChild("Rides"):GetDescendants() do
			if thing:IsA("TextLabel") and string.find(thing.Text, text, 1, true) then
				return true
			end
		end
		return false
	end

	function Phones.body(c, line: string): any
		return c.kernel:Get("Pets"):Body(line)
	end

	return Phones
end
