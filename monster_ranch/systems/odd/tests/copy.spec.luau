-- Way 16, one player too many: a beat late, tangled by three sizes, and never a name.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local new = require("./World")
	local WAY = "extraPlayer"

	local function begins(w)
		expect(w.h:System("Odd"):Begin(w.p, WAY)).toBe(true)
		local run = w.h:System("Odd"):Now(w.p, WAY)
		w:Go(w.p, run.x + 30, run.z)
		return run
	end

	local function pops(w, player, ...)
		for _, size in { ... } do
			w:Size(player, size)
			w.h:Advance(0.4)
		end
	end

	describe("One player too many", function()
		it("does the same, a beat late", function()
			local w = new(t)
			local run = begins(w)
			pops(w, w.p, 2)
			expect(run.size).toBe(1)
			w.h:Advance(2)
			expect(run.size).toBe(2)
			local seen = w.h:Client(w.p).global.Odd.copies
			local _, row = next(seen)
			expect(row.size).toBe(2)
			for name in row do
				expect(table.find({ "x", "z", "size", "after", "tries" }, name) ~= nil).toBe(true) -- no name, no clothes
			end
		end)

		it("falls over three different sizes in three beats, and is hers", function()
			local w = new(t)
			begins(w)
			pops(w, w.p, 0, 1, 2)
			local news = w:Told(w.p, "tangled")
			expect(news.line).toBe("inklet")
			expect(#w.given).toBe(0)
			w.h:Advance(4)
			expect(#w.given).toBe(1)
			expect(w.given[1].size).toBe(0)
			expect(w.h:System("Odd"):Now(w.p, WAY)).toBe(nil)
			expect(next(w.h:Client(w.p).global.Odd.copies)).toBe(nil)
		end)

		it("catches up and waves when she is slow; every time it is slower itself", function()
			local w = new(t)
			local run = begins(w)
			local function slow()
				for _, size in { 0, 1, 2 } do
					w:Size(w.p, size)
					w.h:Advance(0.9)
				end
			end
			slow()
			w.h:Advance(8)
			local tries = 0
			while w.h:System("Odd"):Now(w.p, WAY) and not run.over and tries < 3 do
				expect(run.tries > tries).toBe(true)
				tries = run.tries
				slow()
				w.h:Advance(10)
			end
			expect(tries <= 2).toBe(true)
			expect(#w.given).toBe(1)
		end)

		it("two sizes to and fro never tangle it", function()
			local w = new(t)
			local run = begins(w)
			pops(w, w.p, 0, 1, 0, 1, 0, 1)
			w.h:Advance(8)
			expect(run.over).toBe(nil)
			expect(run.tries).toBe(1)
			expect(w:Told(w.p, "waves") ~= nil).toBe(true)
			expect(#w.given).toBe(0)
		end)

		it("copies whoever popped last, and everybody around gets one", function()
			local w = new(t)
			local q, far = w:Join(), w:Join()
			local run = begins(w)
			w:Go(q, run.x - 20, run.z)
			w:Go(far, run.x + 900, run.z)
			pops(w, w.p, 0, 1)
			expect(run.after).toBe(w.p.UserId)
			pops(w, q, 2)
			expect(run.after).toBe(q.UserId)
			expect(run.over).toBe(nil) -- what the first did is forgotten
			pops(w, q, 0, 1)
			w.h:Advance(4)
			expect(#w.given).toBe(2)
			expect(w:Told(far, "tangled")).toBe(nil)
		end)

		it("does not see who pops far away, and goes when nobody is there", function()
			local w = new(t)
			local run = begins(w)
			w:Go(w.p, run.x + 1500, run.z)
			pops(w, w.p, 0, 1, 2)
			expect(run.over).toBe(nil)
			expect(#run.queue).toBe(0)
			w.h:Advance(95)
			expect(w.h:System("Odd"):Now(w.p, WAY)).toBe(nil)
		end)

		it("trots after her and keeps its distance", function()
			local w = new(t)
			local run = begins(w)
			pops(w, w.p, 1)
			w:Go(w.p, run.x, run.z - 120)
			w.h:Advance(30)
			local far = math.abs(run.z - w.at[w.p].z)
			expect(far > 12 and far < 60).toBe(true)
		end)

		it("comes by itself, one for all who are there", function()
			local w = new(t)
			local q = w:Join()
			w:Ask()
			local a, b = w.h:System("Odd"):Now(w.p, WAY), w.h:System("Odd"):Now(q, WAY)
			expect((a ~= nil) ~= (b ~= nil)).toBe(true)
			w:Ask()
			local n = 0
			for _ in w.h:Client(q).global.Odd.copies do
				n += 1
			end
			expect(n).toBe(1)
		end)
	end)
end
