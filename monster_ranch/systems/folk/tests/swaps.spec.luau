-- Swaps and gifts, and everything a cheat would try. The friends of the two are kept here by the contract of systems/friends.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Folk", "Config").SWAP

	-- Ranches with ids that are never used twice, as in systems/friends.
	local function ranches()
		local f = { of = {}, next = {}, busy = {}, full = {}, moves = 0 }
		function f.add(player, line, more)
			f.of[player] = f.of[player] or {}
			f.next[player] = (f.next[player] or 0) + 1
			local id = "m" .. f.next[player]
			local row = {
				line = line,
				stuff = "ink",
				coat = false,
				name = "",
				way = "giveBack",
				at = f.next[player],
				memories = {},
			}
			for name, value in more or {} do
				row[name] = value
			end
			f.of[player][id] = row
			return id
		end
		function f.count(player)
			local n = 0
			for _ in f.of[player] do
				n += 1
			end
			return n
		end
		f.stub = {
			Get = function(_, player, id)
				return f.of[player] and f.of[player][id]
			end,
			List = function(_, player)
				local list = {}
				for id in f.of[player] do
					table.insert(list, id)
				end
				table.sort(list)
				return list
			end,
			Holds = function()
				return 1
			end,
			Remember = function() end,
			MayMove = function(_, from, id, to)
				local row = f.of[from][id]
				if not row then
					return false, "away"
				elseif row.way == "mama" then
					return false, "mama"
				elseif f.busy[row] then
					return false, "team"
				elseif f.full[to] then
					return false, "full"
				end
				return true
			end,
			Move = function(_, from, id, to)
				local may, why = f.stub:MayMove(from, id, to)
				if not may or f.stuck and f.moves >= f.stuck then
					return nil, why or "team"
				end
				local row = f.of[from][id]
				f.moves += 1
				f.of[from][id] = nil
				f.next[to] += 1
				f.of[to]["m" .. f.next[to]] = row
				return "m" .. f.next[to]
			end,
		}
		return f
	end

	local function two()
		local f = ranches()
		local w = World.new(t, { Friends = f.stub })
		local a, b = w:Join(1001), w:Join(1002)
		for _, player in { a, b } do
			f.add(player, "staticat", { way = "mama" })
		end
		w.at[b] = { x = 10, z = 0 }
		return w, f, a, b
	end
	local function begin(w, a, b)
		w.h:Call(a, "Folk.Offer", { user = b.UserId })
		w.h:Call(b, "Folk.Offer", { user = a.UserId })
	end
	local function session(w, player)
		return w.h:Session(player, "Folk")
	end
	local function shake(w, player)
		return w.h:Call(player, "Folk.Shake", {})
	end
	-- Every monster is there exactly once, whatever has happened.
	local function sound(f, a, b, total)
		local seen, n = {}, 0
		for _, player in { a, b } do
			for _, row in f.of[player] do
				expect(seen[row]).toBeNil()
				seen[row] = true
				n += 1
			end
		end
		expect(n).toBe(total)
	end

	describe("Swaps", function()
		it("both see the real body, both shake hands, and it is done", function()
			local w, f, a, b = two()
			local mine = f.add(a, "budling", { coat = "golden" })
			local theirs = f.add(b, "inklet")
			w.h:Call(a, "Folk.Offer", { user = b.UserId })
			expect(session(w, b).asked.user).toBe(1001)
			expect(session(w, a).swap).toBe(false)
			w.h:Call(b, "Folk.Offer", { user = a.UserId })
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			expect(session(w, b).swap.theirs.line).toBe("budling")
			expect(session(w, b).swap.theirs.coat).toBe("golden")
			w.h:Advance(Config.LOOK + 0.2)
			expect(shake(w, a).done).toBe(false)
			expect(session(w, b).swap.theirReady).toBe(true)
			expect(shake(w, b).done).toBe(true)
			sound(f, a, b, 4)
			local got = w.h:LastEvent(a, "Folk.Swapped").payload.got
			expect(got.line).toBe("inklet")
			expect(f.of[a][got.id].line).toBe("inklet")
			expect(session(w, a).swap).toBe(false)
			expect(#w.h:Section(a, "Folk").swaps).toBe(1)
			expect(#w.h:Section(b, "Folk").swaps).toBe(1)
		end)

		it("nobody can hurry, and nobody can change it in the last moment", function()
			local w, f, a, b = two()
			local good, bad = f.add(a, "cometkit"), f.add(a, "budling")
			local theirs = f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = good })
			w.h:Call(b, "Folk.Put", { id = theirs })
			w.h:Reject(b, "Folk.Shake", {}) -- too soon
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, b)
			-- b has agreed to the comet; now it is another one
			w.h:Call(a, "Folk.Put", { id = bad })
			expect(session(w, b).swap.ready).toBe(false)
			w.h:Reject(a, "Folk.Shake", {})
			w.h:Advance(Config.LOOK + 0.2)
			expect(shake(w, a).done).toBe(false)
			expect(f.moves).toBe(0)
			sound(f, a, b, 5)
		end)

		it("ids that are not hers, Big Mama and strangers are refused", function()
			local w, f, a, b = two()
			local theirs = f.add(b, "inklet")
			w.h:Reject(a, "Folk.Put", { id = "m1" }) -- no swap yet
			w.h:Reject(a, "Folk.Offer", { user = 1001 })
			w.h:Advance(1)
			w.h:Reject(a, "Folk.Offer", { user = 4711 })
			w.h:Advance(1)
			w.at[b] = { x = 900, z = 0 }
			w.h:Reject(a, "Folk.Offer", { user = b.UserId })
			w.h:Advance(1)
			w.at[b] = { x = 9, z = 0 }
			begin(w, a, b)
			w.h:Reject(a, "Folk.Put", { id = theirs .. "9" })
			w.h:Reject(a, "Folk.Put", { id = "m1" }) -- mama
			w.h:Advance(1)
			w.h:Advance(Config.LOOK)
			w.h:Reject(a, "Folk.Shake", {}) -- an empty blanket
			expect(f.moves).toBe(0)
		end)

		it("what was given away in the meantime cannot be swapped as well", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "cometkit"), f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, b)
			f.of[a][mine] = nil -- gone by another way
			w.h:Reject(a, "Folk.Shake", {})
			expect(f.moves).toBe(0)
			expect(f.of[b][theirs] ~= nil).toBe(true)
			expect(session(w, b).swap.ready).toBe(false)
			expect(session(w, b).swap.theirs).toBe(false)
		end)

		it("all or nothing: when the second one cannot go, the first one comes home", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "cometkit", { name = "Rocket" }), f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			f.busy[f.of[b][theirs]] = true
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			w.h:Reject(b, "Folk.Shake", {})
			sound(f, a, b, 4)
			local home = 0
			for _, row in f.of[a] do
				home += if row.name == "Rocket" then 1 else 0
			end
			expect(home).toBe(1)
			expect(#w.h:Section(a, "Folk").swaps).toBe(0)
			-- and they can go on from there
			f.busy = {}
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			expect(shake(w, b).done).toBe(true)
			sound(f, a, b, 4)
		end)

		it("a ring begun before the second hand is no way to keep both", function()
			for _, thief in { 1, 2 } do
				local w, f, a, b = two()
				local mine, theirs = f.add(a, "cometkit"), f.add(b, "inklet")
				begin(w, a, b)
				w.h:Call(a, "Folk.Put", { id = mine })
				w.h:Call(b, "Folk.Put", { id = theirs })
				w.h:Advance(Config.LOOK + 0.2)
				shake(w, a)
				w.away[if thief == 1 then b else a] = "ring"
				w.h:Reject(b, "Folk.Shake", {})
				expect(f.moves).toBe(0) -- not even the first one has gone
				expect(f.of[a][mine].line).toBe("cometkit")
				expect(f.of[b][theirs].line).toBe("inklet")
				w.away = {}
				w.h:Advance(1)
				expect(shake(w, b).done).toBe(true)
				sound(f, a, b, 4)
			end
		end)

		it("nothing moves before both ways are open", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "cometkit"), f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			w.h:Advance(Config.LOOK + 0.2)
			f.full[a] = true
			shake(w, a)
			w.h:Reject(b, "Folk.Shake", {})
			expect(f.moves).toBe(0)
		end)

		it("if it stops half way all the same, it is written down and comes back", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "cometkit"), f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			f.stuck = 1 -- after one step nothing goes any more
			w.h:Reject(b, "Folk.Shake", {})
			sound(f, a, b, 4)
			expect(w.h:Section(a, "Folk").swaps[1].gave.line).toBe("cometkit")
			f.stuck = nil
			w.h:Advance(2)
			w.h:Call(a, "Folk.Return", { n = 1 })
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			expect(shake(w, b).done).toBe(true)
			expect(f.count(a)).toBe(2)
			sound(f, a, b, 4)
		end)

		it("keeps nobody's name, and nobody's number longer than a day", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "cometkit"), f.add(b, "inklet")
			begin(w, a, b)
			expect(session(w, a).swap.name).toBeNil()
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			shake(w, b)
			local row = w.h:Section(a, "Folk").swaps[1]
			expect(row.name).toBeNil()
			expect(row.user).toBe(b.UserId)
			row.name = "an old save"
			row.at -= Config.BACK + 1
			w.h:Advance(6)
			expect(row.name).toBeNil()
			expect(row.user).toBe(false)
			w.h:Reject(a, "Folk.Return", { n = 1 })
		end)

		it("nothing moves while the store does not take both of them, whoever of the two it is", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "budling"), f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			local store = w.h.adapters.DataStore
			local update = store.Update
			for _, down in { a, b } do
				w.h:Advance(Config.LOOK + 0.2)
				store.Update = function(self, key, transform)
					if string.find(tostring(key), tostring(down.UserId), 1, true) then
						return false, "down"
					end
					return update(self, key, transform)
				end
				expect(shake(w, a).done).toBe(false)
				w.h:Reject(b, "Folk.Shake", {})
				expect(f.moves).toBe(0)
				-- Both see that the hands are open again, and nothing is lost.
				expect(session(w, a).swap.ready).toBe(false)
				expect(session(w, b).swap.ready).toBe(false)
				expect(f.of[a][mine].line).toBe("budling")
				expect(f.of[b][theirs].line).toBe("inklet")
				store.Update = update
			end
			-- It is back: the same two shake hands once more.
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			expect(shake(w, b).done).toBe(true)
			expect(f.moves).toBe(2)
			sound(f, a, b, 4)
		end)

		it(
			"whoever lays down something else while the store is at work has shaken no hand on that",
			function()
				local w, f, a, b = two()
				local mine, theirs = f.add(a, "budling", { coat = "golden" }), f.add(b, "inklet")
				local poor = f.add(a, "budling")
				begin(w, a, b)
				w.h:Call(a, "Folk.Put", { id = mine })
				w.h:Call(b, "Folk.Put", { id = theirs })
				w.h:Advance(Config.LOOK + 0.2)
				shake(w, a)
				local store = w.h.adapters.DataStore
				local update, done = store.Update, false
				store.Update = function(self, key, transform)
					if not done then
						done = true
						w.h:Call(a, "Folk.Put", { id = poor })
					end
					return update(self, key, transform)
				end
				w.h:Reject(b, "Folk.Shake", {})
				expect(done).toBe(true)
				expect(f.moves).toBe(0)
				expect(session(w, b).swap.theirs.coat).toBe(false) -- and she sees what lies there now
			end
		)

		it("whom I have hidden, or who has hidden me, is asked nothing", function()
			local hidden = false
			local w = World.new(t, {
				Hud = {
					Hidden = function()
						return hidden
					end,
				},
			})
			local a, b = w:Join(1001), w:Join(1002)
			w.at[b] = { x = 5, z = 0 }
			local Folk = w.h:System("Folk")
			expect((Folk:MayAsk(a, b))).toBe(true)
			hidden = true
			local ok, why = Folk:MayAsk(a, b)
			expect({ ok, why }).toEqual({ false, "Not just now." }) -- and not a word of why
		end)

		it("whoever gets no answer, or a no, asks the same one again in ten minutes", function()
			local Asks = t.Shared("Folk", "Config").ASKS
			local w, _, a, b = two()
			for _, how in { "wait", "wave" } do
				w.h:Call(a, "Folk.Offer", { user = b.UserId })
				if how == "wave" then
					w.h:Call(b, "Folk.Wave", {})
				else
					w.h:Advance(Config.ASK + 2)
				end
				expect(session(w, b).asked).toBe(false)
				w.h:Reject(a, "Folk.Offer", { user = b.UserId })
				w.h:Advance(Asks.QUIET - 30)
				w.h:Reject(a, "Folk.Offer", { user = b.UserId })
				w.h:Advance(33)
			end
			w.h:Call(a, "Folk.Offer", { user = b.UserId })
			expect(session(w, b).asked.user).toBe(a.UserId)
			expect(session(w, b).asked.kind).toBe("swap")
			-- going away and coming back is no way around it
			w.h:Leave(a)
			w.h:Advance(2)
			expect(session(w, b).asked).toBe(false)
			local back = w:Join(1001)
			w.h:Advance(2)
			w.h:Reject(back, "Folk.Offer", { user = b.UserId })
		end)

		it("one question at a time, and none when she is not free for it", function()
			local w, _, a, b = two()
			local d = w:Join(1003)
			w.at[d] = { x = 5, z = 3 }
			w.h:Call(a, "Folk.Offer", { user = b.UserId })
			w.h:Reject(d, "Folk.Offer", { user = b.UserId })
			local Folk = w.h:System("Folk")
			expect((Folk:MayAsk(d, b))).toBe(false) -- ring asks here too
			w.h:Call(b, "Folk.Wave", {})
			expect((Folk:MayAsk(d, b))).toBe(true)
			Folk:Ask(d, b, "ring", 25, { cup = 3 })
			expect(session(w, b).asked.kind).toBe("ring")
			expect(session(w, b).asked.cup).toBe(3)
			Folk:Said(d, b, true)
			expect(session(w, b).asked).toBe(false)
			expect((Folk:MayAsk(d, b))).toBe(true) -- she said yes: welcome again
			w.away[b] = "dream"
			expect((Folk:MayAsk(d, b))).toBe(false)
			w.away[b] = nil
			w.h:Section(b, "Folk").since += 30 -- her first day
			expect((Folk:MayAsk(d, b))).toBe(false)
			w.h.adapters.friends[d.UserId] = { [b.UserId] = true } -- closed for strangers only
			expect((Folk:MayAsk(d, b))).toBe(true)
			w.h.adapters.friends[d.UserId] = nil
			w.h:Section(b, "Folk").since -= 30
			w.h:Call(b, "Folk.Asks", { who = "none" })
			expect((Folk:MayAsk(d, b))).toBe(false)
			w.h:Advance(1)
			w.h:Call(b, "Folk.Asks", { who = "friends" })
			expect((Folk:MayAsk(d, b))).toBe(false)
			w.h.adapters.friends[d.UserId] = { [b.UserId] = true }
			expect((Folk:MayAsk(d, b))).toBe(true)
			w.h:Advance(1)
			w.h:Reject(b, "Folk.Asks", { who = "me" })
		end)

		it("whoever leaves, or walks away, takes everything along", function()
			for _, how in { "leave", "walk", "quit" } do
				local w, f, a, b = two()
				local mine = f.add(a, "cometkit")
				local theirs = f.add(b, "inklet")
				begin(w, a, b)
				w.h:Call(a, "Folk.Put", { id = mine })
				w.h:Call(b, "Folk.Put", { id = theirs })
				w.h:Advance(Config.LOOK + 0.2)
				shake(w, a)
				if how == "leave" then
					w.h:Call(a, "Folk.Leave", {})
				elseif how == "walk" then
					w.at[a] = { x = 800, z = 0 }
					w.h:Reject(b, "Folk.Shake", {})
					w.h:Advance(Config.APART + 2)
				else
					w.h:Leave(a)
				end
				w.h:Advance(1)
				expect(session(w, b).swap).toBe(false)
				w.h:Reject(b, "Folk.Shake", {})
				expect(f.moves).toBe(0)
			end
		end)

		it("presents: only what is there twice, three a day, and the other one has to want it", function()
			local w, f, a, b = two()
			local one = f.add(a, "budling")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = one })
			w.h:Advance(Config.LOOK + 0.2)
			w.h:Reject(a, "Folk.Shake", {}) -- the only one
			for _ = 1, 4 do
				f.add(a, "budling")
			end
			w.h:Advance(1)
			shake(w, a)
			expect(f.moves).toBe(0)
			expect(shake(w, b).done).toBe(true)
			for n = 2, 4 do
				w.h:Advance(2)
				begin(w, a, b)
				local id
				for name, row in f.of[a] do
					id = if row.line == "budling" then name else id
				end
				w.h:Call(a, "Folk.Put", { id = id })
				w.h:Advance(Config.LOOK + 0.2)
				if n < 4 then
					shake(w, a)
					shake(w, b)
				else
					w.h:Section(a, "Folk").swaps = {} -- twenty swaps have pushed them out of the list
					w.h:Reject(a, "Folk.Shake", {})
				end
			end
			expect(f.moves).toBe(3)
			sound(f, a, b, 7)
		end)

		it("within a day both can swap back, once, and only together", function()
			local w, f, a, b = two()
			local mine, theirs = f.add(a, "cometkit"), f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Call(b, "Folk.Put", { id = theirs })
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			shake(w, b)
			w.h:Advance(2)
			w.h:Call(a, "Folk.Return", { n = 1 })
			expect(session(w, b).swap.mine.line).toBe("cometkit")
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			expect(f.moves).toBe(2) -- not before the other one wants it
			shake(w, b)
			sound(f, a, b, 4)
			local lines = {}
			for _, row in f.of[a] do
				lines[row.line] = true
			end
			expect(lines.cometkit).toBe(true)
			w.h:Advance(2)
			w.h:Reject(a, "Folk.Return", { n = 1 })
			w.h:Advance(2)
			w.h:Reject(a, "Folk.Return", { n = 2 })
			w.h:Advance(2)
			w.h:Reject(a, "Folk.Return", { n = 9 })
		end)

		it("on the blanket the way back lies there at once, but only with the same friend", function()
			local w, f, a, b = two()
			f.add(a, "cometkit")
			f.add(a, "budling")
			local mine = f.add(a, "budling") -- a gift: the same one is there twice
			f.add(b, "inklet")
			begin(w, a, b)
			w.h:Call(a, "Folk.Put", { id = mine })
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			shake(w, b)
			w.h:Advance(2)
			begin(w, a, b)
			w.h:Call(b, "Folk.Return", { n = 1 })
			expect(session(w, b).swap.mine.line).toBe("budling")
			expect(session(w, a).swap.mine).toBe(false)
			w.h:Advance(Config.LOOK + 0.2)
			shake(w, a)
			shake(w, b)
			expect(f.moves).toBe(2)
		end)

		it("a third one cannot come in between", function()
			local w, f, a, b = two()
			local d = w:Join(1003)
			f.add(d, "staticat", { way = "mama" })
			f.add(a, "budling")
			begin(w, a, b)
			w.h:Reject(d, "Folk.Offer", { user = a.UserId })
			w.h:Advance(1)
			w.h:Reject(d, "Folk.Put", { id = "m1" })
			w.h:Reject(d, "Folk.Shake", {})
			expect(session(w, a).swap.user).toBe(1002)
		end)
	end)
end
