-- The sheep like snowflakes: out of the fur, three at a time; a softer pillow; the lights out of the bag; and counted.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").FLUFF
	local world = require("./World")(t)

	local function begin()
		local w, h = world()
		local p = h:Join()
		h:Call(p, "Story.Seen", { step = "mama" })
		w.Big:Grant(p, "friend")
		local me = { w = w, h = h, p = p }
		function me.be(size: number, place: string)
			w.Big:SetSize(me.p, "m_" .. p.UserId .. "_1", size)
			w.go(me.p, C.PLACES[place])
		end
		function me.ask(id: string)
			h:Advance(1)
			h:Call(me.p, "Story.Do", { id = id })
		end
		function me.no(id: string)
			h:Advance(1)
			h:Reject(me.p, "Story.Do", { id = id })
		end
		function me.land()
			return w.Story:Land(me.p, "fluff")
		end
		return me
	end

	describe("Fluff", function()
		it("gives three lambs to a kitten, and only three at a time", function()
			local me = begin()
			me.be(1, "ruff")
			me.no("ruff")
			me.be(0, "ruff")
			me.ask("ruff")
			me.be(0, "back")
			me.no("back") -- her back is full
			me.be(1, "pen") -- how she gets there is her own affair
			me.ask("pen")
			expect(me.land().done.ruff).toBe(true)
			me.no("pen")
			me.be(0, "ruff")
			me.no("ruff") -- there is nobody left in there
		end)

		it(
			"has them in the fur again when she rides out of the land with them, and tells her phone",
			function()
				local me = begin()
				me.be(0, "ruff")
				me.ask("ruff")
				expect(me.h:Client(me.p).session.Story.lambs).toBe("ruff")
				me.w.go(me.p, { x = 0, z = 0 })
				me.h:Advance(1.5)
				expect(me.h:Client(me.p).session.Story.lambs).toBe(nil)
				me.be(0, "pen")
				me.no("pen")
				me.be(0, "ruff")
				me.ask("ruff")
				me.be(0, "pen")
				me.ask("pen")
				expect(me.land().done.ruff).toBe(true)
			end
		)

		it("is told to the end in its order, and then the land has a heart more", function()
			local me = begin()
			me.be(2, "bag")
			me.no("pillow")
			for spot in C.SPOTS do
				me.be(0, spot)
				me.ask(spot)
				me.be(0, "pen")
				me.ask("pen")
			end
			expect(me.land().step).toBe(1)
			me.no("count")
			me.be(0, "bag")
			me.no("bag") -- he lies on it
			me.no("pillow") -- a kitten is no pillow for him
			me.be(2, "bag")
			me.ask("pillow")
			me.no("bag") -- a house has no fingers for that
			me.be(0, "bag")
			me.ask("bag")
			expect(me.w.Story:Hearts(me.p, "fluff")).toBe(0)
			me.be(0, "pen")
			me.ask("count")
			expect(me.land().step).toBe(4)
			expect(me.w.Story:Sewn(me.p, "fluff", "baron")).toBe(true)
			me.no("count")
		end)

		it("lets the lambs fall back into the fur when she goes away with them", function()
			local me = begin()
			me.be(0, "tail")
			me.ask("tail")
			me.p = me.h:Rejoin(me.p)
			me.h:Advance(1)
			me.be(0, "pen")
			me.no("pen")
			me.be(0, "tail")
			me.ask("tail")
		end)

		it("does nothing for the prompts of another land", function()
			local me = begin()
			me.be(0, "pen")
			me.no("mole")
			me.w.go(me.p, t.Shared("Story", "Config").TOON.PLACES.mole)
			me.no("pen")
		end)
	end)
end
