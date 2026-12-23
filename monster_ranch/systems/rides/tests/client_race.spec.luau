-- A race through the interface, seen by a neighbour too.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phones = require("./Phones")(t)
	local Spots, Config = t.Shared("Rides", "Spots"), t.Shared("Rides", "Config")
	local Rules = t.Shared("Rides", "Rules")
	local Sky = t.Content("Sky")
	local CFrame = t.Roblox.CFrame
	local FRAME = Phones.FRAME

	describe("Rides, the race", function()
		it("runs, is cheered for by two, and everybody gets a prize", function()
			local h, players, phones = Phones.world(2, 2)
			local a, b = phones[1], phones[2]
			local plot = Sky.plot(h:System("Ranch"):PlotOf(players[1]))
			for _, c in phones do
				Phones.stand(c, plot * CFrame.new(Spots.SIGN + t.Roblox.Vector3.new(3, 3, 3)))
			end
			a:Advance(0.6, FRAME)
			expect(Phones.button(b, "Race")).toBe(nil) -- not her ranch
			Phones.press(a, "Race")
			a:Advance(Config.READY + 1.5, FRAME)
			for _ = 1, 4 do
				Phones.press(b, "Cheer_3")
				a:Advance(0.3, FRAME)
			end
			local run = h.kernel.State:GlobalRoot("Rides").races["p" .. h:System("Ranch"):PlotOf(players[1])]
			expect(run.cheers[3]).toBe(4)
			local function shown(c, lane: number): number
				return Phones.run(c, function(parts)
					return parts.races.run.runners[lane].shown
				end)
			end
			for lane = 1, 5 do
				expect(math.abs(shown(a, lane) - shown(b, lane)) < 0.03).toBe(true)
			end
			a:Advance(Config.LONGEST - 2, FRAME)
			for _, c in phones do
				for _, prize in Rules.prizes(Rules.race(run.seed, 5), run.cheers) do
					expect(Phones.says(c, Config.PRIZES[prize][1])).toBe(true)
				end
			end
			a:Advance(Config.PARTY + 3, FRAME)
			for _, c in phones do
				expect(Phones.run(c, function(parts)
					return parts.races.run
				end)).toBe(nil)
				expect(c:Problems()).toEqual({})
			end
			expect(Phones.body(a, "budling").still).toBe(false) -- given back
		end)
	end)
end
