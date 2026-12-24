-- The second evening (design/wild/DAY2.md, 20:00): another Hill than yesterday, and it needs her second friend.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Event, Config = t.Shared("Hills", "Event"), t.Shared("Hills", "Config")

	describe("A Hill on the second evening", function()
		it(
			"itches on both soles at once for one with a second friend, who scratches where it was set down",
			function()
				local posy = Config.ByKey.g_toon_2
				local function soles(pal: boolean): number
					local event, now = Event.new(posy, 0, t.Package("Rng").new(3)), 0
					local lx, lz = Event.world(posy, posy.spots[1].x, posy.spots[1].z)
					local rx, rz = Event.world(posy, posy.spots[2].x, posy.spots[2].z)
					local me = {
						user = 1,
						x = lx,
						z = lz,
						size = 0,
						lights = 0,
						moved = 0,
						tap = 0,
						pull = 0,
						team = 2,
					}
					me.pals = if pal then { { x = rx, z = rz, size = 0, lights = 0 } } else {}
					repeat
						now += 0.2
						Event.step(event, now, 0.2, { me })
						if event.see.mood == "itch" and event.see.spots[1] then
							expect(event.see.spots[2] ~= false).toBe(true)
						end
					until event.see.spots[1] == 100 or now > 300
					if pal then
						expect(event.see.spots[2]).toBe(100)
					end
					return now
				end
				expect(soles(true) * 1.3 < soles(false)).toBe(true)
			end
		)

		it("is another one than yesterday for whoever is alone with her second evening", function()
			local function choose(n, of, helped)
				return Event.choose(Config.Rows, n, of, function(row)
					return if row.land == "toon" and not helped[row.key] then 1 else 0
				end)
			end
			for n = 0, 40 do
				local row = choose(n, 1, { g_toon_1 = true })
				expect(row.land).toBe("toon")
				expect(row.key ~= "g_toon_1").toBe(true)
				-- One new one among twenty changes nothing for the others.
				expect(choose(n, 20, {})).toBe(Event.pick(Config.Rows, n))
			end
		end)
	end)
end
