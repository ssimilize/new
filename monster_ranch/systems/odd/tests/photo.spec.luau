-- Way 28, the stranger in your photo: the same bodies in the same places, and the third picture of a land has one in any case.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local new = require("./World")
	local WAY = "photo"

	local function snap(w, player)
		w.h:Advance(2)
		local answer = w.h:Invoke(player or w.p, "Odd.Snap", {})
		expect({ answer.ok, table.concat(t.warnings, " | ") }).toEqual({ true, "" })
		return answer.data
	end

	describe("The stranger in your photo", function()
		it("is on the first picture when the way is open, and the phone knows it before", function()
			local w = new(t)
			w.h:Advance(2)
			expect(w.h:Client(w.p).session.Odd.photo.comes.line).toBe("boolet")
			w:Size(w.p, 1)
			expect(snap(w).stranger).toBe(true)
			local mine = w.h:Client(w.p).profile.Odd.photo
			expect(mine.size).toBe(1)
			expect(mine.line).toBe("boolet")
			expect(#w.given).toBe(0)
		end)

		it("comes with the third picture of a land, however few friends she has", function()
			local w = new(t)
			w.friends = 2
			expect(snap(w).stranger).toBe(false)
			w.land = "plush"
			expect(snap(w).stranger).toBe(false)
			w.land = "toon"
			expect(snap(w).stranger).toBe(false)
			expect(snap(w).stranger).toBe(true)
		end)

		it("the same picture again, and it is beside her", function()
			local w = new(t)
			w:Size(w.p, 2)
			snap(w)
			w:Go(w.p, 6, 4)
			snap(w)
			expect(w:Told(w.p, "beside").line).toBe("boolet")
			w.h:Advance(4)
			expect(#w.given).toBe(1)
			expect(w.given[1].way).toBe(WAY)
			expect(w.h:Client(w.p).profile.Odd.photo).toBe(false)
			expect(snap(w).stranger).toBe(false) -- the way rests
		end)

		it("another size, place or friend is a wrong picture, and nothing is lost", function()
			local w = new(t)
			w.out[w.p] = { { id = "f2", key = "m_x_2", x = 10, z = 0, size = 0 } }
			w:Size(w.p, 1)
			snap(w)
			w:Size(w.p, 2)
			snap(w)
			expect(w:Told(w.p, "miss").right).toBe(3)
			w:Size(w.p, 1)
			w.out[w.p] = {}
			snap(w)
			expect(w:Told(w.p, "miss").right).toBe(3)
			w:Go(w.p, 90, 0)
			snap(w)
			expect(w:Told(w.p, "miss").right).toBe(2)
			expect(w.h:Section(w.p, "Odd").photo.tries).toBe(3)
			expect(#w.given).toBe(0)
			w:Go(w.p, 0, 0)
			w.out[w.p] = { { id = "f2", key = "m_x_2", x = 12, z = 3, size = 0 } }
			snap(w)
			w.h:Advance(4)
			expect(#w.given).toBe(1)
		end)

		it("the hour counts at first, and no longer after two wrong pictures", function()
			local w = new(t)
			snap(w)
			w.hour = 18
			snap(w)
			snap(w)
			expect(w:Told(w.p, "miss").right).toBe(3)
			expect(#w.given).toBe(0)
			snap(w)
			w.h:Advance(4)
			expect(#w.given).toBe(1)
		end)

		it("everybody in the picture gets one, nobody far away", function()
			local w = new(t)
			local q, far = w:Join(), w:Join()
			w:Go(q, 20, 0)
			w:Go(far, 200, 0)
			snap(w)
			snap(w)
			w.h:Advance(4)
			expect(#w.given).toBe(2)
			for _, one in w.given do
				expect(one.player ~= far).toBe(true)
			end
		end)

		it("waits over night in her save", function()
			local w = new(t)
			snap(w)
			local at = w.at[w.p]
			w.at[w.p] = nil
			local p = w.h:Rejoin(w.p, 9 * 3600)
			w.at[p] = at
			snap(w, p)
			w.h:Advance(4)
			expect(#w.given).toBe(1)
		end)

		it("a picture of another land changes nothing", function()
			local w = new(t)
			snap(w)
			w.land = "jelly"
			expect(snap(w).stranger).toBe(false)
			expect(w.h:Section(w.p, "Odd").photo.tries).toBe(0)
		end)
	end)
end
