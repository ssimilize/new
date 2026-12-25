-- Two cheats that worked until 24 December (previews/reports/cheats_2.md): into a dream whose wish has come true and out again, each time
-- with a new friend; and somebody who ends the dream of somebody else before her wish. Both are friends of the host here: strangers do not
-- get in at all.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- The real dreams, hands, friends, ledger, bag and mount. A host lies down on the grass, a guest stands beside her bubble.
	local function world()
		local h = t.TestKernel.new({
			systems = { "big", "bag", "land", "friends", "mount", "wild", "hold", "story", "dreams" },
		})
		local Mount, Friends = h:System("Mount"), h:System("Friends")
		local w =
			{ h = h, Mount = Mount, Friends = Friends, Bag = h:System("Bag"), Dreams = h:System("Dreams") }
		w.host, w.guest = h:Join(), h:Join()
		h.adapters.friends[w.guest.UserId] = { [w.host.UserId] = true }
		h:Advance(1)
		for _, one in { w.host, w.guest } do -- the film of the first evening is over, and it is her own day 40
			if Mount:Busy(one) then
				Mount:Give(one, Mount:Busy(one))
			end
			h:Session(one, "Dreams").came -= 40
		end
		w.rare = Friends:Join(w.host, { line = "eclipsette", stuff = "moon", way = "giveBack", start = 1 })
		local at = Mount:Where(w.host)
		Mount:Put(w.guest, at.x + 6, at.y, at.z, "test")
		h:Advance(1)
		w.id = h:Call(w.host, "Dreams.Begin", { ids = { w.rare } }).dream
		w.row = w.Dreams:Of(w.host)
		h:Advance(1)
		return w
	end

	describe("Dreams and a cheat", function()
		it("whoever only looks in takes no friend home", function()
			local w = world()
			local h, guest = w.h, w.guest
			-- The host has played her dream to its wish and stands on the last floor. She only has to stay.
			w.row.wished = true
			local before, stars, times = #w.Friends:List(guest), w.Bag:Count(guest, "star", "all"), 10
			local began = h.adapters.Clock.Unix()
			for _ = 1, times do
				h:Call(guest, "Dreams.Enter", { dream = w.id })
				h:Call(guest, "Dreams.Wake")
				h:Invoke(guest, "Hold.Give", { back = false })
				h:Advance(1)
			end
			local more, alike = #w.Friends:List(guest) - before, 0
			for _, id in w.Friends:List(guest) do
				local one = w.Friends:Get(guest, id)
				alike += if one.line == "eclipsette"
						and one.stuff == "moon"
						and one.way == "dreamer"
					then 1
					else 0
			end
			local paid = w.Bag:Count(guest, "star", "all") - stars
			print(
				string.format(
					"dreams: in and out %d times in %d seconds, no floor walked: %d new friends, %d of them the host's own kind, %d stars, trust %s, the dream still open %s",
					times,
					h.adapters.Clock.Unix() - began,
					more,
					alike,
					paid,
					tostring(w.Friends:Knows(guest, "eclipsette")),
					tostring(w.Dreams:Of(w.host) ~= nil)
				)
			)
			expect(more).toBe(0)
			expect(paid).toBe(0)
		end)

		it("a guest does not end her dream before her wish", function()
			local w = world()
			local h, row = w.h, w.row
			local Config, Make = t.Shared("Dreams", "Config"), t.Shared("Dreams", "Make")
			h:Call(w.guest, "Dreams.Enter", { dream = w.id })
			-- The last floor, its rooms done, its small thing found: she is on her way to where the wish is granted.
			row.first = row.floor - (Make.last(row.first, row.week) - row.first)
			row.found = 1
			for n in row.done do
				row.done[n] = true
			end
			local last = row.floor == Make.last(row.first, row.week)
			h:Advance(Config.SHORTEST + 1)
			local made = Make.floor(row, row.floor, row.door or nil)
			local x, z = Make.point(made.doors, -1.5 * 38, 60)
			local sx, sz = Config.slot(row.slot)
			w.Mount:Put(w.guest, sx + x, Config.HIGH, sz + z, "test")
			local answer =
				h:Invoke(w.guest, "Dreams.Reach", { dream = w.id, floor = row.floor + 1, door = 0 })
			local over = w.Dreams:Of(w.host) == nil
			print(
				string.format(
					"dreams: the last floor %s, the stranger's door ok %s, the host is awake %s, her wish came true %s",
					tostring(last),
					tostring(answer.ok),
					tostring(over),
					tostring(row.wished)
				)
			)
			expect(over and not row.wished).toBe(false)
		end)
	end)
end
