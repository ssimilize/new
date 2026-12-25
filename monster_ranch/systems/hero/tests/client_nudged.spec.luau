-- Her monster pushes her when she has stood there for long (src/client/Nudged): she feels it when it touches her, once, and to its side.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench(form: number, x: number)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local CF = c.globals.CFrame
		local Nudged = c:require(c.systems.Hero.Nudged)
		local b: any = { poses = {}, doing = nil, pace = 1, rides = false }
		local critter = {
			body = {},
			form = form,
			pace = 1,
			place = CF.new(x, 0, 1),
			Doing = function()
				return b.doing
			end,
		}
		b.critter = critter
		b.walker = {
			Doing = "stand",
			Riding = function()
				return b.rides
			end,
			Shows = function()
				return b.shows == true
			end,
			Pose = function(_, name)
				table.insert(b.poses, name)
			end,
			Hero = {
				Ready = function()
					return true
				end,
				Feet = function()
					return CF.new(0, 0, 0)
				end,
			},
		}
		local nudged = Nudged.new({
			Get = function(_, name)
				return if name == "Mount"
					then {
						Body = function()
							return critter
						end,
					}
					else nil
			end,
		})
		function b.go(seconds: number)
			for _ = 1, math.round(seconds * 20) do
				c.world:Run(function()
					nudged:Step(b.walker, 1, 0.05)
				end)
			end
		end
		return b
	end

	describe("Hero: her monster nudges her", function()
		it("falls to the other side the moment it touches her, once each time", function()
			local b = bench(2, -4)
			b.go(1)
			b.doing = "shove"
			b.go(0.2)
			expect(#b.poses).toBe(0) -- it is still on its way
			b.go(1)
			expect(b.poses).toEqual({ "nudgeleft" })
			b.doing = nil
			b.go(0.5)
			b.doing, b.critter.pace = "shove", 0.5 -- a larger one takes longer
			b.go(0.5)
			expect(#b.poses).toBe(1)
			b.go(0.3)
			expect(#b.poses).toBe(2)
			local small = bench(1, 2)
			small.doing = "shove"
			small.go(1)
			expect(small.poses).toEqual({ "nudgelowright" })
		end)

		it("is nothing to her in the saddle, on her way, and while she shows something", function()
			for _, set in
				{
					function(b)
						b.rides = true
					end,
					function(b)
						b.walker.Doing = "walk"
					end,
					function(b)
						b.shows = true
					end,
				}
			do
				local b = bench(2, 4)
				set(b)
				b.doing = "shove"
				b.go(1)
				expect(b.poses).toEqual({})
			end
		end)
	end)
end
