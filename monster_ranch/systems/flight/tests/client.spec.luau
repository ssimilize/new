-- Flight, the phone: whole flights with a finger, over lines that are slow and lose calls. What the player sees must
-- be what the server pays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local start, launch, answer, play = phone.start, phone.launch, phone.answer, phone.play

	describe("Flight client", function()
		it("a thumb on a clean line: the sum on the screen is the sum of the server", function()
			local h, p, c, flight = start()
			local plan, ended = launch(h, p, c, flight)
			answer(c, flight, plan)
			local tally
			local function gold(): boolean -- the sky of a Fever lies over that of the world
				for _, push in c.kernel.Core.Stage.Light._pushes do
					if push.name == "fever" and push.goal == 1 then
						return true
					end
				end
				return false
			end
			local wrong, golden = 0, false
			play(c, flight, plan, {
				thumb = true,
				each = function(inside)
					tally = inside.tally
					golden = golden or gold()
					wrong += if (inside.hot or false) ~= gold() then 1 else 0
				end,
			})
			expect(golden).toBe(true)
			expect(wrong).toBe(0)
			expect(gold()).toBe(false)
			expect(c:Problems()).toEqual({})
			expect(#ended).toBe(1)
			local result = ended[1]
			expect(result.left).toBe(false)
			expect(result.caught).toBe(tally.caught)
			expect(result.of).toBe(tally.of)
			expect(result.rings).toBe(tally.rings)
			expect(result.plain).toBe(tally.plain)
			expect(result.glow).toBe(tally.glow)
			expect(result.caught > result.of * 0.8).toBe(true)
			expect(result.rings > result.ringsOf * 0.8).toBe(true)
			expect(result.glow >= 7).toBe(true)
			expect(flight:Busy()).toBe(false)
		end)

		it("a slow line that loses calls changes nothing", function()
			local h, p, c, flight = start({ network = { lag = 0.25, loss = 0.15, seed = 4 } })
			local plan, ended = launch(h, p, c, flight, { base = 420 })
			answer(c, flight, plan)
			local tally
			play(c, flight, plan, {
				thumb = true,
				each = function(inside)
					tally = inside.tally
				end,
			})
			c:Advance(8)
			expect(c:Problems()).toEqual({})
			expect(#ended).toBe(1)
			local result = ended[1]
			expect(result.left).toBe(false)
			expect({ result.caught, result.rings, result.plain, result.glow }).toEqual({
				tally.caught,
				tally.rings,
				tally.plain,
				tally.glow,
			})
			expect(result.caught > result.of * 0.75).toBe(true)
		end)

		it("nobody touches anything: it lands too", function()
			local h, p, c, flight = start()
			local plan, ended = launch(h, p, c, flight)
			answer(c, flight, plan)
			play(c, flight, plan)
			expect(c:Problems()).toEqual({})
			expect(#ended).toBe(1)
			expect(ended[1].left).toBe(false)
			expect(ended[1].bullseye).toBe(false)
			expect(h:System("Flight"):Running(p)).toBe(nil)
		end)
	end)
end
