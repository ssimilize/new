-- Her hour on a server: with one, two and twenty players, somebody who leaves in the middle, and the laziest cheat.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Ride = t.Shared("Warm", "Config"), t.Shared("Warm", "Ride")

	-- They have been under a Hill before: for whoever has not, the story keeps the time of her first one free (Claim, "first").
	local function start(players)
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
				"warm",
			},
			startTime = 1_800_000_720,
		})
		local w =
			{ h = h, list = {}, Warm = h:System("Warm"), Mount = h:System("Mount"), Big = h:System("Big") }
		for n = 1, players do
			local p = h:Join()
			h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
			w.list[n] = p
			local seen = h:Section(p, "Story")
			seen.seen.hill, seen.under = true, true
		end
		h:Advance(200) -- the story has told them its first minute
		function w.To(p, far, n)
			local see = w.Warm:Now()
			local a = (n or 1) * 2.4
			local x, z = see.x + math.sin(a) * far, see.z + math.cos(a) * far
			w.Mount:Put(p, x, h:System("Land"):Height(x, z), z, "test")
		end
		function w.Ask(p, what, args)
			local answer = h:Invoke(p, "Warm." .. what, args)
			w.why = answer.err
			return answer.ok
		end
		function w.Live(seconds)
			h:Advance(seconds)
		end
		return w
	end

	describe("Warm on the server", function()
		it("borrows a light and gives it back, and one hand only every three minutes", function()
			local w = start(1)
			local p = w.list[1]
			w.Warm:Come("toon")
			w.To(p, 300)
			w.Live(1)
			expect(w.Ask(p, "Glow", {})).toBe(false) -- from afar
			w.Live(2)
			w.To(p, 12)
			local free = w.Big:Free(p)
			local stars = w.h:System("Bag"):Count(p, "star")
			expect(w.Ask(p, "Glow", {})).toBe(true)
			expect(w.Big:Free(p)).toBe(free - 1)
			expect(w.h:System("Bag"):Count(p, "star")).toBe(stars + Config.PAY.glow)
			w.Live(2)
			expect(w.Ask(p, "Glow", {})).toBe(false) -- the same hand at once
			expect(w.Warm:Now().glows).toBe(1)
			w.Live(Config.BACK)
			expect(w.Big:Free(p)).toBe(free)
			w.Live(Config.REST - Config.BACK)
			expect(w.Ask(p, "Glow", {}) or w.why).toBe(true)
			expect(w.Warm:Now().glows).toBe(2)
		end)

		it("comes first: at once when no giant is about, else right behind the one that is up", function()
			local w = start(1)
			local Hills = w.h:System("Hills")
			local function about() -- one is up, a wonder has been told, or the next gong is near
				local now = w.h.kernel.Clock.Unix()
				local all = w.h:Client(w.list[1]).global.Hills
				return Hills:Awake() or all.wonder or all.next - now < 200
			end
			local waited = 0
			while about() and waited < 3000 do
				w.Live(5)
				waited += 5
			end
			expect(not about()).toBe(true)
			w.Warm:Come("toon", 1)
			w.Live(6)
			expect(w.Warm:Now().phase).toBe("call")

			w = start(1)
			Hills = w.h:System("Hills")
			if not Hills:Awake() then
				expect(Hills:Wake((next(t.Shared("Hills", "Config").ByKey)))).toBe(true)
			end
			w.Warm:Come("toon", 1)
			waited = 0
			local ended
			while w.Warm:Now().phase ~= "call" and waited < 900 do
				w.Live(1)
				waited += 1
				if Hills:Awake() then
					expect(ended).toBe(nil) -- nobody else gets up before her
				else
					ended = ended or waited
				end
			end
			expect(w.Warm:Now().phase).toBe("call")
			expect(waited - ended <= 130).toBe(true) -- two quiet minutes behind him
		end)

		for _, many in { 1, 2, 20 } do
			it(`carries {many} up, over the clouds, and sets them down again`, function()
				local w = start(many)
				local see = w.Warm:Come("toon", 0.999)
				for n, p in w.list do
					w.To(p, 14 + n, n)
				end
				w.Live(1)
				expect(w.Ask(w.list[1], "Glow", {})).toBe(true)
				local waited = 0
				while w.Warm:Now().phase ~= "call" and waited < 1100 do
					w.Live(1)
					waited += 1
				end
				expect(w.Warm:Now().phase).toBe("call")
				for _, p in w.list do
					expect(w.Ask(p, "Glow", {})).toBe(true) -- all lay a hand on her
				end
				local gone = if many > 1 then w.list[many] else nil
				w.Live(Config.CALL + 4)
				see = w.Warm:Now()
				expect(see.phase).toBe("rise")
				expect(w.Mount:Busy(w.list[1])).toBe("warm")
				if gone then
					w.h:Leave(gone) -- in the middle of the sky
				end
				w.Live(Config.RISE + 1)
				see = w.Warm:Now()
				expect(see.phase).toBe("up")
				for n = 1, many - (if gone then 1 else 0) do
					local here = w.Mount:Where(w.list[n])
					expect(here.y > 300).toBe(true)
					expect(w.Mount:Busy(w.list[n])).toBe(nil)
				end
				-- a star: from far away it is not hers
				local p, now = w.list[1], w.h.kernel.Clock.Unix()
				local head = Ride.head(see, now, function(x, z)
					return w.h:System("Land"):Floor(x, z)
				end)
				local here = w.Mount:Where(p)
				local mine = head:PointToObjectSpace(t.Roblox.Vector3.new(here.x, here.y, here.z))
				local far, k = 0, 1
				for i = 1, Ride.STARS do
					local x, y, z = Ride.star(i, now)
					local d = (t.Roblox.Vector3.new(x, y, z) - mine).Magnitude
					if d > far then
						far, k = d, i
					end
				end
				expect(w.Ask(p, "Catch", { k = k })).toBe(false)
				local x, _, z = Ride.star(1, now)
				local at = head * t.Roblox.Vector3.new(x * 0.8, (Ride.back(x * 0.8, z * 0.8) or 60), z * 0.8)
				w.Mount:Put(p, at.X, at.Y, at.Z, "test")
				local lent, lend = 0, w.Mount.Lend
				w.Mount.Lend = function(self, who, move, seconds)
					lent += 1
					return lend(self, who, move, seconds)
				end
				w.Live(3)
				w.Mount.Lend = lend
				expect(lent >= 2).toBe(true) -- else the server does not believe the slides
				w.Mount:Put(p, at.X, at.Y, at.Z, "test")
				w.Live(0)
				expect(w.Ask(p, "Catch", { k = 1 })).toBe(true)
				expect(w.Ask(p, "Catch", { k = 1 })).toBe(false)
				w.Live(Config.UP)
				see = w.Warm:Now()
				expect(see.phase).toBe("down")
				expect(w.Mount:Busy(p)).toBe("warm")
				expect(w.Ask(p, "Down", { x = 5000, z = 0 })).toBe(false)
				w.Live(Config.DOWN)
				expect(w.Mount:Busy(p)).toBe(nil)
				here = w.Mount:Where(p)
				expect(here.y < 60).toBe(true)
				w.Live(Config.NAP + 2)
				expect(w.Warm:Now()).toBe(nil)
			end)
		end

		it("takes nobody who has not touched her; two who come late get two seats", function()
			local w = start(3)
			w.Warm:Come("toon", 1)
			for n, p in w.list do
				w.To(p, 14 + n, n)
			end
			w.Live(1)
			local waited = 0
			while w.Warm:Now().phase ~= "call" and waited < 1100 do
				w.Live(1)
				waited += 1
			end
			expect(w.Ask(w.list[1], "Glow", {})).toBe(true)
			w.Live(Config.CALL + 2)
			expect(w.Mount:Busy(w.list[1])).toBe("warm")
			expect(w.Mount:Busy(w.list[2])).toBe(nil)
			w.Live(Config.RISE + 1)
			local stars = w.h:System("Bag"):Count(w.list[2], "star")
			expect(w.Ask(w.list[2], "Up", {})).toBe(true)
			expect(w.Ask(w.list[3], "Up", {})).toBe(true)
			local rides = w.h.kernel.State:GlobalRoot("Warm").rides
			local a, b = rides["u" .. w.list[2].UserId], rides["u" .. w.list[3].UserId]
			expect(a.n ~= b.n and a.n ~= 1 and b.n ~= 1).toBe(true)
			w.Live(6)
			expect(w.Mount:Where(w.list[2]).y > 300).toBe(true)
			expect(w.h:System("Bag"):Count(w.list[2], "star") - stars).toBe(Config.PAY.trip)
		end)

		it("falls asleep half warm and goes on from there", function()
			local w = start(1)
			w.Warm:Come("toon", 0.5)
			w.To(w.list[1], 12)
			w.Live(1)
			expect(w.Ask(w.list[1], "Glow", {})).toBe(true)
			w.Live(Config.LONG + Config.SLEEPY)
			expect(w.Warm:Now()).toBe(nil)
			local see = w.Warm:Come("plush")
			expect(see.warm > 0.5 and see.warm < 1).toBe(true)
		end)
	end)
end
