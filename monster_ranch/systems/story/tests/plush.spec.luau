-- The hole that has to be sewn: a thread, a cat, a star around six posts, and three pulls.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").PLUSH
	local Rules = t.Shared("Story", "Rules")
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
		function me.ask(id: string)
			h:Advance(1)
			h:Call(p, "Story.Do", { id = id })
		end
		function me.no(id: string)
			h:Advance(1)
			h:Reject(p, "Story.Do", { id = id })
		end
		function me.land()
			return w.Story:Land(p, "plush")
		end
		function me.heard(): string
			local last = h:LastEvent(p, "Story.Thread")
			return last and last.payload.what .. last.payload.n or "nothing"
		end
		function me.brings()
			me.be(1)
			me.go(C.END)
			me.ask("thread")
			for n = 1, 3 do
				me.be(1)
				me.go(C.TEARS[n])
				me.be(0)
				h:Advance(3.5)
			end
			me.go(C.HOLE)
		end
		function me.sews(order: { number })
			for _, n in order do
				me.go(C.POSTS[n])
			end
		end
		return me
	end

	describe("Plush", function()
		it("lets her bring the ball: under each paw as a kitten", function()
			local me = begin()
			me.be(1)
			me.go(C.HOLE)
			expect(me.land().step).toBe(0) -- without the thread nothing comes along
			me.go(C.END)
			me.ask("thread")
			expect(me.heard()).toBe("held0")
			me.no("thread")
			me.go(C.TEARS[2]) -- the second one sleeps as long as the first was not there
			expect(me.heard()).toBe("held0")
			me.go(C.TEARS[1])
			expect(me.heard()).toBe("up1")
			me.be(0)
			me.h:Advance(3)
			expect(me.heard()).toBe("miss1")
			expect(me.land().done.tear1).toBe(true)
		end)

		it("catches a horse, then the end lies there, and there is more time", function()
			local me = begin()
			me.be(1)
			me.go(C.END)
			me.ask("thread")
			me.go(C.TEARS[1])
			me.h:Advance(3)
			expect(me.heard()).toBe("catch1")
			expect(me.land().done.tear1).toBe(nil)
			me.ask("thread") -- pulled out of her paws, right here
			me.h:Advance(0.5)
			expect(me.heard()).toBe("up1")
			me.h:Advance(2)
			me.be(0)
			me.h:Advance(1.5)
			expect(me.heard()).toBe("miss1")
		end)

		it(
			"keeps the thread over the border for a moment, and says so when it has slipped out of her hand",
			function()
				local me = begin()
				local elsewhere = { x = 0, z = 0 }
				me.be(1)
				me.go(C.END)
				me.ask("thread")
				me.go(elsewhere)
				me.h:Advance(3)
				me.go(C.TEARS[1])
				expect(me.heard()).toBe("up1")
				me.h:Advance(3)
				expect(me.heard()).toBe("catch1")
				me.go(elsewhere)
				me.h:Advance(9)
				expect(me.heard()).toBe("spilt0")
				me.go(C.TEARS[1])
				me.no("thread") -- it lies where it was at the beginning
				me.go(C.END)
				me.ask("thread")
				expect(me.heard()).toBe("held0")
			end
		)

		it("catches whoever runs away from the paw", function()
			local me = begin()
			me.be(1)
			me.go(C.END)
			me.ask("thread")
			me.go(C.TEARS[1])
			me.be(0)
			me.go(C.TEARS[2])
			me.h:Advance(3)
			expect(me.heard()).toBe("catch1")
			me.no("thread")
			me.go(C.TEARS[1])
			me.ask("thread")
		end)

		it("is a star of six stitches, in any order; a wrong one undoes itself", function()
			expect(Rules.seam(1, 3) .. " " .. Rules.seam(3, 1) .. " " .. Rules.seam(6, 2)).toBe("1 1 6")
			expect(Rules.seam(1, 2)).toBe(nil)
			expect(Rules.seam(1, 4)).toBe(nil)
			local me = begin()
			me.brings()
			expect(me.land().step).toBe(1)
			me.sews({ 1, 3 })
			expect(me.land().done.seam1).toBe(nil) -- with what?
			me.go(C.NEEDLE)
			me.ask("needle")
			me.sews({ 1, 3, 5, 1 })
			expect(me.land().done.seam1 and me.land().done.seam3 and me.land().done.seam5).toBe(true)
			me.sews({ 2 })
			expect(me.heard()).toBe("plip2")
			me.sews({ 6, 4 })
			expect(me.land().step).toBe(1)
			me.sews({ 2 })
			expect(me.land().step).toBe(2)
		end)

		it("is pulled shut by a horse, a house and a hill, and the ball is a ball for a cat", function()
			local me = begin()
			local w, h, p = me.w, me.h, me.p
			me.brings()
			me.go(C.NEEDLE)
			me.ask("needle")
			me.sews({ 1, 3, 5, 1, 2, 4, 6, 2 })
			expect(me.land().step).toBe(2)
			me.go(C.BALL)
			me.no("ball")
			me.go(C.LOOP)
			me.be(2)
			me.no("pull")
			me.be(1)
			me.ask("pull")
			me.no("pull")
			me.be(2)
			me.ask("pull")
			me.no("pull")
			me.go(C.BALL)
			me.ask("ball")
			expect(w.Big:Size("s_ball", p)).toBe(0)
			me.be(3)
			me.go(C.LOOP)
			me.ask("pull")
			expect(me.land().step).toBe(3)
			expect(w.Story:Sewn(p, "plush", "baron")).toBe(true)
			h:Advance(120)
			expect(w.Big:Size("s_ball", p) .. " " .. w.Big:Size("s_star", p)).toBe("0 3")
			expect(w.Big:Pool(p)).toBe(3)
		end)
	end)
end
