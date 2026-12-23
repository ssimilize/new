-- Live: one case for each promise in the module's header, and the leak check.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Live = t.Package("Live")

	describe("Live", function()
		it("reads and writes a Value, and tells live things from others", function()
			local n = Live.Value(0)
			expect(n()).toBe(0)
			n(5)
			expect(n()).toBe(5)
			n(nil)
			expect(n()).toBeNil()
			expect(Live.IsLive(n)).toBe(true)
			expect(Live.IsLive(Live.Map(function()
				return 1
			end))).toBe(true)
			for _, other in { 1, "x", {}, print } do
				expect(Live.IsLive(other)).toBe(false)
			end
		end)

		it("caches a Map and computes it only when it is read", function()
			local n, runs = Live.Value(2), 0
			local double = Live.Map(function()
				runs += 1
				return n() * 2
			end)
			expect(runs).toBe(0)
			expect(double()).toBe(4)
			expect(double()).toBe(4)
			expect(runs).toBe(1)
			n(3)
			expect(double()).toBe(6)
			expect(runs).toBe(2)
		end)

		it("runs an effect once per write in a diamond, with both sides new", function()
			local n = Live.Value(1)
			local left = Live.Map(function()
				return n() * 10
			end)
			local right = Live.Map(function()
				return n() * 100
			end)
			local seen = {}
			Live.Effect(function()
				table.insert(seen, left() + right())
			end)
			n(2)
			expect(seen).toEqual({ 110, 220 })
		end)

		it("does nothing when a value is set to the same value, but a table always notifies", function()
			local n, list, runs = Live.Value(1), Live.Value({ 1 }), 0
			Live.Effect(function()
				n()
				list()
				runs += 1
			end)
			n(1)
			expect(runs).toBe(1)
			local same = list()
			table.insert(same, 2)
			list(same)
			expect(runs).toBe(2)
			n(0 / 0)
			n(0 / 0)
			expect(runs).toBe(3)
		end)

		it("does not run an effect when the Map it reads comes out the same", function()
			local n, runs = Live.Value(1), 0
			local big = Live.Map(function()
				return n() > 10
			end)
			Live.Effect(function()
				big()
				runs += 1
			end)
			n(2)
			n(3)
			expect(runs).toBe(1)
			n(11)
			expect(runs).toBe(2)
		end)

		it("follows only what the last run read", function()
			local which, a, b, runs = Live.Value("a"), Live.Value(1), Live.Value(1), 0
			Live.Effect(function()
				runs += 1
				if which() == "a" then
					a()
				else
					b()
				end
			end)
			b(2)
			expect(runs).toBe(1)
			which("b")
			a(2)
			expect(runs).toBe(2)
			b(3)
			expect(runs).toBe(3)
		end)

		it("destroys nested effects when their owner runs again", function()
			local outer, inner, log = Live.Value(1), Live.Value(1), {}
			Live.Effect(function()
				local mine = outer()
				Live.Effect(function()
					table.insert(log, mine .. "/" .. inner())
				end)
			end)
			outer(2)
			inner(2)
			expect(log).toEqual({ "1/1", "2/1", "2/2" })
		end)

		it("runs the owner first when both changed, so the old child never runs", function()
			local n, log = Live.Value(1), {}
			Live.Effect(function()
				local mine = n()
				Live.Effect(function()
					table.insert(log, mine .. "/" .. n())
				end)
			end)
			n(2)
			expect(log).toEqual({ "1/1", "2/2" })
		end)

		it("runs cleanups before the next run and at the end, newest first", function()
			local n, log = Live.Value(1), {}
			local stop = Live.Effect(function()
				local mine = n()
				Live.Cleanup(function()
					table.insert(log, "first " .. mine)
				end)
				Live.Cleanup(function()
					table.insert(log, "second " .. mine)
				end)
			end)
			n(2)
			expect(log).toEqual({ "second 1", "first 1" })
			stop()
			stop()
			expect(log).toEqual({ "second 1", "first 1", "second 2", "first 2" })
			n(3)
			expect(#log).toBe(4)
			expect(function()
				Live.Cleanup(function() end)
			end).toThrow("needs an Effect, a Map or a Scope")
		end)

		it("gives a scope's result, ends what it made, and ends with its owner", function()
			local n, runs = Live.Value(1), 0
			local function make()
				Live.Effect(function()
					n()
					runs += 1
				end)
				return "built"
			end
			local result, destroy = Live.Scope(make)
			expect(result).toBe("built")
			n(2)
			expect(runs).toBe(2)
			destroy()
			n(3)
			expect(runs).toBe(2)
			local _, destroyOuter = Live.Scope(function()
				Live.Scope(make)
				return nil
			end)
			expect(runs).toBe(3)
			destroyOuter()
			n(4)
			expect(runs).toBe(3)
		end)

		it("ends what a failing scope had made and passes the error on", function()
			local n, runs = Live.Value(1), 0
			expect(function()
				Live.Scope(function()
					Live.Effect(function()
						n()
						runs += 1
					end)
					error("half built")
				end)
			end).toThrow("half built")
			n(2)
			expect(runs).toBe(1)
		end)

		it("updates once for a batch, also when the batch fails", function()
			local a, b, seen = Live.Value(1), Live.Value(1), {}
			Live.Effect(function()
				table.insert(seen, a() + b())
			end)
			expect(Live.Batch(function()
				a(2)
				Live.Batch(function()
					b(2)
					return nil
				end)
				expect(#seen).toBe(1)
				return "done"
			end)).toBe("done")
			expect(seen).toEqual({ 2, 4 })
			expect(function()
				Live.Batch(function()
					a(5)
					error("oops")
				end)
			end).toThrow("oops")
			expect(seen).toEqual({ 2, 4, 7 })
		end)

		it("reads without subscribing in Untrack", function()
			local a, b, runs = Live.Value(1), Live.Value(1), 0
			Live.Effect(function()
				runs += 1
				a()
				Live.Untrack(b)
			end)
			b(2)
			expect(runs).toBe(1)
			a(2)
			expect(runs).toBe(2)
		end)

		it("makes writing or starting an effect inside a Map an error", function()
			local n = Live.Value(1)
			expect(Live.Map(function()
				n(2)
				return 1
			end)).toThrow("a Map must not write a Value")
			expect(Live.Map(function()
				Live.Effect(function() end)
				return 1
			end)).toThrow("a Map must not start an Effect")
			expect(function()
				Live.Map(function()
					return 1
				end)(5)
			end).toThrow("a Map cannot be written")
			expect(n()).toBe(1)
		end)

		it("reports an error in one effect and runs the others", function()
			local n, seen = Live.Value(1), {}
			Live.Effect(function()
				if n() == 2 then
					error("boom")
				end
			end)
			Live.Effect(function()
				table.insert(seen, n())
			end)
			n(2)
			n(3)
			expect(seen).toEqual({ 1, 2, 3 })
			expect(#t.warnings).toBe(1)
			expect(t.warnings[1]).toContain("boom")
		end)

		it("raises a Map's error in every reader and recovers", function()
			local n = Live.Value(1)
			local half = Live.Map(function()
				assert(n() ~= 2, "no twos")
				return n() / 2
			end)
			expect(half()).toBe(0.5)
			n(2)
			expect(half).toThrow("no twos")
			expect(half).toThrow("no twos")
			n(4)
			expect(half()).toBe(2)
		end)

		it("gives a clear error for a Map that reads itself", function()
			local a, b
			a = Live.Map(function()
				return b() + 1
			end)
			b = Live.Map(function()
				return a() + 1
			end)
			expect(a).toThrow("a Map reads itself")
		end)

		it("stops an effect that keeps triggering itself, with a clear report", function()
			local n, other, seen = Live.Value(0), Live.Value(0), 0
			Live.Effect(function()
				n(n() + 1)
			end)
			expect(#t.warnings).toBe(1)
			expect(t.warnings[1]).toContain("keeps triggering itself")
			Live.Effect(function()
				other()
				seen += 1
			end)
			other(1)
			expect(seen).toBe(2) -- everything else goes on
		end)

		it("lets an effect write what others read", function()
			local a, b, seen = Live.Value(1), Live.Value(0), {}
			Live.Effect(function()
				b(a() * 2)
			end)
			Live.Effect(function()
				table.insert(seen, b())
			end)
			a(5)
			expect(seen).toEqual({ 2, 10 })
			expect(#t.warnings).toBe(0)
		end)

		it("refuses to yield, and is whole afterwards", function()
			expect(Live.Map(function()
				coroutine.yield()
				return 1
			end)).toThrow("must not yield")
			expect(function()
				Live.Scope(function()
					coroutine.yield()
				end)
			end).toThrow("must not yield")
			expect(Live.IsOwned()).toBe(false)
			local n, runs = Live.Value(1), 0
			Live.Effect(function()
				n()
				runs += 1
			end)
			n(2)
			expect(runs).toBe(2)
		end)

		it("keeps no reference to a destroyed scope", function()
			local source = Live.Value(1)
			local kept = setmetatable({}, { __mode = "k" })
			local destroy = (function()
				local stop
				local big = { table.create(100, 1) }
				kept[big] = true
				_, stop = Live.Scope(function()
					local map = Live.Map(function()
						return big[1][source()]
					end)
					kept[map] = true
					Live.Effect(function()
						map()
					end)
					return nil
				end)
				return stop
			end)()
			source(2)
			t.Collect()
			expect(next(kept) ~= nil).toBe(true) -- alive while the scope is
			destroy()
			destroy = nil
			t.Collect()
			expect(next(kept)).toBeNil()
			expect(next((source :: any).observers)).toBeNil()
		end)
	end)
end
