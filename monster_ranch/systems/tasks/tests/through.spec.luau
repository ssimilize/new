-- The holes that lead through: in here, out far away, and nobody jumps to the end.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local Fit = t.Shared("Tasks", "Fit")
	local Hole = t.Shared("Tasks", "Kinds.Hole")
	local Plan = t.Shared("Tasks", "Kinds.Through")
	local WAYS = { "under_the_dog", "zip", "under_candy" }

	local function inside(id, lights)
		local w = World.new()
		local p, place = w:Join(lights or 1), w.Tasks:Place(id)
		w:Go(p, place.x, place.z)
		w:Size(p, 0)
		w.h:Call(p, "Tasks.Begin", { task = id })
		local function go(ahead, right)
			w:Go(p, Fit.out(Hole.frame(place), right or 0, ahead))
			w.h:Advance(0.3)
		end
		return w, p, place, go
	end

	describe("A hole that leads through", function()
		it("breathes so that a kitten always gets through, and never stands open for good", function()
			for _, kind in { "belly", "lining", "straw" } do
				for fold = 1, #Plan.FOLDS do
					local clear, shut = 0, 0
					for step = 0, 99 do
						local time = step / 100 * Plan.BREATH
						clear += if Plan.clear(kind, fold, time) then 1 else 0
						shut += if Plan.lean(kind, fold, time) > Plan.SHUT then 1 else 0
					end
					expect({ kind, fold, clear > 20, shut > 25 }).toEqual({ kind, fold, true, true })
				end
			end
			expect(Plan.wide(0) > 7).toBe(true)
			expect(Plan.wide(1) < 1).toBe(true)
			for n = 0, #Plan.FOLDS do
				expect(Plan.fold(Plan.hollow(n))).toBeNil()
				expect(Plan.near(Plan.hollow(n) + 2)).toBe(Plan.hollow(n))
			end
		end)

		it("brings her out far from where she went in, in each of the three lands", function()
			for _, id in WAYS do
				local w, p, place = inside(id)
				expect(w.where[p].y).toBe(Config.UNDER)
				local seconds = w:Play(p, id, 60)
				expect({ id, seconds < 35 }).toEqual({ id, true })
				local at = w.where[p]
				expect(at.y > -20).toBe(true)
				local far = math.sqrt((at.x - place.x) ^ 2 + (at.z - place.z) ^ 2)
				expect({ id, far > 180 }).toEqual({ id, true })
				expect(w.paid.star).toBe(90)
				expect(#w.paid.sewn).toBe(1)
			end
		end)

		it("does not believe in a jump to the end", function()
			local w, p, _, go = inside("under_the_dog")
			go(Plan.END + 4)
			w.h:Advance(3)
			expect(w.paid.star).toBe(0)
			for n = 1, #Plan.FOLDS do
				go(Plan.hollow(n))
			end
			expect(w.paid.star).toBe(0)
			go(Plan.END + 4)
			expect(w.paid.star).toBe(90)
			expect(w.h:Session(p, "Tasks").now).toBe(false)
		end)

		it("gives something to eat to whoever takes along what lay in there", function()
			local w, p, _, go = inside("zip")
			local lost = w:State("zip").now.lost
			go(lost.z, lost.x)
			expect(w.h:Session(p, "Tasks").now.found).toBe(true)
			for n = 1, #Plan.FOLDS do
				go(Plan.hollow(n))
			end
			go(Plan.END + 4)
			expect(w.paid.treat).toBe(1)
		end)

		it("is tickled by a horse and coughs up a house", function()
			local w, p, _, go = inside("under_the_dog", 4)
			w:Size(p, 1)
			go(Plan.hollow(0))
			local tickled = w:State("under_the_dog").now.tickled
			expect(tickled > 0).toBe(true)
			w.h:Advance(1)
			expect(w:State("under_the_dog").now.tickled).toBe(tickled)
			w:Size(p, 2)
			w.h:Advance(0.5)
			expect(w.where[p].y > -20).toBe(true)
			expect(w.paid.star).toBe(0)
		end)
	end)
end
