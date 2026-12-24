-- Way 9, the shadow without an owner: evening, the right size at the right place, three times, and nobody else's size will do.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local new = require("./World")
	local WAY = "shadow"
	local Rules = t.Shared("Odd", "Rules")

	local function lies(w)
		w.hour = 18
		expect(w.h:System("Odd"):Begin(w.p, WAY)).toBe(true)
		return w.h:System("Odd"):Now(w.p, WAY)
	end

	-- She steps to its feet in this size and stays so long.
	local function stands(w, run, size, seconds, player)
		w:Go(player or w.p, run.x + 1, run.z)
		w:Size(player or w.p, size)
		w:Live(seconds)
	end

	describe("The shadow without an owner", function()
		it("lies there only when the sun is low", function()
			local w = new(t)
			w.hour = 12
			w:Ask()
			expect(w.h:System("Odd"):Now(w.p, WAY)).toBe(nil)
			w.hour = 17.5
			w:Ask()
			expect(w.h:System("Odd"):Now(w.p, WAY) ~= nil).toBe(true)
		end)

		it("falls away from the sun and is never as small as a kitten at first", function()
			for luck = 0, 0.99, 0.09 do
				local sizes = Rules.sizes(luck)
				expect(sizes[1] ~= 0).toBe(true)
				table.sort(sizes)
				expect(sizes).toEqual({ 0, 1, 2 })
			end
			local w = new(t)
			expect(lies(w).side).toBe(1)
			local v = new(t)
			v.hour = 7
			v.h:System("Odd"):Begin(v.p, WAY)
			expect(v.h:System("Odd"):Now(v.p, WAY).side).toBe(-1)
		end)

		it("covered three times in its three sizes it stands up, as large as it was", function()
			local w = new(t)
			local run = lies(w)
			for step = 1, 3 do
				expect(run.step).toBe(step)
				stands(w, run, run.sizes[step], 3.6)
			end
			local news = w:Told(w.p, "stands")
			expect(news.line).toBe("nullkit")
			expect(news.size).toBe(run.sizes[3])
			w.h:Advance(4)
			expect(#w.given).toBe(1)
			expect(w.given[1].size).toBe(run.sizes[3])
			expect(next(w.h:Client(w.p).global.Odd.shades)).toBe(nil)
		end)

		it("does not count when she comes for a moment", function()
			local w = new(t)
			local run = lies(w)
			stands(w, run, run.sizes[1], 2)
			expect(run.fit ~= false).toBe(true)
			w:Go(w.p, run.x + 60, run.z)
			w.h:Advance(1)
			expect(run.fit).toBe(false)
			stands(w, run, run.sizes[1], 2)
			expect(run.step).toBe(1)
		end)

		it("shrugs and slides on when an ear sticks out; after four times it lies still", function()
			local w = new(t)
			local run = lies(w)
			local wrong = (run.sizes[1] + 1) % 3
			local x, z = run.x, run.z
			stands(w, run, wrong, 3)
			expect(w:Told(w.p, "shrug") ~= nil).toBe(true)
			expect(run.x ~= x or run.z ~= z).toBe(true)
			expect((run.x - x) ^ 2 + (run.z - z) ^ 2 < 17 ^ 2).toBe(true)
			for _ = 1, 3 do
				stands(w, run, wrong, 3.4)
			end
			expect(run.tries).toBe(4)
			x, z = run.x, run.z
			stands(w, run, wrong, 3.4)
			expect({ run.x, run.z }).toEqual({ x, z })
			stands(w, run, run.sizes[1], 3.6)
			expect(run.step).toBe(2)
		end)

		it("has two heads for two, and gives both of them one", function()
			local w = new(t)
			local q = w:Join()
			local run = lies(w)
			expect(run.heads).toBe(2)
			for step = 1, 3 do
				local size = run.sizes[step]
				w:Go(q, run.x + 60, run.z)
				stands(w, run, size, 3.6)
				expect(run.step).toBe(step) -- one is not enough
				w:Go(q, run.x - 1, run.z)
				w:Size(q, size)
				w:Live(3.6)
			end
			w.h:Advance(4)
			expect(#w.given).toBe(2)
		end)

		it("loses a head when one of the two leaves", function()
			local w = new(t)
			local q = w:Join()
			local run = lies(w)
			w:Leave(q)
			w.h:Advance(1)
			expect(run.heads).toBe(1)
			stands(w, run, run.sizes[1], 3.6)
			expect(run.step).toBe(2)
		end)

		it("goes home at night and remembers it; on the third evening it stays where it is", function()
			local w = new(t)
			lies(w)
			w.hour = 21
			w.h:Advance(1)
			expect(w.h:System("Odd"):Now(w.p, WAY)).toBe(nil)
			expect(w.h:Section(w.p, "Odd").evenings).toBe(1)
			lies(w)
			w.hour = 21
			w.h:Advance(1)
			local run = lies(w)
			expect(run.quiet).toBe(true)
			local x = run.x
			stands(w, run, (run.sizes[1] + 1) % 3, 3)
			expect(run.x).toBe(x)
		end)

		it("under its cap it waits all day, at one place", function()
			local w = new(t)
			w.hour = 6
			local at = w.caps[WAY](w.p, "toon")
			w.up = { id = WAY, land = "toon", x = at.x, z = at.z }
			w.hour = 12
			w.h:Advance(5)
			expect(w.caps[WAY](w.p, "toon")).toEqual(at)
		end)
	end)
end
