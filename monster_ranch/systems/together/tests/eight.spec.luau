-- Eight players on one server: guest jumps, the Great Launch and the course of the week, while people come and go.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Party = require("./Party")(t)
	local Pilot = Party.Pilot
	local Rules = t.Shared("Together", "Rules")

	local QUARTER = 1790000000 // 900 * 900
	local LINES = { "staticat", "budling", "pebblet", "bubblin", "mochibun", "inklet", "castlet", "drizzlet" }
	local THUMBS = { Pilot.NEW, Pilot.USUAL, Pilot.GOOD, Pilot.BEST }

	local function server()
		return t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together" },
			startTime = QUARTER + 700,
		})
	end

	local function come(h, index: number, user: number?)
		local p = h:Join(user, "Kid" .. index)
		local line = LINES[(index - 1) % #LINES + 1]
		h:System("Pets"):Welcome(p, line)
		h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(40 * 3 ^ (index % 8))
		h:System("Worlds"):Reach(p, Laws.metres(3 + 0.1 * index))
		return p
	end

	-- Nothing of somebody who is gone, nothing that is over.
	local function tidy(h, here)
		local global = h:Client(here).global
		expect(next(global.Together.offers)).toBe(nil)
		expect(global.Together.great).toEqual({ at = 0, riders = {} })
		expect(next(global.Flight.flyers)).toBe(nil)
	end

	describe("Eight players together", function()
		it("a whole quarter of an hour with friends", function()
			local h = server()
			local kids = {}
			for index = 1, 8 do
				kids[index] = come(h, index)
			end
			local jobs = {}

			-- 1 to 6 ride; 7 leaves in the climb and comes back; 8 is late for the launch and flies the course.
			for index = 1, 6 do
				jobs[index] = function(mine)
					local me = kids[index]
					local mate = kids[if index % 2 == 0 then index - 1 else index + 1]
					-- First a favour: the even ones throw the odd ones.
					if index % 2 == 0 then
						mine:Call(me, "Together.Help", { user = mate.UserId })
						mine:Advance(70)
					else
						mine:Advance(3)
						local result, launch = Party.jump(mine, me, { thumb = THUMBS[index % 4 + 1] })
						assert(launch.jumpers[2].guest == "Kid" .. index + 1, "no guest")
						assert(result.stars > 0, "no stars")
					end
					mine:Advance(
						math.max(
							0,
							Rules.great(mine.kernel.Clock.Unix()) - 18 + index - mine.kernel.Clock.Unix()
						)
					)
					return Party.great(mine, me, { thumb = THUMBS[index % 4 + 1], sides = true })
				end
			end
			jobs[7] = function(mine)
				local me = kids[7]
				mine:Advance(188)
				mine:Call(me, "Together.Join", {})
				while #mine:Events(me, "Together.Go") == 0 do
					mine:Advance(0.5)
				end
				local plan = Party.taps(mine, me, mine:LastEvent(me, "Together.Go").payload.launch)
				Pilot.play(mine, me, plan, { stop = "climb" })
				local before = mine:System("Pets"):Stars(me)
				me = mine:Rejoin(me, 0)
				kids[7] = me
				assert(mine:System("Pets"):Stars(me) > before, "the flight of who left was not paid")
				return true
			end
			jobs[8] = function(mine)
				local me = kids[8]
				mine:Advance(195)
				local plan = mine:Call(me, "Together.Course").plan
				mine:Advance(8)
				local refused = mine:Reject(me, "Together.Join", {})
				assert(string.find(refused, "in the air"), refused)
				return Pilot.play(mine, me, plan, { thumb = Pilot.GOOD })
			end
			-- Somebody new walks in while all of them are up.
			local late
			jobs[9] = function(mine)
				mine:Advance(212)
				mine:Leave(kids[8] and come(mine, 9))
				late = true
				return true
			end

			local results = Party.run(h, jobs)
			expect(late).toBe(true)
			for index = 1, 6 do
				local result = results[index]
				expect(result.by).toBe("great")
				expect(result.left).toBe(false)
				expect(h:Section(kids[index], "Together").great).toBe(1)
				-- The pay, once more from the outside.
				local bonus = h:LastEvent(kids[index], "Together.Together").payload
				expect(bonus.rings <= math.min(25, result.rings)).toBe(true)
				expect(bonus.stars).toBe(math.floor(result.stars * 0.02 * bonus.rings))
			end
			expect(results[8].by).toBe("weekly")
			expect(h:Section(kids[8], "Together").week.points > 0).toBe(true)
			h:Advance(4)
			local photo = h:Client(kids[1]).global.Together.photo
			expect(#photo.riders).toBe(7) -- who left in the air is in the picture too
			local cheer = h:LastEvent(kids[8], "Together.Cheer").payload
			expect(cheer.riders).toBe(7)
			expect(cheer.user).toBe(photo.riders[7].user)
			for index = 2, 6, 2 do
				expect(h:Section(kids[index], "Together").helps).toBe(1)
			end
			tidy(h, kids[1])
			expect(#t.warnings).toBe(0)
		end)

		it(
			"sixteen quarters with people leaving at every moment: nothing stays behind, nobody loses a star",
			function()
				local h = server()
				local rng = t.Package("Rng").new(77)
				local kids, jars = {}, {}
				for index = 1, 8 do
					kids[index] = come(h, index)
					jars[index] = h:System("Pets"):Stars(kids[index])
				end
				for _ = 1, 16 do
					h:Advance(Rules.great(h.kernel.Clock.Unix()) - 15 - h.kernel.Clock.Unix())
					local launches = {}
					for index, kid in kids do
						if rng:Chance(0.3) then
							h:Invoke(kid, "Together.Help", { user = rng:Pick(kids).UserId })
						end
						if rng:Chance(0.8) then
							h:Call(kid, "Together.Join", {})
						end
						if rng:Chance(0.1) then
							kids[index] = h:Rejoin(kid, 0)
						end
					end
					h:Advance(16)
					for index, kid in kids do
						local go = h:LastEvent(kid, "Together.Go")
						launches[index] = go and go.payload.launch or nil
					end
					h:Advance(8)
					for index, kid in kids do
						local what = rng:Int(1, 4)
						if what == 1 then
							kids[index] = h:Rejoin(kid, 0)
						elseif what > 2 and launches[index] then
							h:Invoke(kid, "Seesaw.Taps", {
								id = launches[index].id,
								taps = table.create(#launches[index].jumpers, 0),
							})
						end
					end
					h:Advance(rng:Int(5, 40))
					for index, kid in kids do
						if rng:Chance(0.2) then
							kids[index] = h:Rejoin(kid, 0)
						end
					end
					h:Advance(240) -- silent flights are settled, helpers go home
					tidy(h, kids[1])
					for index, kid in kids do
						local jar = h:System("Pets"):Stars(kid)
						expect(jar >= jars[index]).toBe(true)
						jars[index] = jar
					end
				end
				expect(#t.warnings).toBe(0)
			end
		)
	end)
end
