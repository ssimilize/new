--# selene: allow(unused_variable)
-- The ranches of the others: far and near, twelve bodies, their flights, and ten visitors without a leak.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Vector3 = t.Roblox.Vector3
	local FRAME = Yard.FRAME
	local Sky = t.Content("Sky")
	local Lines = t.Content("Lines")

	local function row(user: number, count: number, kg: number)
		local pets = {}
		for index = 1, count do
			pets[Lines.List[index * 2].id] = {
				kg = kg * index,
				rank = index % 3,
				twins = 0,
				gift = index % 3,
				job = if index <= 3 then index else 0,
			}
		end
		return { user = user, name = "Player" .. user, best = 500, pages = { 1, 4 }, pile = 5, pets = pets }
	end

	local function put(h, slot: number, value: any)
		h.kernel.State:GlobalRoot("Ranch").plots["p" .. slot] = value
		h.kernel.State:DirtyGlobal({ "Ranch", "plots", "p" .. slot })
	end

	local function bodies(neighbours): number
		local count = 0
		for _, home in neighbours.Homes do
			for _ in home.bodies do
				count += 1
			end
		end
		return count
	end

	local function go(c, slot: number)
		local own = Sky.plot(c:Store("session.Ranch.plot"))
		Yard.stand(c, own:PointToObjectSpace(Sky.plot(slot).Position))
	end

	describe("Neighbours", function()
		it("far a few parts, near a ranch, twelve bodies at most, and their team throws them", function()
			local h, p, c, ranch, parts = Yard.world()
			local all = parts.neighbours
			for slot = 2, 8 do
				put(h, slot, row(9000 + slot, 6, 60))
			end
			c:Advance(3, FRAME)
			local home = all.Homes.p2
			expect(home.near).toBe(false)
			expect(#home.things <= 12).toBe(true)
			go(c, 2)
			c:Advance(9, FRAME)
			expect(home.near).toBe(true)
			expect(#home.things <= 68).toBe(true)
			expect(#home.old).toBe(0)
			local count = bodies(all)
			expect(count >= 6 and count <= 12).toBe(true)
			-- Somebody shoots up.
			h.kernel.State:GlobalRoot("Flight").flyers.u9002 =
				{ at = c.kernel:Now(), top = 1, seconds = 20, leg = 1, crew = {} }
			h.kernel.State:DirtyGlobal({ "Flight", "flyers", "u9002" })
			c:Advance(1.6, FRAME)
			expect(home.lands).toBe(3)
			c:Advance(1, FRAME)
			expect(home.tilt.Goal).toBe(-1)
			h.kernel.State:GlobalRoot("Flight").flyers.u9002 = nil
			h.kernel.State:DirtyGlobal({ "Flight", "flyers", "u9002" })
			c:Advance(3, FRAME)
			expect(home.tilt.Goal).toBe(1)
			-- Whoever is out for a walk with her player is not at home, and is again when they are back.
			local line = next(home.bodies)
			local function walk(value: any)
				local root = h.kernel.State:GlobalRoot("Rides")
				root.riders = root.riders or {}
				root.riders.u9002 = value
				h.kernel.State:DirtyGlobal({ "Rides", "riders", "u9002" })
				c:Advance(8, FRAME)
			end
			walk({ user = 9002, name = "Player9002", line = line, kg = 60, with = false, x = 0, z = 0, r = 0 })
			expect(home.bodies[line]).toBe(nil)
			walk(nil)
			expect(home.bodies[line] ~= nil).toBe(true)
			-- A tap on somebody else's pet strokes her.
			c:Click(Yard.named(c, "Neighbour_p2_" .. line))
			expect(home.bodies[line].body:Doing()).toBe("pet")
			expect(c:Problems()).toEqual({})
		end)

		it("their pets wear the hats their player gave them, and nothing stays when they go", function()
			local h, p, c, ranch, parts = Yard.world({
				systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys" },
				clients = { "ranch", "toys" },
			})
			local all = parts.neighbours
			local first, second = Lines.List[2].id, Lines.List[4].id
			local function visit(hats: any)
				local one = row(9002, 2, 60)
				one.hats = hats
				put(h, 2, one)
				c:Advance(2.4, FRAME)
				return all.Homes.p2
			end
			go(c, 2)
			local home = visit({ [first] = "toon_party" })
			c:Advance(2, FRAME)
			expect(home.bodies[first].hat).toBe("toon_party")
			expect(home.bodies[first].off ~= nil).toBe(true)
			expect(home.bodies[second].off).toBe(nil)
			-- One more, one less, and one that nobody knows.
			visit({ [second] = "toon_party", [first] = "toon_nothing_like_that" })
			expect(home.bodies[first].off).toBe(nil)
			expect(home.bodies[second].off ~= nil).toBe(true)
			put(h, 2, nil)
			c:Advance(1.6, FRAME)
			expect(#all.folder:GetChildren()).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("they come and go ten times and leave nothing", function()
			local h, p, c, ranch, parts = Yard.world()
			local all = parts.neighbours
			go(c, 2)
			local function round(user: number)
				put(h, 2, row(user, 4, 200))
				c:Advance(3.2, FRAME)
				expect(all.Homes.p2.user).toBe(user)
				put(h, 2, nil)
				c:Advance(1.6, FRAME)
				expect(all.Homes.p2 == nil).toBe(true)
			end
			round(1)
			c:Advance(9, FRAME)
			local before = Yard.count(c)
			for user = 2, 10 do
				round(user)
			end
			c:Advance(9, FRAME)
			expect(Yard.count(c) <= before).toBe(true)
			expect(#all.folder:GetChildren()).toBe(0)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
