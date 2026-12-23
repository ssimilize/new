--[[
	Eight players on one server with everything friends do at once: rides, races, the band, help and the Great Launch.
	Each presses whatever comes to mind, also what makes no sense; some leave in the middle. After every quarter of an hour
	nobody who is gone sits anywhere, nobody is in two places, and nobody has lost a star.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Together", "Rules")
	local Cast = t.Shared("Rides", "Cast")
	local Songs = t.Shared("Band", "Config")
	local SYSTEMS = table.clone(Cast.SYSTEMS)
	table.insert(SYSTEMS, "band")

	local function check(h, kids)
		local here = {}
		for _, kid in kids do
			here[kid.UserId] = kid
		end
		local global = h:Client(kids[1]).global
		local seats, users = {}, {}
		for who, row in global.Rides.riders do
			assert(here[row.user], "a rider who is gone")
			assert("u" .. row.user == who, "a rider under a wrong name")
			assert(not users[row.user], "on two heads")
			users[row.user] = true
			seats[row.user .. row.line] = true
			if row.with then
				assert(here[row.with.user], "a passenger who is gone")
				assert(not users[row.with.user], "a passenger on two heads")
				users[row.with.user] = true
			end
			assert(h:System("Pets"):Has(here[row.user], row.line), "somebody else's pet")
		end
		for who in global.Flight.flyers do
			assert(not global.Rides.riders[who], "rides and flies")
		end
		for part, row in global.Band.seats do
			assert(here[row.user], "a musician of somebody who is gone")
			assert(not seats[row.user .. row.line], "one pet in two places: " .. part)
		end
		for _, row in global.Together.tower.rows do
			assert(here[row.user], "a pet of somebody who is gone in the tower")
		end
		local tag, playing = global.Together.tag, 0
		for who, row in tag and tag.players or {} do
			assert(here[row.user] and not global.Flight.flyers[who], "plays tag and is not here")
			playing += 1
		end
		assert(not tag or not tag.it or (playing >= 2 and tag.players["u" .. tag.it]), "a bubble over nobody")
		assert(not tag or playing > 0, "a game of nobody")
		local stick = global.Band.stick
		assert(not stick or here[stick.user], "the stick of somebody who is gone")
		for _, run in global.Rides.races do
			assert(here[run.user], "a race of somebody who is gone")
		end
	end

	describe("Everything at once", function()
		it("eight players, six quarters, whatever comes to mind", function()
			local h = t.TestKernel.new({ systems = SYSTEMS, startTime = 1790000000 // 900 * 900 + 400 })
			local rng = t.Package("Rng").new(4711)
			local kids, jars = {}, {}
			local function pay(index: number)
				local jar = h:System("Pets"):Stars(kids[index])
				assert(jar >= jars[index], "somebody lost stars")
				jars[index] = jar
			end
			for index = 1, 8 do
				kids[index] = h:Join(nil, "Kid" .. index)
				Cast.fill(h, kids[index], index, t.Content("Laws"))
				h:System("Worlds"):Reach(kids[index], t.Content("Laws").metres(3))
				jars[index] = h:System("Pets"):Stars(kids[index])
			end
			local function line(kid): string
				return rng:Pick(h:System("Pets"):Lines(kid))
			end
			local WISHES = {
				function(kid)
					return "Rides.Mount", { line = line(kid) }
				end,
				function()
					return "Rides.Climb", { user = rng:Pick(kids).UserId }
				end,
				function()
					return "Rides.Walk", { x = rng:Int(-5000, 5000), z = 0, r = 0, still = true }
				end,
				function()
					return "Rides.Trick", { kind = "nap" }
				end,
				function()
					return "Rides.Off", {}
				end,
				function()
					return "Rides.Race", {}
				end,
				function()
					return "Rides.Cheer", { plot = rng:Int(1, 8), lane = rng:Int(1, 5) }
				end,
				function(kid)
					return "Band.Sit", { line = line(kid), part = rng:Pick(Songs.PARTS) }
				end,
				function(kid)
					return "Band.Sit", { line = line(kid) }
				end,
				function()
					return "Band.Conduct", {}
				end,
				function()
					return "Band.Lead", { e = rng:Int(0, 10), hit = 3 }
				end,
				function()
					return "Band.Stand", {}
				end,
				function()
					return "Together.Help", { user = rng:Pick(kids).UserId }
				end,
				function()
					return "Together.Five", { user = rng:Pick(kids).UserId }
				end,
				function(kid)
					return "Together.Stack", { line = line(kid), x = rng:Int(-60, 60) }
				end,
				function()
					return "Together.Tag", { on = rng:Chance(0.8) }
				end,
				function()
					return "Together.Pass", { user = rng:Pick(kids).UserId }
				end,
				-- What a cheat would try first.
				function()
					return "Rides.Mount", { line = "nobody" }
				end,
				function(kid)
					return "Rides.Climb", { user = kid.UserId }
				end,
				function()
					return "Rides.Walk", { x = 0 / 0, z = 1e9, r = 0 }
				end,
				function()
					return "Rides.Cheer", { plot = 99, lane = -1 }
				end,
				function()
					return "Band.Tape", { way = string.rep("!", 64) }
				end,
			}
			local done = 0
			local function press(times: number)
				for _ = 1, times do
					for index, kid in kids do
						local action, args = rng:Pick(WISHES)(kid)
						local ok: any = h:Invoke(kid, action, args)
						done += if ok.ok then 1 else 0
						if rng:Chance(0.02) then
							kids[index] = h:Rejoin(kid, 0)
						end
					end
					h:Advance(0.7)
					check(h, kids)
				end
			end
			local flown = 0
			for _ = 1, 6 do
				press(12)
				h:Advance(Rules.great(h.kernel.Clock.Unix()) - 15 - h.kernel.Clock.Unix())
				for _, kid in kids do
					if rng:Chance(0.85) then
						h:Invoke(kid, "Together.Join", {})
					end
				end
				h:Advance(16)
				for index, kid in kids do
					local go = h:LastEvent(kid, "Together.Go")
					if go and rng:Chance(0.8) then
						h:Advance(0.1)
						local taps =
							{ id = go.payload.launch.id, taps = table.create(#go.payload.launch.jumpers, 0) }
						h:Invoke(kid, "Seesaw.Taps", taps)
					end
					if rng:Chance(0.15) then
						kids[index] = h:Rejoin(kid, 0)
					end
				end
				h:Advance(8)
				for _ in h:Client(kids[1]).global.Flight.flyers do
					flown += 1
				end
				press(6) -- in the air too
				h:Advance(230)
				check(h, kids)
				expect(next(h:Client(kids[1]).global.Together.great.riders)).toBe(nil)
				for index in kids do
					pay(index)
				end
			end
			-- It was a real party, not a row of refusals.
			expect(done > 200).toBe(true)
			expect(flown > 10).toBe(true)
			for index = 2, 8 do
				h:Leave(kids[index])
			end
			h:Call(kids[1], "Rides.Off", {})
			h:Advance(2)
			local global = h:Client(kids[1]).global
			expect(next(global.Rides.riders)).toBe(nil)
			for _, row in global.Band.seats do
				expect(row.user).toBe(kids[1].UserId)
			end
			expect(#t.warnings).toBe(0)
		end)
	end)
end
