-- The brush as thin as a match: three widths of a line, each with the body it wants, and eight lights for the fox.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").PAINTED
	local world = require("./World")(t)

	local function begin()
		local w, h = world()
		local p = h:Join()
		h:Call(p, "Story.Seen", { step = "mama" })
		w.Big:Grant(p, "friend")
		local me = { w = w, h = h, p = p }
		function me.be(size: number)
			w.Big:SetSize(p, "m_" .. p.UserId .. "_1", size)
		end
		function me.go(at: any)
			w.go(p, at)
			h:Advance(0.5)
		end
		function me.wet()
			me.go(C.PAN)
			me.go({ x = C.PAN.x + 60, z = C.PAN.z - 30 })
		end
		-- Around the head from the front, so many twelfths.
		function me.round(cells: number)
			for i = 0, cells * 2 do
				local a = i / 24 * 2 * math.pi
				me.go({ x = C.RING.x - math.cos(a) * C.RING.r, z = C.RING.z + math.sin(a) * C.RING.r })
			end
		end
		function me.line(n: number, back: boolean?)
			local line = C.LINES[n]
			me.go(line[if back then 2 else 1])
			me.go(line[if back then 1 else 2])
		end
		function me.land()
			return w.Story:Land(p, "painted")
		end
		function me.painted()
			me.wet()
			me.be(2)
			me.round(11)
			me.be(1)
			for n in C.LINES do
				me.line(n, n % 2 == 0)
			end
			me.be(0)
			for id, at in C.EYES do
				me.go(at)
				h:Advance(1)
				h:Call(p, "Story.Do", { id = id })
			end
		end
		return me
	end

	describe("Painted", function()
		it("paints nothing without paint, and nothing with a line that is too thin", function()
			local me = begin()
			me.be(2)
			me.round(12)
			expect(me.land().done.mane).toBe(nil)
			me.wet()
			me.be(1)
			me.round(12)
			expect(me.land().done.mane).toBe(nil)
		end)

		it(
			"has the mane as a house: most of the way round is enough, and she sees each piece of it",
			function()
				local me = begin()
				me.wet()
				expect(me.h:LastEvent(me.p, "Story.Paint").payload.wet > 80).toBe(true)
				me.be(2)
				me.round(5)
				expect(me.land().done.mane).toBe(nil)
				expect(me.h:LastEvent(me.p, "Story.Paint").payload.down["3"]).toBe(true)
				me.round(11)
				expect(me.land().done.mane).toBe(true)
			end
		)

		it("dries: then she goes to the pan once more, and what is done stays done", function()
			local me = begin()
			me.wet()
			me.be(2)
			me.round(11)
			me.h:Advance(C.WET + 1)
			me.be(1)
			me.line(1)
			expect(me.land().done.line1).toBe(nil)
			me.wet()
			me.line(1)
			expect(me.land().done.line1 and me.land().done.mane).toBe(true)
		end)

		it(
			"wants the whiskers as a horse, from one end to the other, and the eyes last, as a kitten",
			function()
				local me = begin()
				me.wet()
				me.be(2)
				me.round(11)
				me.line(2)
				expect(me.land().done.line2).toBe(nil) -- too thick
				me.go(C.CHIN) -- not back along the whisker: as a horse that would be it
				me.be(1)
				me.go(C.LINES[2][1])
				me.h:Advance(C.QUICK + 1)
				me.go(C.LINES[5][2])
				expect(me.land().done.line2).toBe(nil)
				me.line(2, true)
				expect(me.land().done.line2).toBe(true)
				me.be(0)
				me.go(C.EYES.eye1)
				me.h:Reject(me.p, "Story.Do", { id = "eye1" })
			end
		)

		it("is told to the end: he sneezes eight lights, and with them the brush is a brush again", function()
			local me = begin()
			local w, h, p = me.w, me.h, me.p
			me.painted()
			expect(me.land().step).toBe(1)
			expect(w.Big:Size("s_snuff", p) .. " " .. w.Big:Size("s_brush", p)).toBe("3 0")
			me.be(0)
			me.go(C.CHIN)
			h:Advance(1)
			h:Call(p, "Story.Do", { id = "snuff" })
			expect(w.Big:Size("s_snuff", p)).toBe(0)
			me.go(C.BRUSH)
			h:Advance(1)
			h:Call(p, "Story.Do", { id = "brush" })
			expect(me.land().step).toBe(2)
			expect(w.Story:Sewn(p, "painted", "baron")).toBe(true)
			h:Advance(120)
			expect(w.Big:Size("s_snuff", p) .. " " .. w.Big:Size("s_brush", p)).toBe("0 3")
			expect(w.Big:Pool(p)).toBe(3)
		end)
	end)
end
