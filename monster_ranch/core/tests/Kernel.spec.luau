-- The server kernel: start order, contracts, validation, replication, saving, and one broken system
-- never taking the others down. The two fixture systems are in core/tests/fixtures.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, MockAdapters = t.TestKernel, t.MockAdapters

	local function boot(options)
		options = options or {}
		options.fixtures = "core/tests/fixtures"
		options.systems = options.systems or { "fixture_bonus", "fixture_counter" }
		return TestKernel.new(options)
	end

	-- A bare kernel for systems written in a spec: add(module, contract?) before start().
	local function bare(strict: boolean?)
		local Contracts = t.Package("Contracts")
		local contracts = Contracts.new()
		contracts.Strict = strict == true
		local adapters = MockAdapters.new()
		local kernel = t.Core("server", "Kernel").new({ adapters = adapters, contracts = contracts })
		return kernel,
			function(module, contract)
				if contract then
					contracts:Add(module.Name, function(T)
						return contract(T)
					end)
				end
				kernel:AddSystem(module)
			end,
			adapters
	end

	local function join(adapters, userId)
		local player = TestKernel.fakePlayer(userId)
		adapters._onAdded(player)
		return player
	end

	describe("Kernel start", function()
		it("starts a dependency first, whatever order the systems come in", function()
			local h = boot()
			expect(h.kernel._order).toEqual({ "FixtureCounter", "FixtureBonus" })
			expect(h.kernel:SystemState("FixtureBonus")).toBe("ready")
		end)

		it("runs Init for all, then Start for all, and stops in reverse when a player leaves", function()
			local kernel, add, adapters = bare()
			local log = {}
			for _, def in { { "B", { "A" } }, { "C", { "B" } }, { "A", {} } } do
				local name = def[1]
				add({
					Name = name,
					Dependencies = def[2],
					Init = function()
						table.insert(log, "init " .. name)
					end,
					Start = function()
						table.insert(log, "start " .. name)
					end,
					PlayerRemoving = function()
						table.insert(log, "leave " .. name)
					end,
				})
			end
			kernel:Start()
			local player = join(adapters)
			adapters._onRemoving(player)
			expect(table.concat(log, ", ")).toBe(
				"init A, init B, init C, start A, start B, start C, leave C, leave B, leave A"
			)
		end)

		it("switches a system off when its required dependency is missing or refused", function()
			local kernel, add = bare()
			add({ Name = "Needy", Dependencies = { "Ghost" } })
			add({ Name = "Fine" })
			kernel.Contracts.Failed.Broken = "bad contract"
			add({ Name = "Broken" })
			add({ Name = "Child", Dependencies = { "Broken" } })
			kernel:Start()
			expect(kernel:SystemState("Needy")).toBe("failed")
			expect(kernel:SystemState("Broken")).toBe("failed")
			expect(kernel:SystemState("Child")).toBe("failed")
			expect(kernel:SystemState("Fine")).toBe("ready")
		end)

		it("names the systems in a dependency cycle", function()
			local kernel, add = bare()
			add({ Name = "A", Dependencies = { "B" } })
			add({ Name = "B", Dependencies = { "A" } })
			expect(function()
				kernel:Start()
			end).toThrow("dependency cycle between: A, B")
		end)

		it("only hands out systems that were declared as dependencies", function()
			local kernel, add = bare()
			local ctx
			add({ Name = "Other" })
			add({
				Name = "Curious",
				OptionalDependencies = { "Absent" },
				Init = function(c)
					ctx = c
				end,
			})
			kernel:Start()
			expect(ctx:GetSystem("Absent")).toBeNil()
			expect(ctx:HasSystem("Other")).toBe(true)
			expect(function()
				ctx:GetSystem("Other")
			end).toThrow("is not declared in Dependencies")
		end)
	end)

	describe("A broken system", function()
		it("is switched off alone: no actions, no timers, no subscriptions, the rest runs", function()
			local kernel, add, adapters = bare()
			local ran = {}
			local contract = function(T)
				return { Actions = { Go = { args = T.none, rate = 5 } }, Topics = { "Ping" } }
			end
			add({
				Name = "Broken",
				Init = function(ctx)
					ctx.Net:Handle("Go", function()
						return "half alive"
					end)
					ctx:Every(1, function()
						table.insert(ran, "timer")
					end)
					ctx.Bus:Subscribe("Fine.Ping", function()
						table.insert(ran, "bus")
					end)
					error("boom")
				end,
			}, contract)
			local fine
			add({
				Name = "Fine",
				Init = function(ctx)
					fine = ctx
					ctx.Net:Handle("Go", function()
						return "fine"
					end)
				end,
			}, contract)
			kernel:Start()
			expect(kernel:SystemState("Broken")).toBe("failed")
			local player = join(adapters)
			expect(kernel.Net:Invoke(player, "Broken.Go").err).toBe("NotAvailable")
			expect(kernel.Net:Invoke(player, "Fine.Go").data).toBe("fine")
			fine.Bus:Publish("Ping", player)
			adapters.advance(5)
			adapters._step()
			expect(ran).toEqual({})
		end)

		it("does not stop a player from joining, playing and leaving", function()
			local kernel, add, adapters = bare()
			local function boom()
				error("boom")
			end
			add({
				Name = "Broken",
				PlayerAdded = boom,
				PlayerRemoving = boom,
				BeforeSave = boom,
				Start = boom,
			})
			add({
				Name = "Wallet",
				Profile = {
					Version = 1,
					Default = function()
						return { coins = 3 }
					end,
				},
			})
			kernel:Start()
			local player = join(adapters, 9)
			expect(kernel:IsReady(player)).toBe(true)
			adapters._onRemoving(player)
			expect(adapters.store.player_9.data.Wallet.coins).toBe(3)
		end)

		it("answers a crashing action with a general sentence and a refusal with its own", function()
			local h = boot()
			local p = h:Join()
			expect(h:Reject(p, "FixtureCounter.Crash")).toBe("Something went wrong. Please try again.")
			expect(t.warnings[#t.warnings]).toContain("counter crashed")
			expect(h:Reject(p, "FixtureCounter.Refuse")).toBe("The counter is resting.")
			expect(h:Call(p, "FixtureCounter.Add", { amount = 2 }).count).toBe(2)
		end)
	end)

	describe("Actions", function()
		it("refuses an undeclared action and one whose system is off", function()
			local h = boot({ systems = {} })
			local p = h:Join()
			expect(h:Reject(p, "Nope.Nothing", {})).toBe("UnknownAction")
			expect(h:Reject(p, "FixtureCounter.Add", { amount = 1 })).toBe("NotAvailable")
			expect(h:Reject(p, 5 :: any)).toBe("BadRequest")
		end)

		it("refuses bad payloads before the handler runs", function()
			local h = boot()
			local p = h:Join()
			for _, bad in
				{
					{},
					{ amount = 0 },
					{ amount = 11 },
					{ amount = 1.5 },
					{ amount = "1" },
					{ amount = 1, x = 1 },
					"1",
				}
			do
				expect(h:Reject(p, "FixtureCounter.Add", bad)).toBe("BadRequest")
			end
			expect(h:Reject(p, "FixtureCounter.Add", { amount = 0 / 0 })).toBe("BadRequest")
			expect(h:Reject(p, "FixtureCounter.Add")).toBe("BadRequest")
			expect(h:Section(p, "FixtureCounter").count).toBe(0)
		end)

		it("limits bursts and recovers", function()
			local h = boot()
			local p = h:Join()
			local allowed = 0
			for _ = 1, 100 do
				if h:Invoke(p, "FixtureCounter.Add", { amount = 1 }).ok then
					allowed += 1
				end
			end
			expect(allowed).toBeAtMost(10)
			expect(h:Reject(p, "FixtureCounter.Add", { amount = 1 })).toBe("TooFast")
			expect(h:Section(p, "FixtureCounter").count).toBe(allowed)
			h:Advance(3)
			h:Call(p, "FixtureCounter.Add", { amount = 1 })
		end)

		it("refuses a player whose data is not loaded", function()
			local h = boot()
			local stranger = TestKernel.fakePlayer()
			expect(h.kernel.Net:Invoke(stranger, "FixtureCounter.Add", { amount = 1 }).err).toBe("NotReady")
		end)
	end)

	describe("Contracts in the kernel", function()
		local function failing(init, contract)
			local kernel, add = bare(true)
			add({ Name = "Other" }, function()
				return { Topics = { "Ping" }, Events = { "Ping" } }
			end)
			add({ Name = "Rogue", Init = init }, contract)
			kernel:Start()
			return kernel:SystemState("Rogue"), kernel._systems.Rogue.error or ""
		end

		it("refuses undeclared names in tests", function()
			local cases = {
				function(ctx)
					ctx.Net:Handle("Go", function() end)
				end,
				function(ctx)
					ctx.Net:FireAll("Went")
				end,
				function(ctx)
					ctx.Bus:Publish("Went")
				end,
				function(ctx)
					ctx.Bus:Subscribe("Other.Typo", function() end)
				end,
			}
			for _, init in cases do
				local state, err = failing(init)
				expect(state).toBe("failed")
				expect(err).toContain("is not declared in a Contract.luau")
			end
		end)

		it("keeps a system to its own names", function()
			local state, err = failing(function(ctx)
				ctx.Bus:Publish("Other.Ping")
			end)
			expect(state).toBe("failed")
			expect(err).toContain("belongs to Other")
			state = failing(function(ctx)
				ctx.Bus:Subscribe("Other.Ping", function() end)
				ctx.Bus:Subscribe("Kernel.PlayerReady", function() end)
			end)
			expect(state).toBe("ready")
		end)

		it("makes marking an undeclared state root an error", function()
			local kernel, add, adapters = bare(true)
			local ctx
			add({
				Name = "Quiet",
				Init = function(c)
					ctx = c
				end,
			}, function()
				return { State = { session = true } }
			end)
			kernel:Start()
			local player = join(adapters)
			ctx:DirtySession(player, "x")
			expect(function()
				ctx:Dirty(player, "x")
			end).toThrow("no State.profile = true")
			expect(function()
				ctx:DirtyGlobal("x")
			end).toThrow("no State.global = true")
		end)

		it("only warns on a live server, once", function()
			local kernel, add, adapters = bare(false)
			local ctx
			add({
				Name = "Live",
				Init = function(c)
					ctx = c
				end,
			})
			kernel:Start()
			local player = join(adapters)
			local before = #t.warnings
			ctx.Bus:Publish("Typo", player)
			ctx.Bus:Publish("Typo", player)
			ctx:Dirty(player)
			expect(#t.warnings).toBe(before + 2)
			expect(kernel.State:TakePatches(player)).toEqual({})
		end)

		it(
			"sends again what left with answers since then, with the values of now, and to nobody else",
			function()
				local h = boot({ fixtures = "core/tests/fixtures", systems = { "fixture_counter" } })
				local p, q = h:Join(), h:Join()
				local net = h.kernel.Net
				h:Advance(1)
				net:Invoke(p, "FixtureCounter.Add", { amount = 1 })
				h:Advance(10)
				net:Invoke(p, "FixtureCounter.Add", { amount = 1 })
				local function again(player, seconds)
					h:Advance(3)
					local answer = net:Invoke(player, "Kernel.Again", seconds)
					expect(answer.ok).toBe(true)
					local got = {}
					for _, patch in answer.patches do
						got[patch[1]] = patch[2]
					end
					return got
				end
				expect(again(p, 4)["profile.FixtureCounter"].count).toBe(2)
				expect(next(again(q, 300))).toBeNil()
				h:Advance(60)
				expect(next(again(p, 1))).toBeNil()
				-- A cheat asks for nonsense, and all the time.
				for _, payload in { "x", 0 / 0, {} } do
					expect(net:Invoke(p, "Kernel.Again", payload).ok).toBe(false)
				end
				expect(net:Invoke(p, "Kernel.Again", nil).ok).toBe(false)
				local passed = 0
				for _ = 1, 50 do
					passed += if net:Invoke(p, "Kernel.Again", 1e9).ok then 1 else 0
				end
				expect(passed <= 3).toBe(true)
			end
		)

		it("lets a system listen to one that is switched off", function()
			local h = boot({
				systems = { "fixture_bonus" },
				stubs = { FixtureCounter = { RegisterBonus = function() end } },
			})
			expect(h.kernel:SystemState("FixtureBonus")).toBe("ready")
		end)
	end)

	describe("State", function()
		it("gives a new player the default sections, without private keys", function()
			local h = boot()
			local p = h:Join()
			expect(h:Section(p, "FixtureCounter").secret).toBe(0)
			local client = h:Client(p)
			expect(client.profile.FixtureCounter.count).toBe(0)
			expect(client.profile.FixtureCounter.secret).toBeNil()
			expect(client.profile._meta).toBeNil()
		end)

		it(
			"never sends a private key, not even when the whole section or the key itself is marked",
			function()
				local h = boot()
				local p = h:Join()
				h:Call(p, "FixtureCounter.Add", { amount = 1 }) -- marks the whole section
				h:Advance(1)
				expect(h:Section(p, "FixtureCounter").secret).toBe(1)
				h.kernel.State:Dirty(p, { "profile", "FixtureCounter", "secret" })
				h:Advance(1)
				expect(h:Client(p).profile.FixtureCounter.count).toBe(1)
				expect(h:Client(p).profile.FixtureCounter.secret).toBeNil()
				for _, message in h.adapters.log.states[p] do
					local function search(node)
						for key, value in node do
							expect(key ~= "secret").toBe(true)
							if type(value) == "table" then
								search(value)
							elseif type(value) == "string" then
								expect(string.find(value, "secret")).toBeNil()
							end
						end
					end
					search(message)
				end
			end
		)

		it("puts the new state in the reply itself", function()
			local h = boot()
			local p = h:Join()
			local response = h.kernel.Net:Invoke(p, "FixtureCounter.Add", { amount = 4 })
			local byPath = {}
			for _, patch in response.patches do
				byPath[patch[1]] = patch[2]
			end
			expect(byPath["profile.FixtureCounter"].count).toBe(4)
			expect(byPath["session.FixtureCounter.adds"]).toBe(1)
		end)

		it("sends session and global state of the roots a contract declares", function()
			local h = boot()
			local a, b = h:Join(), h:Join()
			h:Call(a, "FixtureCounter.Add", { amount = 3 })
			h:Advance(1)
			expect(h:Client(a).session.FixtureBonus.heard).toBe(3)
			expect(h:Client(b).session.FixtureBonus).toBeNil()
			expect(h:Client(b).global.FixtureBonus.total).toBe(3)
			-- Someone who joins later sees it at once.
			expect(h:Client(h:Join()).global.FixtureBonus.total).toBe(3)
		end)
	end)

	describe("Systems together", function()
		it("adds a provider's bonus and hears the topic", function()
			local h = boot()
			local p = h:Join()
			h:System("FixtureBonus").amount = 5
			expect(h:Call(p, "FixtureCounter.Add", { amount = 1 }).count).toBe(6)
			expect(h:LastEvent(p, "FixtureCounter.Added").payload.count).toBe(6)
			expect(h:Session(p, "FixtureBonus").heard).toBe(1)
		end)

		it("gives every test kernel fresh systems", function()
			boot():System("FixtureBonus").amount = 9
			expect(boot():System("FixtureBonus").amount).toBe(0)
		end)

		it("reports time away on rejoin", function()
			local h = boot()
			local seen
			h.kernel.Bus:Subscribe("Kernel.PlayerReady", function(_player, info)
				seen = info
			end)
			local p = h:Join(77)
			expect(seen.firstJoin).toBe(true)
			expect(seen.awaySeconds).toBe(0)
			p = h:Rejoin(p, 3600)
			expect(seen.firstJoin).toBe(false)
			expect(seen.awaySeconds).toBe(3600)
			expect(h:Session(p, "FixtureCounter").away).toBe(3600)
			h:Rejoin(p, 30 * 86400)
			expect(seen.awaySeconds).toBe(7 * 86400) -- capped
		end)

		it("notifies a player", function()
			local kernel, add, adapters = bare(true)
			local ctx
			add({
				Name = "Speaker",
				Init = function(c)
					ctx = c
				end,
			})
			kernel:Start()
			local player = join(adapters)
			ctx:Notify(player, "Hello")
			expect(adapters.log.events[player]).toEqual({
				{ name = "Kernel.Notify", payload = { text = "Hello", kind = "info" } },
			})
		end)
	end)
end
