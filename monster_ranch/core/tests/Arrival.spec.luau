-- Nobody gets a character before the land carries her, and who falls out of the world comes back.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Arrival = t.Loader.require(t.Loader.game:GetService("ServerScriptService").Core.Arrival)

	describe("Arrival", function()
		it("waits for the ground, puts her where the server has her, and again after a fall", function()
			local h = t.TestKernel.new({ systems = {} })
			local kernel = h.kernel
			local waited, carries = 0, false
			kernel:Stub("Land", {
				Ready = function()
					return carries
				end,
				Height = function()
					return 12
				end,
			})
			local at = nil
			kernel:Stub("Mount", {
				Where = function()
					return at
				end,
			})
			local arrived = kernel.Adapters.log.arrived
			local player
			kernel.Adapters.Wait = function(seconds)
				waited += seconds
				for one in arrived do
					error("too early for " .. tostring(one))
				end
				carries = waited > 3
			end
			Arrival.Start(kernel)
			player = h:Join()
			expect(waited > 3 and waited < 4).toBe(true)
			expect(arrived[player].cframe.Position.Y).toBe(12)
			-- She falls out of the world.
			kernel.Adapters.Wait = function() end
			at = { x = 40, y = 7, z = -9, r = 1 }
			local fell = arrived[player].gone
			fell()
			local place = arrived[player].cframe
			expect(place.Position).toBe(t.Roblox.Vector3.new(40, 7, -9))
			-- Who has left does not come back.
			fell = arrived[player].gone
			h:Leave(player)
			arrived[player] = nil
			fell()
			expect(arrived[player]).toBeNil()
		end)

		it("does not let anybody wait for ever", function()
			local h = t.TestKernel.new({ systems = {} })
			h.kernel:Stub("Land", {
				Ready = function()
					return false
				end,
			})
			Arrival.Start(h.kernel)
			local player = h:Join()
			expect(h.kernel.Adapters.log.arrived[player] ~= nil).toBe(true)
		end)
	end)
end
