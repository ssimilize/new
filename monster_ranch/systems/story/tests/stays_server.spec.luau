-- What stays when the thing of the Baron is undone, as the server keeps it: a rope, a way below the quilt, a small thing of hers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Story", "Config")
	local C = Config.PLUSH
	local world = require("./World")(t)

	local function begin(land: string, step: number)
		local w, h = world()
		local p = h:Join()
		h:Call(p, "Story.Seen", { step = "mama" })
		w.stubs.Friends.Join(nil, p, { line = "budling", way = "test" })
		if step > 0 then
			w.Story:Turn(p, land, step)
		end
		local me = { w = w, h = h, p = p }
		function me.go(x: number, z: number)
			w.go(p, { x = x, z = z })
			h:Advance(1)
		end
		function me.be(size: number)
			w.Big:Grant(p, "friend")
			expect(w.Big:SetSize(p, "m_" .. p.UserId .. "_1", size, true)).toBe(true)
		end
		return me
	end
	local function kept(me: any): string
		local list = {}
		for name in me.w.Story:Land(me.p, "plush").done do
			if string.sub(name, 1, 5) == "keep_" then
				table.insert(list, name)
			end
		end
		return table.concat(list, " ")
	end

	describe("What stays, on the server", function()
		for _, land in { "toon", "plush" } do
			it("lends her the speed of a rope only where hers hangs: " .. land, function()
				local row = Config.SWINGS[land]
				local me = begin(land, row.step - 1)
				me.go(row.x, row.z)
				me.h:Reject(me.p, "Story.Do", { id = "swing" })
				expect(me.w.lent).toBe(nil)
				me.w.Story:Turn(me.p, land, row.step)
				me.h:Advance(1)
				me.h:Call(me.p, "Story.Do", { id = "swing" })
				expect(me.w.lent.p).toBe(me.p)
				me.go(row.x + 180, row.z)
				me.h:Reject(me.p, "Story.Do", { id = "swing" })
				me.go(row.x, row.z)
				me.be(2) -- a house on a rope
				me.h:Advance(1)
				me.h:Reject(me.p, "Story.Do", { id = "swing" })
			end)
		end

		it("opens the patch for a kitten at the loop, and puts her below the quilt a moment later", function()
			local me = begin("plush", 2)
			me.go(C.SLIDE.x, C.SLIDE.z)
			me.h:Reject(me.p, "Story.Do", { id = "slide" }) -- a visitor for whom the hole is still open
			me.w.Story:Turn(me.p, "plush", 3)
			me.go(C.SLIDE.x + 60, C.SLIDE.z)
			me.h:Reject(me.p, "Story.Do", { id = "slide" })
			me.go(C.SLIDE.x, C.SLIDE.z)
			me.h:Call(me.p, "Story.Do", { id = "slide" })
			expect(me.h:LastEvent(me.p, "Story.Thread").payload.what).toBe("slide")
			expect(me.w.under).toBe(nil)
			me.h:Advance(2)
			expect(me.w.under).toBe(me.p)
			me.w.under = nil
			me.h:Advance(3)
			expect(me.w.under).toBe(nil) -- once
			me.h:Call(me.p, "Story.Do", { id = "slide" }) -- but as often as she likes
			me.h:Advance(2)
			expect(me.w.under).toBe(me.p)
		end)

		it("sews in who led her then, and never takes it out for another", function()
			local me = begin("plush", 0)
			me.go(C.HOLE.x, C.HOLE.z)
			expect(kept(me)).toBe("")
			me.w.Story:Turn(me.p, "plush", 3)
			me.h:Advance(2)
			expect(kept(me)).toBe("keep_budling")
			me.w.friends[me.p][1].line = "staticat"
			me.go(0, 0)
			me.go(C.HOLE.x, C.HOLE.z)
			me.h:Advance(2)
			expect(kept(me)).toBe("keep_budling")
		end)
	end)
end
