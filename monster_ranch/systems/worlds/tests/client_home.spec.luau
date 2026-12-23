-- A new floor holds its breath once in a life; the way home breaks the same floors.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fly = require("./Flights")(t)
	local world, way, climb, dive, Laws = fly.world, fly.way, fly.climb, fly.dive, fly.Laws

	describe("Worlds client, new floors and home", function()
		it("holds its breath before a floor nobody broke yet, once, and shows the name", function()
			local c, Worlds, heard = world({ save = { open = 1 } })
			local seen = false
			local path = way(c, 2.4)
			local holds = climb(c, Worlds, path, {}, function()
				seen = seen or c.playerGui:FindFirstChild("NewWorld", true) ~= nil
			end)
			expect(#holds).toBe(2)
			for index, hold in holds do
				local beats = hold.seconds / Laws.BEAT
				expect(math.abs(beats - math.round(beats)) < 1e-4).toBe(true)
				-- In the floor where it has a lid (Toon's clouds); else a beat before it, open already, or one thing would
				-- fill the picture.
				local early = (path:Crossing(index + 1) - hold.t) / Laws.BEAT
				local want = if index == 1 then 0 else 1
				expect(math.abs(early - want) < 1.5 * fly.FRAME / Laws.BEAT).toBe(true)
			end
			expect(seen).toBe(true)
			expect(#heard.Opened).toBe(2)
			expect(heard.Opened[1]).toBe(2)
			expect(#heard.Entered).toBe(2)
			-- A flight that opens nothing (a friend's plank, a test) never stops.
			dive(c, Worlds, path, 2.5)
			expect(#climb(c, Worlds, way(c, 2.4), { opens = false })).toBe(0)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it(
			"comes home from a flight that opens nothing (the first one, a gift) without a complaint",
			function()
				local c, Worlds = world({ save = { open = 2 } })
				local path = way(c, 2.4)
				climb(c, Worlds, path, { opens = false })
				c.world:Run(function()
					Worlds:Home()
				end)
				c:Advance(1, fly.FRAME)
				expect(Worlds:Here()).toBe(1)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("comes home through the same floors", function()
			local c, Worlds, heard = world({ save = { open = 4 } })
			local path = way(c, 3.4)
			climb(c, Worlds, path, {})
			table.clear(heard.Entered)
			dive(c, Worlds, path, 3.6)
			local list = {}
			for index, cue in heard.Entered do
				list[index] = cue.place
			end
			expect(table.concat(list, " ")).toBe("3 2 1")
			expect(Worlds:Here()).toBe(1)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
