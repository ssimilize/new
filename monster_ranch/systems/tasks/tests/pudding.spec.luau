-- The pudding: small one moves nothing, large one breaks through, and by turns all three sweets come over the rim.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Pudding")
	local ID = "pudding_pond"

	local function start(lights: number, size: number)
		local w = World.new()
		local p, place = w:Join(lights), w.Tasks:Place(ID)
		w:Go(p, place.x, place.z + 36)
		w:Size(p, size)
		w.h:Advance(1)
		return w, p, place
	end

	describe("The pudding", function()
		it("is another one each time, with sweets that lie free and always a way out", function()
			local seen, n = {}, 0
			for seed = 1, 80 do
				local plan = Plan.make(seed)
				local words = #plan.holes .. plan.line
				for _, sweet in plan.sweets do
					words ..= sweet.kind
					for _, hole in plan.holes do
						local far = math.sqrt((sweet.x - hole.x) ^ 2 + (sweet.z - hole.z) ^ 2)
						expect(far > Plan.HOLE + 1).toBe(true)
					end
					local _, _, blocked = Plan.lane(sweet, plan.holes)
					expect(blocked).toBe(false)
				end
				n += if seen[words] then 0 else 1
				seen[words] = true
			end
			expect(n > 30).toBe(true)
		end)

		it("rolls slower and slower, and stops", function()
			local sweet = { x = 0, z = 0, vx = Plan.shove("cherry", 1), vz = 0, since = 0 }
			local last = 0
			for step = 1, 60 do
				local x = Plan.at(sweet, step * 0.1)
				expect(x >= last).toBe(true)
				last = x
			end
			expect(select(3, Plan.at(sweet, 6))).toBe(0)
			expect(last > 10 and last < 20).toBe(true)
			expect(Plan.shove("nut", 1) < Plan.shove("cherry", 1)).toBe(true)
			expect(Plan.shove("cherry", 1) < Plan.shove("marsh", 1)).toBe(true)
			expect(Plan.shove("marsh", 0)).toBe(0)
		end)

		it("is emptied with one light by who is small in time", function()
			local w, p = start(1, 0)
			w:Play(p, ID, 90)
			expect(w.paid.star).toBe(100)
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w.h:LastEvent(p, "Tasks.Oops")).toBeNil() -- it never broke
		end)

		it("breaks under whoever stays large, and heals under a kitten", function()
			local w, p, place = start(3, 0)
			local before = w:State(ID).now.broke
			w:Go(p, place.x + 25, place.z)
			w.h:Advance(20)
			expect(w:State(ID).now.broke).toBe(before)
			w:Size(p, 1)
			w.h:Advance(Plan.LASTS[1] - 0.5)
			w:Size(p, 0)
			w.h:Advance(Plan.HEALS + 0.3)
			w:Size(p, 1)
			w.h:Advance(Plan.LASTS[1] - 0.5)
			expect(w:State(ID).now.broke).toBe(before)
			w.h:Advance(1)
			expect(w:State(ID).now.broke).toBe(before + 1)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("dip")
		end)

		it("gives back what fell into a hole, in the middle where no hole is", function()
			local w, _, place = start(1, 0)
			local now = w:State(ID).now
			now.holes = { { x = 20, z = 0, id = 90 }, { x = 0, z = 4, id = 91 } }
			local sweet = now.sweets[1]
			sweet.x, sweet.z, sweet.vx, sweet.vz = 20, 0, 0, 0
			w.h:Advance(0.5)
			sweet = w:State(ID).now.sweets[1]
			expect(sweet.dips).toBe(1)
			expect(sweet.x * sweet.x + sweet.z * sweet.z < 26 * 26).toBe(true)
			expect((sweet.x - 0) ^ 2 + (sweet.z - 4) ^ 2 > Plan.HOLE ^ 2).toBe(true)
			expect(place.id).toBe(ID)
		end)

		it("pays nobody who only stood at the rim, and is whole again when all have gone", function()
			local w, p, place = start(1, 0)
			local idle = w:Join(1)
			w:Go(idle, place.x + 45, place.z)
			w:Play(p, ID, 90)
			expect(w.paid.star).toBe(100)
			local other = World.new()
			local q = other:Join(3)
			other:Go(q, place.x + 25, place.z)
			other:Size(q, 1)
			other.h:Advance(3)
			local seed = other:State(ID).seed
			other:Go(q, place.x - 900, place.z)
			other.h:Advance(1)
			expect(other:State(ID).seed ~= seed).toBe(true)
		end)
	end)
end
