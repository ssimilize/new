--# selene: allow(unused_variable)
-- What the specs of the keepsakes have in common. Each of them is a file of its own: together they took 106 seconds
-- on a free PC, and more than the limit of a file on a full one.
return function(t)
	local it, expect = t.it, t.expect
	local Yard = require("./Yard")(t)
	local Vector3 = t.Roblox.Vector3
	local FRAME = Yard.FRAME
	local Worlds = t.Content("Worlds")
	local LINES = { "staticat", "budling", "inklet", "cometkit", "bubblin" }
	local Keepsakes = {}

	-- A ranch on which the keepsakes of these pages stand.
	function Keepsakes.pages(list: { number }, options: any?)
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

	-- Three of them, one after the other: each does its thing for ten seconds, pets join in, nothing is left behind.
	function Keepsakes.shows(first: number)
		it("pages " .. first .. " to " .. first + 2 .. " do something and end", function()
			local h, p, c, ranch, parts = Keepsakes.pages({ first, first + 1, first + 2 })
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

	return Keepsakes
end
