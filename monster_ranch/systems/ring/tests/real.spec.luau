-- The ring with the real monsters around it (Big, Land, Friends, Mount, Wild): what stand-ins would never notice.
return function(t)
	local it, expect = t.it, t.expect

	local function world(size: number)
		local h = t.TestKernel.new({
			systems = { "big", "land", "friends", "mount", "wild", "hold", "bag", "ring" },
		})
		local w = {
			h = h,
			Big = h:System("Big"),
			Friends = h:System("Friends"),
			Mount = h:System("Mount"),
			Ring = h:System("Ring"),
		}
		local p = h:Join()
		w.p = p
		-- Not the twelfth light: that evening her three grow by themselves (friends, Abreast).
		for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff" } do
			w.Big:Grant(p, reason)
		end
		assert(w.Big:Pool(p) < 12, "her three would grow by themselves")
		w.ids = {}
		for n, line in { "staticat", "budling", "inklet" } do
			w.ids[n] = w.Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 3 })
		end
		h:Call(p, "Friends.Team", { ids = w.ids })
		h:Advance(1)
		local y = h:System("Land"):Height(300, 300)
		w.Mount:Put(p, 300, y, 300, "scene", 0)
		w.key = h:System("Wild")
			:Spawn({ line = "gravitoad", stuff = "ink", size = size, x = 320, z = 280, life = 9999 })
		h:Advance(3)
		w.id = h:Call(p, "Ring.Challenge", { key = w.key }).fight
		return w
	end

	local function row(w)
		return w.h:Client(w.p).global.Ring.fights[w.id]
	end

	-- A beat with this body, by this one of hers.
	local function beat(w, size: number, id: string?)
		for _ = 1, 40 do
			local now = row(w)
			if now and now.beat > (w.beat or 0) then
				break
			end
			w.h:Advance(0.2)
		end
		local now = assert(row(w), "the fight has gone")
		w.beat = now.beat
		w.h:Advance(0.2)
		if id then
			w.h:Call(w.p, "Ring.Swap", { fight = w.id, id = id })
		end
		w.h:Call(w.p, "Ring.Answer", { fight = w.id, beat = now.beat, size = size })
		w.h:Advance(0.1)
	end

	local function sizes(w)
		local list = {}
		for n, id in w.ids do
			list[n] = w.Big:Size(w.Friends:Key(w.p, id))
		end
		return list
	end

	it(
		"one hops in and grows, nobody else moves the lights, and afterwards all three are as they were",
		function()
			local w = world(3)
			local p, h = w.p, w.h
			expect(w.Friends:Team(p)).toEqual(w.ids)
			beat(w, 1)
			expect(sizes(w)).toEqual({ 1, 0, 0 })
			beat(w, 0, w.ids[2])
			expect(sizes(w)).toEqual({ 0, 0, 0 })
			beat(w, 2)
			expect(sizes(w)).toEqual({ 0, 2, 0 }) -- the real Big and the real Friends let her
			-- And nothing else does while she is in the ring.
			expect(h:Invoke(p, "Big.Size", { key = w.Friends:Key(p, w.ids[2]), size = 0 }).ok).toBe(false)
			expect(h:Invoke(p, "Big.Size", { key = w.Friends:Key(p, w.ids[3]), size = 1 }).ok).toBe(false)
			expect(h:Invoke(p, "Friends.Team", { ids = { w.ids[2], w.ids[1] } }).ok).toBe(false)
			expect(h:Invoke(p, "Friends.Set", { id = w.ids[3] }).ok).toBe(false)
			expect(w.Friends:Leave(p, w.ids[2])).toBe(false)
			expect(sizes(w)).toEqual({ 0, 2, 0 })
			local pool = w.Big:Pool(p)
			h:Call(p, "Ring.Flee", { fight = w.id })
			h:Advance(3)
			expect(w.Mount:Busy(p)).toBeNil()
			expect(sizes(w)).toEqual({ 0, 0, 0 })
			expect(w.Big:Free(p)).toBe(pool)
			expect(h:Invoke(p, "Friends.Team", { ids = { w.ids[2], w.ids[1], w.ids[3] } }).ok).toBe(true)
		end
	)

	it("whoever goes away in the middle of it takes nothing along and leaves nothing behind", function()
		local w = world(3)
		beat(w, 1)
		beat(w, 0, w.ids[3])
		beat(w, 2)
		w.h:Leave(w.p)
		w.h:Advance(3)
		expect(next(w.h.kernel.State and w.h:System("Ring"):Of(w.p) or {})).toBeNil()
		expect(w.h:System("Wild"):Get(w.key) ~= nil).toBe(true)
	end)

	-- Plays until the last clash is decided.
	local function win(w)
		local clash = t.Content("Big").clash
		for _ = 1, 200 do
			local now = row(w)
			if not now or now.over then
				break
			end
			local side = now.sides["u" .. w.p.UserId]
			local best, value = nil, -2
			for body = 0, 3 do
				if bit32.band(side.may, 2 ^ body) ~= 0 and clash(body, now.foe.body) > value then
					best, value = body, clash(body, now.foe.body)
				end
			end
			w.h:Invoke(w.p, "Ring.Answer", { fight = w.id, beat = now.beat, size = best })
			w.h:Advance(0.3)
		end
	end

	it("whoever closes the game while the last clash is still being seen has won all the same", function()
		local w = world(1)
		win(w)
		local ring = w.h:System("Ring")
		expect(row(w).over).toBe("won")
		local bag = w.h:System("Bag")
		local paid, add = {}, bag.Add
		bag.Add = function(self, player, kind, id, n, why)
			table.insert(paid, kind)
			return add(self, player, kind, id, n, why)
		end
		local told = nil
		w.h.kernel.Bus:Subscribe("Ring.Over", function(_, what)
			told = what
		end)
		w.h:Leave(w.p)
		bag.Add = add
		expect(told.won and told.first).toBe(true)
		expect(table.find(paid, "star") ~= nil and table.find(paid, "stuff") ~= nil).toBe(true)
		w.h:Advance(3)
		expect(ring:Of(w.p)).toBeNil()
	end)

	it("won with real hands behind it: it sits down, is held, and comes along", function()
		local w = world(1)
		win(w)
		w.h:Advance(6)
		local held = w.h:Client(w.p).session.Hold.now
		expect(held.line).toBe("gravitoad")
		expect(w.Mount:Busy(w.p)).toBe("hold")
		w.h:Advance(6)
		w.h:Call(w.p, "Hold.Done", { share = 80 })
		w.h:Advance(2)
		local said = w.h:Invoke(w.p, "Hold.Give", { back = true })
		assert(said.ok, said.error)
		w.h:Advance(2)
		expect(w.Mount:Busy(w.p)).toBeNil()
	end)
end
