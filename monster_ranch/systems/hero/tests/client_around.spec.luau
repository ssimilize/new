-- What the open world is like where she is, and what she makes of it (src/client/Around).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Around = c:require(c.systems.Hero.Around)
		local CF = c.globals.CFrame
		local b: any = { hour = 12, weather = "clear", land = "toon", did = {}, looks = 0 }
		b.ride = { size = 1, swim = 0, air = false }
		local mine = {
			Hero = {
				Ready = function()
					return true
				end,
				Feet = function()
					return CF.new(0, 5, 0)
				end,
			},
			Carried = function()
				return { ride = b.ride }
			end,
			Shows = function()
				return b.shows == true
			end,
			Mind = {
				React = function(_, name)
					table.insert(b.did, name)
				end,
				Notice = function()
					b.looks += 1
				end,
			},
		}
		local systems = {
			Land = {
				Weather = function(_, land)
					return if land == b.land then b.weather else "clear"
				end,
				Hour = function()
					return b.hour
				end,
				At = function()
					return b.land
				end,
			},
			Dreams = {
				Now = function()
					return b.dream
				end,
			},
		}
		local ctx = {
			Get = function(_, name)
				return systems[name]
			end,
		}
		local system = {
			Of = function()
				return mine
			end,
			All = function()
				return { mine }
			end,
		}
		b.of = function()
			return Around.of(ctx, system)
		end
		local step = Around.start(ctx, system)
		b.run = function(seconds)
			for _ = 1, math.ceil(seconds * 30) do
				step(1 / 30)
			end
		end
		b.gone = function()
			systems.Land = nil
		end
		return b
	end

	describe("Hero: the world around her", function()
		it("knows rain, frost and a late hour, and none of them in a dream", function()
			local b = bench()
			expect(b.of()).toEqual({ night = false, rain = false, cold = false })
			b.weather = "thunder"
			expect(b.of().rain).toBe(true)
			b.weather, b.hour = "clear", 22
			expect(b.of()).toEqual({ night = true, rain = false, cold = false })
			b.land = "fluff"
			expect(b.of().cold).toBe(true)
			b.weather, b.dream = "frost", {}
			expect(b.of()).toEqual({ night = false, rain = false, cold = false })
			b.gone()
			expect(b.of()).toBe(nil)
		end)

		it("notices a weather that comes, once, and not the one she arrived in", function()
			local b = bench()
			b.weather = "thunder"
			b.run(2)
			expect(b.did).toEqual({})
			b.weather = "rainbow"
			b.run(2)
			expect(b.did).toEqual({ "awe" })
			expect(b.looks).toBe(1)
			b.weather = "clear"
			b.run(60)
			b.weather = "thunder"
			b.run(5)
			expect(b.did).toEqual({ "awe", "drops" })
		end)

		it("shakes herself after a swim, but not after a splash, and never on a house", function()
			local b = bench()
			b.ride.swim = 1
			b.run(0.4)
			b.ride.swim = 0
			b.run(2)
			expect(b.did).toEqual({})
			b.ride.swim = 1
			b.run(3)
			b.ride.swim, b.ride.air = 0, true
			b.run(1)
			expect(b.did).toEqual({})
			b.ride.air = false
			b.run(0.2)
			expect(b.did).toEqual({ "wet" })
			b.ride.size, b.ride.swim = 2, 1
			b.run(3)
			b.ride.swim = 0
			b.run(2)
			expect(b.did).toEqual({ "wet" })
		end)

		it("has a scene for every word it says", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
			local Mind = c:require(c.core.Hero.Mind)
			local Wear = t.Package("Wear")
			for name, row in Mind.REACT do
				if row.act and not Wear.Poses.ACTS[row.act] then
					error(name .. ": no act " .. row.act)
				end
			end
			for _, name in { "wet", "drops", "cold", "awe", "woke", "tired" } do
				expect(Mind.REACT[name] ~= nil).toBe(true)
			end
		end)
	end)
end
