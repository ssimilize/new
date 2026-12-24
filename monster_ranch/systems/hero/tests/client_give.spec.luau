-- Light from hand to hand (src/client/Door): one throws, the other has it when it arrives; Big's loans say who. No world.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local ME, FRIEND = 7, 12

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Door = c:require(c.systems.Hero.Door)
		local CF, V3 = c.globals.CFrame, c.globals.Vector3
		local b: any = { c = c, did = {}, walkers = {}, heard = {} }
		for user, x in { [ME] = 0, [FRIEND] = 14 } do
			b.walkers[user] = {
				Riding = function()
					return true
				end,
				Mind = {
					Notice = function(_, at)
						b.looks = { user, at() }
					end,
				},
				Hero = {
					Ready = function()
						return true
					end,
					At = function()
						return CF.new(x, 3, 0)
					end,
					Do = function(_, name, how)
						table.insert(b.did, { user, name })
						b.at = how.at and how.at()
						return true
					end,
				},
			}
		end
		b.door = Door.new({
			Player = { UserId = ME },
			Get = function() end,
			Net = { On = function() end },
			Cue = { Subscribe = function() end },
			Store = {
				Get = function()
					return b.loans
				end,
				Watch = function(_, path, fn)
					b.heard[path] = fn
				end,
			},
		}, {
			Of = function(_, user)
				return b.walkers[user or ME]
			end,
		}, nil)
		b.V3 = V3
		function b.start(loans: any?)
			b.loans = loans
			b.door:Start()
		end
		-- What Big says now about my loans, and what everybody did within so many seconds.
		function b.say(loans: { any }, seconds: number): { any }
			b.did = {}
			c.world:Run(function()
				b.heard["session.Big.loans"](loans)
			end)
			c:Advance(seconds)
			return b.did
		end
		return b
	end

	describe("Hero: light from hand to hand", function()
		it("throws what I lend, and the friend has it a moment later; and the other way round", function()
			local b = bench()
			b.start({})
			local loan = { key = "u" .. FRIEND, n = -1 }
			expect(b.say({ loan }, 0.1)).toEqual({ { ME, "pour1" } })
			expect(b.at.X).toBe(14)
			expect(b.looks[1]).toBe(FRIEND)
			expect(b.looks[2].X).toBe(0)
			b.c:Advance(1)
			expect(b.did).toEqual({ { ME, "pour1" }, { FRIEND, "catch1" } })
			-- Three more, and then they give two back.
			loan = { key = "u" .. FRIEND, n = -4 }
			expect(b.say({ loan }, 1.2)).toEqual({ { ME, "pour3" }, { FRIEND, "catch" } })
			loan = { key = "u" .. FRIEND, n = -2 }
			expect(b.say({ loan }, 1.2)).toEqual({ { FRIEND, "pour1" }, { ME, "catch1" } })
			-- Its time is over: it flies home by itself, and nobody throws.
			expect(b.say({}, 1.2)).toEqual({})
		end)

		it(
			"shows nothing that was before I looked, nothing of a mushroom, and nobody who is not here",
			function()
				local b = bench()
				b.start({ { key = "u" .. FRIEND, n = 3 } })
				expect(b.say({ { key = "u" .. FRIEND, n = 3 } }, 1.2)).toEqual({})
				expect(b.say({ { key = "u" .. FRIEND, n = 3 }, { key = "toon_shroom_4", n = 1 } }, 1.2)).toEqual({})
				expect(b.say({ { key = "u99", n = -1 } }, 1.2)).toEqual({})
				expect(b.door:Do("give", { to = 99 })).toBe(false)
				expect(b.door:Do("give", { to = ME })).toBe(false)
				-- They go away while it flies.
				b.c.world:Run(function()
					expect(b.door:Do("give", { to = FRIEND, count = 8 })).toBe(true)
				end)
				b.walkers[FRIEND] = nil
				b.did = {}
				b.c:Advance(2)
				expect(b.did).toEqual({})
			end
		)
	end)
end
