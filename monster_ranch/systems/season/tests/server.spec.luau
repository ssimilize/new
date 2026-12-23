-- The season's server: steps, things taken once, two sides, roads that never end; and the laziest cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local SPRING = 1804345200

	local function start(startTime: number?)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "decor", "toys", "season" },
			startTime = startTime or SPRING - 90 * 86400,
		})
		local p = h:Join()
		h:Step()
		return h, p, h:System("Season")
	end
	local function has(h, p, id: string): boolean
		return h:System("Toys"):Has(p, id) or h:System("Decor"):Count(p, id) > 0
	end
	local function take(h, p, stop: number, side: string, season: string?)
		h:Advance(1)
		return h:Call(p, "Season.Take", { season = season or "lantern", stop = stop, side = side })
	end
	local function refuse(h, p, stop: number, side: string, season: string?): string
		h:Advance(1)
		return h:Reject(p, "Season.Take", { season = season or "lantern", stop = stop, side = side })
	end

	describe("Season: the roads", function()
		it("hold things that exist, are found and never sold, each once", function()
			local Seasons, Toys, Decor = t.Content("Seasons"), t.Content("Toys"), t.Content("Decor")
			local seen, bad = {}, {}
			for _, season in Seasons.List do
				local before = 0
				expect(season.startsAt == 0 or (season.startsAt - 15 * 3600) % 86400 == 0).toBe(true)
				for _, stop in season.stops do
					expect(stop.at > before).toBe(true)
					before = stop.at
					for _, id in { stop.free, stop.more } do
						local row = Toys.HatById[id] or Toys.ById[id] or Decor.ById[id]
						if not row or seen[id] or row.hearts ~= 0 or row.world ~= season.id then
							table.insert(bad, id)
						end
						seen[id] = true
					end
				end
			end
			for _, list in { Toys.SeasonHats, Toys.SeasonToys, Decor.Season } do
				for _, row in list do
					if not seen[row.id] then
						table.insert(bad, row.id .. " lies on no road")
					end
				end
			end
			expect(table.concat(bad, " ")).toBe("")
		end)
	end)

	describe("Season: walking", function()
		it("landings and wishes are steps, a stop says so, its thing comes once", function()
			local h, p, season = start()
			local bus = h.kernel.Bus
			bus:Publish("Flight.Landed", p, { left = true })
			expect(h:Section(p, "Season").walks.lantern).toBe(nil)
			bus:Publish("Flight.Landed", p, { left = false })
			bus:Publish("Ranch.WishGranted", p, { line = "staticat" })
			expect(h:Section(p, "Season").walks.lantern.points).toBe(2)
			expect(h:LastEvent(p, "Season.Reached")).toBe(nil)
			expect(refuse(h, p, 1, "free")).toContain("more flights")
			season:Step(p, 1)
			expect(h:LastEvent(p, "Season.Reached").payload).toEqual({ season = "lantern", stop = 1 })
			expect(take(h, p, 1, "free").id).toBe("lantern_lamp")
			expect(take(h, p, 1, "free").id).toBe("lantern_lamp") -- a lost answer
			expect(has(h, p, "lantern_lamp")).toBe(true)
			expect(refuse(h, p, 1, "more")).toContain("second side")
		end)

		it("the second side opens for ever and gives what lies behind her", function()
			local h, p, season = start()
			season:Step(p, 14)
			expect(season:Opened(p, "lantern")).toBe(false)
			expect(season:Unlock(p, "lantern", "shop")).toBe(true)
			expect(season:Unlock(p, "nowhere", "shop")).toBe(false)
			for stop = 1, 3 do
				take(h, p, stop, "more")
			end
			expect(has(h, p, "lantern_star") and has(h, p, "lantern_stove") and has(h, p, "lantern_jar")).toBe(
				true
			)
			expect(refuse(h, p, 4, "more")).toContain("more flights")
			local again = h:Rejoin(p, 400 * 86400)
			expect(h:System("Season"):Opened(again, "lantern")).toBe(true)
			expect(h:Section(again, "Season").walks.lantern.points).toBe(14)
		end)

		it(
			"another season begins on its day; the old road stays, and a finished one passes its steps on",
			function()
				local h, p, season = start(SPRING - 3600)
				expect(h:Session(p, "Season").open).toEqual({ "lantern" })
				expect(refuse(h, p, 1, "free", "spring")).toContain("not begun")
				expect(h:Reject(p, "Season.Walk", { season = "spring" })).toContain("not begun")
				season:Step(p, 80) -- 75 are the whole road, and there is no other yet
				expect(h:Section(p, "Season").walks.lantern.points).toBe(75)
				h:Advance(3700)
				expect(h:Session(p, "Season").open).toEqual({ "lantern", "spring" })
				season:Step(p, 5)
				expect(h:Section(p, "Season").now).toBe("spring")
				expect(h:Section(p, "Season").walks.spring.points).toBe(5)
				expect(take(h, p, 8, "free").id).toBe("lantern_parade") -- the old road, after it ended for everybody else
				expect(has(h, p, "lantern_parade")).toBe(true)
			end
		)

		it("she may walk an old road while a new one is open", function()
			local h, p, season = start(SPRING + 86400)
			h:Call(p, "Season.Walk", { season = "spring" })
			season:Step(p, 3)
			h:Advance(2)
			h:Call(p, "Season.Walk", { season = "lantern" })
			season:Step(p, 3)
			local walks = h:Section(p, "Season").walks
			expect({ walks.spring.points, walks.lantern.points }).toEqual({ 3, 3 })
		end)
	end)

	describe("Season: cheats", function()
		it("made-up stops, sides and steps are refused, and its things cannot be bought", function()
			local h, p = start()
			expect(refuse(h, p, 99, "free")).toBe("BadRequest")
			expect(refuse(h, p, 12, "free")).toContain("ends before")
			expect(refuse(h, p, 1, "both")).toBe("BadRequest")
			expect(refuse(h, p, 1, "free", "summer")).toBe("BadRequest")
			h:Advance(1)
			expect(h:Reject(p, "Season.Take", { season = "lantern", stop = 1, side = "free", points = 99 })).toBe(
				"BadRequest"
			)
			h:System("Pets"):Welcome(p, "staticat")
			h:System("Pets"):AddHearts(p, "staticat", 99)
			h:Advance(1)
			expect(h:Reject(p, "Toys.Buy", { id = "lantern_owl" })).toBe("BadRequest")
			expect(h:Reject(p, "Decor.Buy", { id = "lantern_tree", have = 0 })).toContain("road")
			expect(has(h, p, "lantern_tree") or has(h, p, "lantern_owl")).toBe(false)
		end)
	end)
end
