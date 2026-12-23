--!strict
local spec = require("@lib/spec")
local Kernel = require("./Kernel")

local describe, it, expect = spec.describe, spec.it, spec.expect

local function quiet() end

local function entry(sys: any): any
	return {
		id = sys.name,
		load = function()
			return sys
		end,
	}
end

describe("Kernel.run", function()
	it("inits in dependency order, then starts", function()
		local calls = {}
		local function sys(name: string, deps: { string }?)
			return entry({
				name = name,
				deps = deps,
				init = function()
					table.insert(calls, "init " .. name)
				end,
				start = function()
					table.insert(calls, "start " .. name)
				end,
			})
		end
		local report = Kernel.run({ sys("A", { "B" }), sys("B"), sys("C", { "A" }) }, { log = quiet })
		expect(report.ok).toBe(3)
		expect(calls).toEqual({ "init B", "init A", "init C", "start B", "start A", "start C" })
	end)

	it("isolates a broken system and fails only its dependents", function()
		local started = {}
		local function ok(name: string, deps: { string }?)
			return entry({
				name = name,
				deps = deps,
				start = function()
					table.insert(started, name)
				end,
			})
		end
		local broken = entry({
			name = "Broken",
			init = function()
				error("boom")
			end,
		})
		local throwsOnLoad = {
			id = "BadModule",
			load = function()
				error("syntax-ish")
			end,
		}
		local entries = { ok("Fine"), broken, ok("NeedsBroken", { "Broken" }), throwsOnLoad }
		table.insert(entries, ok("NeedsGhost", { "Ghost" }))
		local report = Kernel.run(entries, { log = quiet })
		expect(started).toEqual({ "Fine" })
		expect(report.ok).toBe(1)
		expect(report.failed).toBe(4)
		local phases = {}
		for _, r in report.systems do
			phases[r.id] = r.phase or "ok"
		end
		expect(phases).toEqual({
			Fine = "ok",
			Broken = "init",
			NeedsBroken = "init",
			BadModule = "load",
			NeedsGhost = "order",
		})
	end)

	it("reports dependency cycles", function()
		local report = Kernel.run({
			entry({ name = "X", deps = { "Y" } }),
			entry({ name = "Y", deps = { "X" } }),
		}, { log = quiet })
		expect(report.failed).toBe(2)
		expect(report.systems[1].error).toContain("cycle")
	end)

	it("gives ctx.get, side and extra ctx fields to systems", function()
		local seen
		Kernel.run({
			entry({ name = "Dep" }),
			entry({
				name = "User",
				deps = { "Dep" },
				init = function(ctx)
					seen = { side = ctx.side, dep = ctx.get("Dep") ~= nil, extra = ctx.extra }
				end,
			}),
		}, { side = "server", ctx = { extra = 7 }, log = quiet })
		expect(seen).toEqual({ side = "server", dep = true, extra = 7 })
	end)

	it("records per-system time and heap growth, and warns past heapWarnKb", function()
		-- its own gauge: the real heap moves whenever the collector runs, which made this flaky
		local kb = 1000
		local warnings = {}
		local report = Kernel.run({
			entry({
				name = "Hog",
				init = function()
					kb += 300
				end,
				start = function()
					kb += 200
				end,
			}),
			entry({ name = "Lean" }),
		}, {
			heap = function()
				return kb
			end,
			heapWarnKb = 100,
			log = function(level, message)
				if level == "warn" then
					table.insert(warnings, message)
				end
			end,
		})
		local byId = {}
		for _, r in report.systems do
			byId[r.id] = r
		end
		expect(byId.Hog.heapKb).toBe(500)
		expect(byId.Lean.heapKb).toBe(0)
		expect(report.heapKb).toBe(500)
		expect(byId.Hog.initMs >= 0).toBe(true)
		expect(#warnings).toBe(1)
		expect(warnings[1]).toContain("Hog grew the Luau heap")
	end)

	it("reads the real heap with gcinfo when no gauge is given", function()
		local report = Kernel.run({ entry({ name = "A" }) }, { log = quiet })
		expect(type(report.heapKb)).toBe("number")
	end)

	it("does not block on a start that yields", function()
		local after = false
		local report = Kernel.run({
			entry({
				name = "A",
				start = function()
					coroutine.yield()
				end,
			}),
			entry({
				name = "B",
				start = function()
					after = true
				end,
			}),
		}, { log = quiet })
		expect(after).toBe(true)
		expect(report.ok).toBe(2)
	end)
end)
