-- A Hill in the ring, from the first ladder to the last, with the true rules and brains: 600 people, each of them against a Hill of each of
-- the three lands until she has won ten times.   lune run labs/body/quick labs/hillfight/table.spec.luau
-- She is a model, not a person: her thumb gets quicker (reaction 1.45 s at first, 0.75 s after some twenty fights), and what she has seen of
-- a habit helps her when she was too slow to look. Both numbers are guesses; the rest is the game's.
return function(t)
	local Rules, Brains, Config =
		t.Shared("Ring", "Rules"), t.Shared("Ring", "Brains"), t.Shared("Ring", "Config")
	local Lands, Rng = t.Content("Lands"), t.Package("Rng")
	local PEOPLE = 600

	local function normal(rng): number
		return math.sqrt(-2 * math.log(1 - rng:Next())) * math.cos(2 * math.pi * rng:Next())
	end

	local function best(bodies, body, rng): number
		local choice, value = bodies[1], -9
		for _, one in bodies do
			local v = Rules.clash(one, body) + rng:Next() * 0.01
			if v > value then
				choice, value = one, v
			end
		end
		return choice
	end

	-- One fight. she = { fights, seen = { [habit] = beats } }. -> won, seconds, beats, how far down it came, right answers of hers, looked in time
	local function fight(she, land, stuff, most, rng)
		local team = {}
		for n = 1, she.team do
			team[n] = { stuff = "ink" }
		end
		local me = Rules.side(team, { most = most, act = 1 })
		local foe = Rules.side({ { stuff = stuff } }, { most = 3, act = 1, shrinks = true, need = Rules.OLD })
		local bout = Rules.fight({ u = me }, foe)
		local habit, quick = Brains.of(stuff), 0.75 + 0.7 * math.exp(-she.fights / 7) + she.slow
		local seconds, down, hits, looked = Config.BOW, 0, 0, 0
		local old, hit = -1, false
		for beat = 1, Config.LONGEST do
			local index, largest = Rules.next(me), Rules.limit(foe)
			local bodies = Rules.bodies(foe, Rules.next(foe))
			local body = Brains.pick(habit, {
				bodies = bodies,
				last = foe.last,
				most = largest,
				beat = beat,
				mine = me.last,
				hit = hit,
				up = foe.last > old,
			}, rng)
			old = foe.last
			local long = Config.beat(math.min(3, largest))
			local time = long
				- Config.lag(land, true)
				- Config.CLOSE
				+ (if she.fights < Config.FIRST then Config.PATIENCE else 0)
			local mine = Rules.bodies(me, index)
			local choice
			local knows = 0.85 * (1 - math.exp(-(she.seen[habit] or 0) / 40))
			if quick + 0.3 * normal(rng) < time then
				choice = best(mine, body, rng)
				looked += 1
			elseif rng:Next() < knows then
				choice = best(mine, body, rng)
			else
				choice = mine[rng:Int(1, #mine)]
			end
			she.seen[habit] = (she.seen[habit] or 0) + 1
			local result = Rules.step(bout, {
				u = { body = choice, off = 0.05 + 0.7 * rng:Next(), monster = index },
				foe = { body = body, off = Brains.off(habit, rng), monster = 1 },
			})
			local side = result.sides.u
			hit = result.lost > 0
			hits += if side.won == 1 then 1 else 0
			down += result.shaken
			if result.shaken > 0 then
				habit = Brains.HABITS[rng:Int(1, #Brains.HABITS)] -- an old one has another habit in every body
			end
			seconds += long
			if side.tie then
				seconds += Config.NOSE + Config.RING
			end
			if result.over then
				she.fights += 1
				return result.over == "us", seconds + Config.OVER, beat, down, hits, looked
			end
			seconds += if next(result.rests) then Config.REST elseif result.shaken > 0 then Config.SHOW else 0
		end
		she.fights += 1
		return false, seconds, Config.LONGEST, down, hits, looked
	end

	t.it("the table", function()
		for _, case in
			{
				{ "one monster, first fights, house", 1, 0, 2 },
				{ "three, first fights, house", 3, 0, 2 },
				{ "one, first fights, half a second slower", 1, 0, 2, 0.5 },
				{ "three, first fights, half a second slower", 3, 0, 2, 0.5 },
				{ "three, first fights, a whole second slower", 3, 0, 2, 1 },
				{ "one, a whole second slower", 1, 0, 2, 1 },
				{ "three, after 15 fights, house", 3, 15, 2 },
				{ "three, after 40 fights, hill", 3, 40, 3 },
				{ "one, after 40 fights, hill", 1, 40, 3 },
				{ "one, after 15 fights, house", 1, 15, 2 },
				{ "one, after 40 fights, house", 1, 40, 2 },
			}
		do
			for number, land in { "toon", "plush", "jelly" } do
				local stuff = Lands.ById[land].stuff
				local tries, first, lost, won, beats, saw, n, gave = {}, 0, 0, 0, 0, 0, 0, 0
				local laterWon, later = 0, 0
				for person = 1, PEOPLE do
					local rng = Rng.new(person * 97 + number)
					local she = { fights = case[3], seen = {}, team = case[2], slow = case[5] or 0 }
					local count = 0
					for wins = 1, 5 do
						local ok
						repeat
							local s, b, down, hits, looked
							ok, s, b, down, hits, looked = fight(she, number, stuff, case[4], rng)
							if wins == 1 then
								count += 1
								n += 1
								beats += b
								saw += looked
								if ok then
									won += s
								else
									lost += s
									gave += down
								end
								if count == 1 and ok then
									first += 1
								end
							else
								later += 1
								laterWon += if ok then 1 else 0
							end
						until ok or she.fights > 400
					end
					table.insert(tries, count)
				end
				table.sort(tries)
				print(
					string.format(
						"%-42s %-6s %-9s first try %3.0f %%  tries: half %d, nine of ten %d  won in %.0f s  lost after %.0f s, %.1f bodies down  %.1f beats  looks in time %.0f %%  later fights won %.0f %%",
						case[1],
						land,
						Brains.of(stuff),
						first / PEOPLE * 100,
						tries[PEOPLE // 2],
						tries[PEOPLE * 9 // 10],
						won / PEOPLE,
						lost / math.max(1, n - PEOPLE),
						gave / math.max(1, n - PEOPLE),
						beats / n,
						saw / beats * 100,
						laterWon / later * 100
					)
				)
			end
		end
	end)
end
