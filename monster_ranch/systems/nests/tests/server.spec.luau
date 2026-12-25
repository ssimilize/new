-- Eggs on the server: laid, carried, warmed, hatched, and every lazy cheat.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local HOUR = 3600
	local JELLY = { x = 0, z = 900 } -- in the lagoon, far from every place an egg may like

	describe("An egg of two friends", function()
		it("has the family of the first and the coat of the second", function()
			local w = World.new(t)
			local p = w:Join()
			local egg = w:Egg(p, w.h:Call(p, "Nests.Lay", { a = "m2", b = "m1" }).egg)
			expect(egg.line).toBe("budling")
			expect(egg.coat).toBe("golden")
			expect(egg.way).toBe("nest")
			-- both parents remember it
			expect(#w.remembered).toBe(2)
			expect(w.remembered[1].kind).toBe("egg")
		end)

		it(
			"needs three memories in common, the first Hill, the nest itself and something new for the next one",
			function()
				local w = World.new(t)
				local p = w:Join()
				w.step[p] = 5 -- room for a second one
				expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m3" })).toBe(
					"They need more memories together."
				)
				w.h:Advance(3)
				expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m1" })).toBe(
					"You need two friends for that."
				)
				w.h:Advance(3)
				expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m77" })).toBe(
					"You need two friends for that."
				)
				w.h:Advance(3)
				w.pool[p] = 3
				w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })
				w.h:Advance(3)
				w.pool[p] = 4
				w.at[p] = { x = 0, z = 0 }
				expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })).toBe("Only at your own nest.")
				w.h:Advance(3)
				w:Home(p)
				w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
				w.h:Advance(3)
				local again = "They want to see something new together first."
				expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })).toBe(again)
				w.h:Advance(20 * HOUR) -- time alone is nothing new
				w:Learn(p, "m1", "dream")
				-- one of them is not enough, and the other way round is the same two
				expect(w.h:Reject(p, "Nests.Lay", { a = "m2", b = "m1" })).toBe(again)
				w.h:Advance(3)
				w:Learn(p, "m2", "race")
				w.h:Call(p, "Nests.Lay", { a = "m2", b = "m1" })
			end
		)

		it("a full nest lays none, but a gift always fits, and the one on her back leaves room", function()
			local w = World.new(t)
			local p = w:Join()
			local id
			for _ = 1, t.Shared("Nests", "Rules").nests(1) do
				id = w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" })
			end
			local before = w.h:Section(p, "Nests").next
			expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })).toBe("Your nests are full.")
			expect(w.h:Section(p, "Nests").next).toBe(before)
			expect(w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" }) ~= nil).toBe(true)
			w.h:Advance(3)
			w.h:Call(p, "Nests.Carry", { egg = id })
			w.h:Advance(3)
			w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" }) -- the gift lies there now
			w.step[p] = 5 -- a larger home has more of them
			w.h:Advance(3)
			w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
		end)

		it("forgets the pair when one of them lives with somebody else", function()
			local w = World.new(t)
			local p = w:Join()
			w.step[p] = 5
			w.friends[p].m3.memories = table.clone(w.friends[p].m2.memories) -- these two have seen the same
			w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
			expect(w.h:Section(p, "Nests").lived["m1 m2"]).toEqual({ 4, 4 })
			w.friends[p].m1 = nil
			w.h:Advance(3)
			w.h:Call(p, "Nests.Lay", { a = "m2", b = "m3" })
			expect(w.h:Section(p, "Nests").lived["m1 m2"]).toBeNil()
			expect(w.h:Section(p, "Nests").lived["m2 m3"]).toEqual({ 4, 4 })
		end)
	end)

	describe("On her back", function()
		local function carrying()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			w:Egg(p, id).ask = 0 -- it thinks of nothing until it is stroked
			return w, p, id
		end

		it("hatches as what the land is made of in which it was warm for forty minutes", function()
			local w, p, id = carrying()
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].line).toBe("staticat")
			w:Egg(p, id).warm = { jelly = 2300 }
			w:Ride(p, JELLY.x, JELLY.z, 95)
			w.h:Reject(p, "Nests.Open", { egg = id })
			w:Ride(p, JELLY.x, JELLY.z, 6)
			local born = w.h:Call(p, "Nests.Open", { egg = id })
			expect(born.stuff).toBe("jelly")
			expect(w.joined[1].new).toEqual({
				line = "staticat",
				stuff = "jelly",
				coat = "golden",
				way = "nest",
				start = 0,
			})
			expect(w:Egg(p, id)).toBeNil()
			expect(w.h:System("Nests"):Carried(p)).toBeNil()
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId]).toBeNil()
			expect(w.h:LastEvent(p, "Nests.Born").payload.stuff).toBe("jelly")
			w.h:Advance(2)
			w.h:Reject(p, "Nests.Open", { egg = id })
			expect(#w.joined).toBe(1)
		end)

		it("loses nothing on the way through another land, and opens only where it is ready", function()
			local w, p, id = carrying()
			w:Egg(p, id).warm = { toon = 2390 }
			w:Ride(p, 0, 0, 11) -- ready in Toon, but nobody opens it
			w:Ride(p, JELLY.x, JELLY.z, 300)
			expect(w.h:Reject(p, "Nests.Open", { egg = id })).toBe("It is not ready yet.")
			local egg = w:Egg(p, id)
			expect(egg.warm.toon).toBe(2400)
			expect(egg.warm.jelly >= 299).toBe(true)
			w:Ride(p, 0, 0, 2)
			expect(w.h:Call(p, "Nests.Open", { egg = id }).stuff).toBe("ink")
		end)

		it("is warmed faster by a big body, also by the one of a friend", function()
			local w, p, id = carrying()
			w.size[p] = 3
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).warm.jelly).toBe(150)
			w.size[p] = 0
			local q = w:Join()
			w.size[q] = 3
			w.at[q] = { x = JELLY.x + 80, z = JELLY.z }
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).warm.jelly).toBe(300)
			w.size[q] = 1 -- a horse eighty studs away warms nobody
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).warm.jelly).toBe(400)
		end)

		it("does not warm for somebody who is not there, and not in a dream", function()
			local w, p, id = carrying()
			w.at[p] = { x = JELLY.x, z = JELLY.z }
			w.h:Advance(1000)
			expect(w:Egg(p, id).warm.jelly <= 91).toBe(true)
			w:Ride(p, 8000, 0, 100)
			expect(w:Egg(p, id).warm.moon).toBeNil()
			expect(w:Egg(p, id).warm.painted).toBeNil()
		end)

		it(
			"takes longer for a rare family, a sixth less for each wish, and half of it in any case",
			function()
				local Rules = t.Shared("Nests", "Rules")
				local rare = { "staticat", "budling", "inklet", "cometkit" }
				local all = {}
				for _, line in rare do
					table.insert(all, Rules.need({ line = line, granted = 0 }))
				end
				table.sort(all)
				expect(all).toEqual({ 2400, 2400, 3600, 4800 })
				expect(math.round(Rules.need({ line = "budling", granted = 1 }))).toBe(
					math.round(Rules.need({ line = "budling" }) * 5 / 6)
				)
				expect(Rules.need({ line = "budling", granted = 50 })).toBe(
					Rules.need({ line = "budling" }) / 2
				)
			end
		)

		it("goes home from anywhere, and is taken up only there", function()
			local w, p, id = carrying()
			w.at[p] = { x = 0, z = 0 }
			expect(w.h:Call(p, "Nests.Carry", { egg = "none" }).egg).toBe("none")
			w.h:Advance(1)
			w.h:Reject(p, "Nests.Carry", { egg = id })
			w.h:Advance(1)
			w.h:Reject(p, "Nests.Open", { egg = id })
			w:Home(p)
			w.h:Advance(1)
			w.h:Call(p, "Nests.Carry", { egg = id })
		end)

		it("stays an egg when the friends have no room just now", function()
			local w, p, id = carrying()
			w:Egg(p, id).warm.jelly = 2390
			w:Ride(p, JELLY.x, JELLY.z, 11)
			w.full = true
			w.h:Reject(p, "Nests.Open", { egg = id })
			w.full = false
			w.h:Advance(2)
			w.h:Call(p, "Nests.Open", { egg = id })
		end)

		it("is still there after she was away, as warm as before", function()
			local w, p, id = carrying()
			w:Egg(p, id).warm.jelly = 1100
			w:Ride(p, JELLY.x, JELLY.z, 100)
			p = w.h:Rejoin(p, HOUR)
			expect(w:Egg(p, id).warm.jelly).toBe(1200)
			expect(w.h:System("Nests"):Carried(p)).toBe(id)
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].stage).toBe(1)
		end)
	end)

	describe("The nests of a ranch that walks", function()
		it("are tucked in on the way and stand again where he lies down", function()
			local w = World.new(t)
			local p = w:Join()
			w.h:Advance(12)
			local session = w.h:Session(p, "Nests")
			expect(session.place.x).toBe(w.NEST.x)
			for step = 1, 4 do
				w.walks = { x = w.SITE.x + step * 50, z = w.SITE.z }
				w.h:Advance(5)
			end
			expect(session.place).toBe(false)
			w.h:Advance(10)
			expect(session.place.x).toBe(w.NEST.x + 200)
			w.at[p] = { x = w.NEST.x + 200, z = w.NEST.z, r = 0 }
			w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
		end)

		it("say in the morning which egg is ready", function()
			local w = World.new(t)
			local p = w:Join()
			expect(w.mornings.nests(p)).toBeNil()
			w:Home(p)
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.bag[p] = { plush = 40 }
			w.h:Advance(3)
			w.h:Call(p, "Nests.Bed", { egg = id, stuff = "plush" })
			expect(w.mornings.nests(p)).toBeNil()
			w:Egg(p, id).till = 0
			expect(w.mornings.nests(p).act).toBe("rock")
		end)
	end)

	describe("What an egg wants to see", function()
		local function carrying()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			return w, p, id
		end

		it("thinks of the first thing by itself, of the next one when it is stroked", function()
			local w, p, id = carrying()
			w:Ride(p, JELLY.x, JELLY.z, 45)
			local wish = w:Egg(p, id).wish
			expect(wish ~= false).toBe(true)
			expect(wish.land).toBe("jelly")
			w:Wish(p, id, "ring", "jelly")
			w:Tell(p, "Ring.Over", { won = true, kind = "wild" })
			expect(w:Egg(p, id).wish).toBe(false)
			expect(w:Egg(p, id).granted).toBe(1)
			expect(w.h:LastEvent(p, "Nests.Liked").payload.kind).toBe("ring")
			w:Ride(p, JELLY.x, JELLY.z, 60)
			expect(w:Egg(p, id).wish).toBe(false)
			wish = w.h:Call(p, "Nests.Stroke").wish
			expect(wish ~= false).toBe(true)
			-- stroking again does not change its mind
			w.h:Advance(1)
			expect(w.h:Call(p, "Nests.Stroke").wish).toEqual(wish)
		end)

		it("wears a cap once: its next wish counts twice, and the little one keeps it on", function()
			local w, p, id = carrying()
			local Nests = w.h:System("Nests")
			expect(Nests:Cap(p, "e99")).toBe(false)
			expect(Nests:Cap(p)).toBe(true) -- the one on her back
			expect(Nests:Cap(p, id)).toBe(false) -- there is one on it: the second is not used up
			w.h:Advance(1)
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].cap).toBe(true)
			w:Wish(p, id, "ring", "jelly")
			w:Tell(p, "Ring.Over", { won = true })
			expect(w:Egg(p, id).granted).toBe(2)
			w:Wish(p, id, "hole", "jelly")
			w:Tell(p, "Tasks.Done", { kind = "hole" })
			expect(w:Egg(p, id).granted).toBe(3) -- from now on they count once, and three are all there are
			expect(Nests:Cap(p, id)).toBe(false)
			w:Egg(p, id).warm.jelly = 1300
			w:Ride(p, JELLY.x, JELLY.z, 3)
			expect(w.h:Call(p, "Nests.Open", { egg = id }).cap).toBe(true)
			local Config = t.Shared("Nests", "Config")
			local Hat = t.Content("Toys").HatById[Config.HAT]
			expect(w.joined[1].new.hat).toBe(if Hat then Config.HAT else nil)
		end)

		it("no cap for an egg that has seen everything, or lies at home while she is out", function()
			local w, p, id = carrying()
			local Nests = w.h:System("Nests")
			w:Egg(p, id).granted = 3
			expect(Nests:Cap(p, id)).toBe(false)
			w:Egg(p, id).granted = 0
			w.h:Call(p, "Nests.Carry", { egg = "none" })
			w.at[p] = { x = 0, z = 0 }
			expect(Nests:Cap(p, id)).toBe(false)
			w:Home(p)
			expect(Nests:Cap(p, id)).toBe(true)
		end)

		it("is glad only about what it has wished for", function()
			local w, p, id = carrying()
			w:Egg(p, id).ask = 0
			w:Ride(p, JELLY.x, JELLY.z, 2)
			w:Tell(p, "Ring.Over", { won = true })
			expect(w:Egg(p, id).granted).toBe(0)
			w:Wish(p, id, "ring", "jelly")
			w:Tell(p, "Ring.Over", { won = false })
			w:Tell(p, "Tasks.Done", { kind = "hole" })
			w:Tell(p, "Mount.Dipped", { stuff = "jelly" })
			expect(w:Egg(p, id).granted).toBe(0)
			w:Wish(p, id, "hole", "jelly")
			w:Tell(p, "Tasks.Done", { kind = "race" })
			expect(w:Egg(p, id).granted).toBe(0)
			w:Tell(p, "Tasks.Done", { kind = "hole" })
			expect(w:Egg(p, id).granted).toBe(1)
			w:Wish(p, id, "wet", "jelly")
			w:Tell(p, "Mount.Dipped", { stuff = "jelly" })
			expect(w:Egg(p, id).granted).toBe(2)
			w:Wish(p, id, "ring", "jelly")
			w:Tell(p, "Ring.Over", { won = true })
			expect(w:Egg(p, id).granted).toBe(3)
			-- three in its life: now it only wants to come out
			w.h:Advance(1)
			expect(w.h:Call(p, "Nests.Stroke").wish).toBe(false)
			-- half the time is left of the forty minutes
			w:Egg(p, id).warm.jelly = 1199
			w:Ride(p, JELLY.x, JELLY.z, 3)
			expect(w.h:Call(p, "Nests.Open", { egg = id }).stuff).toBe("jelly")
			-- and what it has seen it remembers, and so does the one that carried it
			expect(w.joined[1].new.start).toBe(3)
			local lead = 0
			for _, row in w.remembered do
				lead += if row.kind == "egg" and row.id == "m1" then 1 else 0
			end
			expect(lead >= 3).toBe(true)
		end)

		it("leans to three places, one after the other", function()
			local w, p, id = carrying()
			w:Egg(p, id).ask = 0
			local Rules = t.Shared("Nests", "Rules")
			local spots = { { x = 100, z = 1300 }, { x = -100, z = 1300 }, { x = 0, z = 1500 } }
			local seen = {}
			for n = 1, 3 do
				local like = Rules.like(w:Egg(p, id), "jelly", spots)
				seen[like.x .. " " .. like.z] = true
				w:Wish(p, id, "place", "jelly", { x = like.x, z = like.z })
				w:Ride(p, like.x, like.z, 2)
				expect(w:Egg(p, id).likes.jelly).toBe(n)
			end
			expect(seen).toEqual({ ["100 1300"] = true, ["-100 1300"] = true, ["0 1500"] = true })
		end)

		it("hears three sizes sing, and stands on the head of a hill", function()
			local w, p, id = carrying()
			w:Egg(p, id).ask = 0
			w:Wish(p, id, "song", "jelly")
			w.size[p] = 0
			w:Ride(p, JELLY.x, JELLY.z, 3)
			w.size[p] = 1
			w:Ride(p, JELLY.x, JELLY.z, 20) -- too slow for a song
			w.size[p] = 2
			w:Ride(p, JELLY.x, JELLY.z, 2)
			expect(w:Egg(p, id).granted).toBe(0)
			w.size[p] = 0
			w:Ride(p, JELLY.x, JELLY.z, 2)
			expect(w:Egg(p, id).granted).toBe(1)
			w:Wish(p, id, "head", "jelly")
			w:Ride(p, JELLY.x, JELLY.z, 2)
			expect(w:Egg(p, id).granted).toBe(1)
			w.size[p] = 3
			w:Ride(p, JELLY.x, JELLY.z, 1)
			expect(w:Egg(p, id).granted).toBe(2)
		end)

		it("meets the egg of somebody else, and looks for a wish that the next land can grant", function()
			local w, p, id = carrying()
			w:Egg(p, id).ask = 0
			local q = w:Join()
			w:Wish(p, id, "egg", "jelly")
			w.at[q] = { x = JELLY.x + 10, z = JELLY.z }
			w:Ride(p, JELLY.x, JELLY.z, 2)
			expect(w:Egg(p, id).granted).toBe(0)
			local other = w.h:System("Nests"):Give(q, { line = "jellow", way = "gift" })
			w.h:Section(q, "Nests").carry = other
			w:Ride(p, JELLY.x, JELLY.z, 1)
			expect(w:Egg(p, id).granted).toBe(1)
			-- there is no bath in Toon here
			w:Wish(p, id, "wet", "jelly", { x = 1, z = 1 })
			w:Ride(p, 0, 0, 1)
			local wish = w:Egg(p, id).wish
			expect(wish == false or (wish.kind ~= "wet" and wish.land == "toon")).toBe(true)
		end)

		it("wishes for something else when the other egg has gone home", function()
			local w, p, id = carrying()
			w:Egg(p, id).ask = 0
			local q = w:Join()
			w.at[q] = { x = JELLY.x + 200, z = JELLY.z }
			local other = w.h:System("Nests"):Give(q, { line = "jellow", way = "gift" })
			w.h:Section(q, "Nests").carry = other
			w:Wish(p, id, "egg", "jelly")
			w:Ride(p, JELLY.x, JELLY.z, 200)
			expect(w:Egg(p, id).wish.kind).toBe("egg") -- as long as she is about, it waits
			w.at[q] = nil
			w.h:Leave(q)
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).wish.kind).toBe("egg")
			w:Ride(p, JELLY.x, JELLY.z, 30)
			local wish = w:Egg(p, id).wish
			expect(wish == false or wish.kind ~= "egg").toBe(true)
		end)
	end)

	describe("A family that is no more in the game", function()
		it("stops nobody: its egg is laid aside and comes back with the family", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			local save = w.h:Section(p, "Nests")
			local line = save.eggs[id].line
			save.eggs[id].line = "no_such_line"
			w.h:System("Nests").PlayerAdded(p)
			expect(save.eggs[id]).toBeNil()
			expect(save.lost[id] ~= nil).toBe(true)
			expect(save.carry).toBe(false)
			w:Ride(p, JELLY.x, JELLY.z, 6)
			save.lost[id].line = line
			w.h:System("Nests").PlayerAdded(p)
			expect(save.eggs[id].line).toBe(line)
			expect(save.lost).toBeNil()
		end)
	end)

	describe("Dew", function()
		it("warms the egg on her back like four minutes; without one five showers wait, no more", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			for _ = 1, 9 do
				w:Tell(p, "Dew.Shaken", { kind = "ball" })
			end
			w:Ride(p, JELLY.x, JELLY.z, 10)
			expect(w.h:Section(p, "Nests").dew).toBe(5)
			expect(w:Egg(p, id).warm.jelly).toBeNil()
			w:Home(p)
			w.h:Call(p, "Nests.Carry", { egg = id })
			w:Egg(p, id).ask = 0
			w:Ride(p, JELLY.x, JELLY.z, 10)
			expect(w.h:Section(p, "Nests").dew).toBe(0)
			expect(w:Egg(p, id).warm.jelly).toBe(5 * 240 + 10)
			expect(w.h:LastEvent(p, "Nests.Dewed").payload).toEqual({ egg = id, left = 0 })
		end)

		it("is not poured over an egg that is warm enough: it waits for the next", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			w:Egg(p, id).ask = 0
			w:Egg(p, id).warm.jelly = 2400
			w:Tell(p, "Dew.Shaken", { kind = "ball" })
			w:Ride(p, JELLY.x, JELLY.z, 5)
			expect(w.h:Section(p, "Nests").dew).toBe(1)
		end)
	end)

	describe("The sky it wishes for", function()
		local function carrying(clouds)
			local w = World.new(t, { clouds = clouds })
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			local egg = w:Egg(p, id)
			egg.ask = 0
			for _, kind in { "place", "wet", "hole", "head", "song", "ring", "egg" } do
				egg.seen[kind] = 5 -- it has seen everything but the sky
			end
			w:Ride(p, JELLY.x, JELLY.z, 2)
			return w, p, id
		end

		it("is one of the ten, everybody can read it, and it is granted when it comes", function()
			local w, p, id = carrying(true)
			w.size[p] = 3
			local wish = w.h:Call(p, "Nests.Stroke").wish
			expect(wish.kind).toBe("sky")
			expect(t.Content("Coats").ById[wish.coat] ~= nil).toBe(true)
			expect(wish.coat ~= w:Egg(p, id).coat).toBe(true)
			w.h:Advance(1)
			local backs = w.h:Client(p).global.Nests.backs
			expect(backs["u" .. p.UserId].sky).toBe(wish.coat)
			w.sky.jelly = if wish.coat == "frost" then "candy" else "frost"
			w:Ride(p, JELLY.x, JELLY.z, 3)
			expect(w:Egg(p, id).granted).toBe(0)
			w.sky.jelly = wish.coat
			w:Ride(p, JELLY.x, JELLY.z, 2)
			expect(w:Egg(p, id).granted).toBe(1)
			expect(w.h:LastEvent(p, "Nests.Liked").payload.kind).toBe("sky")
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].sky).toBe(false)
		end)

		it("is never asked for where nobody can make it", function()
			local w, p = carrying(false)
			w.size[p] = 3
			expect(w.h:Call(p, "Nests.Stroke").wish.kind ~= "sky").toBe(true)
		end)
	end)

	describe("The weather it is carried through", function()
		local function carrying()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			w:Egg(p, id).ask = 0
			return w, p, id
		end

		it("gets into it after a whole minute, and it is born wearing it", function()
			local w, p, id = carrying()
			w.sky.jelly = "frost"
			w:Ride(p, JELLY.x, JELLY.z, 59)
			expect(w:Egg(p, id).coat).toBe("golden")
			w:Ride(p, JELLY.x, JELLY.z, 1)
			expect(w:Egg(p, id).coat).toBe("frost")
			expect(w.h:LastEvent(p, "Nests.Dyed").payload.coat).toBe("frost")
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].coat).toBe("frost")
			-- the first one stays
			w.sky.jelly = "candy"
			w:Ride(p, JELLY.x, JELLY.z, 200)
			expect(w:Egg(p, id).coat).toBe("frost")
			w:Egg(p, id).warm.jelly = 2390
			w:Ride(p, JELLY.x, JELLY.z, 11)
			expect(w.h:Call(p, "Nests.Open", { egg = id }).coat).toBe("frost")
			expect(w.sewn).toEqual({ { player = p, land = "jelly", piece = "native" } })
		end)

		it("does nothing under a clear sky or to somebody who sleeps, and is no native elsewhere", function()
			local w, p, id = carrying()
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).coat).toBe("golden")
			w.sky.toon = "frost"
			w:Ride(p, 0, 0, 60)
			expect(w:Egg(p, id).coat).toBe("frost")
			w:Egg(p, id).warm.jelly = 2390
			w:Ride(p, JELLY.x, JELLY.z, 11)
			w.h:Call(p, "Nests.Open", { egg = id })
			expect(w.sewn).toEqual({})
		end)

		it("comes out of a jar as well, one jar for one egg", function()
			local w, p, id = carrying()
			w.h:Reject(p, "Nests.Pour", { egg = id, coat = "candy" })
			expect(w.h:System("Nests"):Jar(p, "candy")).toBe(1)
			w.h:Advance(2)
			w.h:Reject(p, "Nests.Pour", { egg = "e77", coat = "candy" })
			w.h:Advance(2)
			expect(w.h:Call(p, "Nests.Pour", { egg = id, coat = "candy" }).left).toBe(0)
			expect(w:Egg(p, id).coat).toBe("candy")
			expect(w.h:Section(p, "Nests").jars.candy).toBeNil()
			w.h:Advance(2)
			-- the same once more would be a jar for nothing
			w.h:System("Nests"):Jar(p, "candy")
			expect(w.h:Reject(p, "Nests.Pour", { egg = id, coat = "candy" })).toBe("It wears that already.")
			expect(w.h:Section(p, "Nests").jars.candy).toBe(1)
			-- not from afar over one that lies at home
			w.h:Call(p, "Nests.Carry", { egg = "none" })
			w.at[p] = { x = 0, z = 0 }
			w.h:System("Nests"):Jar(p, "ember")
			w.h:Advance(2)
			expect(w.h:Reject(p, "Nests.Pour", { egg = id, coat = "ember" })).toBe("Only at your own nest.")
		end)
	end)

	describe("In a bed of stuff", function()
		it("hatches over night as what it lay in, also while she is away", function()
			local w = World.new(t)
			local p = w:Join()
			w.bag[p].plush = 50
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Reject(p, "Nests.Bed", { egg = id, stuff = "jelly" })
			w.h:Advance(2)
			w.h:Call(p, "Nests.Bed", { egg = id, stuff = "plush" })
			expect(w.bag[p].plush).toBe(10)
			w.h:Advance(2)
			w.h:Reject(p, "Nests.Bed", { egg = id, stuff = "plush" })
			w.h:Reject(p, "Nests.Open", { egg = id })
			local bag, row = w.bag[p], w.at[p]
			p = w.h:Rejoin(p, 24 * HOUR)
			w.bag[p], w.at[p] = bag, row
			expect(w.h:Call(p, "Nests.Open", { egg = id }).stuff).toBe("plush")
		end)

		it("gives everything back when it is taken out again", function()
			local w = World.new(t)
			local p = w:Join()
			w.bag[p].plush = 40
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Bed", { egg = id, stuff = "plush" })
			w.h:Call(p, "Nests.Carry", { egg = id })
			expect(w.bag[p].plush).toBe(40)
			expect(w:Egg(p, id).bed).toBe(false)
		end)

		it("hatches one egg a night: first the one beside the biggest sleeper", function()
			local Calendar, Rules = t.Content("Calendar"), t.Shared("Nests", "Rules")
			local w = World.new(t)
			local p = w:Join()
			w.step[p] = 6 -- three nests
			w.bag[p].plush = 120
			local ids = {}
			for index = 1, 3 do
				ids[index] = w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" })
				w.h:Call(p, "Nests.Bed", { egg = ids[index], stuff = "plush" })
				w.h:Advance(2)
			end
			local now = w.h.adapters.Clock.Unix()
			local today = Calendar.day(now)
			local function days()
				local list = {}
				for index, id in ids do
					local till = w:Egg(p, id).till
					expect(Calendar.day(till - 1)).toBe(Calendar.day(till) - 1) -- in the morning
					list[index] = Calendar.day(till) - today
				end
				return list
			end
			-- nobody sleeps there: one after the other, the oldest first
			local home = w.at[p]
			w.at[p] = { x = JELLY.x, z = JELLY.z }
			w.h:Advance(6)
			expect(days()).toEqual({ 1, 2, 3 })
			-- she sets a house down beside the third one, and rides on
			local cot = t.Shared("Nests", "Config").COTS[3]
			w.out[p] = { { x = w.NEST.x + cot[1], z = w.NEST.z + cot[2] + 1, size = 2 } }
			w.h:Advance(6)
			expect(days()).toEqual({ 2, 3, 1 })
			-- it stays so while she is not there; in the morning there is one, and only one
			local bag, step = w.bag[p], w.step[p]
			w.out[p] = {}
			p = w.h:Rejoin(p, w:Egg(p, ids[3]).till - w.h.adapters.Clock.Unix())
			w.bag[p], w.step[p], w.at[p] = bag, step, home
			w.h:Advance(6)
			expect(w.h:Reject(p, "Nests.Open", { egg = ids[1] })).toBe("It is not ready yet.")
			w.h:Advance(2)
			expect(w.h:Call(p, "Nests.Open", { egg = ids[3] }).stuff).toBe("plush")
			-- a clock that has been turned back changes nothing that is ready
			local eggs = { e1 = { bed = "plush", till = 100, lap = 0 } }
			expect(#Rules.nights(eggs, 200)).toBe(0)
			expect(eggs.e1.till).toBe(100)
		end)

		it("takes one egg for each nest", function()
			local w = World.new(t)
			local p = w:Join()
			w.bag[p].plush = 80
			local a = w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" })
			local b = w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" })
			w.h:Call(p, "Nests.Bed", { egg = a, stuff = "plush" })
			w.h:Advance(2)
			expect(w.h:Reject(p, "Nests.Bed", { egg = b, stuff = "plush" })).toBe(
				"Every nest has an egg in it."
			)
			expect(w.bag[p].plush).toBe(40)
		end)
	end)

	describe("The egg that hops after her", function()
		local function stray(w, p)
			w.at[p] = { x = 0, z = 0, r = 0 }
			expect(w.h:System("Nests"):Stray(p, "boolet")).toBe(true)
			local place = w.h:Session(p, "Nests").stray
			-- it stands behind her: north is -z, so behind is +z
			expect(place.z > 0).toBe(true)
			return place
		end

		it("asks four times for a size and hatches after the fourth", function()
			local w = World.new(t)
			local p = w:Join()
			local place = stray(w, p)
			w.at[p] = { x = place.x, z = place.z }
			local id = w.h:Call(p, "Nests.Adopt").egg
			for sits = 1, 4 do
				for _ = 1, 130 do
					if w:Egg(p, id).wish then
						break
					end
					w.h:Advance(1)
				end
				local wish = w:Egg(p, id).wish.size
				expect(wish ~= (w.size[p] or 1)).toBe(true) -- never what she is already
				expect(wish <= 2).toBe(true) -- with four lights nobody is a hill
				w.h:Reject(p, "Nests.Open", { egg = id })
				w.size[p] = wish
				w.h:Advance(8)
				expect(w:Egg(p, id).sits).toBe(sits)
			end
			w.at[p] = { x = 0, z = 1300 }
			expect(w.h:Call(p, "Nests.Open", { egg = id }).stuff).toBe("jelly")
			expect(w.joined[1].new.way).toBe("lostEgg")
			expect(w.rested[p]).toBe(true)
		end)

		it(
			"comes by itself with the seventh friend or after four hours, and not again while the way rests",
			function()
				local w = World.new(t)
				local p = w:Join()
				w.at[p] = { x = 0, z = 0, r = 0 }
				local function look(times)
					for _ = 1, times do
						w.ways.lostEgg(w.h.adapters.Clock.Now())
					end
					return w.h:Session(p, "Nests").stray
				end
				expect(look(400)).toBe(false) -- three friends
				for n = 4, 7 do
					w.friends[p]["m" .. n] = { line = "inklet", stuff = "ink", memories = {} }
				end
				w.busy[p] = "ring"
				expect(look(400)).toBe(false)
				w.busy[p] = nil
				expect(look(400).line).toBe("pengling") -- one she lacks
				w.h:Advance(182) -- she has not looked round: gone, and it stays away for a while
				expect(look(400)).toBe(false)
				w.h.adapters.advance(1200)
				expect(look(400) ~= false).toBe(true)

				local q = w:Join()
				w.at[q] = { x = 0, z = 0, r = 0 }
				w.played = 14400
				w.rested[q] = true
				look(400)
				expect(w.h:Session(q, "Nests").stray).toBe(false)
				w.rested[q] = nil
				look(400)
				expect(w.h:Session(q, "Nests").stray ~= false).toBe(true)
			end
		)

		it("is as happy with a friend who sits in for her", function()
			local w = World.new(t)
			local p, q = w:Join(), w:Join()
			local id = w.h:System("Nests"):Give(p, { line = "boolet", way = "lostEgg" })
			w.at[p], w.at[q] = { x = 0, z = 0 }, { x = 400, z = 0 }
			w.h:Advance(26)
			w.size[q] = w:Egg(p, id).wish.size
			w.h:Advance(8)
			expect(w:Egg(p, id).sits).toBe(0) -- too far away
			w.at[q] = { x = 10, z = 0 }
			w.h:Advance(8)
			expect(w:Egg(p, id).sits).toBe(1)
		end)

		it("only shivers when nobody sits down, and asks again", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:System("Nests"):Give(p, { line = "boolet", way = "lostEgg" })
			w.h:Advance(26)
			expect(w:Egg(p, id).wish ~= false).toBe(true)
			w.h:Advance(31)
			expect(w:Egg(p, id).wish).toBe(false)
			expect(w.h:LastEvent(p, "Nests.Sat").payload.well).toBe(false)
			w.h:Advance(61)
			expect(w:Egg(p, id).wish ~= false).toBe(true)
			expect(w:Egg(p, id).sits).toBe(0)
		end)

		it("holds no wish of yesterday against her, and asks anew once she is up", function()
			for _, up in { true, false } do
				local w = World.new(t)
				local p = w:Join()
				local id = w.h:System("Nests"):Give(p, { line = "boolet", way = "lostEgg" })
				w.h:Advance(26)
				local egg = w:Egg(p, id)
				egg.sits = 1
				expect(egg.wish ~= false).toBe(true)
				w.h:Leave(p)
				w.h.adapters.advance(14 * 86400)
				p = w:Join(p.UserId)
				expect(w:Egg(p, id).wish).toBe(false)
				w.h:Advance(20)
				expect(w:Egg(p, id).wish).toBe(false) -- nothing begins before her first step
				if up then
					w:Tell(p, "Home.Up", { woke = true })
					w.h:Advance(2)
				else
					w.h:Advance(7) -- nobody has said that she is up
				end
				expect(w:Egg(p, id).wish ~= false).toBe(true)
				expect(w:Egg(p, id).sits).toBe(1)
				expect(#w.h:Events(p, "Nests.Sat")).toBe(0)
			end
		end)

		it("does not come from afar, nor twice, and waits while she fights", function()
			local w = World.new(t)
			local p = w:Join()
			w.h:Reject(p, "Nests.Adopt")
			w.h:Advance(2)
			stray(w, p)
			w.at[p] = { x = 400, z = 0 }
			w.h:Reject(p, "Nests.Adopt")
			w.h:Advance(200) -- it has gone
			expect(w.h:Session(p, "Nests").stray).toBe(false)
			local id = w.h:System("Nests"):Give(p, { line = "boolet", way = "lostEgg" })
			expect(w.h:System("Nests"):Stray(p)).toBe(false)
			w.busy[p] = "ring"
			w.h:Advance(300)
			expect(w:Egg(p, id).wish).toBe(false)
			expect(w.h:Reject(p, "Nests.Carry", { egg = id })).toBe("This one walks by itself.")
		end)
	end)
end
