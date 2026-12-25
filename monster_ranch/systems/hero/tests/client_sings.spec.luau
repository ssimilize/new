-- Whoever sits on a cushion of the missing note sings along with their monster, as high as it is small, and whoever stands before a fire holds
-- their hands to it (src/client/Sings, Stays).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Sings = c:require(c.systems.Hero.Sings)
		local b: any = { did = {}, notes = nil, walkers = {} }
		local function walker(user: number)
			local one: any = { User = user, rests = true, at = c.globals.CFrame.new(500, 0, 0) }
			one.Hero = {
				Deeds = function()
					return one.deed
				end,
				Ready = function()
					return true
				end,
				Feet = function()
					return one.at
				end,
			}
			one.Shows = function()
				return one.shows == true
			end
			one.Rests = function()
				return one.rests
			end
			one.Riding = function()
				return one.rides == true
			end
			one.Mind = {
				React = function(_, name)
					table.insert(b.did, name)
				end,
			}
			b.walkers[user] = one
		end
		walker(1)
		walker(2)
		local step = Sings.start({
			Cue = {
				Subscribe = function(_, cue, fn)
					expect(cue).toBe("Big.Dizzy")
					b.dizzy = function(...)
						c.world:Run(fn, ...)
					end
				end,
			},
			Store = {
				Get = function(_, path)
					return if path == "global.Chords.notes"
						then b.notes
						elseif path == "global.Folk.camps" then b.camps
						else error(path)
				end,
			},
		}, {
			Of = function(_, user)
				return b.walkers[user]
			end,
			All = function()
				return b.walkers
			end,
			Do = function(_, name, how, user)
				table.insert(b.did, string.format("%s %s %d", name, tostring(how and how.n or "-"), user))
				b.walkers[user].deed = if name == "stop" then nil else name .. (how.n or "")
				return true
			end,
		})
		b.CF = c.globals.CFrame
		function b.go(n: number?)
			for _ = 1, n or 10 do
				c.world:Run(step, 0.1)
			end
		end
		return b
	end

	describe("Hero: she sings along", function()
		it("as high as her monster is small, until she gets up or the voice has come", function()
			local b = bench()
			b.go()
			b.notes =
				{ a = { phase = "waits", on = { { user = 1, size = 0 }, { key = "f_1", size = 1 }, false } } }
			b.go()
			expect(b.did).toEqual({ "sing 3 1" })
			-- She changes its size: another height. A second one sits down.
			b.notes.a.on = { { user = 1, size = 3 }, false, { user = 2, size = 1 } }
			b.go()
			table.sort(b.did)
			expect(b.did).toEqual({ "sing 1 1", "sing 2 2", "sing 3 1" })
			b.notes.a.on = { false, false, { user = 2, size = 1 } }
			b.go()
			expect(b.did[4]).toBe("stop - 1")
			b.notes.a.phase = "sits"
			b.go()
			expect(b.did[5]).toBe("stop - 2")
			b.go()
			expect(#b.did).toBe(5)
		end)

		it("lets a wave go first and joins in again, and is nobody's business who is not here", function()
			local b = bench()
			b.walkers[1].shows = true
			b.notes =
				{ a = { phase = "sings", on = { { user = 1, size = 1 }, { user = 77, size = 0 }, false } } }
			b.go()
			expect(b.did).toEqual({})
			b.walkers[1].shows = false
			b.go()
			expect(b.did).toEqual({ "sing 2 1" })
			-- Something else in between, and she goes on after it; and whoever leaves in the middle of a laugh is not cut off.
			b.walkers[1].deed = "giggle"
			b.go()
			expect(#b.did).toBe(1)
			b.walkers[1].deed = nil
			b.go()
			expect(#b.did).toBe(2)
			b.walkers[1].deed = "giggle"
			b.notes = {}
			b.go()
			expect(#b.did).toBe(2)
		end)

		it(
			"holds her hands to a fire she has stood before for a moment, and goes on when she goes on",
			function()
				local b = bench()
				local me = b.walkers[1]
				b.camps = { toon = { x = 0, z = 0 } }
				me.at = b.CF.new(0, 0, 7) -- it is right before her
				b.go(15)
				expect(b.did).toEqual({})
				b.go(20)
				expect(b.did).toEqual({ "warm - 1" })
				me.rests = false
				b.go()
				expect(b.did[2]).toBe("stop - 1")
				-- With her back to it, too near, and far away she does nothing of the kind.
				me.rests = true
				for _, at in { b.CF.new(0, 0, -7), b.CF.new(0, 0, 2), b.CF.new(0, 0, 16) } do
					me.at = at
					b.go(40)
				end
				expect(#b.did).toBe(2)
			end
		)

		it("balances on a monster that cannot hold its size, and breathes out when it is over", function()
			local b = bench()
			b.dizzy("m_1_abc", 6)
			b.dizzy("w_77", 6) -- a wild one is nobody's
			b.go()
			expect(b.did).toEqual({}) -- she is on her own feet
			b.walkers[1].rides = true
			b.go()
			expect(b.did).toEqual({ "totter - 1" })
			b.dizzy("m_1_abc", false)
			b.go()
			expect(b.did).toEqual({ "totter - 1", "phew", "stop - 1" })
		end)
	end)
end
