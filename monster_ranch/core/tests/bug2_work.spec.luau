-- Faults of the client of systems/work that somebody else has found by reading (previews/reports/bugs_client.md, 25 Dec). Each case says
-- what should be true, so it is red until the fault is mended; the ones called "control" are green and show that the case itself is sound.
-- It lies here because work was held by another session; whoever mends it may move it to systems/work/tests.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local Vector2, CFrame = t.Roblox.Vector2, t.Roblox.CFrame
	local FRAME = 1 / 30

	-- As boot() of client.spec, only what a round and an evening ask for.
	local function boot()
		local at, state = {}, { lead = "m1", offers = {} }
		local function monster()
			return { line = "budling", stuff = "ink", coat = false, hat = false, name = "" }
		end
		local monsters = { m1 = monster(), m2 = monster(), m3 = monster() }
		local function key(p, id)
			return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
		end
		local function none() end
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "work" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function()
						return at.x and at or nil
					end,
					Near = function(_, _, x, z, reach)
						return at.x ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 < reach * reach
					end,
					Busy = none,
					Lead = function(_, p)
						return key(p, state.lead)
					end,
					Within = function()
						return {}
					end,
				},
				Friends = {
					List = function()
						return { "m1", "m2", "m3" }
					end,
					Team = function()
						return { state.lead }
					end,
					Get = function(_, _, id)
						return monsters[id]
					end,
					Key = function(_, p, id)
						return key(p, id)
					end,
					Of = function(_, body)
						local user, n = string.match(body, "^m_(%d+)_(%d+)$")
						return tonumber(user), n and "m" .. n
					end,
					Leave = function()
						return true
					end,
					Order = function()
						return true
					end,
					Holds = function()
						return 3
					end,
					Remember = function()
						return 1
					end,
				},
			},
		})
		local p = h:Join()
		h:Step()
		local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
		local get = c.kernel.Get
		local others = {
			Mount = {
				Lead = function()
					return key(p, state.lead)
				end,
				Body = none,
				Place = function()
					return c.character.PrimaryPart.CFrame
				end,
				Eye = none,
				Solids = function()
					return { Set = none, Drop = none }
				end,
				Seen = none,
				Size = function()
					return 1
				end,
				-- One word for who has her: another one's word goes over it, and only the last one gives her back (mount, init).
				Busy = function()
					return state.taken
				end,
				Take = function(_, why)
					state.taken = why
				end,
				Give = function(_, why)
					if state.taken == why then
						state.taken = nil
					end
				end,
				Carry = function(_, now)
					state.carry = now
				end,
			},
			Friends = {
				Team = function()
					return { state.lead }
				end,
				Key = function(_, id)
					return key(p, id)
				end,
				Holds = function()
					return 3
				end,
				List = function()
					return { "m1", "m2", "m3" }
				end,
				Get = function(_, id)
					return monsters[id]
				end,
			},
			Wild = {
				Near = function()
					return {}
				end,
				Row = none,
			},
			Hud = {
				Put = function()
					return none
				end,
				Door = function(_, leave)
					state.door = leave
					return none
				end,
				Offer = function(_, id, offer)
					state.offers[id] = offer
					return function()
						if state.offers[id] == offer then
							state.offers[id] = nil
						end
					end
				end,
			},
		}
		c.kernel.Get = function(self, name)
			return others[name] or get(self, name)
		end
		c:Advance(1.2, FRAME)
		local Home, save = h:System("Home"), h:Section(p, "Work")
		if not Home:Find(p, "work_garden") then
			Home:Add(p, "work_garden", 14, 0)
		end
		save.places.garden = { id = "m2", size = 0, since = 1, work = 0 }
		save.places.mill = { id = "m3", size = 0, since = 1, work = 0 }
		save.first, save.soon = false, false
		h:Advance(21)

		local g = { h = h, p = p, c = c, state = state, save = save }
		function g.join(place: string): any
			local _, piece = Home:Find(p, "work_" .. place)
			local site = c.kernel:Get("Home"):Mine()
			local to = Rules.frame(site) * CFrame.new(piece.x, 3, piece.z + 6)
			at.x, at.z = to.X, to.Z
			c.character.PrimaryPart.CFrame = to
			c:Advance(1.5, FRAME)
			local offer = state.offers["work.join"] or error("no hand over the " .. place)
			c.world:Run(offer.fn)
			c:Advance(0.3, FRAME)
			local rounds = c.kernel:Get("Work"):Rounds()
			expect(rounds.On).toBe(place)
			return rounds
		end
		-- What a good hand does, until the round is over or stop() says so.
		function g.plays(rounds: any, stop: (() -> boolean)?)
			for _ = 1, 600 do
				if not rounds.On or stop and stop() then
					return
				end
				local want = rounds:Want()
				c.world:Run(function()
					if want.down and not g.pressed then
						g.pressed = true
						rounds:Down()
					elseif not want.down and g.pressed then
						g.pressed = nil
						rounds:Up()
					end
				end)
				c:Advance(0.1, FRAME)
				h:Advance(0.1)
			end
			error("the round never ends")
		end
		return g
	end

	describe("Work, faults of the client", function()
		it("control: on the sail of the first round she sits", function()
			local g = boot()
			g.join("mill")
			expect(g.state.carry.pose).toBe("sit")
			expect(g.c:Problems()).toEqual({})
		end)

		it("on the sail of a second round she sits as well, and does not cheer from the last one", function()
			local g = boot()
			g.plays(g.join("garden"))
			g.join("mill")
			expect(g.state.carry.pose).toBe("sit")
			expect(g.c:Problems()).toEqual({})
		end)

		it("who left the mill in the middle of a leap sits on the sail when she comes again", function()
			local g = boot()
			local rounds = g.join("mill")
			g.plays(rounds, function()
				return rounds.air ~= nil
			end)
			g.c.world:Run(g.state.door)
			expect(rounds.On).toBeNil()
			g.c:Advance(1, FRAME)
			g.pressed = nil
			g.join("mill")
			expect((g.state.carry.hero.Position - rounds:_seat()).Magnitude < 0.1).toBe(true)
			expect(g.c:Problems()).toEqual({})
		end)

		-- She has asked a friend for a play fight, begins something else, and the friend says yes: the hammer notices (home, Yard.away).
		it("a round makes way when a fight takes her, and does not pull at her body", function()
			local g = boot()
			local rounds = g.join("garden")
			g.state.taken, g.state.carry = "ring", nil
			g.c:Advance(1, FRAME)
			expect({ pulls = g.state.carry ~= nil, on = rounds.On ~= nil, taken = g.state.taken }).toEqual({
				pulls = false,
				on = false,
				taken = "ring",
			})
		end)

		it("the evening makes way when a fight takes her", function()
			local g = boot()
			local evening = g.c.kernel:Get("Home"):Yard().extras.work_evening
			g.c.world:Run(function()
				evening:Open()
			end)
			g.c:Advance(1, FRAME)
			expect(evening.On).toBe(true)
			g.state.taken = "ring"
			g.c:Advance(1, FRAME)
			expect(evening.On).toBe(false)
		end)
	end)
end
