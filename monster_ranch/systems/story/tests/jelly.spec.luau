-- The sea in a bathtub: a duck, a cherry, a tub, in any order; and what happens with an open hole.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").JELLY
	local world = require("./World")(t)

	local function begin()
		local w, h = world()
		local p = h:Join()
		h:Call(p, "Story.Seen", { step = "mama" })
		w.Big:Grant(p, "friend")
		local me = { w = w, h = h, p = p }
		function me.go(at: any, y: number?)
			w.go(p, at)
			w.at[p].y = y or 0
			h:Advance(0.5)
		end
		-- In steps of so many studs a second.
		function me.ride(from: any, to: any, speed: number)
			local dx, dz = to.x - from.x, to.z - from.z
			local count = math.ceil(math.sqrt(dx * dx + dz * dz) / (speed * 0.5))
			for i = 1, count do
				me.go({ x = from.x + dx * i / count, z = from.z + dz * i / count })
			end
		end
		function me.ask(id: string)
			h:Advance(1)
			h:Call(p, "Story.Do", { id = id })
		end
		function me.no(id: string)
			h:Advance(1)
			h:Reject(p, "Story.Do", { id = id })
		end
		function me.size(key: string, size: number): any
			h:Advance(1)
			return h:Invoke(p, "Big.Size", { key = key, size = size }).ok
		end
		function me.land()
			return w.Story:Land(p, "jelly")
		end
		function me.heard(): string
			local last = h:LastEvent(p, "Story.Sea")
			return last and last.payload.what .. last.payload.n or "nothing"
		end
		function me.hat()
			me.go(C.HAT, C.HAT.up)
			me.ask("hat")
		end
		function me.plug()
			me.go(C.HOLE)
			expect(me.size("s_plug", 2)).toBe(true)
		end
		function me.carry()
			me.go(C.TUB)
			me.ask("tub")
			me.ride(C.TUB, C.HOLE, 30)
		end
		return me
	end

	describe("Jelly", function()
		it("gives the duck away only to who stands on her hat", function()
			local me = begin()
			me.go(C.DUCK)
			expect(me.size("s_duck", 2)).toBe(false)
			me.go(C.HAT, 3) -- below it
			me.no("hat")
			me.hat()
			expect(me.land().done.hat).toBe(true)
			me.go(C.DUCK)
			expect(me.size("s_duck", 0)).toBe(true)
		end)

		it("has a hole that only a house fits, and that costs nothing", function()
			local me = begin()
			local free = me.w.Big:Free(me.p)
			me.go(C.HOLE)
			expect(me.size("s_plug", 1)).toBe(true)
			expect(me.land().done.plug).toBe(nil)
			expect(me.size("s_plug", 0)).toBe(true)
			expect(me.size("s_plug", 2)).toBe(true)
			expect(me.land().done.plug).toBe(true)
			expect(me.w.Big:Free(me.p)).toBe(free)
			expect(me.w.Big:Size("s_plug", me.p)).toBe(2)
			expect(me.size("s_plug", 0)).toBe(false) -- it stays there
		end)

		it("slops over when one gallops, and stands on the bank again after three waves", function()
			local me = begin()
			me.no("tub") -- not from here
			me.go(C.TUB)
			me.ask("tub")
			expect(me.heard()).toBe("held0")
			me.no("tub")
			me.ride(C.TUB, { x = C.TUB.x + 55, z = C.TUB.z + 10 }, 56)
			expect(me.heard()).toBe("slop2")
			me.ride(C.HOLE, C.TUB, 56)
			expect(me.heard()).toBe("spilt0")
			expect(me.land().done.tub).toBe(nil)
			me.carry()
			expect(me.heard()).toBe("down0")
			expect(me.land().done.tub).toBe(true)
		end)

		it("fills the bay with what was in the duck", function()
			local me = begin()
			me.plug()
			me.carry()
			me.ask("pour") -- with her own three it is a pool, no sea
			expect(me.w.Big:Size("s_tub", me.p)).toBe(2)
			expect(me.land().step).toBe(0)
			me.hat()
			me.go(C.DUCK)
			expect(me.size("s_duck", 0)).toBe(true)
			me.go(C.HOLE)
			me.ask("pour")
			expect(me.land().step).toBe(1)
			expect(me.w.Story:Sewn(me.p, "jelly", "baron")).toBe(true)
			me.h:Advance(100) -- for good
			expect(me.w.Big:Size("s_tub", me.p)).toBe(3)
			expect(me.w.Big:Size("s_duck", me.p)).toBe(0)
			me.no("pour")
		end)

		it("runs out again when the hole is open, and nothing is lost", function()
			local me = begin()
			me.carry()
			me.hat()
			me.go(C.DUCK)
			expect(me.size("s_duck", 0)).toBe(true)
			me.go(C.HOLE)
			me.ask("pour")
			expect(me.heard()).toBe("drain0")
			expect(me.land().step).toBe(0)
			me.h:Advance(C.DRAINS + 1)
			expect(me.w.Big:Size("s_tub", me.p)).toBe(0)
			me.plug() -- her own lights, or those of the sea
			me.h:Advance(1)
			me.ask("pour")
			expect(me.land().step).toBe(1)
		end)
	end)
end
