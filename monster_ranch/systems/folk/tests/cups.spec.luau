-- Cups: everybody against everybody, equal lights, folk in the empty places, a sash for everybody, and nothing to win by cheating.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Folk", "Config").CUP

	local function square()
		return t.Shared("Folk", "Rules").square("toon", t.Shared("Land", "Spots").of("toon", "square"))
	end
	local function at(w, player, dx)
		local spot = square()
		w.at[player] = { x = spot.x + (dx or 0), z = spot.z }
	end
	local function row(w)
		local _, cup = next(w.h:Client(w.first).global.Folk.cups)
		return cup
	end
	local function count(map)
		local n = 0
		for _ in map do
			n += 1
		end
		return n
	end
	-- Ends every ring that is open: the first one of it wins if `won` says so.
	local function finish(w, won, beats)
		for n, fight in w.fights do
			if not fight.over then
				w:End(won(fight), n, nil, beats)
			end
		end
	end
	local function play(w, won, beats)
		for _ = 1, 400 do
			local cup = row(w)
			if not cup or cup.phase == "over" then
				return cup
			end
			finish(w, won, beats)
			w.h:Advance(1)
		end
		error("the cup never ends")
	end

	describe("Cups", function()
		it("opens by what she has done: a week, three winners, three evenings", function()
			local w = World.new(t)
			local p = w:Join()
			at(w, p)
			local mine = w.h:Section(p, "Folk")
			mine.since += 25 -- five days
			w.h:Reject(p, "Folk.Cup", { cup = 3 })
			w.h:Advance(2)
			mine.since -= 25
			w.winners[p] = 2
			w.h:Reject(p, "Folk.Cup", { cup = 3 })
			w.h:Advance(2)
			w.winners[p], mine.cup.small = 3, 2
			w.h:Reject(p, "Folk.Cup", { cup = 8 })
			w.h:Advance(2)
			expect(next(w.h:Client(p).global.Folk.cups)).toBeNil()
			w.h:Call(p, "Folk.Cup", { cup = 3 })
			play(w, function()
				return true
			end)
			expect(mine.cup.small).toBe(3)
			expect(w.remembered[1].kind).toBe("cup")
			w.h:Advance(Config.AFTER + 2)
			w.h:Call(p, "Folk.Cup", { cup = 8 })
		end)

		it("one player: three folk come, three rings with the same lights, a sash and the pay", function()
			local w = World.new(t)
			local p = w:Join()
			w.h:Reject(p, "Folk.Cup", { cup = 3 }) -- no lanterns here
			w.h:Advance(2)
			at(w, p)
			w.h:Call(p, "Folk.Cup", { cup = 3 })
			expect(#w.fights).toBe(0)
			w.h:Advance(Config.GATHER + 1)
			local cup = row(w)
			expect(count(cup.who)).toBe(4)
			expect(cup.rounds).toBe(3)
			expect(#w.fights).toBe(1)
			expect(w.fights[1].foe.cup).toBe(3)
			local met = {}
			cup = play(w, function(fight)
				expect(met[fight.foe.key]).toBeNil()
				met[fight.foe.key] = true
				return true
			end)
			expect(count(met)).toBe(3)
			expect(cup.who["u" .. p.UserId].wins).toBe(3)
			expect(cup.who["u" .. p.UserId].sash).toBe("cup")
			expect(w.stars[p]).toBe(3 * Config.STARS)
			expect(w.h:Section(p, "Folk").cup.sashes.cup).toBe(1)
			-- A cup is no way around the folk themselves.
			expect(count(w.h:Section(p, "Folk").beaten)).toBe(0)
			expect(w.h:Section(p, "Folk").sack).toBe(false)
			w.h:Advance(Config.AFTER + 2)
			expect(row(w)).toBeNil()
		end)

		it("five friends: everybody rings everybody once, and everybody has a sash", function()
			local w = World.new(t)
			local list = {}
			for n = 1, 5 do
				list[n] = w:Join(2000 + n)
				at(w, list[n], n)
				w.h:Call(list[n], "Folk.Cup", { cup = 8 })
			end
			w.h:Advance(Config.GATHER + 1)
			expect(row(w).rounds).toBe(5)
			local seen = {}
			local cup = play(w, function(fight)
				local a, b = fight.players[1].UserId, fight.players[2].UserId
				local key = math.min(a, b) .. "_" .. math.max(a, b)
				expect(seen[key]).toBeNil()
				seen[key] = true
				expect(fight.foe.cup).toBe(8)
				return a < b
			end)
			expect(count(seen)).toBe(10)
			local wins = 0
			for _, one in cup.who do
				wins += one.wins
				expect(one.sash ~= false).toBe(true)
			end
			expect(wins).toBe(10)
			expect(cup.who.u2001.sash).toBe("cup")
		end)

		it(
			"every week another rule: only what ring has built, the same for everybody, twelve in a row",
			function()
				local Turns, Laws = t.Shared("Folk", "Turns"), t.Shared("Ring", "Laws")
				local seen, built = {}, 0
				for _ in Laws.ByCup do
					built += 1
				end
				expect(built).toBe(12)
				-- One round, from its first week on: each rule once.
				local first = 2900 // built * built
				for week = first, first + built - 1 do
					local n = Turns.of(week)
					expect(Laws.ByCup[Turns.cup(n)] ~= nil).toBe(true)
					expect(Turns.of(week)).toBe(n)
					expect(built == 1 or Turns.of(week + 1) ~= n).toBe(true)
					seen[n] = true
				end
				expect(count(seen)).toBe(built)
				local placeOf = {}
				for n in Turns.List do
					placeOf[Turns.cup(n) or 0] = n
				end
				-- What the row over the square says without words is true.
				for n, law in Laws.ByCup do
					local shows = Turns.List[placeOf[n]].shows
					for index, what in shows do
						local one, other = tonumber(shows[index - 1]), tonumber(shows[index + 1])
						if what == "arrowRight" and one and other then
							expect({ n, one, other, t.Shared("Ring", "Rules").beats(law, one - 1, other - 1) }).toEqual({
								n,
								one,
								other,
								1,
							})
						end
						if string.sub(what, 2) == "-" and shows[index + 1] == "cross" then -- this body is not there at all
							local bit = 2 ^ ((tonumber(string.sub(what, 1, 1)) :: number) - 1)
							expect(bit32.band(law.bodies or 15, bit)).toBe(0)
						end
					end
				end
				-- Twenty years of Saturdays: never without a rule, never the same one twice in a row, whatever ring has built by then.
				local all = table.clone(Laws.ByCup)
				for n = 0, 12 do
					Laws.ByCup[n] = n > 0 and (Laws.ByCup[n] or { id = "later" }) or nil
					for week = 2900, 2900 + 1040 do
						local one = Turns.of(week)
						expect(Laws.ByCup[Turns.cup(one)] ~= nil and Turns.of(week + 1) ~= one).toBe(true)
					end
				end
				table.clear(Laws.ByCup)
				for n, law in all do
					Laws.ByCup[n] = law
				end
				-- Every champion meets every rule: both must not turn in step.
				local Calendar, pairs = t.Content("Calendar"), {}
				local open = 0
				for _, land in t.Content("Lands").List do
					open += if t.Content("Lands").open(land.id) then 1 else 0
				end
				for week = 2900, 2900 + 12 * open * built do
					for _, one in Calendar.champions(week) do
						pairs[one.land .. one.n .. " " .. Turns.of(week)] = true
					end
				end
				expect(count(pairs)).toBe(3 * open * built)
				local held = table.clone(Laws.ByCup)
				table.clear(Laws.ByCup)
				expect(Turns.of(2900)).toBeNil() -- nothing built: a cup as it always was
				for n, law in held do
					Laws.ByCup[n] = law
				end
			end
		)

		it(
			"the first ring won under the rule sews its patch on her belt, once, for everybody to see",
			function()
				local w = World.new(t)
				local p, q = w:Join(5001), w:Join(5002)
				local Turns = t.Shared("Folk", "Turns")
				local law = Turns.now(w.h.adapters.Clock.Unix())
				at(w, p)
				w.h:Call(p, "Folk.Cup", { cup = 3 })
				expect(row(w).law).toBe(law)
				w.h:Advance(Config.GATHER + 1)
				expect(w.fights[1].foe.law).toBe(Turns.cup(law))
				expect(w.fights[1].foe.brain ~= nil).toBe(true)
				w:End(true, 1, nil, 1) -- a ring that was none
				expect(w.h:Section(p, "Folk").cup.belt).toBeNil()
				expect(w.h:System("Folk"):Rule(p)).toBe(law) -- caps asks: it can still be sewn on
				play(w, function()
					return true
				end)
				expect(w.h:Section(p, "Folk").cup.belt[Turns.key(law)] ~= nil).toBe(true)
				expect(w.h:LastEvent(p, "Folk.Patch").payload).toEqual({ law = law, n = 1 })
				expect(w.h:System("Folk"):Rule(p)).toBeNil()
				expect(w.h:System("Folk"):Rule(q)).toBe(law)
				expect(w.h:Client(q).global.Folk.belts.u5001).toEqual({ law })
				-- Again under the same rule: nothing new.
				local save = w.h:Section(p, "Folk").cup.belt
				w.h:Advance(Config.AFTER + 2)
				w.h:Call(p, "Folk.Cup", { cup = 3 })
				w.h:Advance(Config.GATHER + 1)
				play(w, function()
					return true
				end)
				expect(count(save)).toBe(1)
				-- It is hers tomorrow as well, and goes with her.
				p = w.h:Rejoin(p, 86400)
				w.h:Advance(1)
				expect(w.h:Client(q).global.Folk.belts.u5001).toEqual({ law })
				w.h:Leave(p)
				w.h:Advance(1)
				expect(w.h:Client(q).global.Folk.belts.u5001).toBeNil()
			end
		)

		it("two friends in a cup play under the rule, too", function()
			local w = World.new(t)
			local a, b = w:Join(5101), w:Join(5102)
			for _, p in { a, b } do
				at(w, p)
				w.h:Call(p, "Folk.Cup", { cup = 3 })
			end
			w.h:Advance(Config.GATHER + 1)
			for _, fight in w.fights do
				expect(fight.foe.law).toBe(t.Shared("Folk", "Turns").cup(row(w).law))
			end
		end)

		it("whoever leaves loses only what is left, and the others need not wait", function()
			local w = World.new(t)
			local a, b, d = w:Join(3001), w:Join(3002), w:Join(3003)
			for _, p in { a, b, d } do
				at(w, p)
				w.h:Call(p, "Folk.Cup", { cup = 3 })
			end
			w.h:Advance(Config.GATHER + 1)
			w.h:Leave(b)
			for _, fight in w.fights do
				if table.find(fight.players, b) then
					fight.over = true
				end
			end
			local cup = play(w, function(fight)
				expect(table.find(fight.players, b)).toBeNil()
				return true
			end)
			expect(cup.who.u3002.out).toBe(true)
			expect(cup.who.u3002.sash).toBe(false)
			expect(cup.who.u3001.sash ~= false).toBe(true)
			-- walking away counts as well
			w.h:Advance(Config.AFTER + 2)
			w.h:Call(a, "Folk.Cup", { cup = 3 })
			w.at[a] = { x = 5000, z = 5000 }
			w.h:Advance(2)
			expect(row(w) == nil or count(row(w).who) == 0).toBe(true)
		end)

		it("no pay for rings that were none, and only so many a day", function()
			local w = World.new(t)
			local p = w:Join()
			at(w, p)
			local function cup(beats)
				w.h:Call(p, "Folk.Cup", { cup = 3 })
				w.h:Advance(Config.GATHER + 1)
				play(w, function()
					return false
				end, beats)
				w.h:Advance(Config.AFTER + 2)
			end
			cup(1)
			expect(w.stars[p]).toBeNil()
			for _ = 1, 5 do
				cup(6)
			end
			expect(w.stars[p]).toBe(Config.PAID * Config.STARS)
		end)

		it("two friends who play cup after cup are paid once a day for their ring", function()
			local w = World.new(t)
			local a, b = w:Join(3001), w:Join(3002)
			at(w, a)
			at(w, b, 4)
			for time = 1, 2 do
				w.h:Call(a, "Folk.Cup", { cup = 3 })
				w.h:Call(b, "Folk.Cup", { cup = 3 })
				w.h:Advance(Config.GATHER + 1)
				play(w, function()
					return true
				end)
				w.h:Advance(Config.AFTER + 2)
				-- two folk sit in the other places: these pay every time
				expect(w.stars[a]).toBe((1 + 2 * time) * Config.STARS)
			end
		end)

		it("a ring in which both laughed belongs to nobody, and the cup goes on", function()
			local w = World.new(t)
			local p = w:Join()
			at(w, p)
			w.h:Call(p, "Folk.Cup", { cup = 3 })
			w.h:Advance(Config.GATHER + 1)
			local cup = play(w, function()
				return "draw"
			end)
			expect(#w.fights).toBe(3)
			expect(cup.who["u" .. p.UserId].wins).toBe(0)
			expect(cup.who["u" .. p.UserId].sash ~= false).toBe(true)
		end)

		it("nobody is in two cups, comes in late, or is held", function()
			local w = World.new(t)
			local a, b = w:Join(4001), w:Join(4002)
			at(w, a)
			at(w, b)
			w.h:Call(a, "Folk.Cup", { cup = 3 })
			w.h:Reject(b, "Folk.Cup", { cup = 8 })
			w.h:Advance(2)
			expect(w.h:Call(a, "Folk.Cup", { cup = 3 }).cup).toBe(false) -- thought better of it
			w.h:Advance(3)
			w.h:Call(a, "Folk.Cup", { cup = 8 })
			w.h:Advance(Config.GATHER + 1)
			w.h:Reject(b, "Folk.Cup", { cup = 8 })
			w.h:Reject(a, "Folk.Cup", { cup = 8 })
			-- a ring that never ends is ended
			w.h:Advance(Config.LONGEST + 2)
			expect(w.fights[1].over).toBe(true)
			expect(row(w).phase ~= "play" or row(w).round > 1).toBe(true)
		end)
	end)
end
