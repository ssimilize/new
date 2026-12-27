-- The first evening as the server sees it: nothing blocks, nothing is counted twice, nobody is stuck on a bridge.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules = t.Shared("Story", "Config"), t.Shared("Story", "Rules")
	local Hearts = t.Content("Hearts")

	local world = require("./World")(t)

	describe("Story", function()
		it("holds a new player for the film, and lets go when it was seen", function()
			local w, h = world()
			local p = h:Join()
			expect(w.busy[p]).toBe("film")
			expect(w.at[p].z).toBe(Config.START.z)
			expect(w.Story:Step(p)).toBe("mama")
			expect(h:Reject(p, "Story.Seen", { step = "horse" })).toBe("Not just now.")
			h:Advance(1)
			expect(h:Reject(p, "Story.Seen", { step = "eye" })).toBe("Not just now.")
			h:Advance(1)
			h:Call(p, "Story.Seen", { step = "mama" })
			expect(w.busy[p]).toBe(nil)
			expect(w.at[p].x).toBe(Config.SNEEZE.x)
			expect(w.Story:Step(p)).toBe("horse")
			w.go(p, { x = 5, z = 5 })
			h:Advance(1)
			h:Call(p, "Story.Seen", { step = "mama" }) -- seen again: nobody is carried back
			expect(w.at[p].x).toBe(5)
		end)

		it("who leaves in the film sees it from the start, who has seen it never again", function()
			local w, h = world()
			local p = h:Join()
			h:Advance(5)
			p = h:Rejoin(p, 60)
			expect(w.busy[p]).toBe("film")
			h:Call(p, "Story.Seen", { step = "mama" })
			p = h:Rejoin(p, 60)
			expect(w.busy[p]).toBe(nil)
			expect(w.Story:Did(p, "mama")).toBe(true)
		end)

		it("lets go of a new player by the clock when nobody says that the film is over", function()
			local w, h = world()
			local p = h:Join()
			h:Advance(Config.FILM - 5)
			expect(w.busy[p]).toBe("film")
			h:Advance(8)
			expect(w.busy[p]).toBe(nil)
			expect(w.Story:Did(p, "mama")).toBe(true)
			expect(w.at[p].x).toBe(Config.SNEEZE.x)
			-- with her face to the Baron, and behind him the gold and the bridge
			local r = w.at[p].r
			local to = { x = Config.BRIDGE.x - Config.SNEEZE.x, z = Config.BRIDGE.z - Config.SNEEZE.z }
			local ahead = (-math.sin(r) * to.x - math.cos(r) * to.z) / math.sqrt(to.x ^ 2 + to.z ^ 2)
			expect(ahead > 0.9).toBe(true)
		end)

		it("takes a friend who stands on the bridge into the fight, and then it is her turn", function()
			local w, h = world()
			local a = h:Join()
			h.adapters.friends[a.UserId] = { [a.UserId + 1] = true }
			h.adapters.friends[a.UserId + 1] = { [a.UserId] = true }
			local b, c = h:Join(), h:Join()
			for _, p in { a, b, c } do
				h:Call(p, "Story.Seen", { step = "mama" })
			end
			h:Advance(1)
			for _, p in { a, b, c } do
				w.go(p, Config.BRIDGE)
			end
			h:Advance(3)
			if w.fights[a].guest then -- whoever the server looks at first begins
				a, b = b, a
			end
			expect(w.fights[a].id).toBe("f" .. a.UserId)
			expect(w.fights[b].id).toBe("f" .. a.UserId)
			expect(w.fights[b].guest).toBe(true)
			expect(w.spawned["w_" .. b.UserId]).toBe(nil) -- one of them is enough in one picture
			expect(w.fights[c].id).toBe("f" .. c.UserId) -- a stranger has her own
			w.over(a, true)
			w.over(b, true)
			h:Advance(1)
			expect(w.Story:Did(a, "bridge")).toBe(true)
			expect(w.Story:Did(b, "bridge")).toBe(false) -- it was not hers
			expect(w.spawned["w_" .. b.UserId].only).toBe(b.UserId) -- there sits the next one
			h:Advance(Config.AGAIN + 3)
			expect(w.fights[b].id).toBe("f" .. b.UserId)
			expect(w.fights[a]).toBe(nil) -- whoever has hers already goes in by the door, if she likes
			w.over(b, true)
			expect(w.Story:Did(b, "bridge")).toBe(true)
			h:Advance(Config.WAIT + 1)
			expect(#w.friends[a]).toBe(1)
			expect(#w.friends[b]).toBe(1)
		end)

		it("plays the bridge: a tap, a fight, a friend, three lights", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			h:Call(p, "Big.Size", { key = "m_" .. p.UserId .. "_1", size = 1 })
			expect(w.Story:Did(p, "horse")).toBe(true)
			h:Advance(1)
			local key = "w_" .. p.UserId
			expect(w.spawned[key].x).toBe(Config.BRIDGE.x) -- seen from afar
			expect(w.asked).toBe(nil)
			w.go(p, Config.BRIDGE)
			h:Advance(1)
			expect(w.fights[p]).toBe(nil) -- it has seen her, and is glad: nobody is in a match all of a sudden
			expect(w.told.hop).toBe(key)
			h:Advance(2)
			expect(w.fights[p].foe.brain).toBe("first")
			expect(w.fights[p].foe.key).toBe(key)
			w.over(p, false) -- lost: it wants to play once more
			h:Advance(1)
			expect(w.fights[p]).toBe(nil)
			h:Advance(Config.AGAIN + 2)
			w.over(p, true)
			expect(w.Story:Step(p)).toBe("friend")
			h.kernel.Bus:Publish("Hold.Given", p, { key = key, lights = 1 })
			h:Advance(4)
			expect(#w.friends[p]).toBe(1)
			expect(w.Big:Pool(p)).toBe(3)
			expect(w.Story:Step(p)).toBe("hideout")
			h:Advance(60)
			expect(#w.friends[p]).toBe(1) -- it comes along once
			expect(w.spawned[key]).toBe(nil)
			expect(w.Story:Hearts(p, "toon")).toBe(0) -- a family alone is three twelfths of one
			local sewn = 0
			for n = 1, 4 do
				sewn += if w.Story:Sewn(p, "toon", "family" .. n) then 1 else 0
			end
			expect(sewn).toBe(1)
		end)

		it(
			"whoever loses the first fight twice has made it laugh: it lies in her hands, and nobody asks a third time",
			function()
				local w, h = world()
				local p = h:Join()
				h:Call(p, "Story.Seen", { step = "mama" })
				w.go(p, Config.BRIDGE)
				for _ = 1, Config.LOSES do
					h:Advance(Config.AGAIN + 2)
					expect(w.fights[p] ~= nil).toBe(true)
					w.over(p, false)
					expect(w.Story:Did(p, "bridge")).toBe(false)
					expect(w.offered == nil or w.offered[p] == nil).toBe(true)
				end
				h:Advance(Config.ROLLS + 2)
				expect(w.fights[p]).toBe(nil)
				expect(w.offered[p].line).toBe(Config.FIRST.line)
				expect(w.offered[p].key).toBe("w_" .. p.UserId)
				expect(w.offered[p].way).toBe("giveBack")
				expect(w.Story:Did(p, "bridge")).toBe(true)
				h.kernel.Bus:Publish("Hold.Given", p, { key = "w_" .. p.UserId, lights = 1 })
				h:Advance(4)
				expect(#w.friends[p]).toBe(1)
				expect(w.Story:Did(p, "friend")).toBe(true)
			end
		)

		it("nobody is stuck on the bridge when the ring says no or the hands stay empty", function()
			local w, h = world({ noRing = true })
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			w.go(p, Config.BRIDGE)
			h:Advance(Config.TRIES * (Config.AGAIN + 3) + 3)
			expect(w.asked).toBe(Config.TRIES)
			expect(w.Story:Did(p, "friend")).toBe(true)

			local v, k = world()
			local q = k:Join()
			k:Call(q, "Story.Seen", { step = "mama" })
			v.go(q, Config.BRIDGE)
			k:Advance(3)
			v.over(q, true)
			v.closed = true
			k:Advance(Config.WAIT + 2) -- the door of Friends is closed just now
			expect(v.Story:Did(q, "friend")).toBe(false)
			v.closed = false
			k:Advance(Config.WAIT + 2)
			expect(v.Story:Did(q, "friend")).toBe(true)
		end)

		it("gives two players in the same first evening one each", function()
			local w, h = world()
			local a, b = h:Join(), h:Join()
			h:Call(a, "Story.Seen", { step = "mama" })
			h:Call(b, "Story.Seen", { step = "mama" })
			w.go(a, Config.BRIDGE)
			w.go(b, Config.BRIDGE)
			h:Advance(3)
			expect(w.spawned["w_" .. a.UserId].only).toBe(a.UserId)
			expect(w.spawned["w_" .. b.UserId].only).toBe(b.UserId)
			w.over(a, true)
			h:Leave(a)
			expect(w.spawned["w_" .. a.UserId]).toBe(nil)
			h:Advance(30)
			expect(w.Story:Did(b, "bridge")).toBe(false)
			w.over(b, true)
			h:Advance(Config.WAIT + 1)
			expect(w.Story:Did(b, "friend")).toBe(true)
		end)

		it("counts what comes first, in whatever order", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			local bus = h.kernel.Bus
			bus:Publish("Tasks.Done", p, { task = "x", kind = "race", land = "toon" })
			expect(w.Story:Did(p, "gap")).toBe(false)
			bus:Publish("Tasks.Done", p, { task = "x", kind = "bridge", land = "toon", problem = true })
			bus:Publish("Tasks.Done", p, { task = "x", kind = "hole", land = "toon" })
			bus:Publish("Home.Placed", p, { slot = "p1" })
			expect(w.Story:Did(p, "gap") and w.Story:Did(p, "hole") and w.Story:Did(p, "place")).toBe(true)
			expect(w.Story:Step(p)).toBe("horse")
			w.h:System("Friends"):Join(p, { line = "staticat", way = "giveBack" }) -- a friend before the bridge
			expect(w.Story:Did(p, "bridge")).toBe(true)
			expect(w.Story:Did(p, "hideout")).toBe(true) -- who has built there was there
			expect(w.Story:Step(p)).toBe("team")
			expect(w.Big:Pool(p)).toBe(3)
			w.h:System("Friends"):Join(p, { line = "inklet", way = "giveBack" })
			expect(w.Big:Pool(p)).toBe(4) -- the second and the third bring a light each, the fourth none
			w.h:System("Friends"):Join(p, { line = "floelet", way = "giveBack" })
			w.h:System("Friends"):Join(p, { line = "mochibun", way = "giveBack" })
			expect(w.Big:Pool(p)).toBe(5)
			-- A save from before there was this step.
			h:Section(p, "Story").seen.hideout = nil
			p = h:Rejoin(p, 10)
			expect(w.Story:Step(p)).toBe("team")
		end)

		it("asks for her first Hill when she is three, and again when she has missed it", function()
			local G = Config.GONG
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			w.go(p, { x = 5, z = 5 })
			local began = h.adapters.Clock.Unix()
			h:Advance(5)
			expect(w.claims.first.long).toBe(G.long) -- its time is booked from the first minute on: no wonder takes it
			expect(math.abs(w.claims.first.from - began - 60 * G.minutes) < 5).toBe(true)
			-- The kitten that freezes goes before her: what has moved is not asked for a second time.
			local booking = w.claims.first
			booking.how.moves(booking.from + 300)
			h:Advance(60 * G.minutes)
			expect(#w.wants).toBe(0) -- she is not three yet
			h:Advance(G.long + 200)
			expect(w.claims.first == booking).toBe(true)
			h:Advance(120)
			expect(w.claims.first == booking).toBe(false) -- she has missed it: a new one
			for _ = 1, 3 do
				w.h:System("Friends"):Join(p, { line = "budling", way = "giveBack" })
			end
			h.kernel.Bus:Publish("Friends.Team", p, {})
			expect(w.Story:Did(p, "team")).toBe(true)
			h:Advance(3)
			expect(w.wants).toEqual({ { land = "toon", hill = 1, within = G.within } })
			expect(w.claims.first).toBe(nil) -- the booking has made room for it
			h:Advance(G.again - 10)
			expect(#w.wants).toBe(1)
			h:Advance(12)
			expect(#w.wants).toBe(2)
			h.kernel.Bus:Publish("Hills.Over", p, {})
			h:Advance(G.again + 5)
			expect(#w.wants).toBe(3) -- she helped one, but the hole below it had shut before she came: another one
			h.kernel.Bus:Publish("Friends.Remembered", p, { id = "m1", kind = "hollow" })
			h:Advance(G.again + 5)
			expect(#w.wants).toBe(3)
		end)

		it("opens the eye at home, in the evening, and only then", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			w.sites[p] = { id = "s20", x = -540, z = -270 }
			w.go(p, w.sites[p])
			w.h:System("Friends"):Join(p, { line = "budling", way = "giveBack" })
			h.kernel.Bus:Publish("Home.Placed", p, {})
			h:Advance(Config.EYE.minutes * 60 + 5)
			expect(h:LastEvent(p, "Story.Film")).toBe(nil) -- no Hill yet
			h.kernel.Bus:Publish("Hills.Over", p, {})
			h:Advance(3)
			expect(h:LastEvent(p, "Story.Film").payload.id).toBe("eye")
			h:Call(p, "Story.Seen", { step = "eye" })
			expect(w.Story:Did(p, "eye")).toBe(true)
		end)

		it("sews each piece once, thirteen hearts of which ten count, and silver only afterwards", function()
			local w, h = world()
			local p, heard = h:Join(), {}
			h.kernel.Bus:Subscribe("Story.Heart", function(_, what)
				table.insert(heard, what.piece)
			end)
			expect(w.Story:Sew(p, "toon", "hill")).toBe(1)
			expect(w.Story:Sew(p, "toon", "hill")).toBe(1)
			expect(heard).toEqual({ "hill" })
			w.Story:Sew(p, "toon", "ride")
			expect(w.Story:Sewn(p, "toon", "ride")).toBe(false)
			w.Story:AddHeart(p, "toon", 12, "champion")
			w.Story:AddHeart(p, "toon", 6, "noise")
			expect(w.Story:Sewn(p, "toon", "champion1") and w.Story:Sewn(p, "toon", "wrong1")).toBe(true)
			expect(w.Story:Sewn(p, "toon", "champion2")).toBe(false)
			for _, row in Hearts.List do
				w.Story:Sew(p, "toon", row.id)
			end
			expect(#heard).toBe(#Hearts.List)
			expect(w.Story:Hearts(p, "toon")).toBe(10)
			w.Story:Sew(p, "toon", "ride")
			expect(w.Story:Sewn(p, "toon", "ride")).toBe(true)
			expect(h:Client(p).profile.Story.sewn.toon > 0).toBe(true)
			expect(w.Story:Hearts(p, "moon")).toBe(0)
		end)

		it(
			"says when a land has enough: six hearts for the first, seven for the second, and that stays",
			function()
				local w, h = world()
				local p = h:Join()
				local function sew(land, most)
					for _, row in Hearts.List do
						if w.Story:Hearts(p, land) < most then
							w.Story:Sew(p, land, row.id)
						end
					end
				end
				local function needed(a, b)
					return w.Story:Needed(p, a) .. " " .. w.Story:Needed(p, b)
				end
				expect(needed("toon", "jelly")).toBe("6 6")
				sew("toon", 6)
				expect(needed("toon", "jelly")).toBe("6 7")
				sew("jelly", 7)
				expect(needed("toon", "jelly")).toBe("6 7")
				for _, land in { "plush", "painted", "clay", "foil" } do
					sew(land, 10)
				end
				expect(needed("clay", "moon")).toBe("10 10")
			end
		)

		it("finds the footprint with eight hearts, in the lake, with any body that has room", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			local lake = h:System("Land"):Spots("toon", "print")[1]
			w.go(p, lake)
			h:Advance(3)
			expect(h:Section(p, "Story").prints.toon).toBe(nil)
			w.Story:AddHeart(p, "toon", 96, "test")
			w.go(p, { x = lake.x + lake.r + 5, z = lake.z })
			h:Advance(3)
			expect(h:Section(p, "Story").prints.toon).toBe(nil)
			w.go(p, lake)
			h:Advance(3)
			expect(h:Section(p, "Story").prints.toon).toBe(true)
			expect(w.remembered).toBe(1)
			expect(Rules.fits(3, 130) and Rules.fits(0, 0.5)).toBe(true)
			expect(Rules.fits(1, 0.5) or Rules.fits(3, 22)).toBe(false)
		end)

		it("remembers a photo, but not before the first minute is over", function()
			local w, h = world()
			local p = h:Join()
			h:Reject(p, "Story.Photo")
			h:Call(p, "Story.Seen", { step = "mama" })
			h:Advance(3)
			h:Call(p, "Story.Photo")
			expect(w.remembered).toBe(1)
		end)

		it("keeps the story of a land for each player, and only forward", function()
			local w, h = world()
			local a, b = h:Join(), h:Join()
			expect(w.Story:Turn(a, "toon", 2, "peg1")).toBe(true)
			expect(w.Story:Turn(a, "toon", 1)).toBe(false)
			expect(w.Story:Turn(a, "toon", 1, "peg2")).toBe(true)
			expect(w.Story:Turn(a, "toon", 2, "peg2")).toBe(false)
			expect(w.Story:Land(a, "toon")).toEqual({ step = 2, done = { peg1 = true, peg2 = true } })
			expect(w.Story:Land(b, "toon").step).toBe(0)
			expect(h:Client(a).profile.Story.lands.toon.step).toBe(2)
			a = h:Rejoin(a, 5)
			expect(w.Story:Land(a, "toon").done.peg1).toBe(true)
		end)
	end)
end
