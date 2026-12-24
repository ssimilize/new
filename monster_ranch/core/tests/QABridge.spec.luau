--[[
	QABridge + MemoryStores: the Studio-only QA tools. The in-memory DataStoreService stand-in the
	adapters use on QA_MemoryProfiles, and both bridges' commands (write commands refused unless the
	session runs on memory stores, so a check can never change a real save).
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness
	local MemoryStores = t.Core("server", "MemoryStores")
	local QABridge = t.Core("server", "QABridge")

	describe("MemoryStores", function()
		it("keeps DataStore values, updates atomically and never shares tables", function()
			local service = MemoryStores.new()
			local store = service:GetDataStore("A")
			expect(service:GetDataStore("A")).toBe(store)
			local record = { n = 1 }
			store:SetAsync("k", record)
			record.n = 2
			expect(store:GetAsync("k").n).toBe(1)
			expect(store:UpdateAsync("k", function(current)
				current.n += 5
				return current
			end).n).toBe(6)
			expect(store:UpdateAsync("k", function()
				return nil -- no write
			end)).toBeNil()
			expect(store:GetAsync("k").n).toBe(6)
			expect(store:IncrementAsync("count", 3)).toBe(3)
			store:RemoveAsync("k")
			expect(store:GetAsync("k")).toBeNil()
		end)

		it("sorts an ordered store into pages", function()
			local board = MemoryStores.new():GetOrderedDataStore("LB")
			for i = 1, 5 do
				board:SetAsync("u" .. i, i * 10)
			end
			local pages = board:GetSortedAsync(false, 2)
			local first = pages:GetCurrentPage()
			expect(#first).toBe(2)
			expect(first[1].key).toBe("u5")
			expect(first[2].value).toBe(40)
			expect(pages.IsFinished).toBe(false)
			pages:AdvanceToNextPageAsync()
			pages:AdvanceToNextPageAsync()
			expect(pages:GetCurrentPage()[1].key).toBe("u1")
			expect(pages.IsFinished).toBe(true)
		end)
	end)

	local function boot(qa: boolean)
		local h = TestKernel.new({
			fixtures = "core/tests/fixtures",
			systems = { "fixture_counter", "fixture_bonus" },
		})
		h.adapters.QA = qa
		return h, h:Join()
	end

	describe("the server bridge", function()
		it("reads players, sections and globals on any session", function()
			local h, p = boot(false)
			local players = QABridge.Run(h.kernel, "players")
			expect(players.ok).toBe(true)
			expect(players.result[1].userId).toBe(p.UserId)
			local section =
				QABridge.Run(h.kernel, "section", { userId = p.UserId, system = "FixtureCounter" })
			expect(section.result.count).toBe(0)
			section.result.count = 99 -- a copy
			expect(h:Section(p, "FixtureCounter").count).toBe(0)
			expect(QABridge.Run(h.kernel, "global", { system = "FixtureBonus" }).result).toEqual({})
			expect(QABridge.Run(h.kernel, "nope").ok).toBe(false)
		end)

		it("refuses every write unless the session runs on memory stores", function()
			local h, p = boot(false)
			for _, command in { "set", "call", "system", "content" } do
				local r = QABridge.Run(h.kernel, command, { userId = p.UserId })
				expect(r.ok).toBe(false)
				expect(r.err).toContain("QA_MemoryProfiles")
			end
		end)

		it("sets a save field, calls an action and a method on a QA session", function()
			local h, p = boot(true)
			local set = QABridge.Run(
				h.kernel,
				"set",
				{ userId = p.UserId, path = { "FixtureCounter", "best", "count" }, value = 64 }
			)
			expect(set.ok).toBe(true)
			expect(h:Section(p, "FixtureCounter").best.count).toBe(64)
			expect(h:Client(p).profile.FixtureCounter.best.count).toBe(64)

			local call = QABridge.Run(
				h.kernel,
				"call",
				{ userId = p.UserId, action = "FixtureCounter.Add", payload = { amount = 2 } }
			)
			expect(call.result.data.count).toBe(2)
			-- And her client hears of it, though the answer went to somebody else.
			h:Advance(1)
			expect(h:Client(p).profile.FixtureCounter.count).toBe(2)
			expect(QABridge.Run(h.kernel, "system", { system = "FixtureCounter", method = "Nope" }).ok).toBe(
				false
			)
		end)

		it("changes a content value in memory", function()
			local h = boot(true)
			local Release = t.Content("Release")
			local set =
				QABridge.Run(h.kernel, "content", { path = { "Release", "Off", "Test" }, value = true })
			expect(set.ok).toBe(true)
			expect(Release.Off.Test).toBe(true)
			Release.Off.Test = nil -- shared content: leave it as it was
			expect(QABridge.Run(h.kernel, "content", { path = { "Nope", "x" }, value = 1 }).ok).toBe(false)
		end)
	end)

	describe("the client bridge", function()
		it("reads at any time and writes only on a QA session", function()
			local h, p = boot(false)
			local c = ClientHarness.new(h, p)
			local bridge = c:require(c.core.QABridge)
			local function run(command, args)
				local result
				c.world:Run(function()
					result = bridge.Run(c.kernel, command, args)
				end)
				c:Settle()
				return result
			end
			expect(run("store", { path = "profile.FixtureCounter.count" }).result).toBe(0)
			expect(run("costs").ok).toBe(true)
			expect(run("open", { screen = "FixtureCounter.Board" }).ok).toBe(false)
			c.world.workspace:SetAttribute("QA_MemoryProfiles", true)
			expect(run("open", { screen = "FixtureCounter.Board" }).ok).toBe(true)
			expect(c.kernel.Router:IsOpen("FixtureCounter.Board")).toBe(true)
			local asked = run("request", { action = "FixtureCounter.Add", payload = { amount = 3 } })
			expect(asked.result[1]).toBe(true)
			expect(h:Section(p, "FixtureCounter").count).toBe(3)
			expect(run("close").ok).toBe(true)
			expect(c.kernel.Router:Current()).toBeNil()
			-- The shared layers: a function by its path, called with ":" or with "." as it wants.
			expect(run("layer", { layer = "Stage", path = "World", dot = true, args = { "moon", 0 } }).ok).toBe(
				true
			)
			expect(c.kernel.Core.Stage.Light.Now.id).toBe("moon")
			expect(run("layer", { layer = "Stage", path = "Band.Energy", args = { 2 } }).ok).toBe(true)
			expect(run("layer", { layer = "Stage", path = "Band.Nope" }).err).toContain(
				"Stage has no Band.Nope"
			)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
