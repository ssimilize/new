-- The wrong-size picture on a phone, in the real game: one looks through the lens, walks about in the picture, and it lets go again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local Plan = t.Shared("Tasks", "Kinds.Picture")
	local FRAME = 1 / 30

	describe("The wrong-size picture on a phone", function()
		it("shows both outlines, turns them gold and clicks three times", function()
			local r, c, h, p = phone(1, 162, 144)
			r:Size(0)
			c:Advance(1, FRAME)
			r:Ask("brook_picture")
			c:Advance(1.5, FRAME)
			local view = r:View("brook_picture")
			expect(view.on).toBe(true)
			local eye = c.globals.workspace.CurrentCamera.CFrame.Position
			expect((eye - view.frame.Position).Magnitude < 4).toBe(true)
			local place, stars = view.place, r:Stars()
			for n = 1, 3 do
				local now = h.kernel.State:GlobalRoot("Tasks").open.brook_picture.now
				expect(now.n).toBe(n)
				local picture = Plan.make(now.seed).pictures[n]
				h:Call(p, "Big.Size", { key = now.key, size = picture.pal.size })
				c:Advance(0.6, FRAME)
				expect(string.sub(view.shown.pal, 1, 4)).toBe("gold")
				expect(string.sub(view.shown.me, 1, 4)).toBe("line")
				r:Size(picture.me.size)
				local x, z = Plan.at(place, picture.me)
				r:Go(x - place.world.x, z - place.world.z)
				c:Advance(0.7, FRAME)
				expect(string.sub(view.shown.me, 1, 4)).toBe("gold")
				c:Advance(1.6, FRAME)
			end
			c:Advance(1, FRAME)
			expect(r:Stars() - stars).toBe(110)
			expect(view.on).toBe(false)
			expect({ view.film, view.count, view.print }).toEqual({})
			expect(c.kernel:Get("Mount"):Busy()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
