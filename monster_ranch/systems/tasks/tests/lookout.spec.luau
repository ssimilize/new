-- The look-out: real things only, spread around, found one after the other, and as a hill.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Pick = t.Shared("Tasks", "Kinds.LookOut")
	local PLACE = { x = 0, z = 0 }

	describe("What one finds", function()
		it("is spread around, never too near, and a mix", function()
			local all = {}
			for i = 1, 60 do
				local a = i * 0.7
				local far = 40 + i * 14
				table.insert(all, {
					id = "s" .. i,
					kind = if i % 3 == 0 then "task" elseif i % 3 == 1 then "wild" else "hole",
					icon = "paw",
					x = math.sin(a) * far,
					z = math.cos(a) * far,
					up = 0,
				})
			end
			for seed = 1, 20 do
				local list, kinds = Pick.pick(seed, PLACE, all), {}
				expect(#list).toBe(Pick.SIGHTS)
				for i, one in list do
					kinds[one.kind] = true
					expect(math.sqrt(one.x ^ 2 + one.z ^ 2) >= Pick.NEAR).toBe(true)
					for j = i + 1, #list do
						local a = Pick.angle(PLACE, one) - Pick.angle(PLACE, list[j])
						expect(math.abs((a + math.pi) % (2 * math.pi) - math.pi) >= Pick.APART).toBe(true)
					end
				end
				expect({ kinds.task, kinds.wild, kinds.hole }).toEqual({ true, true, true })
			end
			expect(Pick.pick(1, PLACE, all)).toEqual(Pick.pick(1, PLACE, all))
		end)
	end)

	describe("On the painted feet", function()
		it("finds three things that are really there, and pays", function()
			local w = World.new()
			local p = w:Join(8)
			w:Go(p, -418, -376)
			w:Size(p, 2)
			expect(w.h:Call(p, "Tasks.Begin", { task = "street_look" }).fit).toBe("short")
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("low")
			w:Size(p, 3)
			w.h:Advance(1)
			expect(w.h:Call(p, "Tasks.Begin", { task = "street_look" }).fit).toBe("fits")
			for n = 1, 3 do
				w.h:Advance(2.6)
				local hint = w.Tasks:Hint(p)
				expect(hint.n).toBe(n)
				w.h:Call(p, "Tasks.Act", { task = "street_look", what = "find", n = n })
			end
			expect(w.paid.star).toBe(25)
			expect(w.taken[p]).toBeNil()
			expect(w:State("street_look").till).toBe(false) -- the next one can stand there at once
		end)

		it("does not believe who finds the same twice, what is not there, or everything at once", function()
			local w = World.new()
			local p = w:Join(8)
			w:Go(p, -418, -376)
			w:Size(p, 3)
			w.h:Call(p, "Tasks.Begin", { task = "street_look" })
			w.h:Advance(1)
			expect(w.h:Reject(p, "Tasks.Act", { task = "street_look", what = "find", n = 1 })).toBe(
				"Slow down a little."
			)
			w.h:Advance(1.6)
			local function find(n)
				return { task = "street_look", what = "find", n = n }
			end
			w.h:Call(p, "Tasks.Act", find(1))
			expect(w.h:Reject(p, "Tasks.Act", find(2))).toBe("Slow down a little.")
			w.h:Advance(1)
			expect(w.h:Reject(p, "Tasks.Act", find(1))).toBe("Not just now.")
			expect(w.h:Reject(p, "Tasks.Act", find(40))).toBe("Not just now.")
			expect(w.paid.star).toBe(0)
			w:Size(p, 1)
			w.h:Advance(1)
			expect(w.h:Session(p, "Tasks").now).toBe(false)
			expect(w.taken[p]).toBeNil()
		end)
	end)
end
