-- Two on foot who stand before each other clap their hands together (src/client/Fives).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench(away: number)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local V3, CF = c.globals.Vector3, c.globals.CFrame
		local Fives = c:require(c.systems.Hero.Fives)
		local b: any = { bursts = 0 }
		local function walker(place: any, own: boolean)
			local one: any = { _own = own, rides = false, place = place }
			function one:Riding()
				return self.rides
			end
			function one:Pose(name)
				self._gesture = name
			end
			one.Hero = {
				Feet = function()
					return one.place
				end,
				Do = function(_, name, how)
					one.did, one.at = name, how.at
				end,
			}
			return one
		end
		b.a = walker(CF.lookAt(V3.new(0, 0, 0), V3.new(0, 0, -9)), true)
		b.b = walker(CF.lookAt(V3.new(0, 0, -away), V3.new(0, 0, 9)), false)
		local fives = Fives.new({
			Stage = {
				Sound = { Play = function() end },
				Buzz = function() end,
				Fx = {
					Burst = function()
						b.bursts += 1
					end,
				},
			},
		})
		function b.try(): boolean
			local did = false
			c.world:Run(function()
				did = fives:Try(b.a, b.b, b.b)
			end)
			return did
		end
		b.c, b.V3, b.CF = c, V3, CF
		return b
	end

	describe("Hero: a hand in the air", function()
		it("meets halfway, sounds when it hits, and not again at once", function()
			local b = bench(3.6)
			expect(b.try()).toBe(true)
			expect({ b.a.did, b.b.did, b.a._gesture }).toEqual({ "five", "five", "five" })
			expect(b.a.at.Z).toBeCloseTo(-1.8, 3)
			expect((b.a.at - b.b.at).Magnitude).toBeCloseTo(0, 3)
			b.c:Advance(0.2)
			expect(b.bursts).toBe(0)
			b.c:Advance(0.5)
			expect(b.bursts).toBe(1)
			expect(b.try()).toBe(false)
			b.c:Advance(80)
			expect(b.try()).toBe(true)
			-- The other one walks off before they meet: nobody claps.
			b.b._gesture = nil
			b.c:Advance(1)
			expect(b.bursts).toBe(1)
		end)

		it("needs two who stand before each other, on their own feet, near and as high", function()
			expect(bench(7).try()).toBe(false)
			expect(bench(1).try()).toBe(false)
			local rides = bench(3)
			rides.b.rides = true
			expect(rides.try()).toBe(false)
			local back = bench(3)
			back.b.place = back.CF.lookAt(back.V3.new(0, 0, -3), back.V3.new(0, 0, -9))
			expect(back.try()).toBe(false)
			local high = bench(3)
			high.b.place += high.V3.new(0, 2, 0)
			expect(high.try()).toBe(false)
		end)
	end)
end
