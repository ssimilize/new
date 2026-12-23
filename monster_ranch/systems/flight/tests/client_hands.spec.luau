-- Flight, the phone: everything a player can press, and answers of the server nobody expected.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local start, launch, answer, play = phone.start, phone.launch, phone.answer, phone.play

	describe("Flight client, hands", function()
		it("the crew does her tricks, by button and by key, and the server counts the same", function()
			local h, p, c, flight = start({ lines = { "staticat", "budling", "inklet" } })
			local plan, ended = launch(h, p, c, flight, { base = 420, crew = { "budling", "inklet" } })
			answer(c, flight, plan)
			local tally
			local pressed, tricks = 0, 0
			c.kernel:_cue("Flight.Trick"):Connect(function()
				tricks += 1
			end)
			play(c, flight, plan, {
				thumb = true,
				each = function(inside)
					tally = inside.tally
					if inside.phase == "climb" and inside.leg.Now > 3 + pressed * 4 and pressed < 3 then
						pressed += 1
						if pressed == 2 then
							c:KeyDown("Two")
							c:KeyUp("Two")
						else
							c:Click(c.kernel.Core.UI.Hud:Find("trick1"))
						end
					end
				end,
			})
			expect(c:Problems()).toEqual({})
			expect(tricks).toBe(2) -- the third press came before she was ready
			local result = ended[1]
			expect({ result.caught, result.rings, result.plain, result.run }).toEqual({
				tally.caught,
				tally.rings,
				tally.plain,
				tally.best,
			})
		end)

		it("the phone guessed another flight: the server's plan wins, and the sum is the server's", function()
			local h, p, c, flight = start()
			local plan, ended = launch(h, p, c, flight, { base = 180, guess = 230 })
			c:Advance(1.2, 1 / 30)
			answer(c, flight, plan)
			local tally
			play(c, flight, plan, {
				thumb = true,
				each = function(inside)
					tally = inside.tally
				end,
			})
			expect(c:Problems()).toEqual({})
			expect(ended[1].metres >= 180).toBe(true)
			expect({ ended[1].caught, ended[1].plain }).toEqual({ tally.caught, tally.plain })
		end)

		it(
			"a report that is quicker than the launch does not end the flight; once it is known, gone is gone",
			function()
				local h, p, c, flight = start()
				local plan = launch(h, p, c, flight)
				local net = c.kernel.Net
				local real, early = net.Request, 0
				function net:Request(action, args)
					if action == "Flight.Report" then
						early += 1
						return true, { gone = true }
					end
					return real(self, action, args)
				end
				c:Advance(1.5, 1 / 30)
				expect({ early > 1, flight:Now() ~= nil }).toEqual({ true, true })
				answer(c, flight, plan)
				c:Advance(1.5, 1 / 30)
				expect({ flight:Now() == nil, flight:Busy() }).toEqual({ true, false })
				expect(c:Problems()).toEqual({})
			end
		)

		it("a refused launch: the player stands where they stood", function()
			local h, p, c, flight = start()
			local plan = launch(h, p, c, flight)
			c:Advance(0.5, 1 / 30)
			c.world:Run(function()
				flight:Answer(plan.id, false, "TooFast")
			end)
			c:Advance(1)
			expect(flight:Busy()).toBe(false)
			expect(c.kernel.Core.UI.Hud.Now()).toBe("ranch")
			expect(c:Problems()).toEqual({})
		end)

		it(
			"a flight without an egg: no nests, empty arms, straight down; others can ask where it is",
			function()
				local h, p, c, flight = start()
				expect(flight:Now()).toBe(nil)
				local plan, ended =
					launch(h, p, c, flight, { base = 420, egg = false, seconds = phone.SHORT })
				answer(c, flight, plan)
				local phases, high = {}, 0
				play(c, flight, plan, {
					each = function(inside)
						local where = flight:Now()
						phases[where.phase] = true
						high = math.max(high, where.metres)
						expect(where.frame ~= nil and where.by == "jump").toBe(true)
						expect(inside.egg).toBe(nil)
					end,
				})
				expect(phases.climb and phases.dive).toBe(true)
				expect(phases.ladder).toBe(nil)
				expect(high >= 400).toBe(true)
				expect(ended[1].egg).toBe(false)
				expect(flight:Now()).toBe(nil)
				expect(c:Problems()).toEqual({})
			end
		)

		it("the sneeze of Fluff Peaks: 100 m more on the screen, and the server says the same", function()
			local Rules, Laws = t.Shared("Flight", "Rules"), t.Content("Laws")
			local h, p, c, flight = start({ clients = { "flight", "world_fluff" } })
			local base, seed = Laws.metres(8.2), 1
			while not Rules.sneezed({ top = 8.2, seed = seed }) do
				seed += 1
			end
			local Moments = c:require(c.systems:FindFirstChild("WorldFluff").Moments)
			local plan, ended = launch(
				h,
				p,
				c,
				flight,
				{ id = 7, seed = seed, base = base, seconds = phone.SHORT, egg = false }
			)
			answer(c, flight, plan)
			expect(plan.seed).toBe(seed)
			local reached
			play(c, flight, plan, {
				each = function(inside, clock)
					if clock > 2 and inside.phase == "climb" and inside.blown == 0 then
						c.world:Run(function()
							Moments.Lift(100)
						end)
						expect(inside.blown).toBe(100)
					end
					reached = inside.metres or reached
				end,
			})
			expect(reached).toBe(ended[1].metres)
			expect(reached).toBe(Rules.metres(plan, ended[1].rings))
			expect(reached >= plan.base + 100).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("a nest by a tap on the ladder, and a tap on the beat is a Bullseye", function()
			local h, p, c, flight = start()
			local plan, ended = launch(h, p, c, flight, { base = 420 })
			answer(c, flight, plan)
			local chosen, hit = false, false
			play(c, flight, plan, {
				each = function(inside)
					if inside.phase == "ladder" and inside.age > 0.6 and not chosen then
						chosen = true
						c:KeyDown("Down")
						c:KeyUp("Down")
						c:Advance(0.1, 1 / 30)
						c:KeyDown("Space")
						c:KeyUp("Space")
					elseif
						inside.phase == "dive"
						and not hit
						and inside.leg.Finish - inside.leg.Now < 0.05
					then
						hit = true
						c:KeyDown("Space")
						c:KeyUp("Space")
					end
				end,
			})
			expect(c:Problems()).toEqual({})
			expect({ chosen, hit }).toEqual({ true, true })
			expect(ended[1].bullseye).toBe(true)
			expect(ended[1].nest).toBe(ended[1].place - 1)
		end)

		it("mouse, keys and stick steer as well", function()
			local h, p, c, flight = start({ touch = false })
			local plan = launch(h, p, c, flight)
			answer(c, flight, plan)
			c:Advance(1, 1 / 30)
			c:KeyDown("D")
			c:Advance(0.5, 1 / 30)
			local right = flight._now().leg.X
			c:KeyUp("D")
			c:KeyDown("A")
			c:Advance(0.8, 1 / 30)
			local left = flight._now().leg.X
			c:KeyUp("A")
			expect(right > 4).toBe(true)
			expect(left < right - 4).toBe(true)
			c:Stick(0, 1)
			c:Advance(0.5, 1 / 30)
			expect(flight._now().leg.Y > 3).toBe(true)
			c:Stick(0, 0)
			c:Mouse(t.Roblox.Vector2.new(500, 160))
			c:Advance(0.5, 1 / 30)
			expect(flight._now().leg.X > 4).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("the server ends the flight by itself: home at once, and the sum still comes", function()
			local h, p, c, flight = start()
			local plan, ended = launch(h, p, c, flight)
			answer(c, flight, plan)
			c:Advance(4, 1 / 30)
			h:Advance(32) -- the phone lies in a pocket: thirty seconds without a word
			c:Advance(1, 1 / 30)
			expect(flight:Busy()).toBe(false)
			expect(#ended).toBe(1)
			expect(ended[1].left).toBe(true)
			c:Advance(5)
			expect(c.kernel.Core.UI.Hud.Now()).toBe("ranch")
			expect(c:Problems()).toEqual({})
		end)

		it("calm pictures for whoever asks for them", function()
			local h, p, c, flight = start()
			c.kernel.Prefs.Motion(false)
			local plan, ended = launch(h, p, c, flight, { seconds = phone.SHORT })
			answer(c, flight, plan)
			play(c, flight, plan, { thumb = true })
			expect(#ended).toBe(1)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
