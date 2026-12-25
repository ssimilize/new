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

		it(
			"itches for a hill and a house at the same time when somebody with eleven lights has called it",
			function()
				for _, key in { "g_toon_1", "g_plush_1", "g_jelly_1" } do
					local row = Config.ByKey[key]
					-- A house before its side, then a hill before its nose with the friend left behind as a house.
					local function run(owns: number, called: boolean)
						local event, now = Event.new(row, 0, t.Package("Rng").new(3), called), 0
						local me =
							{ user = 1, moved = 5, tap = 0, pull = 0, team = 2, owns = owns, pals = {} }
						local together, seconds = false, nil
						repeat
							now += 0.2
							local spots = event.see.spots
							local want = nil
							for i, spot in row.spots do
								if spots[i] and spots[i] < 100 then
									want = if spot.kind == "light" or not want then i else want
								end
							end
							local spot = row.spots[want or 1]
							me.x, me.z = Event.world(row, spot.x, spot.z)
							me.size, me.lights = spot.size, ({ 0, 1, 3, 8 })[spot.size + 1]
							me.pals = {}
							if want and spot.kind == "light" and owns >= 11 then
								for _, other in row.spots do
									if other.size == 2 then
										local x, z = Event.world(row, other.x, other.z)
										table.insert(me.pals, { x = x, z = z, size = 2, lights = 3 })
									end
								end
							end
							Event.step(event, now, 0.2, { me })
							if event.see.mood == "itch" then
								local open = {}
								for i, one in row.spots do
									local at = event.see.spots[i]
									open[one.size] = at and at < 100 or open[one.size]
								end
								together = together or open[2] == true and open[3] == true
							elseif event.see.mood == "laugh" then
								seconds = now
							end
						until seconds or now > 300
						return together, seconds
					end
					local together, seconds = run(11, true)
					expect(together).toBe(true)
					expect(seconds < Config.WAKE + 130).toBe(true)
					expect((run(10, true))).toBe(false)
					expect((run(12, false))).toBe(false) -- the gong is for all
				end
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
