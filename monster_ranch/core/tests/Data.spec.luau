-- Saves: loading, the session lock (retry, steal, being stolen from), migration, shutdown. What is
-- checked here is what a player would lose if it broke.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, MockAdapters = t.TestKernel, t.MockAdapters

	local function boot(options)
		options = options or {}
		options.fixtures = "core/tests/fixtures"
		options.systems = { "fixture_counter" }
		return TestKernel.new(options)
	end

	-- Puts a stored profile there as another server left it.
	local function stored(h, userId: number, section, version: number, lock: any?)
		h.adapters.store["player_" .. userId] = {
			v = 1,
			data = {
				_meta = {
					created = 1,
					lastSeen = 1,
					joins = 1,
					playSeconds = 0,
					versions = { FixtureCounter = version },
				},
				FixtureCounter = section,
			},
			lock = lock,
		}
	end

	describe("Saving", function()
		it("saves on leave, releases the lock, and loads on rejoin", function()
			local h = boot()
			local p = h:Join(4242)
			h:Call(p, "FixtureCounter.Add", { amount = 7 })
			h:Advance(60)
			h:Leave(p)
			local record = h.adapters.store.player_4242
			expect(record.lock).toBeNil()
			expect(record.data.FixtureCounter.count).toBe(7)
			expect(record.data._meta.playSeconds).toBe(60)
			expect(h:Section(h:Join(4242), "FixtureCounter").count).toBe(7)
		end)

		it("saves by itself every 90 seconds and keeps the lock", function()
			local h = boot()
			local p = h:Join(1)
			h:Call(p, "FixtureCounter.Add", { amount = 7 })
			h:Advance(91)
			local record = h.adapters.store.player_1
			expect(record.data.FixtureCounter.count).toBe(7)
			expect(record.lock.job).toBe(h.adapters.JobId)
		end)

		it("saves and releases everybody when the server closes", function()
			local h = boot()
			local a, b = h:Join(1), h:Join(2)
			h:Call(a, "FixtureCounter.Add", { amount = 1 })
			h:Call(b, "FixtureCounter.Add", { amount = 2 })
			h.adapters._close()
			for userId = 1, 2 do
				local record = h.adapters.store["player_" .. userId]
				expect(record.lock).toBeNil()
				expect(record.data.FixtureCounter.count).toBe(userId)
			end
		end)

		it("keeps the profile when one save fails and saves it the next time", function()
			local h = boot()
			local p = h:Join(1)
			h:Call(p, "FixtureCounter.Add", { amount = 5 })
			h.adapters.failNextUpdates = 1
			h:Advance(91)
			expect(h.adapters.store.player_1.data).toBeNil()
			h:Advance(90)
			expect(h.adapters.store.player_1.data.FixtureCounter.count).toBe(5)
		end)
	end)

	describe("Loading", function()
		it(
			"tries again when the store fails, and kicks without touching the save when it stays down",
			function()
				local h = boot()
				stored(h, 1, { count = 9 }, 2)
				h.adapters.failNextUpdates = 5
				expect(h:Section(h:Join(1), "FixtureCounter").count).toBe(9)
				stored(h, 2, { count = 8 }, 2)
				h.adapters.failNextUpdates = 6
				local p = h:Join(2)
				expect(p.kicked).toContain("Please come in again")
				expect(h.kernel:IsReady(p)).toBe(false)
				expect(h.adapters.store.player_2.data.FixtureCounter.count).toBe(8)
			end
		)

		it("waits for another server's fresh lock three times, then takes it", function()
			local h = boot()
			stored(h, 555, { count = 3 }, 2, { job = "other-server", at = h.adapters.Clock.Now() })
			local waits = {}
			h.adapters.Wait = function(seconds)
				table.insert(waits, seconds)
			end
			local p = h:Join(555)
			expect(waits).toEqual({ 3, 3, 3 })
			expect(h.kernel:IsReady(p)).toBe(true)
			expect(h:Section(p, "FixtureCounter").count).toBe(3)
			expect(h.adapters.store.player_555.lock.job).toBe(h.adapters.JobId)
		end)

		it("loads what the other server saved while it waited", function()
			local h = boot()
			stored(h, 555, { count = 3 }, 2, { job = "other-server", at = h.adapters.Clock.Now() })
			h.adapters.Wait = function()
				stored(h, 555, { count = 50 }, 2, nil) -- it saved and let go
			end
			expect(h:Section(h:Join(555), "FixtureCounter").count).toBe(50)
		end)

		it("takes a lock older than 30 minutes at once", function()
			local h = boot()
			stored(h, 5, { count = 3 }, 2, { job = "dead-server", at = h.adapters.Clock.Now() - 30 * 60 })
			h.adapters.Wait = function()
				error("must not wait")
			end
			expect(h.kernel:IsReady(h:Join(5))).toBe(true)
		end)

		it("releases the lock when the player leaves while loading", function()
			local h = boot()
			stored(h, 6, { count = 3 }, 2, { job = "other-server", at = h.adapters.Clock.Now() })
			local player = TestKernel.fakePlayer(6)
			h.adapters.Wait = function()
				h.adapters._onRemoving(player)
			end
			h.adapters._onAdded(player)
			expect(h.kernel:IsReady(player)).toBe(false)
			expect(h.adapters.store.player_6.lock).toBeNil()
			expect(h.adapters.store.player_6.data.FixtureCounter.count).toBe(3)
		end)
	end)

	describe("A stolen lock", function()
		it("kicks the old copy, which never writes over the new one", function()
			local one = boot()
			local p1 = one:Join(7)
			one:Call(p1, "FixtureCounter.Add", { amount = 2 })
			one:Advance(91)

			local adapters = MockAdapters.new()
			adapters.store = one.adapters.store -- the same data store, another server
			local two = boot({ adapters = adapters })
			local p2 = two:Join(7)
			expect(two:Section(p2, "FixtureCounter").count).toBe(2)
			two:Call(p2, "FixtureCounter.Add", { amount = 10 })

			one:Call(p1, "FixtureCounter.Add", { amount = 1 })
			one:Advance(91)
			expect(p1.kicked).toBe("Your ranch was opened somewhere else. Everything is safe there.")
			one:Leave(p1)
			expect(adapters.store.player_7.lock.job).toBe(adapters.JobId)
			two:Leave(p2)
			expect(adapters.store.player_7.data.FixtureCounter.count).toBe(12)
		end)
	end)

	describe("Migration", function()
		it("brings an old section to the new shape and adds new defaults", function()
			local h = boot()
			stored(h, 1, { value = 40 }, 1)
			local p = h:Join(1)
			expect(h:Section(p, "FixtureCounter")).toEqual({ count = 40, secret = 7, best = { count = 0 } })
			h:Leave(p)
			expect(h.adapters.store.player_1.data._meta.versions.FixtureCounter).toBe(2)
			p = h:Join(1)
			expect(h:Section(p, "FixtureCounter").count).toBe(40) -- not migrated twice
		end)

		it("keeps the save as it was when a migration fails", function()
			local h = boot()
			stored(h, 1, { value = "odd" }, 1)
			local p = h:Join(1)
			expect(p.kicked).toContain("Nothing is lost")
			local record = h.adapters.store.player_1
			expect(record.data.FixtureCounter).toEqual({ value = "odd" })
			expect(record.data._meta.versions.FixtureCounter).toBe(1)
			expect(record.lock).toBeNil()
			h:Leave(p)
			expect(h.adapters.store.player_1.data.FixtureCounter).toEqual({ value = "odd" })
		end)

		it("does not let an old server touch a newer save", function()
			local h = boot()
			stored(h, 1, { count = 5, new = true }, 3)
			local p = h:Join(1)
			expect(p.kicked).toContain("something new")
			expect(h.adapters.store.player_1.data._meta.versions.FixtureCounter).toBe(3)
			expect(h.adapters.store.player_1.lock).toBeNil()
		end)

		it("leaves the section of a system that is switched off alone", function()
			local h = TestKernel.new({ systems = {} })
			stored(h, 1, { count = 5 }, 2)
			h:Leave(h:Join(1))
			expect(h.adapters.store.player_1.data.FixtureCounter).toEqual({ count = 5 })
		end)
	end)

	describe("ctx:SaveNow and ctx:RequestSave", function()
		it("write at once, with BeforeSave run first", function()
			local adapters = MockAdapters.new()
			local kernel = t.Core("server", "Kernel").new({
				adapters = adapters,
				contracts = t.Package("Contracts").new(),
			})
			local ctx
			kernel:AddSystem({
				Name = "Shop",
				Profile = {
					Version = 1,
					Default = function()
						return { bought = 0, touched = false }
					end,
				},
				Init = function(c)
					ctx = c
				end,
				BeforeSave = function(player)
					ctx:Section(player).touched = true
				end,
			})
			kernel:Start()
			local player = TestKernel.fakePlayer(3)
			adapters._onAdded(player)
			ctx:Section(player).bought = 1
			expect(ctx:SaveNow(player)).toBe(true)
			expect(adapters.store.player_3.data.Shop).toEqual({ bought = 1, touched = true })
			ctx:Section(player).bought = 2
			ctx:RequestSave(player)
			expect(adapters.store.player_3.data.Shop.bought).toBe(2)
			adapters.failNextUpdates = 1
			expect(ctx:SaveNow(player)).toBe(false)
			adapters._onRemoving(player)
			expect(ctx:SaveNow(player)).toBe(false)
		end)
	end)
end
