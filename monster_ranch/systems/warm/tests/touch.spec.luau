-- previews/reports/studio_night_1.md, t 2530: a house, alone, all lights in her own body, presses E at the kitten. Every press is answered within
-- 0.3 s in every phase, as large as she is; and when the kitten has gone, so have the button and the pin.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Warm", "Config")

	local function start(warm, giant)
		local list = {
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
		}
		local h = t.TestKernel.new({ systems = list, startTime = 1_800_000_720 })
		local w =
			{ h = h, p = h:Join(), Big = h:System("Big"), Mount = h:System("Mount"), Warm = h:System("Warm") }
		h:System("Friends"):Join(w.p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		local story = h:Section(w.p, "Story")
		story.seen.hill, story.under = true, true -- the time of her first Hill is not kept free any more
		h:Advance(200)
		for _, why in { "friend", "toon", "jelly", "clay", "plush" } do
			if w.Big:Pool(w.p) < 3 then
				w.Big:Grant(w.p, why)
			end
		end
		if giant then -- one is up: she waits for him
			h:System("Hills"):Wake((next(t.Shared("Hills", "Config").ByKey)))
		end
		w.see = w.Warm:Come("jelly", warm)
		w.key = w.Mount:Lead(w.p)
		function w.House()
			w.Big:SetSize(w.p, w.key, 2)
			local x, z = w.see.x, w.see.z + 24
			w.Mount:Put(w.p, x, h:System("Land"):Height(x, z), z, "test", 0)
		end
		w.House()
		h:Advance(1)
		local c = t.ClientHarness.new(h, w.p, {
			clients = { "big", "land", "friends", "mount", "bag", "hud", "folk", "warm" },
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		w.c = c
		function w.Live(seconds, frame)
			c:Advance(seconds, frame or 1 / 30)
		end
		function w.Button()
			local root = c.playerGui.Hud.Layer:FindFirstChild("Prompt", true)
			return root
				and (if root:IsA("GuiButton") then root else root:FindFirstChildWhichIsA("GuiButton", true))
		end
		w.Live(2)
		w.place = c.kernel:Get("Warm"):Place()
		for _ = 1, 200 do
			if w.place.made then
				break
			end
			w.Live(0.5)
		end
		-- what the eye and the ear get
		local Stage, seen = c.kernel.Core.Stage, { hearts = 0, wave = 0, purr = 0 }
		w.seen = seen
		local burst, play = Stage.Fx.Burst, Stage.Sound.Play
		Stage.Fx.Burst = function(self, name, at, options)
			if seen[name] and options and options.size then
				seen[name] = math.max(seen[name], options.size)
			end
			return burst(self, name, at, options)
		end
		Stage.Sound.Play = function(self, name, options)
			if seen[name] then
				seen[name] += 1
			end
			return play(self, name, options)
		end
		-- One press of the button, then a third of a second.
		function w.Press(size)
			seen.hearts, seen.wave, seen.purr = 0, 0, 0
			local button, strokes = w.Button(), w.place.strokes
			expect(button ~= nil).toBe(true)
			c:Click(button)
			w.Live(0.3)
			expect(w.place.strokes).toBe(strokes + 1) -- one press, one answer
			expect(seen.purr >= 1).toBe(true) -- a light that arrives purrs, too
			expect(w.place.ear > 0).toBe(true)
			expect(seen.wave * 19 >= size).toBe(true) -- a wave of size 1 is 19 studs wide
			expect(seen.hearts * 1.25 * 5 >= size * 0.5).toBe(true)
		end
		function w.Until(phase)
			local waited = 0
			while w.Warm:Now() and w.Warm:Now().phase ~= phase and waited < 2000 do
				w.Live(1, 0.25)
				waited += 1
			end
		end
		w.Live(1)
		return w
	end

	describe("Warm, a house alone with all her lights in her", function()
		it(
			"cold: the first press gives of her own size, the next ones stroke, the buds show what is missing",
			function()
				local w = start(0.3)
				expect(w.Big:Free(w.p)).toBe(0)
				local flowers = #w.place.flowers
				w.Press(26)
				expect(#w.place.flowers > flowers).toBe(true)
				w.Live(1.5)
				expect(w.Warm:Now().glows).toBe(1)
				expect(w.Big:Size(w.key)).toBe(1)
				for _ = 1, 5 do
					w.Press(8)
				end
				w.House() -- nobody takes her size from her while she only strokes
				w.Live(6)
				w.Press(8)
				expect(w.Warm:Now().glows).toBe(1)
				expect(#w.place.flowers > flowers).toBe(true)
				w.Live(6)
				expect(#w.place.flowers < 22).toBe(true)
			end
		)

		it("before it begins, in the call, asleep and after the end", function()
			local w = start(1, true)
			w.Until("soon")
			w.Press(20)
			local function open()
				local n = 0
				for _, one in w.place.flowers do
					n += if one.bud then 0 else 1
				end
				return n
			end
			local early = open()
			expect(early < #w.place.flowers).toBe(true) -- buds: she still waits
			w.Live(60, 0.25)
			w.Press(20)
			expect(open() > early).toBe(true)
			expect(w.Big:Size(w.key)).toBe(2) -- she is warm: that costs nobody her size
			w.Until("call")
			w.House()
			w.Live(7)
			w.Press(20) -- her hand: she goes with her
			w.Press(8) -- and once more
			w.Until("nap")
			w.House()
			w.Live(2)
			for _ = 1, 3 do
				w.Press(20)
			end
			w.Live(Config.NAP)
			expect(w.Warm:Now()).toBe(nil)
			expect(w.Button()).toBe(nil)
			expect(w.c.playerGui.Hud.Layer:FindFirstChild("Mark_warm", true)).toBe(nil)
		end)

		it("the hour is over and she was not warm: she can be touched until she goes", function()
			local w = start(0.5)
			w.Warm:Now().till = w.h.kernel.Clock.Unix() + 3
			w.Until("sleepy")
			w.Live(2)
			w.Press(20)
			w.Live(Config.SLEEPY)
			expect(w.Button()).toBe(nil)
		end)
	end)
end
