-- The save at the door: what a player keeps when the store fails, is slow or has no budget just while she leaves, comes back
-- or the server closes. Time, waiting and the store are the spec's own here, so that things really run side by side.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, MockAdapters = t.TestKernel, t.MockAdapters

	local TICK = 0.5 -- seconds between two steps of the servers

	--[[
		One clock and one store for one or more servers.
		  w.store.delay   seconds each call takes
		  w.store.down    until when (w.now) every call fails
		  w.store.budget  nil: enough; a number: so many calls may go, the others ask again every half second, ten seconds long
		  w.store.log     { at, job, n, lock } of every write
	]]
	local function world()
		local w = { now = 0, servers = {} }
		local waiting, order = {}, 0
		local store = { delay = 0, down = 0, budget = nil :: number?, log = {}, asked = {}, rows = {} }
		w.store = store

		local function resume(thread, ...)
			local ok, err = coroutine.resume(thread, ...)
			if not ok then
				error(debug.traceback(thread, tostring(err)), 0)
			end
		end
		function w.spawn(fn, ...)
			resume(coroutine.create(fn), ...)
		end
		function w.wait(seconds: number)
			order += 1
			table.insert(waiting, { at = w.now + seconds, order = order, thread = coroutine.running() })
			coroutine.yield()
		end
		function w.run(seconds: number)
			local till = w.now + seconds
			while true do
				table.sort(waiting, function(a, b)
					return if a.at == b.at then a.order < b.order else a.at < b.at
				end)
				local tick = (w.now // TICK + 1) * TICK
				local first = waiting[1]
				local at = math.min(tick, if first then first.at else tick)
				local over = at > till
				at = math.min(at, till)
				for _, server in w.servers do
					server.adapters.advance(at - w.now)
				end
				w.now = at
				if over then
					break
				end
				if first and first.at <= at then
					table.remove(waiting, 1)
					resume(first.thread)
				else
					for _, server in w.servers do
						w.spawn(server.adapters._step)
					end
				end
			end
		end

		function w.server()
			local adapters = MockAdapters.new()
			adapters.store = store.rows
			adapters.Wait, adapters.Spawn = w.wait, w.spawn
			local plain = adapters.DataStore.Update
			adapters.DataStore.Update = function(self, key, transform)
				table.insert(store.asked, w.now)
				for _ = 1, 20 do
					if not store.budget or store.budget > 0 then
						break
					end
					w.wait(0.5)
				end
				if store.budget then
					store.budget = math.max(0, store.budget - 1)
				end
				if store.delay > 0 then
					w.wait(store.delay)
				end
				if w.now < store.down then
					return false, "the store is down"
				end
				return plain(self, key, function(old)
					local new = transform(old)
					if new then
						table.insert(store.log, {
							at = w.now,
							job = adapters.JobId,
							n = new.data and new.data.Shop and new.data.Shop.n,
							lock = new.lock ~= nil,
						})
					end
					return new
				end)
			end
			local kernel = t.Core("server", "Kernel").new({
				adapters = adapters,
				contracts = t.Package("Contracts").new(),
			})
			local server = { adapters = adapters, kernel = kernel, left = 0, seen = 0, hook = nil :: any }
			kernel:AddSystem({
				Name = "Shop",
				Profile = {
					Version = 1,
					Default = function()
						return { n = 0 }
					end,
				},
				Init = function(ctx)
					server.ctx = ctx
				end,
				PlayerAdded = function()
					if server.hook then
						server.hook()
					end
				end,
				PlayerRemoving = function()
					server.left += 1
				end,
				BeforeSave = function()
					server.seen += #server.ctx:Players()
				end,
			})
			kernel:Start()
			table.insert(w.servers, server)

			function server.join(userId: number)
				local player = TestKernel.fakePlayer(userId)
				w.spawn(adapters._onAdded, player)
				return player
			end
			function server.leave(player)
				w.spawn(adapters._onRemoving, player)
			end
			function server.set(player, n: number)
				server.ctx:Section(player).n = n
			end
			function server.get(player): number?
				local section = server.ctx:Section(player)
				return section and section.n
			end
			-- Closes; close.took is filled when Shutdown comes back.
			function server.close()
				local close = { took = nil :: number? }
				local began = w.now
				w.spawn(function()
					adapters._close()
					close.took = w.now - began
				end)
				return close
			end
			return server
		end

		function w.row(userId: number): any
			return store.rows["player_" .. userId]
		end
		function w.kept(userId: number): number?
			local row = w.row(userId)
			return row and row.data and row.data.Shop.n
		end
		return w
	end

	-- When the store was asked, counted from `from`.
	local function times(w, from: number): string
		local list = {}
		for _, at in w.store.asked do
			if at >= from then
				table.insert(list, string.format("%g", at - from))
			end
		end
		return table.concat(list, " ")
	end

	describe("The save at the door", function()
		it("is tried again when the store fails once", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			s.set(p, 5)
			local from = w.now
			w.store.down = w.now + 1
			s.leave(p)
			w.run(10)
			print("  fails once: asked at " .. times(w, from) .. " s")
			expect(w.kept(1)).toBe(5)
			expect(w.row(1).lock).toBeNil()
			expect(s.kernel.Data:Get(p)).toBeNil()
		end)

		it("outlives a store that is down for five minutes", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			s.set(p, 5)
			local from = w.now
			w.store.down = w.now + 300
			s.leave(p)
			w.run(400)
			print("  down for 300 s: asked at " .. times(w, from) .. " s")
			expect(w.kept(1)).toBe(5)
			expect(w.row(1).lock).toBeNil()
		end)

		it("gives up after six tries, forgets her, and the save of before stays whole", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			s.set(p, 5)
			w.run(91)
			s.set(p, 6)
			local from, asked = w.now, #w.store.asked
			w.store.down = w.now + 1000
			s.leave(p)
			w.run(400)
			print("  down for 1000 s: asked at " .. times(w, from) .. " s")
			expect(#w.store.asked - asked).toBe(6)
			expect(w.kept(1)).toBe(5)
			expect(s.kernel.Data:Get(p)).toBeNil()
			w.run(700)
			local again = s.join(1)
			expect(s.get(again)).toBe(5)
		end)
	end)

	describe("A server that closes", function()
		for _, case in { { 1, 1 }, { 8, 8 } } do
			local delay, most = case[1], case[2]
			it(
				string.format("saves twenty players in %d s when the store takes %d s", most, delay),
				function()
					local w = world()
					local s = w.server()
					for id = 1, 20 do
						s.set(s.join(id), id)
					end
					w.store.delay = delay
					local close = s.close()
					w.run(200)
					print(string.format("  store %g s: closed after %g s", delay, close.took))
					for id = 1, 20 do
						expect(w.kept(id)).toBe(id)
						expect(w.row(id).lock).toBeNil()
					end
					expect(s.left).toBe(20)
					expect(close.took <= most + 0.5).toBe(true)
				end
			)
		end

		it("waits for the autosave that is running, and for who left just before", function()
			local w = world()
			local s = w.server()
			local a, b = s.join(1), s.join(2)
			w.store.delay = 8
			w.run(91)
			s.set(a, 7)
			s.set(b, 8)
			s.ctx:RequestSave(a) -- would be done after the running one, and cost another 8 s
			s.leave(b)
			w.run(1)
			local close = s.close()
			w.run(60)
			print(string.format("  an 8 s autosave was running: closed after %g s", close.took))
			expect({ w.kept(1), w.kept(2) }).toEqual({ 7, 8 })
			expect({ w.row(1).lock == nil, w.row(2).lock == nil }).toEqual({ true, true })
			expect(close.took <= 16.5).toBe(true)
		end)

		it("does not wait longer than 25 s, and tries often until then", function()
			local w = world()
			local s = w.server()
			s.set(s.join(1), 3)
			w.store.down = w.now + 20
			local close = s.close()
			w.run(100)
			expect(w.kept(1)).toBe(3)
			expect(close.took <= 23).toBe(true)
			print(string.format("  down for 20 s: closed after %g s", close.took))

			s = w.server()
			s.join(2)
			w.store.down = w.now + 1000
			close = s.close()
			w.run(100)
			print(string.format("  down for good: closed after %g s", close.took))
			expect(close.took >= 24 and close.took <= 25.5).toBe(true)
		end)
	end)

	describe("Coming right back to the same server", function()
		it("waits for the save at the door when the budget is empty", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			w.run(91)
			s.set(p, 5)
			w.store.budget = 0
			s.leave(p) -- asks at 0, 0.5, 1 ...
			w.run(0.3)
			local again = s.join(1) -- would ask at 0.3, 0.8 ...
			w.run(0.4)
			w.store.budget = 1 -- and be the first to get it
			w.run(3)
			w.store.budget = 5
			w.run(3)
			expect(s.kernel:IsReady(again)).toBe(true)
			expect(s.get(again)).toBe(5)
			w.store.budget = nil
			w.run(91)
			expect(w.kept(1)).toBe(5)
			expect(again.kicked).toBeNil()
			expect(w.row(1).lock.job).toBe(s.adapters.JobId)
		end)

		it("hurries the save, and loads what it wrote", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			s.set(p, 5)
			w.store.down = w.now + 12
			s.leave(p)
			w.run(8)
			local from = w.now
			local again = s.join(1)
			while not s.kernel:IsReady(again) and w.now - from < 60 do
				w.run(0.5)
			end
			print(string.format("  store back 4 s after she came again: she is in after %g s", w.now - from))
			expect(s.get(again)).toBe(5)
			expect(w.now - from <= 7).toBe(true)
		end)

		it("sends her away when the store stays down, and still saves the newer copy later", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			s.set(p, 5)
			w.store.down = w.now + 100
			s.leave(p)
			w.run(3)
			local again = s.join(1)
			w.run(60)
			expect(again.kicked).toContain("Please come in again")
			s.leave(again)
			w.run(200)
			expect(w.kept(1)).toBe(5)
			expect(w.row(1).lock).toBeNil()
		end)

		it("keeps her lock when she had left while she was still loading", function()
			local w = world()
			local s = w.server()
			w.store.delay = 2
			local p = s.join(1)
			w.run(1)
			s.leave(p)
			local again = s.join(1)
			w.run(20)
			expect(s.kernel:IsReady(p)).toBe(false)
			expect(s.kernel:IsReady(again)).toBe(true)
			expect(w.row(1).lock.job).toBe(s.adapters.JobId)
			s.set(again, 4)
			w.run(95)
			expect({ w.kept(1), again.kicked }).toEqual({ 4 })
		end)
	end)

	describe("Two servers", function()
		it("never both write: a late save at the door leaves the newer one alone", function()
			local w = world()
			local a, b = w.server(), w.server()
			local p = a.join(1)
			a.set(p, 5)
			w.run(91)
			a.set(p, 6)
			-- Only the first server cannot reach the store.
			local reach = a.adapters.DataStore.Update
			local cut = true
			a.kernel.Data._store = {
				Update = function(self, key, transform)
					if cut then
						return false, "cut off"
					end
					return reach(self, key, transform)
				end,
			}
			a.leave(p)
			w.run(1)
			local from = w.now
			local q = b.join(1)
			w.run(15)
			expect(b.kernel:IsReady(q)).toBe(true)
			expect(b.get(q)).toBe(5)
			b.set(q, 50)
			b.leave(q) -- it has saved and given the lock back
			expect(w.kept(1)).toBe(50)
			cut = false
			w.run(400)
			local mine = 0
			for _, one in w.store.log do
				if one.at > from and one.job == a.adapters.JobId then
					mine += 1
				end
			end
			print("  writes of the first server after the second took over: " .. mine)
			expect(mine).toBe(0)
			expect(w.kept(1)).toBe(50)
			expect(w.row(1).lock).toBeNil()
			expect(b.get(b.join(1))).toBe(50)
		end)

		it("a copy that was left standing does not write after the other one has gone", function()
			local w = world()
			local a, b = w.server(), w.server()
			local p = a.join(1)
			w.run(91)
			local q = b.join(1)
			w.run(12)
			b.set(q, 9)
			b.leave(q)
			w.run(80)
			expect(p.kicked).toBe("Your ranch was opened somewhere else. Everything is safe there.")
			a.leave(p)
			w.run(20)
			expect(w.kept(1)).toBe(9)
		end)
	end)

	describe("A save asked for while one is running", function()
		it("is done once more when the running one ends, once and not three times", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			w.store.delay = 1
			s.set(p, 1)
			s.ctx:RequestSave(p)
			local before = #w.store.log
			w.run(0.5)
			for n = 2, 4 do
				s.set(p, n)
				s.ctx:RequestSave(p)
			end
			w.run(10)
			print("  one running, three asked: " .. (#w.store.log - before) .. " writes")
			expect(w.kept(1)).toBe(4)
			expect(#w.store.log - before).toBe(2)
		end)

		it("does not take the lock back when she leaves meanwhile", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			w.store.delay = 1
			s.ctx:RequestSave(p)
			w.run(0.2)
			s.ctx:RequestSave(p)
			s.set(p, 3)
			w.store.delay = 0.1 -- the last one would overtake the running one
			s.leave(p)
			w.run(10)
			expect(w.kept(1)).toBe(3)
			expect(w.row(1).lock).toBeNil()
		end)
	end)

	describe("Leaving", function()
		it("runs once, also when the server closes at the same moment", function()
			for _, first in { "leave", "close" } do
				local w = world()
				local s = w.server()
				local p = s.join(1)
				w.run(60)
				w.store.delay = 2
				s.seen = 0
				if first == "leave" then
					s.leave(p)
					s.close()
				else
					s.close()
					s.leave(p)
				end
				s.leave(p)
				w.run(20)
				expect({ first, s.left, w.row(1).data._meta.playSeconds }).toEqual({ first, 1, 60 })
				expect(s.seen).toBe(0) -- nobody names her any more once her hooks have run
			end
		end)

		it("nobody names her while her last save is on its way", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			w.store.delay = 5
			s.leave(p)
			w.run(1)
			expect(#s.ctx:Players()).toBe(0)
			expect(s.ctx:PlayerByUserId(1)).toBeNil()
			expect(s.ctx:Section(p)).toEqual({ n = 0 })
			w.run(10)
			expect(s.kernel._players[p]).toBeNil()
		end)

		it("while a system still greets her: the hooks run after that, and the lock is given back", function()
			local w = world()
			local s = w.server()
			s.hook = function()
				w.wait(2)
			end
			local p = s.join(1)
			w.run(1)
			s.leave(p)
			w.run(10)
			expect(s.left).toBe(1)
			expect(w.row(1).lock).toBeNil()
			expect(#s.ctx:Players()).toBe(0)
			expect(s.kernel.Data:Get(p)).toBeNil()
		end)
	end)

	describe("Kernel.Saves", function()
		it("says after two failed autosaves that nothing is kept, and once that all is well again", function()
			local w = world()
			local s = w.server()
			local p = s.join(1)
			local function said()
				local list = {}
				for _, event in s.adapters.log.events[p] or {} do
					if event.name == "Kernel.Saves" then
						table.insert(list, event.payload.ok)
					end
				end
				return list
			end
			w.store.down = 95
			w.run(100) -- one failed
			expect(said()).toEqual({})
			w.run(90) -- a good one
			expect(said()).toEqual({})
			w.store.down = w.now + 300
			w.run(90)
			expect(said()).toEqual({})
			w.run(90)
			expect(said()).toEqual({ false })
			w.run(90)
			expect(said()).toEqual({ false })
			w.run(60)
			s.ctx:RequestSave(p) -- any good save takes it away
			expect(said()).toEqual({ false, true })
			w.run(200)
			expect(said()).toEqual({ false, true })
		end)
	end)

	describe("The cover of the start and a slow load", function()
		-- Main.client with a land that is never done and a snapshot that comes when `load` is called.
		local function start(settled: boolean)
			local h = TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			local ClientKernel = c:require(c.core.ClientKernel)
			local new = ClientKernel.new
			local late: any
			ClientKernel.new = function(...)
				local kernel = new(...)
				local apply = kernel.Store.ApplySnapshot
				kernel.Store.ApplySnapshot = function(self, tree)
					late = function()
						apply(self, tree)
					end
				end
				local get = kernel.Get
				kernel.Get = function(self, name)
					if name == "Land" then
						return {
							Settled = function()
								return settled
							end,
						}
					end
					return get(self, name)
				end
				return kernel
			end
			c:Boot()
			ClientKernel.new = new
			local first = c.world.game:GetService("ReplicatedFirst")
			return c, first, function()
				c.kernel.Store.ApplySnapshot = nil
				late()
			end
		end

		it("the nine seconds begin when the save is there", function()
			local c, first, load = start(false)
			c:Advance(15)
			expect(first:GetAttribute("Ready")).toBeNil()
			load()
			c:Advance(8.5)
			expect(first:GetAttribute("Ready")).toBeNil()
			c:Advance(1)
			expect(first:GetAttribute("Ready")).toBe("awake")
		end)

		it("does not open on a world without her", function()
			local c, first, load = start(true)
			c:Advance(5)
			expect(first:GetAttribute("Ready")).toBeNil()
			load()
			c:Advance(0.5)
			expect(first:GetAttribute("Ready")).toBe("awake")
		end)

		it("stops waiting when the cover has gone by itself", function()
			local c, first = start(false)
			c:Advance(12)
			first:SetAttribute("Covered", false)
			c:Advance(0.5)
			expect(first:GetAttribute("Ready")).toBe("awake")
		end)
	end)
end
