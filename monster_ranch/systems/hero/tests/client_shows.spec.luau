-- Whoever shows a monster its work does it once themselves (src/client/Shows): mine in the frame the stroke begins, others when they stand there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench(crews: any)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Shows = c:require(c.systems.Hero.Shows)
		local b: any = { did = {}, crew = {}, crews = crews }
		local hears
		local step = Shows.start({
			Player = { UserId = 1 },
			Get = function(_, name)
				return if name == "Work"
					then {
						Crew = function()
							return b.crew
						end,
					}
					else nil
			end,
			Store = {
				Get = function()
					return b.crews
				end,
				Watch = function(_, path, fn)
					expect(path).toBe("global.Work.crews")
					hears = fn
				end,
			},
		}, {
			Do = function(_, name, how, user)
				table.insert(b.did, string.format("%s %s %s", name, how.id, tostring(user or "me")))
				return true
			end,
		})
		function b.go(n: number)
			for _ = 1, n do
				c.world:Run(step)
			end
		end
		function b.says(news: any)
			c.world:Run(function()
				hears(news)
			end)
		end
		return b
	end

	describe("Hero: she shows the work herself", function()
		it("begins with the stroke, once, and again when it did not work the first time", function()
			local b = bench({})
			b.go(3)
			b.crew.hail = "mill"
			b.go(5)
			b.says({ u1 = { mill = { id = "m_1" } } })
			b.crew.hail = nil
			b.go(5)
			expect(b.did).toEqual({ "job mill me" })
			b.crew.hail = "mill"
			b.go(2)
			expect(#b.did).toBe(2)
			b.crew = nil -- away from home
			b.go(2)
			expect(#b.did).toBe(2)
		end)

		it(
			"sees it of others, but not of a yard that only comes into sight, and not when a size changes",
			function()
				local b = bench({ u2 = { mill = { id = "m_1", size = 1 } } })
				b.says({ u2 = { mill = { id = "m_1", size = 1 } }, u3 = { oven = { id = "m_9" } } })
				expect(b.did).toEqual({})
				b.says({
					u2 = { mill = { id = "m_1", size = 3 }, oven = { id = "m_2" } },
					u3 = { oven = { id = "m_9" } },
				})
				expect(b.did).toEqual({ "job oven 2" })
				b.says({ u2 = { mill = { id = "m_1", size = 3 } } }) -- one comes along again, the other yard is gone
				b.says(nil)
				b.says({ u2 = { mill = { id = "m_1", size = 3 } } })
				expect(#b.did).toBe(1)
			end
		)
	end)
end
