-- The walk of a friend Hill with a true client: she gets into the basket, is up there, goes along, and gets out at the border.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Round, Lie = t.Shared("Hills", "Round"), t.Shared("Hills", "Lie")
	local Lands, Config = t.Content("Lands"), t.Shared("Hills", "Config")
	local start = require("./Whole")(t).start

	describe("The walk at sunset", function()
		it("begins by itself when somebody has the silver piece, and nobody wakes it meanwhile", function()
			local h = t.TestKernel.new({
				startTime = Round.due(1798200000) + Lands.DAY - 200,
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"home",
					"nests",
					"hills",
				},
			})
			local a = h:Join()
			h:Invoke(a, "Story.Seen", { step = "mama" })
			local Hills, root = h:System("Hills"), h.kernel.State:GlobalRoot("Hills")
			local came = {}
			h.kernel.Bus:Subscribe("Hills.Round", function(_, what)
				table.insert(came, what.land)
			end)
			local row = Round.ById.plush
			h:Advance(230)
			expect(came).toEqual({}) -- nobody has it yet: they all sleep on
			h:System("Story"):AddHeart(a, "plush", 120, "test") -- silver comes on top of ten hearts
			h:System("Story"):Sew(a, "plush", "ride")
			if root.coming == row.key then
				Hills:Want(a, "toon", 1, 3000)
			end
			h:Advance(5)
			expect(came).toEqual({ "plush" })
			local hill, now = row.hill, h.kernel.Clock.Unix()
			expect(Hills:Wake(row.key)).toBe(false)
			local Land = h:System("Land")
			expect(Land:Top(hill.x, hill.z) or 0).toBe(0)
			h:Advance(Round.till(row, root.rounds.plush) - now + 2)
			expect(root.rounds.plush).toBe(false)
			expect(came).toEqual({ "plush" }) -- once an evening
			expect(Lie.top(false, now, hill.x, hill.z) > 5).toBe(true)
		end)

		it("takes a kitten up in the basket, carries her, and lets her down at the border", function()
			local row = Round.ById.toon
			local w = start(Config.ByKey[row.key], 1)
			local c, h, p = w.c, w.h, w.players[1].p
			w.Big:SetSize(p, w.Mount:Lead(p), 0)
			local Land = h:System("Land")
			local function ground(x, z)
				return math.max(Land:Height(x, z), Land:Water(x, z))
			end
			local at = w.Hills:Round("toon")
			local function now()
				return h.kernel.Clock.Unix()
			end
			local function to(stop, share)
				while true do
					local when = Round.when(row, at, now())
					if when.stop == stop and when.share >= share or when.act == "done" then
						return
					end
					c:Advance(0.25)
				end
			end
			to(1, 0.5 / Round.STAY * 10) -- the second time it comes down
			while Round.down(Round.when(row, at, now())) < 1 do
				c:Advance(0.1)
			end
			local place = Round.basket(row, at, now(), ground)
			w.Mount:Put(p, place.X, place.Y, place.Z, "test")
			c:Advance(1)
			local Mount = c.kernel:Get("Mount")
			expect(Mount:Deck()).toBe("round_basket_toon")
			while Round.down(Round.when(row, at, now())) > 0 do
				c:Advance(0.1)
			end
			c:Advance(0.5)
			local basket, his = Round.basket(row, at, now(), ground), w.Mount:Where(p)
			local mine = Mount:Place().Position
			if his.y - ground(place.X, place.Z) <= 120 then
				error(
					string.format(
						"the basket is at %.0f %.0f %.0f, I at %.0f %.0f %.0f on %s, for the server at %.0f %.0f %.0f",
						basket.X,
						basket.Y,
						basket.Z,
						mine.X,
						mine.Y,
						mine.Z,
						tostring(Mount:Deck()),
						his.x,
						his.y,
						his.z
					)
				)
			end
			local head = Round.head(row, at, now(), ground)
			w.Mount:Put(p, head.X, head.Y, head.Z, "test")
			c:Advance(1)
			expect(Mount:Deck()).toBe("round_head_toon")
			to(2, 0.2)
			head = Round.head(row, at, now(), ground)
			local here = w.Mount:Where(p)
			expect((here.x - head.X) ^ 2 + (here.z - head.Z) ^ 2 < 40).toBe(true) -- she has gone along, far
			expect(math.abs(here.y - head.Y) < 4).toBe(true)
			local calls = 0
			for _, one in c.world.workspace:GetChildren() do
				calls += if one.Name == "HillRope" then 1 else 0
			end
			expect(calls).toBe(1)
			h:Advance(Round.till(row, at) - now() - 1)
			c:Advance(4)
			for _, one in c.world.workspace:GetChildren() do
				expect(one.Name ~= "HillRope").toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end)
	end)
end
