--[[
	previews/reports/bugs_server_dreams.md: the faults of the servers of dreams, work and night, one case each. A case says what should be true: it is
	red until its row is mended. The controls beside them are green.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local BASE = { "big", "bag", "land", "friends", "mount", "wild", "hold", "story" }

	local function with(...)
		local list = table.clone(BASE)
		for _, id in { ... } do
			table.insert(list, id)
		end
		return list
	end

	-- The film of the first evening is over for her.
	local function awake(h, p)
		local Mount = h:System("Mount")
		if Mount:Busy(p) then
			Mount:Give(p, Mount:Busy(p))
		end
	end

	-- A host who dreams on the grass (her own day 40) and a friend of hers beside the bubble.
	local function dreamers()
		local h = t.TestKernel.new({ systems = with("dreams") })
		local w = { h = h, Mount = h:System("Mount"), Dreams = h:System("Dreams") }
		w.host, w.guest = h:Join(), h:Join()
		h.adapters.friends[w.guest.UserId] = { [w.host.UserId] = true }
		h:Advance(1)
		for _, one in { w.host, w.guest } do
			awake(h, one)
			h:Session(one, "Dreams").came -= 40
		end
		local at = w.Mount:Where(w.host)
		w.Mount:Put(w.guest, at.x + 6, at.y, at.z, "test")
		h:Advance(1)
		w.lead = h:System("Friends"):Lead(w.host)
		w.id = h:Call(w.host, "Dreams.Begin", { ids = { w.lead } }).dream
		h:Advance(1)
		return w
	end

	describe("Dreams", function()
		-- Roblox takes a second to say whether the two are friends; in it she leaves the game, and her last save takes a moment too.
		local function goes(leaves: boolean)
			local w = dreamers()
			local h, waits = w.h, false
			local ask = h.adapters.Players.IsFriendsWith
			h.adapters.Players.IsFriendsWith = function(...)
				if waits then
					coroutine.yield()
				end
				return ask(...)
			end
			local save = h.kernel.Data.Save
			h.kernel.Data.Save = function(self, player, release)
				if waits and release then
					coroutine.yield()
				end
				return save(self, player, release)
			end
			waits = true
			local enters = coroutine.create(function()
				h.kernel.Net:Invoke(w.guest, "Dreams.Enter", { dream = w.id })
			end)
			assert(coroutine.resume(enters))
			local going = coroutine.create(function()
				h:Leave(w.guest)
			end)
			if leaves then
				assert(coroutine.resume(going))
			end
			waits = false
			while coroutine.status(enters) ~= "dead" do
				assert(coroutine.resume(enters))
			end
			while leaves and coroutine.status(going) ~= "dead" do
				assert(coroutine.resume(going))
			end
			h:Advance(2)
			if not leaves then
				expect(w.Dreams:Of(w.guest) ~= nil).toBe(true)
				h:Invoke(w.guest, "Dreams.Wake") -- not Call: row 1
			end
			h:Invoke(w.host, "Dreams.Wake")
			h:Advance(2)
			local open = 0
			for _ in h.kernel.State:GlobalRoot("Dreams").open do
				open += 1
			end
			return open
		end

		it("2: a guest who leaves while Roblox is asked for friends does not keep the dream open", function()
			expect(goes(true)).toBe(0)
		end)

		it("2, control: a guest who stays and wakes", function()
			expect(goes(false)).toBe(0)
		end)

		-- Ten dreams of two, and one of them wakes while the other dreams on.
		local function wakes(alone: boolean): number
			local w, bad = dreamers(), 0
			local h = w.h
			for _ = 1, 10 do
				if not alone then
					h:Call(w.guest, "Dreams.Enter", { dream = w.id })
					h:Advance(1.2)
					bad += if h:Invoke(w.guest, "Dreams.Wake").ok then 0 else 1
				end
				bad += if h:Invoke(w.host, "Dreams.Wake").ok then 0 else 1
				h:Advance(3)
				awake(h, w.guest)
				w.id = h:Call(w.host, "Dreams.Begin", { ids = { w.lead } }).dream
				h:Advance(1)
			end
			return bad
		end

		it("1: whoever wakes while a friend dreams on hears no error", function()
			expect(wakes(false)).toBe(0)
		end)

		it("1, control: whoever dreams alone", function()
			expect(wakes(true)).toBe(0)
		end)

		-- One floor is walked, on the second she wakes by herself or sleeps until her time is up.
		local function depth(sleeps: boolean): number
			local Config, Make = t.Shared("Dreams", "Config"), t.Shared("Dreams", "Make")
			local w = dreamers()
			local h, row = w.h, w.Dreams:Of(w.host)
			h:Advance(Config.SHORTEST + 1)
			for n in row.done do
				row.done[n], row.gate[n] = true, true
			end
			local size = h:System("Big"):Size(w.Mount:Lead(w.host))
			local made = Make.floor(row, row.floor, row.door or nil)
			local x, z = Make.point(made.doors, (size - 1.5) * 38, 60)
			local sx, sz = Config.slot(row.slot)
			w.Mount:Put(w.host, sx + x, Config.HIGH, sz + z, "test")
			h:Call(w.host, "Dreams.Reach", { dream = w.id, floor = row.floor + 1, door = size })
			expect(row.floor).toBe(2)
			if sleeps then
				h:Advance(1200)
			else
				h:Call(w.host, "Dreams.Wake")
			end
			expect(w.Dreams:Of(w.host)).toBeNil()
			return h:Section(w.host, "Dreams").depth
		end

		it("5: a floor on which her time ran out does not count as walked", function()
			expect(depth(true)).toBe(1)
		end)

		it("5, control: a floor on which she woke by herself", function()
			expect(depth(false)).toBe(1)
		end)
	end)

	-- Her ranch with a mill, and three friends of hers.
	local function miller()
		local h = t.TestKernel.new({ systems = with("home", "work") })
		local p, q = h:Join(), h:Join()
		h:Advance(1)
		awake(h, p)
		awake(h, q)
		local Friends, Mount, Home = h:System("Friends"), h:System("Mount"), h:System("Home")
		local w = { h = h, p = p, q = q, Friends = Friends, ids = {} }
		for n, line in { "budling", "inklet" } do
			w.ids[n] = Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		end
		h:Section(p, "Work").soon = false
		function w.go(place: string, along: number?)
			local _, piece = Home:Find(p, "work_" .. place)
			local x, z = Home:Spot(p, piece.x + (along or 0), piece.z)
			Mount:Put(p, x, 24, z, "test")
			h:Advance(1.2)
		end
		function w.show(place: string, id: string)
			local ids = { id }
			for _, one in Friends:Team(p) do
				if one ~= id and #ids < 3 then
					table.insert(ids, one)
				end
			end
			assert(Friends:Order(p, ids))
			h:Advance(1.2)
			w.go(place)
			return h:Call(p, "Work.Show", { place = place, id = id })
		end
		return w
	end

	describe("Work", function()
		local function change(gives: boolean): boolean
			local w = miller()
			local h, p, one, two = w.h, w.p, w.ids[1], w.ids[2]
			w.show("mill", one)
			-- It hops into the team again (it keeps its place), and a friend gets it for good.
			assert(w.Friends:Order(p, { w.Friends:Team(p)[1], one }))
			h:Advance(2)
			if gives then
				local new, why = w.Friends:Move(p, one, w.q)
				assert(new, why)
				h:Advance(2)
			end
			w.show("mill", two)
			h:Advance(2)
			return h:System("Work"):Works(p, "mill")
		end

		it("3: at the place of one that was given away the next one goes to work", function()
			expect(change(true)).toBe(true)
		end)

		it("3, control: at the place of one that walks with her", function()
			expect(change(false)).toBe(true)
		end)

		-- What the mill has finished lies on its table; she stands 12 studs away, where the prompt is and nothing is fetched yet.
		local function finished(what: string): number
			local w = miller()
			local h, p = w.h, w.p
			w.show("mill", w.ids[1])
			h:Advance(45 * 60)
			w.go("mill", 12)
			expect(h:Section(p, "Work").places.mill.done ~= nil).toBe(true)
			if what == "off" then
				h:Call(p, "Work.Rest", { place = "mill" })
			elseif what == "swap" then
				w.show("mill", w.ids[2])
			elseif what == "moved" then
				assert(h:System("Home"):Add(p, "work_garden", 0, 0))
				w.show("garden", w.ids[1])
			end
			h:Advance(2)
			return #h:Call(p, "Work.Fetch").works
		end

		it("4: what is finished is not gone when its maker is taken off", function()
			expect(finished("off")).toBe(1)
		end)

		it("4: nor when its maker is shown another place", function()
			expect(finished("moved")).toBe(1)
		end)

		it("4, control: when another one changes seats with it", function()
			expect(finished("swap")).toBe(1)
		end)
	end)

	describe("Night", function()
		-- A friend knocks at her bell while she is at home; she says yes from there, or from another land.
		local function answers(leaves: boolean): any
			local Field, Config = t.Shared("Night", "Field"), t.Shared("Night", "Config")
			local h = t.TestKernel.new({ systems = with("home", "night") })
			local owner, guest = h:Join(), h:Join()
			h:Advance(1)
			awake(h, owner)
			awake(h, guest)
			local Home, Mount = h:System("Home"), h:System("Mount")
			h.adapters.friends[guest.UserId] = { [owner.UserId] = true }
			h.adapters.friends[owner.UserId] = { [guest.UserId] = true }
			h:Section(owner, "Home").step = 3
			h:Section(owner, "Home").gate = "all"
			h:Section(guest, "Night").best = Config.CALLED + 2
			local x, z = Home:Spot(owner, 0, 0)
			Mount:Put(owner, x, 24, z, "test")
			local bx, bz = Home:Spot(owner, Field.bell(Home:Pieces(owner)))
			Mount:Put(guest, bx, 24, bz, "test")
			h:Advance(1)
			h:Call(guest, "Night.Knock", { user = owner.UserId })
			if leaves then
				Mount:Put(owner, x + 1500, 24, z, "test")
			end
			h:Advance(5)
			local answer = h:Invoke(owner, "Night.Answer", { user = guest.UserId, yes = true })
			h:Advance(2)
			if answer.ok then
				h:System("Night")._dawn(owner.UserId, guest)
			end
			return h:Section(owner, "Night").best
		end

		it("6: an owner who is far away begins no night by saying yes", function()
			expect(answers(true)).toBe(0)
		end)

		it("6, control: an owner who is at home", function()
			expect(answers(false)).toBe(5)
		end)
	end)
end
