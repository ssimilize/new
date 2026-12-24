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

		it("needs three memories in common, the first Hill, a rested nest and the nest itself", function()
			local w = World.new(t)
			local p = w:Join()
			expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m3" })).toBe(
				"They need more memories together."
			)
			w.h:Advance(3)
			expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m1" })).toBe("It takes two friends.")
			w.h:Advance(3)
			expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m77" })).toBe("It takes two friends.")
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
			expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })).toBe("The nest is still resting.")
			w.h:Advance(4 * HOUR)
			w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
		end)

		it("comes from a second nest at the third home step, and never more than nine wait", function()
			local w = World.new(t)
			local p = w:Join()
			w.step[p] = 3
			w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
			w.h:Advance(3)
			w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" })
			w.h:Advance(3)
			w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })
			for _ = 1, 7 do
				w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" })
			end
			w.h:Advance(4 * HOUR)
			expect(w.h:Reject(p, "Nests.Lay", { a = "m1", b = "m2" })).toBe("Your nests are full.")
			-- a gift is never refused
			expect(w.h:System("Nests"):Give(p, { line = "jellow", way = "gift" }) ~= nil).toBe(true)
		end)
	end)

	describe("On her back", function()
		local function carrying()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Carry", { egg = id })
			return w, p, id
		end

		it("hatches as what the land is made of in which it was warm for ten minutes", function()
			local w, p, id = carrying()
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].line).toBe("staticat")
			w:Ride(p, JELLY.x, JELLY.z, 595)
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
			w:Ride(p, 0, 0, 601) -- ready in Toon, but nobody opens it
			w:Ride(p, JELLY.x, JELLY.z, 300)
			expect(w.h:Reject(p, "Nests.Open", { egg = id })).toBe("It is not ready yet.")
			local egg = w:Egg(p, id)
			expect(egg.warm.toon).toBe(600)
			expect(egg.warm.jelly >= 299).toBe(true)
			w:Ride(p, 0, 0, 2)
			expect(w.h:Call(p, "Nests.Open", { egg = id }).stuff).toBe("ink")
		end)

		it("is warmed faster by a big body, also by the one of a friend", function()
			local w, p, id = carrying()
			w.size[p] = 3
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).warm.jelly).toBe(200)
			w.size[p] = 0
			local q = w:Join()
			w.size[q] = 3
			w.at[q] = { x = JELLY.x + 80, z = JELLY.z }
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).warm.jelly).toBe(400)
			w.size[q] = 1 -- a horse eighty studs away warms nobody
			w:Ride(p, JELLY.x, JELLY.z, 100)
			expect(w:Egg(p, id).warm.jelly).toBe(500)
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

		it("likes three places in the lagoon, each once, and is a minute warmer for each", function()
			local w, p, id = carrying()
			local Rules = t.Shared("Nests", "Rules")
			local spots = { { x = 100, z = 1300 }, { x = -100, z = 1300 }, { x = 0, z = 1500 } }
			local seen = {}
			for n = 1, 3 do
				local like = Rules.like(w:Egg(p, id), "jelly", spots)
				seen[like.x .. " " .. like.z] = true
				w:Ride(p, like.x, like.z, 2)
				expect(w:Egg(p, id).likes.jelly).toBe(n)
				expect(w.h:LastEvent(p, "Nests.Liked").payload.n).toBe(n)
			end
			expect(seen).toEqual({ ["100 1300"] = true, ["-100 1300"] = true, ["0 1500"] = true })
			expect(Rules.like(w:Egg(p, id), "jelly", spots)).toBeNil()
			expect(w:Egg(p, id).warm.jelly >= 180).toBe(true)
			w:Ride(p, 100, 1300, 5)
			expect(w:Egg(p, id).likes.jelly).toBe(3)
		end)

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
			w:Ride(p, JELLY.x, JELLY.z, 601)
			w.full = true
			w.h:Reject(p, "Nests.Open", { egg = id })
			w.full = false
			w.h:Advance(2)
			w.h:Call(p, "Nests.Open", { egg = id })
		end)

		it("is still there after she was away, as warm as before", function()
			local w, p, id = carrying()
			w:Ride(p, JELLY.x, JELLY.z, 300)
			p = w.h:Rejoin(p, HOUR)
			expect(w:Egg(p, id).warm.jelly).toBe(300)
			expect(w.h:System("Nests"):Carried(p)).toBe(id)
			expect(w.h:Client(p).global.Nests.backs["u" .. p.UserId].stage).toBe(1)
		end)
	end)

	describe("In a bed of stuff", function()
		it("hatches after two hours as what it lay in, also while she is away", function()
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
			p = w.h:Rejoin(p, 2 * HOUR)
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

		it("is ready sooner beside a hill, and never sooner for a changed clock", function()
			local w = World.new(t)
			local p = w:Join()
			w.bag[p].plush = 40
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Bed", { egg = id, stuff = "plush" })
			w.size[p] = 3
			w.h:Advance(HOUR + 20)
			expect(w.h:Call(p, "Nests.Open", { egg = id }).stuff).toBe("plush")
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
				local wish = w:Egg(p, id).wish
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
