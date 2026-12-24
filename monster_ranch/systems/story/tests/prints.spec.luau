-- The footprints after the first: the right body on the right toe, in the right order; and those that want all at once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Story", "Config")
	local Hearts = t.Content("Hearts")
	local world = require("./World")(t)
	local function begin(hearts: boolean, land: string?)
		local where = land or "jelly"
		local STANDS = Config.PRINTS[where].stands
		local w, h = world()
		local p = h:Join()
		h:Call(p, "Story.Seen", { step = "mama" })
		w.Big:Grant(p, "friend")
		if hearts then
			for _, row in Hearts.List do
				if w.Story:Hearts(p, where) < Config.PRINT then
					w.Story:Sew(p, where, row.id)
				end
			end
		end
		local me = { w = w, h = h, p = p }
		function me.tread(n: number, size: number?)
			w.Big:SetSize(p, "m_" .. p.UserId .. "_1", size or STANDS[n].size)
			w.go(p, STANDS[n])
			h:Advance(1)
		end
		function me.found(): boolean
			return h:Section(p, "Story").prints[where] == true
		end
		return me
	end

	describe("The pond with five toes", function()
		it("is only water as long as the land has no eight hearts", function()
			local me = begin(false)
			for n = 1, 3 do
				me.tread(n)
			end
			expect(me.found()).toBe(false)
		end)

		it("gets up when small, middle and large have sounded in this order", function()
			local me = begin(true)
			me.tread(1)
			me.tread(2)
			expect(me.found()).toBe(false)
			me.tread(3)
			expect(me.found()).toBe(true)
		end)

		it("begins again after a wrong toe, and the first one counts at once", function()
			local me = begin(true)
			me.tread(1)
			me.tread(3) -- too early
			me.tread(2)
			me.tread(3)
			expect(me.found()).toBe(false)
			me.tread(1)
			me.tread(2, 2) -- a house on the toe of a horse says nothing at all
			me.tread(2)
			me.tread(3)
			expect(me.found()).toBe(true)
		end)

		it("does not mind somebody who stays or comes back to a toe that is down", function()
			local me = begin(true)
			me.tread(1)
			me.h:Advance(30)
			me.tread(2)
			me.tread(1)
			me.tread(3)
			expect(me.found()).toBe(true)
		end)

		it("tells her what is down", function()
			local me = begin(true)
			me.tread(1)
			expect(me.h:LastEvent(me.p, "Story.Tread").payload.down).toEqual({ ["1"] = true })
			me.tread(3)
			expect(me.h:LastEvent(me.p, "Story.Tread").payload.down).toEqual({})
		end)
	end)

	describe("The pool with three cords", function()
		it("wants all three at once, in any order, and one player has time enough for that", function()
			local me = begin(true, "plush")
			me.tread(3)
			me.h:Advance(8)
			me.tread(1)
			expect(me.found()).toBe(false)
			me.h:Advance(8)
			me.tread(2)
			expect(me.found()).toBe(true)
		end)

		it("lets a cord slip back after a while", function()
			local me = begin(true, "plush")
			me.tread(1)
			me.tread(2)
			me.w.go(me.p, { x = 0, z = 0 }) -- away to another land and back
			me.h:Advance(30)
			me.tread(3)
			expect(me.found()).toBe(false)
			me.tread(1)
			me.tread(2)
			expect(me.found()).toBe(true)
		end)
	end)

	describe("The door frame without a door", function()
		it("wants a house, a horse and a kitten under their lines", function()
			local me = begin(true, "foil")
			me.tread(2)
			me.tread(3)
			me.tread(1)
			expect(me.found()).toBe(true)
		end)
	end)

	describe("The puddle somebody has knelt at", function()
		it("wants to be knelt at as a house first, then hears its two notes", function()
			local me = begin(true, "clay")
			me.tread(2)
			me.tread(3)
			expect(me.found()).toBe(false)
			me.tread(1)
			me.tread(2)
			me.tread(3)
			expect(me.found()).toBe(true)
		end)
	end)

	describe("The plate that is none", function()
		it("wants paint on the paws of a horse, the whole table, and then a kitten", function()
			local me = begin(true, "painted")
			me.tread(3) -- sits in it, but all 24 are white
			me.tread(2)
			expect(me.found()).toBe(false)
			me.tread(1)
			me.tread(3) -- too early: the paint is dry
			me.tread(2)
			expect(me.found()).toBe(false)
			me.tread(1)
			me.tread(2)
			me.tread(3)
			expect(me.found()).toBe(true)
		end)
	end)

	describe("The pea below eight cushions", function()
		it("is felt by a house, more by a hill, and found by a kitten", function()
			local me = begin(true, "fluff")
			for _, why in { "friend", "toon", "plush", "jelly", "clay", "foil", "step_3" } do -- a hill is eight lights
				me.w.Big:Grant(me.p, why)
			end
			me.tread(3) -- a kitten sleeps like a stone up there
			me.tread(2)
			expect(me.found()).toBe(false)
			me.tread(1)
			me.tread(2)
			expect(me.found()).toBe(false)
			me.tread(3)
			expect(me.found()).toBe(true)
		end)
	end)

	describe("Every footprint", function()
		it("lies in its own land, and asks for one body after the other", function()
			local Lands = t.Content("Lands")
			for land, rule in Config.PRINTS do
				expect(#rule.stands).toBe(3)
				for i, stand in rule.stands do
					expect(Lands.at(stand.x, stand.z)).toBe(land)
					-- The same body in the same place twice would be nothing to do.
					for k, other in rule.stands do
						local far = (stand.x - other.x) ^ 2 + (stand.z - other.z) ^ 2 > 40 ^ 2
						expect(i == k or stand.size ~= other.size or far).toBe(true)
					end
				end
			end
		end)
	end)
end
