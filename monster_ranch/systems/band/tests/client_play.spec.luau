-- The band on a phone: two pets go up, the thumb conducts, eight bars are recorded, the ranch plays them.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local Rules = t.Shared("Band", "Rules")
	local FRAME = Phone.FRAME

	describe("Band on a phone", function()
		it("fills the stage, conducts, records, and takes it home", function()
			local h, players, c = Phone.world(2)
			h:Call(players[2], "Band.Sit", { line = "yetikit" })
			c:Open("Band.Stage")
			c:Advance(0.5, FRAME)
			Phone.click(c, "Play_aurowl") -- where she likes it best
			Phone.click(c, "Seat_bass")
			Phone.click(c, "Play_budling")
			local seats = h.kernel.State:GlobalRoot("Band").seats
			expect(seats.tune.line).toBe("aurowl")
			expect(seats.bass.line).toBe("budling")
			expect(seats.drum.name).toBe(players[2].DisplayName)
			Phone.click(c, "Tab_songs")
			Phone.click(c, "Song_clay")
			expect(c:Store("global.Band.song")).toBe("clay")
			Phone.click(c, "GoStage")
			c:Advance(3, FRAME)
			expect(Phone.run(c, function(parts)
				return parts.source
			end)).toBe("stage")
			-- Only the parts of those who are here, each as herself.
			c.world.log.notes = {}
			c:Advance(3, FRAME)
			expect(#c.world.log.notes > 8).toBe(true)

			c:Open("Band.Stage")
			c:Advance(0.5, FRAME)
			Phone.click(c, "Conduct")
			c:Advance(1, FRAME)
			expect(c:Store("global.Band.stick").user).toBe(players[1].UserId)
			Phone.run(c, function(parts)
				parts.lead:_put(9)
			end)
			Phone.click(c, "Record")
			local beat
			for _ = 1, 38 do
				Phone.run(c, function(parts)
					beat = c.kernel.Core.Stage.Beat()
					if beat % 2 < 1 and math.abs(beat - math.round(beat)) < 0.12 then
						parts.lead:_tap()
					end
				end)
				c:Advance(0.5, FRAME)
			end
			local tape = h:Section(players[1], "Band").tape
			expect(Rules.isWay(tape.way)).toBe(true)
			expect(Rules.unpack(tape.way)[5].e).toBe(9)
			expect(tape.song).toBe("clay")
			Phone.click(c, "LeadDone")
			c:Advance(1, FRAME)
			expect(c:Store("global.Band.stick")).toBe(false)

			Phone.click(c, "PlazaHome")
			c:Advance(4, FRAME)
			local source = Phone.run(c, function(parts)
				return parts.source
			end)
			expect(string.sub(source or "", 1, 2)).toBe("p" .. c:Store("session.Ranch.plot"))
			c:Advance(5, FRAME)
			-- A big moment sends the band away, and it comes back later.
			Phone.run(c, function()
				c.kernel.Core.Stage.Band:Bang()
			end)
			c:Advance(1, FRAME)
			expect(Phone.run(c, function(parts)
				return parts.source
			end)).toBe(nil)
			c:Advance(4, FRAME)
			expect(Phone.run(c, function(parts)
				return parts.source ~= nil
			end)).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
