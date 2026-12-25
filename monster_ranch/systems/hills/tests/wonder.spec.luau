-- The wonders of the lands: when they come, that everybody meets them, and that no gong falls into one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wonders, Calendar = t.Content("Wonders"), t.Content("Calendar")
	local HOUR, MINUTE = Wonders.HOUR, 60
	local FROM = 1797000000 // HOUR * HOUR + Wonders.FIRST

	describe("The wonders", function()
		it("come after every third gong of their day, and the dog on Saturday", function()
			local seen = {}
			for hour = 0, 24 * 14 - 1 do
				local at = FROM + hour * HOUR
				local land, begins = Wonders.plan(at - 100, 0, {})
				expect(begins).toBe(at)
				expect(land ~= nil).toBe(true)
				seen[land] = (seen[land] or 0) + 1
				local weekday = (Calendar.day(at) + 3) % 7
				if weekday == 5 then
					expect(land == "toon" or land == "plush").toBe(true)
				elseif weekday == 1 then
					expect(land).toBe("jelly")
				end
			end
			expect(seen.toon > 24 and seen.plush > 24 and seen.jelly > 24).toBe(true)
		end)

		-- A server with one player who comes every evening at the same minute.
		local function visits(minute: number, long: number, days: number): number
			local met, saw, last = 0, {}, -math.huge
			for day = 0, days - 1 do
				local came = FROM + day * 86400 + 19 * 3600 + minute * MINUTE
				local now, one, till, been = came, nil, 0, 0
				while now < came + long * MINUTE do
					if one and now >= till then
						one = nil
					end
					local at = now + Wonders.soon(now)
					if not one then
						local lacks, week = {}, Calendar.week(at)
						for _, land in Wonders.of(Calendar.day(at)) do
							if saw[land] ~= week and at - came >= Wonders.PLAYED then
								lacks[land] = 1
							end
						end
						local land, begins = Wonders.plan(now, last, lacks)
						if land then
							one, till, last, been =
								{ land, begins }, begins + Wonders.ById[land].long, begins, 0
						end
					elseif now >= one[2] then
						been += 1
						if been >= Wonders.SEEN and saw[one[1]] ~= Calendar.week(one[2]) then
							saw[one[1]] = Calendar.week(one[2])
							met += 1
						end
					end
					now += 1
				end
			end
			return met
		end

		it(
			"meet whoever plays fifty minutes on every evening it is new, at whatever minute she comes",
			function()
				for minute = 0, 55, 11 do
					-- Three lands, once a week each: six in a fortnight is all there is.
					expect(visits(minute, 50, 14) >= 5).toBe(true)
				end
			end
		)

		it("are never two within half an hour", function()
			local land = Wonders.plan(FROM + HOUR / 2 - 10, FROM + 60, { toon = 1, plush = 1, jelly = 1 })
			expect(land).toBe(nil)
		end)

		it("keep the gong out, are remembered once a week, and give what they have to give", function()
			local h = t.TestKernel.new({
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
			local p = h:Join()
			local saw = {}
			h.kernel.Bus:Subscribe("Hills.WonderSeen", function(_, args)
				table.insert(saw, args.land)
			end)
			local wonder, waited = nil, 0
			while not wonder and waited < 3700 do
				h:Advance(5)
				waited += 5
				wonder = h.kernel.State:GlobalRoot("Hills").wonder or nil
			end
			expect(wonder ~= nil).toBe(true)
			local next = h.kernel.State:GlobalRoot("Hills").next
			expect(next > wonder.till + 100 or next + 420 < wonder.at).toBe(true)
			local land, row = t.Content("Lands").ById[wonder.land], Wonders.ById[wonder.land]
			local x, z = land.x + row.x + 60, land.z + row.z
			h:System("Mount"):Put(p, x, h:System("Land"):Height(x, z), z, "test")
			h:Advance(math.max(0, wonder.at - h.kernel.Clock.Unix()) + Wonders.SEEN + 10)
			expect(Wonders.at(wonder.land, h.kernel.Clock.Unix())).toBe(wonder.at)
			expect(saw).toEqual({ wonder.land })
			expect(h.kernel.State:GlobalRoot("Hills").awake).toBe(false)
			h:Advance(row.long)
			expect(Wonders.at(wonder.land, h.kernel.Clock.Unix())).toBe(nil)
			expect(#saw).toBe(1)
			expect(h:Section(p, "Hills").wonders[wonder.land]).toBe(Calendar.week(wonder.at))
		end)
	end)
end
