-- HeroStudio in the open world, the server: what deeds give, what the tailor and the shop take, what the others see.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look, Rows, Rules =
		t.Shared("HeroStudio", "Look"), t.Shared("HeroStudio", "Rows"), t.Shared("HeroStudio", "Rules")

	local function start(sewn, friends)
		local at = {}
		local h = t.TestKernel.new({
			systems = { "bag", "hero_studio" },
			stubs = {
				Mount = {
					Where = function(_, p)
						return at[p]
					end,
				},
				Story = {
					Sewn = function(_, _, land, piece)
						return (sewn or {})[land .. "/" .. piece] == true
					end,
				},
				Friends = {
					List = function()
						local ids = {}
						for id in friends or {} do
							table.insert(ids, id)
						end
						return ids
					end,
					Get = function(_, _, id)
						return { line = (friends or {})[id] }
					end,
				},
				Dreams = {},
				Hills = {},
			},
		})
		local p = h:Join()
		return h, p, h:System("HeroStudio"), h:Section(p, "HeroStudio"), at
	end
	local function tell(h, topic, p, what)
		h.kernel.Bus:Publish(topic, p, what)
	end

	describe("HeroStudio in the open world", function()
		it("somebody new is a whole person before the first choice, and everybody a different one", function()
			local h, p, studio = start()
			local q = h:Join()
			local mine = Look.read(studio:Code(p))
			expect(mine.wear.top ~= nil and mine.wear.bottom ~= nil).toBe(true)
			expect(studio:Code(p) ~= studio:Code(q)).toBe(true)
			expect(h:Client(q).global.HeroStudio.looks["u" .. p.UserId]).toBe(studio:Code(p))
		end)

		it("deeds give their piece, once", function()
			local h, p, studio, save = start()
			for _ = 1, 2 do
				tell(h, "Hills.Over", p, { key = "g_toon_1", land = "toon", share = 1 })
				tell(h, "Friends.Joined", p, { id = "m1", line = "budling", way = "ring" })
				tell(h, "Story.Heart", p, { land = "toon", hearts = 1, piece = "champion1" })
			end
			for _, id in { "hill/g_toon_1", "friend/budling", "sewn/toon/champion1" } do
				expect(studio:Has(p, Rows.From[id][1].path)).toBe(true)
			end
			local count = 0
			for _ in save.owned do
				count += 1
			end
			expect(count).toBe(3)
		end)

		it(
			"a patch that holds two things gives both at once: the Baron's small underpants and his stand",
			function()
				local h, p, studio = start()
				local list = Rows.From["sewn/toon/baron"]
				expect({ list[1].path, list[2].path }).toEqual({ "hat/undies", "pose/flex" })
				tell(h, "Story.Heart", p, { land = "toon", hearts = 1, piece = "baron" })
				expect(studio:Has(p, "hat/undies")).toBe(true)
				expect(studio:Has(p, "pose/flex")).toBe(true)
			end
		)

		it("a dream pays for floors that are done, not for falling asleep", function()
			local h, p, studio = start()
			local function dream(floors)
				tell(h, "Dreams.Began", p, { dream = "d", place = "neon", trouble = "x", wish = "y" })
				tell(h, "Dreams.Woke", p, { dream = "d", floors = floors })
			end
			local list = Rows.From["dream/neon"]
			dream(2)
			expect(studio:Has(p, list[1].path)).toBe(false)
			dream(6)
			expect(studio:Has(p, list[2].path)).toBe(true)
			expect(studio:Has(p, list[3].path)).toBe(false)
		end)

		it("the tailor sews in his land, what he shows, for stuff", function()
			local h, p, studio, save, at = start()
			local list = Rows.From["tailor/toon"]
			local path = list[1].path
			local function buy(what)
				h:Advance(2)
				return h:Reject(p, "HeroStudio.Buy", { path = what })
			end
			expect(buy(path)).toContain("in his land")
			at[p] = { x = 0, y = 0, z = 0, land = "jelly" }
			expect(buy(path)).toContain("in his land")
			at[p].land = "toon"
			expect(buy(path)).toContain("more of it")
			expect(buy(list[#list].path)).toContain("comes first")
			expect(buy(Rows.From["dream/neon"][1].path)).toContain("cannot be bought")
			h:System("Bag"):Add(p, "stuff", t.Content("Lands").ById.toon.stuff, list[1].way.n + 5, "test")
			h:Advance(2)
			expect(h:Call(p, "HeroStudio.Buy", { path = path }).left).toBe(5)
			expect(studio:Has(p, path)).toBe(true)
			expect(table.find(Rules.offer(save, "tailor/toon", 1), path)).toBeNil()
		end)

		it("the tailors sew one a day, and again the next", function()
			local h, p, _, _, at = start()
			at[p] = { x = 0, y = 0, z = 0, land = "toon" }
			h:System("Bag"):Add(p, "stuff", t.Content("Lands").ById.toon.stuff, 500, "test")
			local save = h:Section(p, "HeroStudio")
			local function buy(call)
				h:Advance(2)
				local day = t.Content("Calendar").day(h.kernel.Clock.Now())
				return h[call](h, p, "HeroStudio.Buy", { path = Rules.offer(save, "tailor/toon", day)[1] })
			end
			buy("Call")
			local left = h:System("Bag"):Count(p, "stuff", t.Content("Lands").ById.toon.stuff)
			expect(buy("Reject")).toContain("Tomorrow")
			expect(h:System("Bag"):Count(p, "stuff", t.Content("Lands").ById.toon.stuff)).toBe(left)
			save.hands.tailor.at -= 1 -- a night later
			buy("Call")
		end)

		it("two outfits sent in turn reach the others once a second, and the last one stays", function()
			local h, p, studio = start()
			local q = h:Join()
			local one = Look.read(studio:Code(p))
			local two = Look.copy(one)
			two.wear.top = if one.wear.top == "nova" then "hatchlingtee" else "nova"
			h:Advance(3)
			local seen, last = 0, h:Client(q).global.HeroStudio.looks["u" .. p.UserId]
			for i = 1, 12 do
				h:Call(
					p,
					"HeroStudio.Save",
					{ outfit = 1, code = Look.code(if i % 2 == 0 then one else two) }
				)
				h:Advance(0.5)
				local now = h:Client(q).global.HeroStudio.looks["u" .. p.UserId]
				seen += if now ~= last then 1 else 0
				last = now
			end
			expect(seen <= 7).toBe(true)
			h:Advance(2)
			expect(h:Client(q).global.HeroStudio.looks["u" .. p.UserId]).toBe(studio:Code(p))
		end)

		it("whoever likes who she is has chosen, and her phone hears of it", function()
			local h, p, studio, save = start(nil, { m1 = "budling" })
			save.owned = {} -- her very first friend came by himself, after she had joined
			expect(h:Client(p).profile.HeroStudio.first).toBe(false)
			h:Call(p, "HeroStudio.Save", { outfit = 1, code = studio:Code(p) })
			h:Advance(1)
			expect(h:Client(p).profile.HeroStudio.first).toBe(true)
			local face = Rows.From["friend/budling"][1].path
			expect(studio:Has(p, face)).toBe(true)
			-- It sparkles until she has worn it.
			expect(h:Client(p).profile.HeroStudio.fresh[face]).toBe(true)
			local look = Look.read(studio:Code(p))
			look.wear[Rows.ById[face].slot] = Rows.ById[face].id
			h:Advance(2)
			h:Call(p, "HeroStudio.Save", { outfit = 1, code = Look.code(look) })
			h:Advance(1)
			expect(h:Client(p).profile.HeroStudio.fresh[face]).toBeNil()
		end)

		it("the shop takes stars", function()
			local h, p, studio, save = start()
			local day = t.Content("Calendar").day(h.kernel.Clock.Now())
			local path = Rules.offer(save, "shop", day)[1]
			expect(h:Reject(p, "HeroStudio.Buy", { path = path })).toContain("stars")
			h:System("Bag"):Add(p, "star", "all", 1000, "test")
			h:Advance(2)
			h:Call(p, "HeroStudio.Buy", { path = path })
			expect(studio:Has(p, path)).toBe(true)
		end)

		it("what was done before the piece had a place is there at the next visit", function()
			local _, p, studio = start({ ["toon/hole2"] = true }, { m1 = "budling" })
			expect(studio:Has(p, Rows.From["sewn/toon/hole2"][1].path)).toBe(true)
			expect(studio:Has(p, Rows.From["friend/budling"][1].path)).toBe(true)
		end)

		it(
			"in her first evening she is told at once, back after a night only when two minutes are over",
			function()
				local h, p, studio = start()
				local piece = Rows.From["friend/budling"][1].path
				h:Advance(5)
				tell(h, "Friends.Joined", p, { id = "m1", line = "budling", way = "ring" })
				expect(#h:Events(p, "HeroStudio.Got")).toBe(1)
				local again = h:Rejoin(p, 9 * 3600)
				local before = #h:Events(again, "HeroStudio.Got")
				h:Advance(40)
				tell(h, "Hills.Over", again, { key = "g_toon_1", land = "toon", share = 1 })
				local hill = Rows.From["hill/g_toon_1"][1].path
				expect(studio:Has(again, hill)).toBe(true) -- hers at once
				h:Advance(80)
				expect(#h:Events(again, "HeroStudio.Got")).toBe(before)
				h:Advance(10)
				expect(#h:Events(again, "HeroStudio.Got")).toBe(before + 1)
				expect(h:LastEvent(again, "HeroStudio.Got").payload.paths).toEqual({ hill })
				-- What she buys herself is answered at once, however short she has been here.
				local shopper = h:Rejoin(again, 9 * 3600)
				h:System("Bag"):Add(shopper, "star", "all", 1000, "test")
				h:Advance(3)
				local had = #h:Events(shopper, "HeroStudio.Got")
				local day = t.Content("Calendar").day(h.kernel.Clock.Now())
				h:Call(shopper, "HeroStudio.Buy", {
					path = Rules.offer(h:Section(shopper, "HeroStudio"), "shop", day)[1],
				})
				expect(#h:Events(shopper, "HeroStudio.Got")).toBe(had + 1)
				expect(studio:Has(shopper, piece)).toBe(true)
				-- Whoever leaves before it was told: nothing breaks, and it is hers.
				local short = h:Rejoin(shopper, 9 * 3600)
				tell(h, "Hills.Over", short, { key = "g_toon_2", land = "toon", share = 1 })
				h:Leave(short)
				h:Advance(130)
			end
		)
	end)
end
