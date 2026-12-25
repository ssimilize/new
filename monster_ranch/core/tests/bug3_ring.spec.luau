--[[
	previews/reports/bugs_server_ring.md: the faults of the servers of ring, mount, big, leap, hud, friends and folk, one case each, with its number. A case says what
	should be true: it is red until its row is mended. `ledger` is a control: green.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Content("Big")
	local RingConfig = t.Shared("Ring", "Config")
	local ALL = { "big", "land", "friends", "mount", "wild", "hold", "bag", "ring" }

	local World = {}
	World.__index = World

	-- The real systems on one meadow. more = systems beside them.
	local function world(more: { string }?): any
		local list = table.clone(ALL)
		for _, id in more or {} do
			table.insert(list, id)
		end
		local h = t.TestKernel.new({ systems = list })
		local w = setmetatable({ h = h, count = 0 }, World)
		for _, name in { "Big", "Land", "Friends", "Mount", "Wild", "Hold", "Bag", "Ring" } do
			w[name] = h:System(name)
		end
		return w
	end

	-- A player at x, z with three monsters and this many lights.
	function World:Join(x: number, z: number, lights: number, user: number?): any
		local p = self.h:Join(user)
		for _, reason in
			{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
		do
			if self.Big:Pool(p) < lights then
				self.Big:Grant(p, reason)
			end
		end
		local ids = {}
		for n, line in { "staticat", "budling", "inklet" } do
			ids[n] = self.Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 3 })
		end
		self.h:Call(p, "Friends.Team", { ids = ids })
		self.h:Advance(1)
		self:Put(p, x, z)
		return p, ids
	end

	function World:Put(p: any, x: number, z: number)
		self.Mount:Put(p, x, self.Land:Height(x, z), z, "scene", 0)
	end

	function World:Spawn(size: number, x: number, z: number, line: string?): string
		return self.Wild:Spawn({
			line = line or "gravitoad",
			stuff = "ink",
			size = size,
			x = x,
			z = z,
			life = 99999,
		})
	end

	function World:Row(p: any): any
		return self.Ring:Of(p)
	end

	-- The next beat that she can answer, its wild body shown. nil = the fight is over.
	function World:Beat(p: any, after: number): any
		for _ = 1, 300 do
			local row = self:Row(p)
			if not row or row.over then
				return nil
			elseif row.beat > after and row.foe.turn == row.beat then
				return row
			end
			self.h:Advance(0.1)
		end
		error("no next beat")
	end

	-- The body that beats what stands there (or loses against it) most surely.
	function World:Pick(p: any, row: any, good: boolean): number
		local side = row.sides["u" .. p.UserId]
		local best, value = nil, nil
		for body = 0, 3 do
			if bit32.band(side.may, 2 ^ body) ~= 0 then
				local worth = Rules.clash(body, row.foe.body) * (if good then 1 else -1)
				if value == nil or worth > value then
					best, value = body, worth
				end
			end
		end
		return best :: number
	end

	function World:Tap(p: any, row: any, size: number)
		return self.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = size })
	end

	describe("Ring", function()
		it("4: whom she has only thought of does not keep her lights", function()
			local w = world()
			local p, ids = w:Join(300, 300, 4)
			local key = w:Spawn(3, 320, 280)
			w.h:Advance(3)
			w.h:Call(p, "Ring.Challenge", { key = key })
			local beat, row = 0, nil
			for _ = 1, 40 do
				row = assert(w:Beat(p, beat), "over too early")
				beat = row.beat
				if row.sides["u" .. p.UserId].stands == 0 then
					break -- her first one has sat down: the next one may come in with any body
				end
				w:Tap(p, row, w:Pick(p, row, false))
			end
			expect(row.sides["u" .. p.UserId].stands).toBe(0)
			expect(w.Big:Free(p)).toBe(4)
			expect(w:Tap(p, row, 2).ok).toBe(true) -- the second one as a house ...
			w.h:Call(p, "Ring.Swap", { fight = row.id, id = ids[3] }) -- ... no, rather the third one
			local again = w:Tap(p, row, 2)
			local second = w.Big:Size(w.Friends:Key(p, ids[2]))
			if not again.ok or second ~= 0 then
				error(
					string.format(
						"the third one as a house: %s; the second one has size %d",
						tostring(again.err),
						second
					)
				)
			end
		end)

		it("9: a fight that never begins is not told as begun", function()
			local w = world()
			local a, b = w:Join(300, 300, 4), w:Join(310, 300, 4)
			local began, over = 0, 0
			w.h.kernel.Bus:Subscribe("Ring.Began", function()
				began += 1
			end)
			w.h.kernel.Bus:Subscribe("Ring.Over", function()
				over += 1
			end)
			w.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 3 })
			w.Mount:Take(b, "leap") -- meanwhile a seesaw has her
			expect(w.h:Invoke(b, "Ring.Duel", { user = a.UserId, cup = 3 }).ok).toBe(false)
			expect(w:Row(a)).toBeNil()
			w.h:Advance(5)
			expect(began).toBe(over)
		end)

		it("5: whoever has hidden her since she asked does not get a fight with her", function()
			local w = world({ "hud" })
			local a, b = w:Join(300, 300, 4), w:Join(310, 300, 4)
			w.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 3 })
			w.h:Call(a, "Hud.Hide", { user = b.UserId })
			w.h:Advance(1)
			w.h:Invoke(b, "Ring.Duel", { user = a.UserId, cup = 3 })
			expect(w:Row(a)).toBeNil()
		end)

		it("10: whom she has waved off does not stand between her and the next one", function()
			local w = world({ "story", "folk", "hud" })
			local list = {}
			for n = 1, 3 do
				local p = w.h:Join()
				w.h:Invoke(p, "Story.Seen", { step = "mama" })
				w.h:Section(p, "Folk").since -= 30
				w:Put(p, 300 + 8 * n, 300)
				list[n] = p
			end
			w.h:Advance(1)
			local her, first, second = list[1], list[2], list[3]
			w.h:Call(first, "Ring.Duel", { user = her.UserId, cup = 3 })
			w.h:Call(her, "Folk.Wave", {})
			w.h:Advance(1)
			local said = w.h:Invoke(second, "Ring.Duel", { user = her.UserId, cup = 3 })
			if not said.ok then
				error("the second one hears: " .. said.err)
			end
		end)

		it("2: the wild one does not grow again in the middle of the fight", function()
			local w = world()
			local p = w:Join(300, 300, 4)
			local key = w:Spawn(3, 320, 280)
			w.h:Advance(3)
			w.h:Call(p, "Ring.Challenge", { key = key })
			local beat, shaken = 0, nil
			for _ = 1, 40 do
				local row = w:Beat(p, beat)
				if not row then
					break
				end
				beat = row.beat
				if w.Big:Size(key) > row.foe.max then
					error(
						string.format(
							"beat %d: a %d in the ring, a %d on the meadow",
							beat,
							row.foe.max,
							w.Big:Size(key)
						)
					)
				end
				if row.foe.max < 3 then
					shaken = shaken or w.h.kernel.Clock.Precise()
					w.h:Advance(20) -- she takes her time: the fight waits for her (Config.GONE)
				end
				row = w:Row(p)
				if row and not row.over then
					w:Tap(p, row, w:Pick(p, row, shaken == nil)) -- once it is smaller she plays badly, so that it lasts
				end
			end
			-- Only a fight that has outlasted the clock of the lights says anything.
			expect(shaken ~= nil and w.h.kernel.Clock.Precise() - shaken > Rules.BACK).toBe(true)
		end)
	end)

	describe("Ring, later", function()
		it("1: in a cup the ring belongs to whoever stays when the other one flees", function()
			local w = world({ "story", "folk", "hud" })
			local list = {}
			local spot
			for _, one in w.Land:Spots("toon", "square") do
				spot = if one.id == "cups" then one else spot or one
			end
			for n = 1, 2 do
				local p = w.h:Join()
				w.h:Invoke(p, "Story.Seen", { step = "mama" })
				w.h:Section(p, "Folk").since -= 30
				w.Big:Grant(p, "friend")
				for _, line in { "staticat", "budling", "inklet" } do
					local id = w.Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 3 })
					w.Friends:Remember(p, "fight", id)
				end
				w:Put(p, spot.x + 6 * n, spot.z)
				list[n] = p
			end
			w.h:Advance(2)
			local stays, flees = list[1], list[2]
			for _, p in list do
				w.h:Call(p, "Folk.Cup", { cup = 3 })
			end
			for _ = 1, 600 do
				w.h:Advance(1)
				local a, b = w:Row(stays), w:Row(flees)
				if a and b and a.id == b.id then
					local _, cup = next(w.h.kernel.State:GlobalRoot("Folk").cups)
					local before = cup.who["u" .. stays.UserId].wins
					w.h:Advance(2)
					w.h:Call(flees, "Ring.Flee", { fight = a.id })
					w.h:Advance(3)
					expect(cup.who["u" .. stays.UserId].wins).toBe(before + 1)
					return
				end
				for _, p in list do
					local row = w:Row(p)
					if row and not row.over then
						w.h:Invoke(p, "Ring.Flee", { fight = row.id })
					end
				end
			end
			error("the two have never met")
		end)

		it("3: the lights of a bridge that was left do not fly home in the middle of the next try", function()
			local w = world()
			local p = w:Join(300, 300, 1)
			local key = w:Spawn(2, 320, 280, "gravitoad")
			w.h:Advance(3)
			local foe =
				{ key = key, line = "gravitoad", stuff = "ink", size = 2, kind = "wild", brain = "first" }
			local function try()
				assert(w.Ring:Start({ p }, table.clone(foe)))
				local beat = 0
				for _ = 1, 20 do
					local row = w:Beat(p, beat)
					if not row or row.foe.max < 2 then
						return row
					end
					beat = row.beat
					w:Tap(p, row, w:Pick(p, row, true))
				end
				error("it has never become smaller")
			end
			local row = try()
			w.h:Call(p, "Ring.Flee", { fight = row.id })
			w.h:Advance(10)
			expect(w.Big:Size(key)).toBe(1)
			assert(w.Ring:Start({ p }, table.clone(foe)))
			w.h:Advance(RingConfig.LOAN) -- the beat waits for her without end
			row = assert(w:Row(p), "the fight has gone")
			if w.Big:Size(key) > row.foe.max then
				error(string.format("a %d in the ring, a %d on the meadow", row.foe.max, w.Big:Size(key)))
			end
		end)

		it("8: a whistle does not make her a kitten in the middle of a beat", function()
			local w = world()
			local p, ids = w:Join(300, 300, 9)
			w.h:Call(p, "Friends.Set", { id = ids[2] })
			local key = w:Spawn(3, 320, 280)
			w.h:Advance(3)
			w.h:Call(p, "Ring.Challenge", { key = key })
			local row = assert(w:Beat(p, 0))
			w.h:Call(p, "Ring.Swap", { fight = row.id, id = ids[2] })
			expect(w:Tap(p, row, 0).ok).toBe(true)
			row = assert(w:Beat(p, row.beat))
			expect(w:Tap(p, row, 2).ok).toBe(true)
			expect(w.Big:Size(w.Friends:Key(p, ids[2]))).toBe(2)
			w.h:Invoke(p, "Friends.Whistle", {})
			expect(w.Big:Size(w.Friends:Key(p, ids[2]))).toBe(2)
		end)
	end)

	describe("Big", function()
		it("7: whom she has hidden puts no lights into her hand", function()
			local w = world({ "hud" })
			local a, b = w:Join(300, 300, 3), w:Join(310, 300, 3)
			w.h:Call(a, "Hud.Hide", { user = b.UserId })
			expect(w.h:Invoke(b, "Big.Lend", { user = a.UserId, n = 1 }).ok).toBe(false)
		end)

		it("13: a light that burns at a friend's gate is not in her hand as well", function()
			local w = world()
			local p, q = w:Join(300, 300, 3), w:Join(310, 300, 1)
			local key = w:Spawn(3, 320, 280)
			w.Big:Leave(p, 1, "u" .. q.UserId)
			expect(w.Big:Free(p)).toBe(2)
			expect(w.Big:Shake({ p }, key)).toBe(5)
			w.h:Advance(40)
			expect((w.Big:Lend(p, q, 5))).toBe(true)
			w.Big:SetSize(p, w.Mount:Lead(p), 1)
			w.h:Advance(60) -- the five of the wild one have flown home
			w.Big:SetSize(p, w.Mount:Lead(p), 0)
			w.h:Advance(100) -- and those of the friend as well
			expect(w.Big:Pool(p)).toBe(3)
			expect(w.Big:Free(p)).toBe(2)
		end)

		it("12: nobody has less than no lights after a round", function()
			local w = world()
			local p, q = w:Join(300, 300, 3), w:Join(310, 300, 1)
			local key = w:Spawn(3, 320, 280)
			expect(w.Big:Shake({ p }, key)).toBe(5)
			w.h:Advance(40)
			expect((w.Big:Lend(p, q, 5))).toBe(true)
			w.Big:Play(p, 8, "plays")
			w.h:Advance(60) -- the five of the wild one have flown home meanwhile; the round does not look at them
			w.Big:Play(p, nil, "plays")
			local free = w.Big:Free(p)
			if free < 0 then
				error(free .. " lights in her hand")
			end
		end)
	end)

	describe("Hud", function()
		it("6: when the two come again, her screen knows whom she has hidden", function()
			local w = world({ "hud" })
			local a, b = w:Join(300, 300, 3), w:Join(310, 300, 3)
			w.h:Call(a, "Hud.Hide", { user = b.UserId })
			w.h:Leave(a)
			w.h:Leave(b)
			w.h:Advance(60)
			a, b = w.h:Join(a.UserId), w.h:Join(b.UserId)
			w.h:Advance(60)
			expect(w.h:System("Hud"):Hidden(a, b)).toBe(true) -- the server knows it
			local hers, his = w.h:Client(a).session.Hud, w.h:Client(b).session.Hud
			expect((hers.hidden or {})["u" .. b.UserId]).toBe(true)
			expect((his and his.hidden or {})["u" .. a.UserId]).toBe(true)
		end)
	end)

	describe("Mount", function()
		it("11: nobody rides behind somebody who goes on foot", function()
			local w = world()
			local p, q = w:Join(300, 300, 4), w:Join(310, 300, 1)
			w.h.adapters.friends[p.UserId] = { [q.UserId] = true }
			w.h.adapters.friends[q.UserId] = { [p.UserId] = true }
			w.Big:SetSize(p, w.Mount:Lead(p), 2)
			w.Mount:Friendly(p, q)
			w.h:Advance(1)
			expect(w.h:Call(q, "Mount.Climb", { user = p.UserId }).asked).toBeNil()
			expect(w.Mount:Behind(q)).toBe(p)
			w.h:Call(p, "Mount.Foot", { on = true })
			expect(w.Mount:Behind(q)).toBeNil()
		end)
	end)

	describe("Leap", function()
		it("14: the first seesaw is a memory of the monster that was thrown", function()
			local w = world({ "leap" })
			local p, ids = w:Join(300, 300, 1)
			local board = w.h:System("Leap"):Boards()[1]
			w:Put(p, board.x, board.z)
			w.h:Call(p, "Leap.Jump", { seam = board.seam, off = 0 })
			expect(w.Friends:Get(p, ids[1]).memories.seesaw ~= nil).toBe(true)
		end)
	end)

	describe("All books", function()
		-- Four players, 2,000 things that anybody may do, in any order. Whatever they do, no light comes out of nothing and none is lost.
		local function play(seed: number): any
			local rng = t.Package("Rng").new(seed)
			local w = world({ "hud", "leap", "powers" })
			local h, Big, Ring, Mount = w.h, w.Big, w.Ring, w.Mount
			local people, teams, wild, rounds = {}, {}, {}, {}
			-- How much of it all really came about: a run in which everything is refused proves nothing.
			local seen =
				{ fights = 0, duels = 0, shakes = 0, won = 0, lent = 0, up = 0, rounds = 0, left = 0 }
			h.kernel.Bus:Subscribe("Ring.Began", function(_, what)
				seen.fights += 1
				seen.duels += if what.kind == "friend" then 1 else 0
			end)
			h.kernel.Bus:Subscribe("Ring.Over", function(_, what)
				seen.won += if what.won then 1 else 0
				seen.shakes += what.lights
			end)
			local lights = { 3, 5, 9, 12 }
			for n = 1, 4 do
				local p, ids = w:Join(296 + 6 * n, 300, lights[n], 5000 + n)
				people[n], teams[p] = p, ids
				h.adapters.friends[p.UserId] = {}
			end
			for _, p in people do
				for _, q in people do
					h.adapters.friends[p.UserId][q.UserId] = p ~= q
				end
			end
			local touched: { [string]: boolean } = {}
			for _, thing in w.Land:Things(310, 300, 60) do
				touched[thing.key] = true
			end
			local things = {}
			for key in touched do
				table.insert(things, key)
			end
			table.sort(things)
			local function any(list)
				return list[rng:Int(1, #list)]
			end
			local function key(p, id)
				return w.Friends:Key(p, id)
			end

			local step, did = 0, "nothing"
			local function wrong(text: string)
				error(string.format("seed %d, action %d (%s): %s", seed, step, did, text), 0)
			end
			local function books(last: boolean?)
				local inRound = false
				local sum, should = 0, 0
				for _, p in people do
					local session = h:Session(p, "Big")
					local free = Big:Free(p)
					inRound = inRound or session.play ~= false
					if free < 0 then
						wrong(p.UserId .. " has " .. free .. " lights")
					elseif session.free ~= free and last then
						wrong("her client says " .. tostring(session.free) .. ", the books say " .. free)
					end
					local busy, fight = Mount:Busy(p), Ring:Of(p)
					if (busy == "ring") ~= (fight ~= nil) then
						wrong(
							p.UserId
								.. " is taken by "
								.. tostring(busy)
								.. ", her fight: "
								.. tostring(fight and fight.id)
						)
					end
					sum += free
					should += Big:Pool(p)
					for _, id in w.Friends:List(p) do
						sum += Rules.cost(Big:Size(key(p, id)))
					end
					for _, loan in session.loans do
						if loan.sky or loan.key == false then -- from the sky, or from one that has left the world
							should += loan.n
						end
					end
				end
				for one in touched do
					local look = Big:Look(one)
					if look then
						sum += Big:In(one) - Rules.cost(look.natural)
					end
				end
				if not inRound and (sum > should or last and sum ~= should) then
					wrong(string.format("%d lights, there should be %d", sum, should))
				end
			end

			local acts = {
				function(p)
					local near = {}
					for one in wild do
						if w.Wild:Get(one) then
							table.insert(near, one)
						else
							wild[one] = nil
						end
					end
					table.sort(near)
					if #near < 4 then
						local new = w:Spawn(
							rng:Int(0, 3),
							rng:Int(296, 330),
							rng:Int(280, 320),
							any({ "gravitoad", "budling", "inklet" })
						)
						if new then
							wild[new], touched[new] = true, true
						end
					else
						h:Invoke(p, "Ring.Challenge", { key = any(near) })
					end
					return "challenge"
				end,
				function(p)
					local other = any(people)
					local fight = Ring:Of(other)
					if fight then
						h:Invoke(p, "Ring.Join", { fight = fight.id })
					end
					return "join"
				end,
				function(p)
					local other = any(people)
					if rng:Chance(0.25) then
						h:Invoke(p, "Ring.Duel", { user = other.UserId, cup = any({ 3, 8 }) })
						h:Invoke(other, "Ring.Duel", { user = p.UserId, cup = 3 })
					end
					return "duel"
				end,
				function(p)
					h:Invoke(p, "Big.Size", { key = key(p, any(teams[p])), size = rng:Int(0, 3) })
					return "size"
				end,
				function(p)
					if #things > 0 then
						h:Invoke(p, "Big.Size", { key = any(things), size = rng:Int(0, 3) })
					end
					return "thing"
				end,
				function(p)
					if h:Invoke(p, "Big.Lend", { user = any(people).UserId, n = rng:Int(1, 4) }).ok then
						seen.lent += 1
					end
					return "lend"
				end,
				function(p)
					local ids = table.clone(teams[p])
					rng:Shuffle(ids)
					h:Invoke(p, "Friends.Team", { ids = ids })
					return "team"
				end,
				function(p)
					if rng:Chance(0.6) then
						h:Invoke(p, "Friends.Set", { id = any(teams[p]) })
					else
						h:Invoke(p, "Friends.Whistle", {})
					end
					return "set"
				end,
				function(p)
					if rng:Chance(0.6) then
						for _, other in people do -- up behind whoever is large enough
							if h:Invoke(p, "Mount.Climb", { user = other.UserId }).ok then
								seen.up += 1
							end
							h:Advance(0.5)
						end
					else
						h:Invoke(p, "Mount.Off")
					end
					return "climb"
				end,
				function(p)
					h:Invoke(p, "Mount.Foot", { on = rng:Chance(0.3) })
					return "foot"
				end,
				function(p)
					if rounds[p] and not Mount:Busy(p) then
						rounds[p] = nil
						Big:Play(p, nil, any({ "stay", "over" }))
					elseif not rounds[p] and not Mount:Busy(p) and rng:Chance(0.3) then
						rounds[p] = true
						Big:Play(p, 8, "hill")
						seen.rounds += 1
					end
					return "round"
				end,
				function(p)
					if Mount:Busy(p) == "dream" then
						Mount:Give(p, "dream")
					elseif rng:Chance(0.5) then
						Mount:Take(p, "dream")
					end
					return "dream"
				end,
				function(p)
					if rng:Chance(0.2) then
						for n, one in people do
							if one == p then
								rounds[p] = nil
								seen.left += 1
								people[n] = h:Rejoin(p, 1)
								teams[people[n]], teams[p] = teams[p], nil
								w:Put(people[n], 296 + 6 * n, 300)
							end
						end
					end
					return "leave"
				end,
				function(p)
					h:Invoke(p, "Powers.Cast", { x = 310, z = 300 })
					return "cast"
				end,
			}
			local function ring(p, fight)
				local roll = rng:Next()
				if roll < 0.62 then
					local size = if rng:Chance(0.6) then w:Pick(p, fight, true) else rng:Int(0, 3)
					h:Invoke(p, "Ring.Answer", { fight = fight.id, beat = fight.beat, size = size or 0 })
					return "answer"
				elseif roll < 0.74 then
					h:Invoke(p, "Ring.Swap", { fight = fight.id, id = any(teams[p]) })
					return "swap"
				elseif roll < 0.84 then
					h:Invoke(p, "Ring.Power", { fight = fight.id, beat = fight.beat })
					return "power"
				elseif roll < 0.9 then
					h:Invoke(
						p,
						"Ring.Shove",
						{ fight = fight.id, beat = fight.beat, off = rng:Int(-300, 300) }
					)
					return "shove"
				elseif roll < 0.97 then
					h:Invoke(p, "Ring.Lend", { fight = fight.id, user = any(people).UserId })
					return "ring lend"
				end
				h:Invoke(p, "Ring.Flee", { fight = fight.id })
				return "flee"
			end
			for n = 1, 2000 do
				step = n
				local p = any(people)
				local fight = Ring:Of(p)
				did = if fight and rng:Chance(0.8) then ring(p, fight) else any(acts)(p)
				books()
				h:Advance(rng:Next() * 0.7)
				did = "time after " .. did
				books()
			end
			-- Everybody lets go of everything.
			did = "the end"
			for _, p in people do
				local fight = Ring:Of(p)
				if fight then
					h:Invoke(p, "Ring.Flee", { fight = fight.id })
				end
				Mount:Give(p, "dream")
			end
			h:Advance(60)
			for _, p in people do
				Big:Play(p, nil)
				h:Invoke(p, "Friends.Whistle", {})
				Big:SetSize(p, key(p, w.Friends:Lead(p)), 0)
			end
			h:Advance(200)
			books(true)
			for one in touched do
				local look = Big:Look(one)
				if look and Big:In(one) ~= Rules.cost(look.natural) then
					wrong(
						string.format(
							"%s keeps %d lights, by nature it has %d",
							one,
							Big:In(one),
							Rules.cost(look.natural)
						)
					)
				elseif wild[one] and w.Wild:Get(one) and w.Wild:Get(one).held then
					wrong(one .. " is still held")
				end
			end
			for _, p in people do
				if Mount:Busy(p) then
					wrong("still taken by " .. Mount:Busy(p))
				elseif Big:Free(p) ~= Big:Pool(p) then
					wrong(string.format("%d of %d lights", Big:Free(p), Big:Pool(p)))
				end
			end
			return seen
		end
		it("ledger: after 2,000 actions of four players every light is where it belongs", function()
			for seed = 1, 3 do
				local seen = play(seed)
				-- A run in which everything is refused proves nothing.
				expect(
					seen.fights > 20
						and seen.won > 3 -- an ending takes five seconds since 24 December
						and seen.lent > 10
						and seen.left > 10
						and seen.rounds > 5
				).toBe(true)
			end
		end)
	end)
end
