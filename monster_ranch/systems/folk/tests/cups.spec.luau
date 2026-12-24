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
