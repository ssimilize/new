-- Copy the rocks: rows one can play with the lights one has, a wrong note costs nothing, and only the whole song pays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Copy")
	local ID = "three_rocks"

	local function begin(w, lights)
		local p = w:Join(lights)
		local place = w.Tasks:Place(ID)
		w:Go(p, place.x, place.z)
		w:Size(p, 1)
		expect(w.h:Call(p, "Tasks.Begin", { task = ID })).toEqual({})
		return p, function()
			return w.h:Session(p, "Tasks").now
		end
	end

	describe("Copy the rocks", function()
		it("has rows without the same note twice, and only bodies she can be", function()
			for seed = 1, 60 do
				for round = 1, #Plan.LONG do
					for top = 1, 2 do
						local last = 1
						for _, size in Plan.row(seed, round, top) do
							expect(size ~= last and size >= 0 and size <= top).toBe(true)
							last = size
						end
					end
				end
			end
			local n = Plan.note(1, 10, 10 + Plan.LEAD + Plan.BEAT[1] * 1.5)
			expect(n).toBe(2)
			expect(Plan.note(1, 10, Plan.over(1, 10) + 0.01)).toBe(0)
		end)

		it("is played with three lights, and with one", function()
			for _, lights in { 3, 1 } do
				local w = World.new()
				local p, now = begin(w, lights)
				expect(now().top).toBe(if lights == 3 then 2 else 1)
				w:Play(p, ID, 90)
				expect(now()).toBe(false)
				expect(w.paid.star).toBe(80)
			end
		end)

		it("sings it once more after a wrong note, and after none", function()
			local w = World.new()
			local p, now = begin(w, 3)
			w.h:Advance(Plan.LEAD + 0.5)
			w:Size(p, 0) -- in the middle of their song: nobody minds
			expect(now().step).toBe(0)
			w:Size(p, 1)
			w.h:Advance(Plan.over(1, 0) - Plan.LEAD)
			expect(now().mine).toBe(true)
			local want = Plan.row(now().seed, 1, 2)[1]
			w:Size(p, if want == 0 then 2 else 0)
			expect({ now().mine, now().step, now().round }).toEqual({ false, 0, 1 })
			expect(w.h:LastEvent(p, "Tasks.Oops") ~= nil).toBe(true)
			w.h:Advance(Plan.over(1, 0) + 0.4)
			expect(now().mine or now().step > 0).toBe(true)
			w.h:Advance(Plan.WAIT + 0.5)
			expect(now().mine).toBe(false)
			expect(w.paid.star).toBe(0)
		end)

		it("lets go of who walks away", function()
			local w = World.new()
			local p, now = begin(w, 3)
			w:Go(p, 0, 0)
			w.h:Advance(1)
			expect(now()).toBe(false)
			expect(w.paid.star).toBe(0)
		end)
	end)
end
