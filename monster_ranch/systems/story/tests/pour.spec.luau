-- All her light into the first new friend, and Mama onto its head: by the real big, friends and story.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function world()
		local w = require("./Stage")()
		local stubs = { Mount = w.stubs.Mount, Bag = {} }
		w.h = t.TestKernel.new({ systems = { "big", "land", "friends", "story" }, stubs = stubs })
		w.p = w.h:Join()
		local Friends = w.h:System("Friends")
		w.lead = function()
			return Friends:Lead(w.p)
		end
		w.size = function(n)
			return w.h:System("Big"):Size("m_" .. w.p.UserId .. "_" .. n)
		end
		w.h:Call(w.p, "Story.Seen", { step = "mama" })
		Friends:Join(w.p, { line = "budling", stuff = "ink", way = "giveBack" })
		w.busy[w.p] = nil
		w.h:Advance(1)
		w.open = function()
			w.h:Session(w.p, "Story").pour = true -- as when the one on the bridge has just come along
		end
		return w
	end

	describe("The sentence of the game", function()
		it(
			"Mama is a house, then it is the friend, and she a kitten; when it cannot hold it she leads again",
			function()
				local w = world()
				local h, p = w.h, w.p
				w.open()
				expect(h:System("Big"):Pool(p)).toBe(3)
				expect(h:Call(p, "Big.Size", { key = "m_" .. p.UserId .. "_1", size = 2 })).toBeTruthy()
				expect(w.size(1)).toBe(2)
				h:Advance(1)
				expect(h:Call(p, "Story.Pour")).toBeTruthy()
				expect(w.lead()).toBe("m2")
				expect(w.size(1)).toBe(0)
				expect(w.size(2)).toBe(2)
				h:Advance(1.2)
				h:Reject(p, "Story.Pour") -- once
				h:System("Big"):SetSize(p, "m_" .. p.UserId .. "_2", 1)
				h:Advance(5)
				expect(w.lead()).toBe("m2") -- a tap on a size is a size, not another monster under her
				h:System("Big"):SetSize(p, "m_" .. p.UserId .. "_2", 0)
				h:Advance(6)
				expect(w.lead()).toBe("m2") -- she still plays with it
				w.busy[p] = "ring"
				h:Advance(6)
				expect(w.lead()).toBe("m2")
				w.busy[p] = nil
				h:Advance(1)
				expect(w.lead()).toBe("m1")
				expect(h:Section(p, "Story").poured).toBe(true)
				expect(h:System("Big"):Free(p)).toBe(3)
			end
		)

		it("never begins by itself with a friend from elsewhere, nor after her first mouse hole", function()
			local w = world()
			local h, p = w.h, w.p
			expect(h:Session(p, "Story").pour).toBeNil()
			h:Reject(p, "Story.Pour")
			w.open()
			h:Section(p, "Story").seen.hole = true
			h:Advance(1.2)
			h:Reject(p, "Story.Pour")
			expect(w.lead()).toBe("m1")
		end)

		it("gives nothing without a friend, and leaves alone whoever has said herself who leads", function()
			local w = world()
			local h, p = w.h, w.p
			w.open()
			w.busy[p] = "ring"
			h:Reject(p, "Story.Pour")
			w.busy[p] = nil
			h:Advance(1.2)
			expect(h:Call(p, "Story.Pour")).toBeTruthy()
			h:System("Friends"):Order(p, { "m2" })
			h:System("Big"):SetSize(p, "m_" .. p.UserId .. "_2", 1)
			h:Advance(11)
			expect(w.lead()).toBe("m2")
			expect(h:Section(p, "Story").poured).toBe(true)
		end)
	end)
end
