-- Muchlings, their sacks, and champions: what one gets, what one never loses, and what a cheat gets.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Cast = t.Shared("Folk", "Rules"), t.Shared("Folk", "Cast")
	local Config, Looks = t.Shared("Folk", "Config"), t.Shared("Folk", "Looks")

	local function won()
		local w = World.new(t)
		local p = w:Join()
		w:To(p, "nib")
		w.h:Call(p, "Folk.Greet", { who = "nib" })
		w:End(true)
		w.h:Advance(1)
		return w, p, w.h:Section(p, "Folk")
	end

	describe("Folk", function()
		it("walk their roads: never a leap, rests at every stop, the same for everybody", function()
			for who, one in Cast.Muchlings do
				for day = 1, 6 do
					local road = Rules.road(one.land, who)
					local began = (20000 + day) * t.Content("Lands").DAY - 700 -- over the midnight of the land as well
					expect(road.long > 300).toBe(true)
					local px, pz = Rules.walk(road, began)
					local moved, rested = 0, 0
					for second = 1, t.Content("Lands").DAY do
						local x, z, dx, dz, goes = Rules.walk(road, began + second)
						expect(math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) <= Config.PACE + 0.01).toBe(true)
						expect(math.abs(dx * dx + dz * dz - 1) < 0.01).toBe(true)
						moved += if goes then 1 else 0
						rested += if goes then 0 else 1
						px, pz = x, z
					end
					expect(moved > 500 and rested > 200).toBe(true)
				end
			end
		end)

		it("have everything they need: a look, a name, words, a team, a place", function()
			local Lines = t.Content("Lines")
			for _, list in { Cast.Muchlings, Cast.Champions } do
				for who, one in list do
					expect(Looks[who] ~= nil).toBe(true)
					expect(#one.name > 0 and #one.say.hello > 0 and #one.say.lost > 0 and #one.say.won > 0).toBe(
						true
					)
					for _, word in if one.back then { "beaten", "lost", "hill", "family" } else {} do
						expect(#one.back[word] > 0 and #one.back[word] <= 25).toBe(true) -- a bubble holds no more
					end
					expect(list ~= Cast.Champions or one.back ~= nil).toBe(true)
					for _, line in one.team or {} do
						expect(Lines.ById[line] ~= nil).toBe(true)
					end
					for _, stuff in one.stuffs or {} do
						expect(t.Content("Stuffs").ById[stuff] ~= nil).toBe(true)
					end
					expect(one.stuffs == nil or #one.stuffs == #one.team).toBe(true)
				end
			end
			local w = World.new(t)
			for who in Cast.Champions do
				expect(w.h:System("Folk"):Where(who) ~= nil).toBe(true)
			end
		end)

		it(
			"carry somebody of another land, in the stuff of theirs, and a legend in every ninth sack",
			function()
				for opened = 0, 40 do
					local line, legend = Rules.sack("nib", "toon", 100 + opened, opened)
					expect(legend).toBe(opened % 9 == 8)
					expect(table.find({ "budling", "staticat", "inklet", "cometkit" }, line)).toBeNil()
					-- as fixed as the morning
					expect(Rules.sack("nib", "toon", 100 + opened, opened)).toBe(line)
					local team = Rules.team("nib", "toon", 100 + opened, opened)
					expect(#team).toBe(3)
					for _, one in team do
						expect(one.line ~= line).toBe(true)
					end
				end
			end
		)

		it("fight only with somebody who stands there", function()
			local w = World.new(t)
			local p = w:Join()
			w.at[p] = { x = 5000, z = 0 }
			w.h:Reject(p, "Folk.Greet", { who = "nib" })
			w.h:Advance(2)
			w.h:Reject(p, "Folk.Greet", { who = "nobody" })
			expect(#w.fights).toBe(0)
			w.h:Advance(2)
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			local foe = w.fights[1].foe
			expect(foe.kind).toBe("rival")
			expect(#foe.team).toBe(3)
			expect(foe.size).toBe(2) -- four lights: a house
			-- he does not run away from the ring
			local x, z = w.h:System("Folk"):Where("nib")
			w.h:Advance(60)
			local X, Z = w.h:System("Folk"):Where("nib")
			expect(X == x and Z == z).toBe(true)
			w:End(false)
			w.h:Advance(Config.AFTER + 90)
			X, Z = w.h:System("Folk"):Where("nib")
			expect(X == x and Z == z).toBe(false)
		end)

		it("show their next body earlier after each lost ring, and learn from a won one", function()
			local w = World.new(t)
			local p = w:Join()
			local early = {}
			for _ = 1, 6 do
				w:To(p, "nib")
				w.h:Call(p, "Folk.Greet", { who = "nib" })
				table.insert(early, w.fights[#w.fights].foe.early)
				w:End(false)
				w.h:Advance(2)
			end
			expect(early[1]).toBe(0)
			expect(early[2] > 0.19 and early[3] > early[2]).toBe(true)
			expect(early[6]).toBe(Config.EARLIEST)
			-- both laughed: that is neither a lost ring nor a won one
			local losses = w.h:Section(p, "Folk").met.nib.losses
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			w:End("draw")
			w.h:Advance(2)
			expect(w.h:Section(p, "Folk").met.nib.losses).toBe(losses)
			expect(w.h:LastEvent(p, "Folk.Met").payload.draw).toBe(true)
			expect(w.h:System("Folk"):Beaten(p, "nib")).toBe(false)
			expect(w.stars[p]).toBeNil()
			expect(w.h:Section(p, "Folk").sack).toBe(false)
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			expect(w.fights[#w.fights].foe.brain).toBe(Cast.Muchlings.nib.brains[1])
			w:End(true)
			w.h:Section(p, "Folk").sack = false
			w.h:Advance(2)
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			expect(w.fights[#w.fights].foe.brain).toBe(Cast.Muchlings.nib.brains[2])
			expect(w.fights[#w.fights].foe.early).toBe(0)
		end)

		it("leave the sack to whoever wins: three knots, the right body, when it wriggles", function()
			local w, p, save = won()
			expect(w.stars[p]).toBe(150)
			expect(save.sack ~= false).toBe(true)
			expect(w.h:LastEvent(p, "Folk.Met").payload.sack).toBe(true)
			local line = save.sack.line
			for step = 1, 3 do
				-- the wrong body
				w:Grow(p, 3)
				w:Until(true)
				expect(w.h:Call(p, "Folk.Untie", {}).slip).toBe("size")
				w.h:Advance(1)
				-- the wrong moment
				w:Grow(p, step - 1)
				w:Until(false)
				expect(w.h:Call(p, "Folk.Untie", {}).slip).toBe("still")
				expect(save.sack.step).toBe(step)
				w.h:Advance(1)
				w:Until(true)
				local got = w.h:Call(p, "Folk.Untie", {})
				if step < 3 then
					expect(got.step).toBe(step + 1)
				else
					expect(got.line).toBe(line)
				end
				w.h:Advance(1)
			end
			expect(#w.joined).toBe(1)
			expect(w.joined[1].new.way).toBe("freed")
			expect(w.joined[1].new.stuff).toBe("ink")
			expect(save.sack).toBe(false)
			expect(save.opened).toBe(1)
			w.h:Reject(p, "Folk.Untie", {})
			expect(#w.joined).toBe(1)
		end)

		it("ask no house of somebody who cannot be one", function()
			local w = World.new(t)
			local p = w:Join()
			w.pool[p] = 1
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			expect(w.fights[1].foe.size).toBe(1)
			w:End(true)
			for _, knot in w.h:Section(p, "Folk").sack.knots do
				expect(Rules.size(knot) <= 1).toBe(true)
			end
		end)

		it("have one sack a day for everybody", function()
			local w, p, save = won()
			w.h:Advance(2)
			-- not a second one on top of the first
			w:To(p, "nib")
			w.h:Reject(p, "Folk.Greet", { who = "nib" })
			save.sack = false
			w.h:Advance(2)
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			w:End(true)
			expect(save.sack).toBe(false)
			expect(w.stars[p]).toBe(150)
			w.h:Advance(1500, 5)
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			w:End(true)
			expect(save.sack ~= false).toBe(true)
			expect(w.stars[p]).toBe(300)
		end)

		it("give a sack to each of two who fight together", function()
			local w = World.new(t)
			local p, q = w:Join(1001), w:Join(1002)
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			w:End(true, 1, { p, q })
			expect(w.h:Section(p, "Folk").sack ~= false).toBe(true)
			expect(w.h:Section(q, "Folk").sack ~= false).toBe(true)
		end)

		it("nobody loses a sack: gone away, gone home, ranch full", function()
			local w, p, save = won()
			w.at[p] = { x = 640, z = 640 }
			w.h:Advance(3)
			expect(save.sack.home).toBe(true)
			-- the ranch gets up and walks off: the sack goes along
			w.walks = { x = 500, z = 700 }
			w.h:Advance(2)
			expect(save.sack.x > 400 and save.sack.z > 600).toBe(true)
			w.walks = nil
			w.h:Advance(2)
			local x, z = save.sack.x, save.sack.z
			w.at[p] = { x = 0, z = 0 }
			w.h:Reject(p, "Folk.Untie", {})
			w.at[p] = { x = x, z = z }
			w.full = true
			for step = 1, 3 do
				w:Grow(p, step - 1)
				w.h:Advance(1)
				w:Until(true)
				if step < 3 then
					w.h:Call(p, "Folk.Untie", {})
				else
					w.h:Reject(p, "Folk.Untie", {})
				end
			end
			expect(save.sack ~= false).toBe(true)
			w.full = false
			w.h:Advance(1)
			w.h:Call(p, "Folk.Untie", {})
			expect(#w.joined).toBe(1)
			-- and over the night
			local w2, p2 = won()
			local back = w2.h:Rejoin(p2)
			w2.at[back] = { x = 0, z = 0 }
			w2.h:Advance(3)
			expect(w2.h:Section(back, "Folk").sack.home).toBe(true)
		end)

		it("champions want a happy land first, then pay once, and a little every week", function()
			local w = World.new(t)
			local p = w:Join()
			w:To(p, "honk")
			w.h:Reject(p, "Folk.Greet", { who = "honk" })
			w.hearts[p] = 4
			w.h:Advance(2)
			w.h:Call(p, "Folk.Greet", { who = "honk" })
			expect(w.fights[1].foe.brain).toBe("ducks")
			expect(w.fights[1].foe.hops).toBe(false)
			w:End(true)
			expect(w.stars[p]).toBe(250)
			expect(w.sewn[p]).toEqual({ ["toon champion1"] = true })
			expect(#w.prizes).toBe(1)
			expect(w.h:System("Folk"):Beaten(p, "honk")).toBe(true)
			w.h:Advance(2)
			w.h:Call(p, "Folk.Greet", { who = "honk" })
			w:End(true)
			expect(w.stars[p]).toBe(250)
			expect(w.h:LastEvent(p, "Folk.Met").payload.again).toBe(true)
			w.h:Advance(1500, 5) -- the next day of the game is still this week
			w.h:Call(p, "Folk.Greet", { who = "honk" })
			w:End(true)
			expect(w.stars[p]).toBe(250)
			w.h:Section(p, "Folk").met.honk.week -= 1 -- Saturday
			w.h:Advance(2)
			w.h:Call(p, "Folk.Greet", { who = "honk" })
			w:End(true)
			expect(w.stars[p]).toBe(400)
			expect(w.h:LastEvent(p, "Folk.Met").payload.again).toBe(false)
			expect(#w.prizes).toBe(1)
		end)

		it(
			"a champion fought from Friday night into Saturday pays for the old week, and once more for the new one",
			function()
				local Calendar = t.Content("Calendar")
				local w = World.new(t)
				local p = w:Join()
				w.hearts[p] = 4
				w:To(p, "honk")
				local now = w.h.adapters.Clock.Unix()
				local turn = now -- the next Saturday, 05:00
				while Calendar.week(turn) == Calendar.week(now) do
					turn += 600
				end
				w.h.adapters.setTime(turn - 700)
				local old = Calendar.week(turn - 700)
				w.h:Advance(2)
				w:To(p, "honk")
				w.h:Call(p, "Folk.Greet", { who = "honk" })
				w.h.adapters.setTime(turn + 5)
				expect(Calendar.week(turn + 5)).toBe(old + 1)
				w:End(true)
				expect(w.h:Section(p, "Folk").met.honk.week).toBe(old)
				expect(w.stars[p]).toBe(250)
				w.h:Advance(2)
				w.h:Call(p, "Folk.Greet", { who = "honk" })
				w:End(true)
				expect(w.stars[p]).toBe(400)
				expect(w.h:Section(p, "Folk").met.honk.week).toBe(old + 1)
			end
		)

		it("his prize waits for room: the ranch, then the bag, then he keeps it for her", function()
			local w = World.new(t)
			local p = w:Join()
			w.hearts[p] = 10
			w.ranchFull = true
			w:To(p, "honk")
			w.h:Call(p, "Folk.Greet", { who = "honk" })
			w:End(true)
			expect(#w.prizes).toBe(0)
			expect(w.bagged).toEqual({ { player = p, recipe = "folk/prize_peg" } })
			expect(w.h:LastEvent(p, "Folk.Met").payload.prize).toBe(true)
			-- now the bag is full as well
			w.bagFull = true
			w.h:Advance(60)
			local who = ""
			for name, one in t.Shared("Folk", "Cast").Champions do
				who = if one.land == "toon" and one.n == 2 then name else who
			end
			w:To(p, who)
			w.h:Call(p, "Folk.Greet", { who = who })
			w:End(true)
			expect(#w.bagged).toBe(1)
			expect(w.h:LastEvent(p, "Folk.Met").payload.prize).toBe(false)
			expect(w.h:LastEvent(p, "Folk.Met").payload.owed).toBe(true)
			w.h:Advance(12)
			expect(#w.prizes).toBe(0)
			w.ranchFull = false
			w.h:Advance(12)
			expect(#w.prizes).toBe(1)
			expect(w.h:LastEvent(p, "Folk.Owed").payload.who).toBe(who)
			w.h:Advance(30)
			expect(#w.prizes).toBe(1) -- once
		end)

		it(
			"the clouds find the smoke of a camp, and a sack of a family that is gone holds somebody else",
			function()
				local w = World.new(t)
				local p = w:Join()
				w.h:Advance(3)
				local at = w.h:System("Folk"):Camp("toon")
				local row = w.h:Client(p).global.Folk.camps.toon
				expect(at).toEqual(row and { x = row.x, z = row.z } or nil)
				expect(w.h:System("Folk"):Camp("nowhere")).toBeNil()
				local mine = w.h:Section(p, "Folk")
				mine.sack = {
					who = "nib",
					line = "no_such_line",
					stuff = "ink",
					legend = false,
					knots = { 1 },
					step = 1,
					x = 0,
					z = 0,
					home = false,
				}
				w.h:System("Folk").PlayerAdded(p)
				expect(mine.sack.line ~= "no_such_line").toBe(true)
			end
		)

		it(
			"every ninth champion of a week is a light, and nobody beats the same one nine times for it",
			function()
				local w = World.new(t)
				local p = w:Join()
				w.hearts[p] = 10
				w:To(p, "honk")
				local mine = w.h:Section(p, "Folk")
				mine.wins = 7
				for _ = 1, 4 do
					w.h:Advance(2)
					w.h:Call(p, "Folk.Greet", { who = "honk" })
					w:End(true)
				end
				expect(mine.wins).toBe(8)
				expect(#w.grants).toBe(0)
				w.h:Advance(60)
				w:To(p, "baa")
				w.h:Call(p, "Folk.Greet", { who = "baa" })
				w:End(false)
				expect(mine.wins).toBe(8)
				w.h:Advance(2)
				w.h:Call(p, "Folk.Greet", { who = "baa" })
				w:End(true)
				expect(mine.wins).toBe(9)
				expect(w.grants).toEqual({ { player = p, reason = "champions_9" } })
				w.h:Advance(60)
				w:To(p, "bean")
				w.h:Call(p, "Folk.Greet", { who = "bean" })
				expect(w.fights[#w.fights].foe.hops).toBe(true) -- the third one swaps
			end
		)

		it("on the road for a week they give a jar and a silver piece, once", function()
			local Calendar = t.Content("Calendar")
			local Cast, Rules = t.Shared("Folk", "Cast"), t.Shared("Folk", "Rules")
			-- all of the open lands are out in as many weeks as there are open lands: with three of them each one three times in nine
			local open = 0
			for _, land in t.Content("Lands").List do
				open += if t.Content("Lands").open(land.id) then 1 else 0
			end
			local start: number, who, coat = 1800000000 - 7 * 86400, nil, nil
			local weeks = {}
			for later = 1, 9 do
				local at = start + later * 7 * 86400
				for name, one in Cast.Champions do
					if one.land ~= "toon" then
						continue
					end
					local wears = Rules.travels(one, Calendar.week(at))
					if wears then
						weeks[name] = (weeks[name] or 0) + 1
						if not who then
							who, coat = { name = name, at = at }, wears
						end
					end
				end
			end
			expect(weeks).toEqual({ honk = 9 // open, baa = 9 // open, bean = 9 // open })
			local w = World.new(t, { start = who.at })
			local p = w:Join()
			w.hearts[p] = 10
			w:To(p, who.name)
			for time = 1, 3 do
				w.h:Advance(2)
				w.h:Call(p, "Folk.Greet", { who = who.name })
				w:End(true)
				-- the first time is the first time, the one of another week is for the jar, the third one for fun
				expect(#w.jars).toBe(math.min(1, time - 1))
				if time == 1 then
					w.h:Section(p, "Folk").met[who.name].week -= 1
				end
			end
			expect(w.jars[1].coat).toBe(coat)
			expect(w.sewn[p]["toon turned" .. Cast.Champions[who.name].n]).toBe(true)
		end)

		it("hear only of their own rings", function()
			local w = World.new(t)
			local p = w:Join()
			w.h.kernel.Bus:Publish("Ring.Over", p, {
				fight = "f77",
				kind = "rival",
				won = true,
				foe = { key = "f_nib", line = "budling", stuff = "ink", size = 1 },
				beats = 1,
			})
			expect(w.h:Section(p, "Folk").sack).toBe(false)
			expect(w.stars[p]).toBeNil()
		end)
	end)
end
