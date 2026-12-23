--[[
	Seesaw with the real neighbours: bodies lent by the pets, the flyer and the flight of the flight system.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 60

	local function world(network)
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight", "seesaw" } })
		local p = h:Join()
		for index, line in { "staticat", "budling" } do
			h:System("Pets"):Welcome(p, line)
			h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(({ 30, 800 })[index])
		end
		h:Section(p, "Seesaw").places = 2
		h:Call(p, "Pets.Team", { jump = { "staticat", "budling" }, fly = {} })
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets", "flight", "seesaw" },
			viewport = Vector2.new(568, 320),
			network = network,
		})
		c:Advance(2, FRAME)
		return h, p, c
	end

	local function mode(c): string
		local out
		c.world:Run(function()
			out = c.kernel.Core.UI.Hud.Current()
		end)
		return out
	end

	describe("Seesaw with pets and flight", function()
		it("goes over into the flight, and the pets are given back", function()
			local h, p, c = world({ lag = 0.3 })
			local launched, begun = nil, nil
			c.kernel:_cue("Seesaw.Launched"):Connect(function(info)
				launched = info
			end)
			local flight = c.kernel:Get("Flight")
			local begin = flight.Begin
			flight.Begin = function(self, start)
				begun = start
				return begin(self, start)
			end
			c:Click(c:Button("Jump"))
			expect(mode(c)).toBe("show")
			c:Advance(8, FRAME)
			expect(c:Problems()).toEqual({})
			expect(launched ~= nil).toBe(true)
			expect(begun.id ~= nil).toBe(true)
			expect(begun.jumpers).toEqual({ "staticat", "budling" })
			expect(h:System("Flight"):Running(p) ~= nil or mode(c) ~= "show").toBe(true)
			expect(mode(c) ~= "show").toBe(true)
			local pets = c.kernel:Get("Pets")
			local lent
			c.world:Run(function()
				lent = pets:Borrow("staticat", "Spec")
				pets:GiveBack("staticat")
			end)
			expect(lent ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
