-- At home and beside a friend she smiles, and she looks at whoever comes or moves (src/client/Glad).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Glad = c:require(c.systems.Hero.Glad)
		local V3, CF = c.globals.Vector3, c.globals.CFrame
		local b: any = { critters = {}, V3 = V3, CF = CF }
		local function walker(x: number, z: number): any
			local one: any = { at = CF.new(x, 5, z), looks = {}, glad = false }
			one.Hero = {
				Ready = function()
					return true
				end,
				Feet = function()
					return one.at
				end,
				Head = function()
					return one.at * CF.new(0, 4, 0)
				end,
				Glad = function(_, on)
					one.glad = on
				end,
			}
			one.Carried = function()
				return nil
			end
			one.Shows = function()
				return false
			end
			one.Away = function()
				return 0
			end
			one.Mind = {
				Notice = function(_, where)
					table.insert(one.looks, where())
				end,
			}
			return one
		end
		b.me, b.friend = walker(0, 0), walker(0, -60)
		local ctx = {
			Get = function(_, name)
				return if name == "Home" and b.home
					then {
						Where = function()
							return b.home
						end,
					}
					else nil
			end,
			Critters = {
				Near = function(at, reach)
					local list = {}
					for _, critter in b.critters do
						if (critter.place.Position - at).Magnitude < reach then
							table.insert(list, critter)
						end
					end
					return list
				end,
			},
		}
		local step = Glad.start(ctx, {
			Of = function()
				return b.me
			end,
			All = function()
				return { b.me, b.friend }
			end,
		})
		b.run = function(seconds: number, each: ((number) -> ())?)
			for _ = 1, math.ceil(seconds * 30) do
				if each then
					each(1 / 30)
				end
				step(1 / 30)
			end
		end
		return b
	end

	describe("Hero: glad", function()
		it("smiles at home and beside a friend, and not out there alone", function()
			local b = bench()
			b.run(0.5)
			expect(b.me.glad).toBe(false)
			b.home = b.V3.new(30, 0, 20)
			b.run(0.2)
			expect({ b.me.glad, b.friend.glad }).toEqual({ true, false })
			b.home = b.V3.new(900, 0, 0)
			b.friend.at = b.CF.new(0, 5, -9)
			b.run(0.2)
			expect({ b.me.glad, b.friend.glad }).toEqual({ true, true })
		end)

		it(
			"looks at whoever comes, once, and at whoever runs past, and not at who stood there before",
			function()
				local b = bench()
				local cat = { place = b.CF.new(3, 0, -8), height = 2, speed = 0 }
				b.critters = { cat }
				b.run(4)
				expect(#b.me.looks).toBe(0)
				-- A friend comes and stays: one look, at their face.
				b.friend.at = b.CF.new(0, 5, -9)
				b.run(6)
				expect(#b.me.looks).toBe(1)
				expect(b.me.looks[1].Y).toBe(9)
				-- The kitten runs now; and behind her back she does not see it.
				b.run(3, function(dt)
					cat.speed = 6
					cat.place *= b.CF.new(-2 * dt, 0, 0)
				end)
				expect(#b.me.looks).toBe(2)
				expect(b.me.looks[2].Y < 2).toBe(true)
				cat.place = b.CF.new(0, 0, 12)
				b.run(12)
				expect(#b.me.looks).toBe(2)
				-- Who runs herself looks where she goes.
				cat.place = b.CF.new(3, 0, -8)
				b.run(3, function(dt)
					b.me.at *= b.CF.new(18 * dt, 0, 0)
					cat.place = b.CF.new(b.me.at.Position + b.V3.new(3, -5, -8))
				end)
				expect(#b.me.looks).toBe(2)
			end
		)
	end)
end
