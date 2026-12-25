-- Where the ways are played: flat, off the rails and the roads, and nothing wide overhead, in every open land.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands, Way = t.Content("Lands"), t.Shared("Train", "Way")

	describe("The sites", function()
		it("lie flat, beside the rails and in the open, day after day", function()
			local w = require("./World")(t)
			w.p = w.Join(150, 150, 0)
			local ROOMS = { missingNote = 26, exchange = 12, braggart = 9, twinEgg = 13, yawn = 7 }
			local open, all, rails, slowest, bad = 0, 0, 0, 0, {}
			local first = 0
			for _, land in Lands.List do
				w.Land:Rows(land.id) -- the land itself is there before anybody plays
			end
			for day = 1, 4 do
				for _, land in Lands.List do
					if not w.Land:Open(land.id) then
						continue
					end
					for way, room in ROOMS do
						local began = os.clock()
						local at = w.Chords:Place(w.p, way, land.id)
						local took = os.clock() - began
						if day == 1 then
							first = math.max(first, took) -- with the lists of the land
						else
							slowest = math.max(slowest, took)
						end
						all += 1
						if not at then
							table.insert(bad, way .. " nowhere in " .. land.id)
							continue
						end
						local _, aside = Way.of(land.id):Near(at.x, at.z)
						local y, worst = w.Land:Height(at.x, at.z), 0
						for side = 0, 11 do
							local a = side * math.pi / 6
							worst = math.max(
								worst,
								math.abs(
									w.Land:Height(at.x + math.sin(a) * room, at.z + math.cos(a) * room) - y
								)
							)
						end
						rails += if math.abs(aside) < room + 10 then 1 else 0
						if math.abs(aside) >= room + 10 and worst <= 1.6 + 0.24 * room then
							open += 1
						else
							table.insert(
								bad,
								`{way} in {land.id}: rails {math.round(aside)}, slope {math.round(worst)}`
							)
						end
					end
				end
				w.h:Advance(Lands.DAY)
			end
			-- Jelly is all waves: a few of its sites are steeper, none lies on the rails.
			local told = `{open} of {all} in the open, the slowest search {math.round(slowest * 1000)} ms, on the first day {math.round(
				first * 1000
			)}; ` .. table.concat(bad, "; ")
			print(told)
			expect({ rails, open >= 0.9 * all, slowest < 0.4, told }).toEqual({ 0, true, true, told }) -- the clock only stops a search without an end: 1 to 30 ms each when nothing else runs
		end)
	end)
end
