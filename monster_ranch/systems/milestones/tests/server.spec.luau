-- Milestones, server: medals come by themselves and once, no surprise is told before its time, a code works once a life.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Config = t.Shared("Milestones", "Config")

	local ALL = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "milestones" }
	local function world(systems: any?)
		local h = t.TestKernel.new({ systems = systems or ALL })
		return h, h:Join()
	end
	local function got(h: any, p: any): any
		return h:Section(p, "Milestones").got
	end
	local function bus(h: any, topic: string, p: any, detail: any?)
		h.kernel.Bus:Publish(topic, p, detail or {})
	end

	describe("Milestones server", function()
		it("a new ranch has no medal, and gets one when something happens", function()
			local h, p = world()
			h:Advance(3)
			expect(got(h, p)).toEqual({})
			h:System("Pets"):Welcome(p, "staticat")
			h:System("Pets"):Welcome(p, "budling")
			h:Advance(2)
			expect(got(h, p)).toEqual({ lines = 1 })
			local event = h:LastEvent(p, "Milestones.Earned")
			expect(event.payload).toEqual({ ids = { { stat = "lines", step = 1 } } })
			expect(h:System("Milestones"):Count(p)).toBe(1)
		end)

		it("an old save gets what it has earned long ago, and keeps it when a number falls", function()
			local h, p = world()
			h:System("Pets"):Welcome(p, "staticat")
			h:Section(p, "Pets").pets.staticat.eaten = Laws.eatenFor(1200)
			h:Section(p, "Worlds").open = 4
			p = h:Rejoin(p, 60)
			h:Advance(2)
			expect(got(h, p).kg).toBe(3)
			expect(got(h, p).place).toBe(3)
			h:Section(p, "Pets").pets.staticat.eaten = 0 -- a pet went to the stars
			bus(h, "Pets.Changed", p, { what = "born" })
			h:Advance(2)
			expect(got(h, p).kg).toBe(3)
			p = h:Rejoin(p, 60)
			expect(got(h, p).kg).toBe(3)
		end)

		it("as long as an egg waits nothing is said about what is in it", function()
			local h, p = world()
			h:System("Pets"):Welcome(p, "staticat")
			h:Advance(2)
			local Eggs = h:System("Eggs")
			local waits = true
			Eggs.Shell = function()
				return if waits then { line = "budling" } else false
			end
			h:System("Pets"):Welcome(p, "budling")
			h:Advance(3)
			expect(got(h, p).lines).toBeNil()
			waits = false
			h:Advance(2)
			expect(got(h, p).lines).toBe(1)
		end)

		it("counts flights, rings, fevers, and not what Big Mama did in the opening", function()
			local h, p = world()
			local flight =
				{ by = "seesaw", stars = 6000, run = 17, fevers = 1, bullseye = true, duets = { 1 } }
			local first = table.clone(flight)
			first.by = "opening"
			bus(h, "Flight.Landed", p, first)
			h:Advance(2)
			expect(got(h, p).run).toBeNil()
			bus(h, "Flight.Landed", p, flight)
			h:Advance(2)
			local now = got(h, p)
			expect({ now.run, now.fevers, now.eyes, now.duets, now.stars }).toEqual({ 1, 1, 1, 1, 1 })
			expect(h:Section(p, "Milestones").count.flights).toBe(1)
		end)

		it("a perfect start is one where every landing was perfect", function()
			local h, p = world()
			local function launch(grades: any)
				bus(h, "Seesaw.Launched", p, { by = "seesaw", jumpers = { "a", "b" }, grades = grades })
				h:Advance(2)
			end
			launch({ 1, 2 })
			launch({ 1 })
			launch({})
			expect(got(h, p).beats).toBeNil()
			launch({ 1, 1 })
			expect(got(h, p).beats).toBe(1)
		end)

		it("the same medal of the Deep Sky counts once", function()
			local h, p = world()
			for medal = 1, 3 do
				bus(h, "Worlds.Medal", p, { rule = "noceiling", medal = medal })
			end
			h:Advance(2)
			expect(h:Section(p, "Milestones").count.skies).toBe(1)
		end)

		it("a code gives its toy once in the life of a ranch, also after a rejoin", function()
			local h, p = world()
			expect(h:Call(p, "Milestones.Code", { text = "big mama" })).toEqual({
				system = "Decor",
				id = "toon_piano",
			})
			expect(h:System("Decor"):Count(p, "toon_piano")).toBe(1)
			h:Advance(2)
			h:Reject(p, "Milestones.Code", { text = "BIGMAMA" })
			p = h:Rejoin(p, 60)
			h:Advance(2)
			h:Reject(p, "Milestones.Code", { text = "BigMama" })
			expect(h:System("Decor"):Count(p, "toon_piano")).toBe(1)
		end)

		it("the laziest cheat: guessing codes and asking for medals", function()
			local h, p = world()
			for _, bad in
				{
					{},
					{ text = 5 },
					{ text = "" },
					{ text = string.rep("x", 5000) },
					{ text = "a", id = "x" },
				}
			do
				h:Advance(2)
				expect(h:Reject(p, "Milestones.Code", bad)).toBe("BadRequest")
			end
			h:Advance(2)
			h:Reject(p, "Milestones.Code", { text = "__index" })
			local through = 0
			for index = 1, 60 do
				local answer = h:Invoke(p, "Milestones.Code", { text = "GUESS" .. index })
				through += if answer.err ~= "TooFast" then 1 else 0
			end
			expect(through < 12).toBe(true)
			expect(h:Invoke(p, "Milestones.Earned", { stat = "kg", step = 8 }).ok).toBe(false)
		end)

		it("without the system that gives it a code is not used up", function()
			local h, p = world({ "pets", "worlds", "milestones" })
			h:Reject(p, "Milestones.Code", { text = "BIGMAMA" })
			expect(h:Section(p, "Milestones").codes).toEqual({})
		end)

		it("neighbours see the cups", function()
			local h, p = world()
			local q = h:Join()
			h:System("Pets"):Welcome(p, "staticat")
			h:System("Pets"):Welcome(p, "budling")
			h:Advance(8)
			local key = "p" .. h:System("Ranch"):PlotOf(p)
			expect(h:Client(q).global.Ranch.plots[key].cups).toBe("001000000")
		end)

		it("badges only behind their switch, and a failure hurts nobody", function()
			local h, p = world()
			Config.BADGES.lines1 = 77
			h:System("Pets"):Welcome(p, "staticat")
			h:System("Pets"):Welcome(p, "budling")
			h:Advance(2)
			expect(h.adapters.badges[p.UserId]).toBeNil()
			Config.BADGES_ON = true
			local q = h:Join()
			h:System("Pets"):Welcome(q, "staticat")
			h:System("Pets"):Welcome(q, "budling")
			h:Advance(2)
			local badges = h.adapters.badges[q.UserId]
			Config.BADGES_ON, Config.BADGES.lines1 = false, nil
			expect(badges[77]).toBe(true)
		end)
	end)
end
