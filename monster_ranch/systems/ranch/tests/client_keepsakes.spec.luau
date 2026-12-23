--# selene: allow(unused_variable)
-- Nine keepsakes: each does its thing for ten seconds, pets join in, and nothing is left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Vector3 = t.Roblox.Vector3
	local FRAME = Yard.FRAME
	local Worlds = t.Content("Worlds")
	local LINES = { "staticat", "budling", "inklet", "cometkit", "bubblin" }

	local function pages(list: { number }, options: any?)
		local o = options or {}
		o.lines, o.clients = LINES, { "ranch", "pets" }
		o.before = function(h, p)
			h:Section(p, "Worlds").pages = list
			h.kernel.State:Dirty(p, { "profile", "Worlds", "pages" })
			h.kernel.State:FlushAll()
		end
		o.settle = 2.5
		return Yard.world(o)
	end

	describe("Keepsakes", function()
		for first = 1, 9, 3 do
			it("pages " .. first .. " to " .. first + 2 .. " do something and end", function()
				local h, p, c, ranch, parts = pages({ first, first + 1, first + 2 })
				local gravity = c.world.workspace.Gravity
				Yard.stand(c, Vector3.new(-16, 0, 2))
				for place = first, first + 2 do
					local id = Worlds.List[place].id
					c:Click(Yard.named(c, "Keepsake_" .. id))
					local show = parts.keepsakes.Show
					expect(show and show.place).toBe(place)
					c:Advance(4, FRAME)
					expect(#show.guests > 0).toBe(true)
					c:Click(Yard.named(c, "Keepsake_" .. id)) -- one more poke
					c:Advance(6.5, FRAME)
					expect(parts.keepsakes.Show == nil).toBe(true)
				end
				c:Advance(3, FRAME)
				expect(next(parts.friends.guests) == nil).toBe(true)
				expect(math.abs(c.world.workspace.Gravity - gravity) < 0.01).toBe(true)
				expect(c:Problems()).toEqual({})
			end)
		end

		it("another one ends the first, the seesaw ends all, ten times without a leak", function()
			local h, p, c, ranch, parts = pages({ 3, 5, 9 })
			Yard.stand(c, Vector3.new(-16, 0, 2))
			local gravity = c.world.workspace.Gravity
			local function round()
				for _, id in { "clay", "foil", "moon" } do
					c:Click(Yard.named(c, "Keepsake_" .. id))
					c:Advance(1.1, FRAME)
				end
				c.kernel:_cue("Seesaw.Called"):Fire({})
				expect(parts.keepsakes.Show == nil).toBe(true)
				expect(math.abs(c.world.workspace.Gravity - gravity) < 0.01).toBe(true)
				c:Advance(0.5, FRAME)
			end
			round()
			c:Advance(10, FRAME)
			local function things(): number
				-- The star pile comes by itself while we play.
				local count = 0
				for _, one in parts.own.Folder:GetChildren() do
					count += if string.find(one.Name, "pile", 1, true) then 0 else 1
				end
				return count
			end
			local before = things()
			for _ = 1, 9 do
				round()
			end
			c:Advance(10, FRAME)
			expect(things()).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("a page that is finished while one plays drops from the sky", function()
			local h, p, c, ranch, parts = pages({ 1 })
			expect(parts.keepsakes.stands[2] == nil).toBe(true)
			h:Section(p, "Worlds").pages = { 1, 2 }
			h.kernel.State:Dirty(p, { "profile", "Worlds", "pages" })
			c:Advance(1, FRAME)
			expect(parts.keepsakes.stands[2] ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
