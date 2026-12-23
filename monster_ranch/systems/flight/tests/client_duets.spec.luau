-- Flight, the phone: what two tricks make together. Twelve pairs have a finale of their own, all others a heart.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local shows = require("./Shows")(t)
	local Text = t.Shared("Flight", "Text")

	local PAIRS = {
		{ "tempestray", "mochibun", "BIG STORM!" },
		{ "cometkit", "castlet", "SUN BUBBLE!" },
		{ "budling", "mossbun", "FLOWER TORNADO!" },
		{ "aurowl", "prismite", "SAY CHEESE!" },
		{ "nullkit", "lanternling", "COSMIC BURP!" },
		{ "pebblet", "jellow", "BOING!" },
		{ "gravitoad", "mudpuff", "BIG CATCH!" },
		{ "bubblin", "floelet", "BATH TIME!" },
		{ "eclipsette", "drizzlet", "POPCORN!" },
		{ "brassling", "cindlet", "COTTON CANDY!" },
		{ "orbiton", "yetikit", "STRIKE!" },
		{ "scarabit", "tinselkit", "DISCO!" },
		{ "pengling", "pebblet", "DUET!" },
	}

	describe("Flight duets", function()
		it("each pair has its finale, whoever is first; it ends in time and leaves nothing", function()
			local rows, c = shows.duets(PAIRS)
			local wrong = {}
			for index, row in rows do
				if
					row.name ~= PAIRS[index][3]
					or row.both ~= 2
					or row.seconds > 2.6
					or row.left ~= 0
					or row.things ~= 0
				then
					local said = "%s: %s, %.2f s, %d pets, left over: %d tricks, %d things"
					table.insert(
						wrong,
						string.format(
							said,
							PAIRS[index][3],
							row.name,
							row.seconds,
							row.both,
							row.left,
							row.things
						)
					)
				end
			end
			expect(wrong).toEqual({})
			expect(c:Problems()).toEqual({})
		end)

		it("every name is there in Spanish and Portuguese", function()
			for _, pair in PAIRS do
				expect({ pair[3], Text.es[pair[3]] ~= nil, Text.pt[pair[3]] ~= nil }).toEqual({
					pair[3],
					true,
					true,
				})
			end
		end)
	end)
end
