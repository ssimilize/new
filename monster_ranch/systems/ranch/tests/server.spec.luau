-- Ranch, the server: the pile online and away, Big Mama's day, the wind, wishes, plots and what others see.
-- With the real neighbours; flights end through Flight:Settle or the pilot of the flight's specs.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")
	local Pilot = require("../../flight/tests/Pilot")(t)

	local DAY = 86400
	local function start(lines: { string }?, startTime: number?)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch" },
			startTime = startTime or DAY * 20000 + 3600,
		})
		local p = h:Join()
		for _, line in lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		return h, p, h:System("Ranch"), h:System("Pets")
	end

	-- A flight that is up and down again in one step.
	local function hop(h, p, more: { [string]: any }?)
		local options: any = { by = "jump", base = 60, jumpers = h:System("Pets"):Team(p).jump }
		for key, value in more or {} do
			options[key] = value
		end
		assert(h:System("Flight"):Fly(p, options))
		return h:System("Flight"):Settle(p)
	end

	describe("Ranch server: the pile", function()
		it("four hours online and four away are a night; the ninth hour brings nothing", function()
			local h, p, ranch = start()
			local rate = h:Client(p).session.Ranch.rate
			expect(rate).toBeCloseTo(0.009 * math.sqrt(2) * 1 * 1.02, 9)
			h:Advance(4 * 3600)
			expect(ranch:Pile(p)).toBe(math.floor(4 * 3600 * rate))
			p = h:Rejoin(p, 4 * 3600)
			expect(math.abs(ranch:Pile(p) - 8 * 3600 * rate) <= 1).toBe(true)
			p = h:Rejoin(p, 30 * 3600)
			local all = ranch:Pile(p)
			expect(math.abs(all - 8 * 3600 * rate) <= 1).toBe(true)
			-- Collecting pays once and does not start the night anew.
			local answer = h:Call(p, "Ranch.Collect")
			expect(answer).toEqual({ stars = all, jar = all })
			h:Advance(3600)
			expect(h:Call(p, "Ranch.Collect")).toEqual({ stars = 0, jar = all })
			-- A landing does.
			hop(h, p, { pay = 0 })
			h:Advance(3600)
			expect(ranch:Pile(p) > 3500 * rate).toBe(true)
		end)

		it("a heavier team or a new world counts from its own moment on", function()
			local h, p, ranch, pets = start()
			local before = h:Client(p).session.Ranch.rate
			h:Advance(3600)
			pets:AddStars(p, 1e6, "test")
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 1e6 })
			h:Step()
			local after = h:Client(p).session.Ranch.rate
			expect(after > before * 1.4).toBe(true)
			expect(math.abs(ranch:Pile(p) - 3600 * before) <= 1).toBe(true)
			h:Advance(3600)
			expect(math.abs(ranch:Pile(p) - 3600 * (before + after)) <= 1).toBe(true)
			-- The phone counts the same from what it was told.
			local mine, session = h:Client(p).profile.Ranch, h:Client(p).session.Ranch
			local Rules = t.Shared("Ranch", "Rules")
			local shown = Rules.graze(mine.pile, mine.grazed, h.kernel.Clock.Now() - mine.at, session.rate)
			expect(math.floor(shown)).toBe(ranch:Pile(p))
			h:System("Worlds"):Reach(p, 400)
			h:Step()
			expect(h:Client(p).session.Ranch.rate).toBeCloseTo(after * 4, 6)
		end)

		it("nobody lives here yet: no pile, no error", function()
			local h, p, ranch = start({})
			h:Advance(3600)
			expect(ranch:Pile(p)).toBe(0)
			expect(h:Call(p, "Ranch.Collect").stars).toBe(0)
		end)
	end)

	describe("Ranch server: the day", function()
		it("Big Mama jumps once a day, and only when she really jumped", function()
			local h, p, ranch, pets = start({ "staticat", "budling" })
			h:Call(p, "Pets.Team", { jump = { "staticat" }, fly = { "budling" } })
			h:System("Worlds"):Reach(p, 500)
			h:Step()
			expect(h:Client(p).session.Ranch.mama).toBe(true)
			local id = h:Client(p).session.Flight.next.id
			local launch = h:Call(p, "Ranch.Mama", { id = id })
			expect(launch.jumpers[1].body).toBe("bigmama")
			expect(launch.crew).toEqual({ "budling" })
			h:Advance(1)
			expect(h:Call(p, "Ranch.Mama", { id = id })).toEqual(launch) -- the answer got lost
			h:Advance(20) -- nobody tapped: she is still awake
			expect(ranch:MamaAwake(p)).toBe(true)

			launch = h:Call(p, "Ranch.Mama", { id = h:Client(p).session.Flight.next.id })
			h:Advance(launch.last)
			local plan = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0 } }).flight
			expect(ranch:MamaAwake(p)).toBe(false)
			expect(Laws.z(plan.base / 1.15)).toBeCloseTo(Laws.z(500) + 1, 3)
			local shine = pets:Shine(p, { "staticat", "budling" })
			expect(plan.multiplier).toBeCloseTo((1 + shine) * 2, 9) -- her wind too
			local result = Pilot.play(h, p, plan, {})
			expect(result.place).toBe(4)
			expect(result.size).toBe(3) -- the best place is the third: middle, one more is big
			expect(h:System("Worlds"):Highest(p)).toBe(3)
			expect(h:System("Worlds"):Best(p)).toBe(500)
			h:Advance(2)
			expect(h:Reject(p, "Ranch.Mama", { id = launch.id + 1 })).toContain("asleep")
		end)

		it("she wakes once more on the first day, for whoever jumped enough", function()
			local h, p, ranch = start(nil, DAY * 20001 + 60)
			ranch:SpendMama(p)
			local save, many = h:Section(p, "Ranch"), t.Shared("Ranch", "Config").MAMA_AGAIN
			save.jumps = many - 2
			hop(h, p, { pay = 0 })
			hop(h, p, { pay = 0, by = "visit" }) -- somebody else's jump does not count
			h:Step()
			expect(h:Client(p).session.Ranch.mama).toBe(false)
			hop(h, p, { pay = 0 })
			h:Step()
			expect(h:Client(p).session.Ranch.mama).toBe(true)
			ranch:SpendMama(p) -- and never again
			for _ = 1, 3 do
				hop(h, p, { pay = 0 })
			end
			expect(ranch:MamaAwake(p)).toBe(false)
			expect(save.jumps).toBe(-1)
		end)

		it("she wakes at midnight, also for who is there", function()
			local h, p, ranch = start(nil, DAY * 20001 - 120)
			ranch:SpendMama(p)
			for _ = 1, 6 do
				hop(h, p, { pay = 0 })
			end
			h:Step()
			expect(h:Client(p).session.Ranch.mama).toBe(false)
			expect(h:Client(p).session.Ranch.windLeft).toBe(0)
			h:Advance(130)
			expect(h:Client(p).session.Ranch.mama).toBe(true)
			expect(h:Client(p).session.Ranch.windLeft).toBe(6)
			-- Yesterday's jump was yesterday, whatever the phone's clock says.
			expect(ranch:MamaAwake(h:Rejoin(p, 60))).toBe(true)
		end)

		it("six landed flights have the wind, the seventh has not; the opening leaves it alone", function()
			local h, p, ranch = start()
			hop(h, p, { by = "opening", pay = 240 })
			expect(ranch:WindLeft(p)).toBe(6)
			for index = 1, 7 do
				local plan = h:System("Flight"):Fly(p, { by = "jump", base = 60 })
				expect(plan.multiplier).toBeCloseTo(if index <= 6 then 2 else 1, 9)
				h:System("Flight"):Settle(p)
			end
			expect(ranch:WindLeft(p)).toBe(0)
			expect(ranch:WindLeft(h:Rejoin(p, DAY))).toBe(6)
		end)
	end)

	describe("Ranch server: wishes", function()
		local function rich(h, p)
			h:Section(p, "Eggs").hatched = 8
			h:Section(p, "Seesaw").seats = 3
			h:Section(p, "Seesaw").places = 3
			h:System("Worlds"):Reach(p, 4000)
		end

		it("none before eight eggs, then one with each landing, three at most", function()
			local h, p = start({ "staticat", "budling", "inklet", "cometkit", "bubblin" })
			for _ = 1, 7 do
				hop(h, p, { egg = { line = "staticat" } })
			end
			expect(#h:Section(p, "Ranch").wishes).toBe(0)
			rich(h, p)
			-- Flights that grant nothing: nobody is on board.
			for index = 1, 5 do
				hop(h, p, { jumpers = {}, egg = false })
				expect(#h:Section(p, "Ranch").wishes).toBe(math.min(3, index))
			end
			local again = h:Rejoin(p, 60)
			expect(#h:Section(again, "Ranch").wishes).toBe(3)
		end)

		it("a granted wish pays a flight and a heart, once", function()
			local h, p, _, pets = start({ "staticat", "budling" })
			rich(h, p)
			h:Section(p, "Ranch").wishes = { { line = "staticat", kind = "first" } }
			h:Section(p, "Ranch").granted = { day = math.floor(h.kernel.Clock.Now() / DAY), paid = 6 }
			local plan = h:System("Flight"):Fly(p, { by = "jump", base = 60, jumpers = { "staticat" } })
			local result = Pilot.play(h, p, plan, {})
			local price = h:System("Flight"):Last(p)
			expect(price > 0 and price < result.stars).toBe(true) -- without the wind
			expect(pets:Stars(p)).toBe(result.stars + price)
			expect(pets:Get(p, "staticat").hearts).toBe(1)
			expect(h:LastEvent(p, "Ranch.WishGranted").payload).toEqual({
				line = "staticat",
				kind = "first",
				stars = price,
				hearts = 1,
			})
			expect(h:Section(p, "Ranch").wishes).toEqual({}) -- seven are paid: no new one today
			h:Advance(DAY)
			hop(h, p, { jumpers = {}, egg = false })
			expect(#h:Section(p, "Ranch").wishes).toBe(1)
			expect(h:Section(p, "Ranch").granted.paid).toBe(7)
		end)

		it("eight strokes within a minute, for the pet that wished for them", function()
			local h, p, _, pets = start({ "staticat", "budling" })
			h:Section(p, "Ranch").wishes = { { line = "budling", kind = "pat" } }
			for _ = 1, 9 do
				h:Call(p, "Ranch.Pat", { line = "staticat" })
				h:Advance(0.5)
			end
			expect(#h:Section(p, "Ranch").wishes).toBe(1)
			for _ = 1, 7 do
				h:Call(p, "Ranch.Pat", { line = "budling" })
				h:Advance(0.5)
			end
			h:Advance(61)
			h:Call(p, "Ranch.Pat", { line = "budling" })
			expect(#h:Section(p, "Ranch").wishes).toBe(1)
			local refused = 0
			for _ = 1, 20 do
				refused += if h:Invoke(p, "Ranch.Pat", { line = "budling" }).ok then 0 else 1
			end
			expect(refused >= 10).toBe(true)
			for _ = 1, 8 do
				h:Advance(0.5)
				h:Call(p, "Ranch.Pat", { line = "budling" })
			end
			expect(#h:Section(p, "Ranch").wishes).toBe(0)
			expect(pets:Get(p, "budling").hearts).toBe(1)
			h:Advance(1)
			h:Call(p, "Ranch.Pat", { line = "mossbun" }) -- does not live here: nothing happens
		end)
	end)

	describe("Ranch server: neighbours", function()
		it("eight plots, a ninth player still plays, and a plot is free again", function()
			local h, first, ranch = start()
			local players = { first }
			for index = 2, 9 do
				players[index] = h:Join()
			end
			for index = 1, 8 do
				expect(ranch:PlotOf(players[index])).toBe(index)
				expect(ranch:PlayerOn(index)).toBe(players[index])
			end
			expect(ranch:PlotOf(players[9])).toBe(nil)
			h:System("Pets"):Welcome(players[9], "staticat")
			hop(h, players[9])
			h:Advance(5)
			h:Leave(players[3])
			h:Step()
			expect(h:Client(first).global.Ranch.plots.p3).toBe(nil)
			local new = h:Join()
			expect(ranch:PlotOf(new)).toBe(3)
			h:Step()
			expect(h:Client(first).global.Ranch.plots.p3.user).toBe(new.UserId)
		end)

		it("they see the giants and the keepsakes, and nothing that is the player's own business", function()
			local h, p, ranch, pets = start({ "staticat", "budling", "inklet" })
			local q = h:Join()
			local extra: any = { sticker = "wow" }
			ranch:RegisterVisitorView("wall", function(player)
				return if player == p then extra else nil
			end)
			h:Section(p, "Pets").pets.staticat.eaten = Laws.eatenFor(123456)
			h:Section(p, "Seesaw").places = 2
			h:Call(p, "Pets.Team", { jump = { "budling", "staticat" }, fly = {} } :: any)
			h:Advance(4)
			local plot = h:Client(q).global.Ranch.plots.p1
			expect(plot.name).toBe(p.DisplayName)
			expect(plot.pets.staticat.kg).toBe(120000)
			expect(plot.pets.staticat.job).toBe(2)
			expect(plot.pets.inklet.job).toBe(0)
			expect(plot.wall.sticker).toBe("wow")
			for _, secret in { "jar", "wishes", "rate", "misses" } do
				expect(plot[secret]).toBe(nil)
			end
			expect(plot.pets.staticat.eaten).toBe(nil)
			-- A new coat reaches them, one pet at a time.
			pets:Welcome(p, "inklet", "frost")
			extra = nil
			h:Advance(4)
			plot = h:Client(q).global.Ranch.plots.p1
			expect(plot.pets.inklet.coat).toBe("frost")
			expect(plot.wall).toBe(nil)
		end)

		it("nobody spoils an egg that is still closed", function()
			local h, p = start()
			local q = h:Join()
			local result = hop(h, p, { egg = { line = "cometkit" } })
			expect(result.egg.line).toBe("cometkit")
			h:Advance(4)
			expect(h:Client(q).global.Ranch.plots.p1.pets.cometkit).toBe(nil)
			h:Call(p, "Eggs.Open")
			h:Advance(4)
			expect(h:Client(q).global.Ranch.plots.p1.pets.cometkit.kg).toBe(20)
		end)

		it("a full ranch costs little: only what changed is sent", function()
			local h, p, _, pets = start()
			for _, row in Lines.List do
				if row.id ~= "staticat" then
					pets:Welcome(p, row.id)
				end
			end
			h:Advance(4)
			local sent = 0
			local dirty = h.kernel.State.DirtyGlobal
			h.kernel.State.DirtyGlobal = function(self, path)
				sent += 1
				return dirty(self, path)
			end
			h:Advance(60)
			expect(sent <= 1).toBe(true) -- the first hour of the pile
			pets:Welcome(p, "mossbun")
			h:Advance(4)
			expect(sent <= 2).toBe(true)
			h.kernel.State.DirtyGlobal = nil
		end)
	end)
end
