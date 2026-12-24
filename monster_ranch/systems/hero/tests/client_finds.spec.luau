-- Her eyes find a wild one that peeps before the player does (src/client/Finds).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Finds = c:require(c.systems.Hero.Finds)
		local CF = c.globals.CFrame
		local b: any = { rows = {}, looks = {}, did = {}, busy = nil }
		local mine = {
			Hero = {
				Ready = function()
					return true
				end,
				Feet = function()
					return CF.new(0, 0, 0) -- she looks to -Z
				end,
			},
			Shows = function()
				return b.shows == true
			end,
			Mind = {
				React = function(_, name)
					table.insert(b.did, name)
				end,
				Notice = function(_, where)
					table.insert(b.looks, where())
				end,
			},
		}
		local systems = {
			Wild = {
				Near = function(_, _, reach)
					local near = {}
					for _, row in b.rows do
						if math.sqrt(row.x ^ 2 + row.z ^ 2) < reach then
							table.insert(near, row)
						end
					end
					return near
				end,
				At = function(_, key)
					for _, row in b.rows do
						if row.key == key then
							return CF.new(row.x, row.y, row.z)
						end
					end
					return nil
				end,
			},
			Mount = {
				Busy = function()
					return b.busy
				end,
				Body = function()
					return { height = 8 }
				end,
			},
		}
		local step = Finds.start({
			Get = function(_, name)
				return systems[name]
			end,
		}, {
			Of = function()
				return mine
			end,
		})
		function b.go(seconds: number)
			for _ = 1, seconds * 2 do
				c.world:Run(step)
				c:Advance(0.5)
			end
		end
		function b.wild(key: string, x: number, z: number, act: string, coat: string?)
			table.insert(b.rows, { key = key, x = x, y = 0, z = z, act = act, coat = coat, studs = 10 })
		end
		return b
	end

	describe("Hero: her eyes are quicker", function()
		it("finds the one that peeps, not the one that grazes and not the one behind her", function()
			local b = bench()
			b.wild("w_1", 0, -10, "graze")
			b.wild("w_2", 3, 20, "peek")
			b.go(3)
			expect(#b.looks).toBe(0)
			b.wild("w_3", 5, -30, "peek")
			b.go(1)
			expect(#b.looks).toBe(1)
			expect(b.looks[1].X).toBe(5)
			expect(b.looks[1].Y).toBeCloseTo(7.2, 1)
			-- The same one is news again only after a while.
			b.go(30)
			expect(#b.looks).toBe(1)
			b.go(30)
			expect(#b.looks).toBe(2)
			expect(b.did).toEqual({})
		end)

		it(
			"points at one in a rare look, and has no eyes for them in a fight or while she shows something",
			function()
				local b = bench()
				b.wild("w_1", 0, -20, "graze", "aurora")
				b.busy = "ring"
				b.go(3)
				b.busy, b.shows = nil, true
				b.go(3)
				expect(#b.looks).toBe(0)
				b.shows = false
				b.go(1)
				expect(#b.looks).toBe(1)
				expect(b.did).toEqual({ "there" })
			end
		)
	end)
end
