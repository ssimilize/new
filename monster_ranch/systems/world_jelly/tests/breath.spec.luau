--[[
	The second in which the picture holds its breath under a floor nobody has seen yet: what is in the way gives way like
	dough, wakes up, and is gone when it breaks. Never may it stand before the lens.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_jelly", 2

	local function ready()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { PACK } })
		local Stack = c.kernel.Core.World.Stack
		local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
		local C = t.Roblox.CFrame
		local plot = Sky.plot(1)
		local way = Sky.way({
			from = (plot * C.new(20, 6, -34)).Position,
			to = (plot * C.new(38, 1, 2)).Position,
			top = PLACE + 0.6,
		})
		local function stand(at: number, seconds: number, fn: any?)
			c.world.workspace.CurrentCamera.CFrame = way:Up(at) * C.new(0, 0, 14.5)
			Stack:Show(way:UpZ(at), at)
			for _ = 1, seconds * 60 do
				c.world:Frame(1 / 60)
				if fn then
					fn()
				end
			end
		end
		return c, Stack, way, stand
	end

	describe(PACK .. ", a floor that gives way", function()
		it("is pushed up three times, wakes, breaks and is gone", function()
			local c, Stack, way, stand = ready()
			local gate = way:Crossing(PLACE) :: number
			Stack:On(way)
			stand(gate - 1.2, 2)
			local data = Stack._rows[PLACE].place.Data
			local dough = data.dough
			expect(dough.Face.Name).toBe("jelly/dough_nap")
			local tiles = #data.tiles
			local least, talls, asleep = math.huge, {}, nil
			local lens = way:Up(gate).Position.Y - 14.5
			local clock = 0
			stand(gate, 1, function()
				clock += 1 / 60
				local tall = dough._life._row.stretch.Y * 100
				least = math.min(least, Stack._rows[PLACE].place.Floor + tall - lens)
				table.insert(talls, tall)
				if dough.Face.Name == "jelly/dough_wide" then
					asleep = asleep or clock
				end
			end)
			-- The roof is always well over the lens, and higher after each push.
			expect(least > 32).toBe(true)
			expect(talls[14] < talls[30] and talls[30] < talls[58]).toBe(true)
			expect(asleep ~= nil and asleep > 0.4 and asleep < 0.9).toBe(true)
			Stack:Burst(PLACE, way:Up(gate), true)
			expect(data.dough).toBeNil()
			expect(#data.tiles).toBe(tiles)
			stand(gate + 0.4, 1)
			expect(data.dough).toBeNil()
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("lies there as ever for somebody who comes from above", function()
			local c, Stack, way, stand = ready()
			way:Rocket(PLACE + 0.7)
			Stack:On(way, true)
			local gate = way:Falling(PLACE) :: number
			local C = t.Roblox.CFrame
			for step = 0, 5 do
				local at = math.max(0, gate - 1 + step * 0.2)
				c.world.workspace.CurrentCamera.CFrame = way:Down(at) * C.new(0, 0, 14.5)
				Stack:Show(way:DownZ(at), at)
				for _ = 1, 30 do
					c.world:Frame(1 / 60)
				end
			end
			local row = Stack._rows[PLACE]
			expect(row ~= nil and row.layers.floor ~= nil).toBe(true)
			expect(row.place.Data.dough).toBeNil()
			expect(table.concat(c:Problems(), "; ")).toBe("")
			stand(0.1, 0)
		end)
	end)
end
