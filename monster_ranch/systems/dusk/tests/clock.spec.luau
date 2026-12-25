-- Forty days of the land on the clock of a true server: how often a giant really comes, and that he never lies in anything else that is great.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Visit = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Visit")
	local Hour, Warm = t.Shared("Warm", "Hour"), t.Shared("Warm", "Config")
	local Lands = t.Content("Lands")
	local SYSTEMS = {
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
		"train",
		"dusk",
	}
	local FROM = 1797000000

	describe("The clock of the giants", function()
		it(
			"lets at least nine of ten come, and none into a gong, a wonder, the train or the cold kitten",
			function()
				local h = t.TestKernel.new({ systems = SYSTEMS, startTime = FROM })
				local Hills, Dusk, Train = h:System("Hills"), h:System("Dusk"), h:System("Train")
				local root = h.kernel.State:GlobalRoot("Hills")
				local came, late, count, over = 0, 0, { gong = 0, wonder = 0, train = 0, warm = 0 }, {}
				local was: { [string]: any } = {}
				local warm = { n = -1, at = 0, till = 0 }
				local last, days = nil, 40 * Lands.DAY
				local due = 0
				local at = Visit.due(FROM)
				while at < FROM + days - Config.LATE do
					due += 1
					at += Config.EVERY
				end
				for _ = 1, days / 5 do
					h:Advance(5)
					local now = h.kernel.Clock.Unix()
					-- She is warm a quarter of an hour after she has come, and asks for the sky as her server does (systems/warm, heard).
					local n, from = Hour.at(now)
					if n ~= warm.n and now >= from + 900 then
						local long = Warm.CALL + Warm.RISE + Warm.UP + Warm.DOWN + Warm.NAP
						local begins = Hills:Claim(now + 2, long, "warm")
						warm = { n = n, at = begins, till = begins + long }
					end
					local wonder = root.wonder
					local on = {
						gong = Hills:Awake() ~= nil,
						wonder = wonder and now >= wonder.at and now < wonder.till or false,
						train = Train:Now() ~= nil and Train:Now().phase ~= "away",
						warm = now >= warm.at and now < warm.till,
					}
					for what, yes in on do
						count[what] += if yes and not was[what] then 1 else 0
					end
					was = on
					local see = Dusk:Now()
					if see and now >= see.at then
						if see.at ~= last then
							last = see.at
							came += 1
							late = math.max(late, (see.at - Visit.due(FROM)) % Config.EVERY)
						end
						for what, yes in on do
							if yes then
								over[what] = (over[what] or 0) + 5
							end
						end
					end
				end
				print(
					string.format(
						"dusk: %d of %d came, at most %d s late; meanwhile %d gongs, %d wonders, %d trains, %d kittens",
						came,
						due,
						late,
						count.gong,
						count.wonder,
						count.train,
						count.warm
					)
				)
				expect(over).toEqual({})
				expect(count.wonder > 0 and count.train > 0 and count.warm > 0).toBe(true)
				expect(came >= 0.9 * due).toBe(true)
			end
		)

		-- Shortly after he has booked.
		local function booked(): (any, any, { any })
			local h = t.TestKernel.new({ systems = SYSTEMS, startTime = Visit.due(FROM) - Config.BOOKS - 20 })
			local Hills, asked = h:System("Hills"), {}
			local real = Hills.Claim
			function Hills:Claim(from: number, long: number, who: string?): number
				if who == "dusk" then
					table.insert(asked, { from = from, long = long })
				end
				return real(Hills, from, long, who)
			end
			h:Advance(120)
			return h, h:System("Dusk"), asked
		end

		it("books once, twenty minutes ahead, and tells everybody one minute ahead", function()
			local h, Dusk, asked = booked()
			expect(#asked).toBe(1)
			expect(Dusk:Now()).toBe(nil)
			for _ = 1, 400 do
				h:Advance(5)
				if Dusk:Now() then
					break
				end
			end
			expect(#asked).toBe(1)
			local left = Dusk:Now().at - h.kernel.Clock.Unix()
			expect(left > Config.TOLD - 10 and left <= Config.TOLD).toBe(true)
		end)

		it("gives the time back when somebody turns the clock of the server", function()
			local h, Dusk, asked = booked()
			local real = h.kernel.Clock.Unix
			h.kernel.Clock.Unix = function()
				return real() + 3 * 3600
			end
			h:Advance(5)
			expect(#asked >= 2).toBe(true)
			expect(asked[2].long).toBe(0)
			expect(Dusk:Now()).toBe(nil)
		end)

		-- A giant who is due soon after the hour of a wonder: he has booked before it is told, so it has to move.
		for _, land in { "toon", "jelly" } do
			it(
				"moves the wonder of " .. land .. " behind him and never swallows it, nor the gongs",
				function()
					local Wonders, Calendar = t.Content("Wonders"), t.Content("Calendar")
					local HOUR = Wonders.HOUR
					local first = FROM // HOUR * HOUR + Wonders.FIRST
					local at, slot, due = first, 0, 0
					repeat
						due = Visit.due(at)
						slot = due - (due - first - HOUR / 2) % HOUR
						local list = Wonders.of(Calendar.day(slot))
						at = due + 1
					until due - slot < 600 and #list == 1 and list[1] == land
					local h = t.TestKernel.new({ systems = SYSTEMS, startTime = slot - 1800 })
					h:Join()
					local root = h.kernel.State:GlobalRoot("Hills")
					local giant, wonder, gong = nil, nil, nil
					for _ = 1, 2 * HOUR / 5 do
						h:Advance(5)
						local now = h.kernel.Clock.Unix()
						if now >= slot then
							local see, one = h:System("Dusk"):Now(), root.wonder
							giant = giant or see and now >= see.at and see.at or nil
							wonder = wonder or one and one.land == land and now >= one.at and one.at or nil
							gong = gong or h:System("Hills"):Awake() and now or nil
						end
					end
					print(
						string.format(
							"dusk and %s: giant %s s after his time, wonder %s s after its own, first gong %s s after it",
							land,
							tostring(giant and giant - due),
							tostring(wonder and wonder - slot),
							tostring(gong and gong - slot)
						)
					)
					expect(giant ~= nil and wonder ~= nil and gong ~= nil).toBe(true)
				end
			)
		end

		it("stays away when there is no room, asks only once, and leaves the time to the gongs", function()
			local due = Visit.due(FROM)
			local h = t.TestKernel.new({ systems = SYSTEMS, startTime = due - Config.BOOKS - 20 })
			local Hills, asked = h:System("Hills"), {}
			Hills:Claim(due - 60, 2 * Config.LATE, "other")
			local real = Hills.Claim
			function Hills:Claim(from: number, long: number, who: string?): number
				if who == "dusk" then
					table.insert(asked, long)
				end
				return real(Hills, from, long, who)
			end
			h:Advance(Config.BOOKS + 300)
			expect(h:System("Dusk"):Now()).toBe(nil)
			expect(asked).toEqual({ Config.LONG, 0 })
			local root = h.kernel.State:GlobalRoot("Hills")
			expect(root.next - h.kernel.Clock.Unix() < 2 * t.Content("Wonders").HOUR).toBe(true)
		end)
	end)
end
