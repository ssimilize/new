-- The hill on a server: one, two and twenty people, somebody who leaves in the middle, and whoever wants to be paid for nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")
	local Config, Wind = t.Shared("Kites", "Config"), t.Shared("Kites", "Wind")
	local Spot = t.Shared("Kites", "Spot")
	local SYSTEMS = { "big", "bag", "land", "friends", "mount", "wild", "hold", "home", "nests", "kites" }

	local function server(seconds)
		local h = t.TestKernel.new({ systems = SYSTEMS })
		local w = { h = h, Kites = h:System("Kites"), Mount = h:System("Mount"), Big = h:System("Big") }
		w.Bag = h:System("Bag")
		w.hill = Config.HILLS.toon
		function w.Puts(player, side, ahead)
			local x, z = Spot.at(w.hill, side, ahead or 0)
			w.Mount:Put(player, x, h:System("Land"):Height(x, z), z, "test")
		end
		function w.Live(long, brain)
			for _ = 1, math.ceil(long / 0.1) do
				if brain then
					brain()
				end
				h:Advance(0.1)
			end
		end
		function w.Size(player, size)
			local lead = w.Mount:Lead(player)
			if w.Big:Size(lead) ~= size then
				w.Big:SetSize(player, lead, size)
			end
		end
		if seconds then
			w.see = w.Kites:Blow("toon", seconds, "breeze", 7)
		end
		return w
	end
	-- Plays as somebody who looks: the size of what comes next, larger when the trees bend.
	local function plays(w, player)
		local gusts = Wind.gusts(w.see.seed, w.see.till - w.see.from)
		local kite = w.Kites:Of(player)
		local items = Wind.stream(w.see.seed, kite.place, gusts, w.see.till - w.see.from)
		return function()
			local kiteNow = w.Kites:Of(player)
			if not kiteNow then
				return
			end
			local now = w.h.kernel.Clock.Unix() - w.see.from
			local want = 1
			for _, item in items do
				if item.at > now - 0.2 then
					want = 3 - item.lane
					break
				end
			end
			local gust = Wind.next(gusts, now)
			if gust and now > gust.at - Config.TELLS then
				want = math.max(want, gust.need)
			end
			w.Size(player, want)
		end
	end

	describe("Alone on the hill", function()
		it(
			"whoever stands at a peg has the rope; four minutes; paid once a day; the line keeps it until sunrise",
			function()
				local w = server(Config.LONG)
				local p = w.h:Join()
				w.h:Advance(1)
				w.Puts(p, 0)
				w.Live(2)
				local kite, hill = w.Kites:Of(p)
				expect(hill).toBe("toon")
				expect(w.Mount:Busy(p)).toBe("kites")
				expect(w.Big:Size(w.Mount:Lead(p))).toBe(0) -- as she came; only a mountain is made a horse
				local children = 0
				for _, one in w.see.kites do
					children += if one.user then 0 else 1
				end
				expect(children).toBe(Config.FOLK)
				local stars = w.Bag:Count(p, "star")
				w.Live(Config.LONG - 3, plays(w, p))
				expect(kite.n > 40).toBe(true)
				w.Live(3)
				expect(w.Kites:Of(p)).toBeNil()
				expect(w.Mount:Busy(p)).toBeNil()
				local got = w.Bag:Count(p, "star") - stars
				expect(got).toBe(Config.FULL * Config.STARS)
				local lines = w.Kites:Lines("toon")
				expect(#lines.things > 10).toBe(true)
				-- The same day once more: for fun, and a tenth of the stars: two minutes.
				w.see = w.Kites:Blow("toon", 110, "storm", 8)
				w.Puts(p, 30, -30)
				w.Live(1)
				w.Puts(p, 0)
				w.Live(1)
				expect(w.Kites:Of(p) ~= nil).toBe(true)
				local before = w.Bag:Count(p, "star")
				w.Live(112, plays(w, p))
				expect(w.Bag:Count(p, "star") - before).toBe(
					math.floor(2 * Config.STARS * Config.AFTER + 0.5)
				)
				-- Until the sun rises.
				w.h:Advance(Lands.DAY)
				w.Live(2)
				expect(#w.Kites:Lines("toon").things).toBe(0)
			end
		)
		it("walks off whenever she likes, and is not caught again before she has been away", function()
			local w = server(120)
			local p = w.h:Join()
			w.h:Advance(1)
			w.Puts(p, 0)
			w.Live(2)
			w.h:Call(p, "Kites.Stand", { x = 0, off = true })
			expect(w.Mount:Busy(p)).toBeNil()
			w.Live(3)
			expect(w.Kites:Of(p)).toBeNil()
			w.Puts(p, 0, -40)
			w.Live(1)
			w.Puts(p, 0)
			w.Live(1)
			expect(w.Kites:Of(p) ~= nil).toBe(true)
		end)
	end)

	describe("Two on the hill", function()
		it("have a place each; one leaves in the middle and the other flies on", function()
			local w = server(120)
			local a, b = w.h:Join(), w.h:Join()
			w.h:Advance(1)
			w.Puts(a, 0)
			w.Puts(b, Spot.offset(2))
			w.Live(1.5)
			expect(w.Kites:Of(a).place).toBe(1)
			expect(w.Kites:Of(b).place).toBe(2)
			w.Live(20)
			w.h:Leave(b)
			w.Live(5)
			expect(w.Kites:Of(a) ~= nil).toBe(true)
			for _, kite in w.see.kites do
				expect(kite.user ~= b.UserId).toBe(true)
			end
		end)
		it("two that touch noses are told so, once, and have a light more afterwards", function()
			local w = server(200)
			local a, b = w.h:Join(), w.h:Join()
			local met = 0
			w.h.kernel.Bus:Subscribe("Kites.Nosed", function(player)
				met += if player == a then 1 else 0
			end)
			w.h:Advance(1)
			w.Puts(a, 0)
			w.Puts(b, Spot.offset(2))
			w.Live(1.5)
			w.h:Call(a, "Kites.Stand", { x = 9 })
			w.h:Call(b, "Kites.Stand", { x = -9 })
			local function horses()
				w.Size(a, 1)
				w.Size(b, 1)
			end
			w.Live(14, horses)
			expect(met).toBe(1)
			w.Live(30, horses)
			expect(met).toBe(1)
			w.Kites:Let(a, "test")
			expect(w.Mount:Busy(a)).toBeNil()
		end)
		it("only one is a mountain, and not for long", function()
			local w = server(120)
			local a, b = w.h:Join(), w.h:Join()
			w.h:Advance(1)
			w.Puts(a, 0)
			w.Puts(b, Spot.offset(2))
			w.Live(1.5)
			w.Size(a, 3)
			w.Live(1.5)
			w.Size(b, 3)
			w.Live(0.5)
			expect(w.Big:Size(w.Mount:Lead(a))).toBe(3)
			expect(w.Big:Size(w.Mount:Lead(b)) < 3).toBe(true)
			w.Live(Config.SITS + 1)
			expect(w.Big:Size(w.Mount:Lead(a))).toBe(2)
		end)
	end)

	describe("Twenty on the hill", function()
		it("eight fly, twelve look on, and nobody is stuck afterwards", function()
			local w = server(60)
			local all = {}
			for n = 1, 20 do
				all[n] = w.h:Join()
			end
			w.h:Advance(1)
			for n, p in all do
				w.Puts(p, Spot.offset((n - 1) % 8 + 1))
			end
			w.Live(3)
			local flying = 0
			for _, p in all do
				flying += if w.Kites:Of(p) then 1 else 0
			end
			expect(flying).toBe(Config.PLACES)
			w.Live(60)
			for _, p in all do
				expect(w.Mount:Busy(p)).toBeNil()
			end
		end)
	end)

	describe("Whoever cheats", function()
		it("stands at most ten studs beside her peg, and gets nothing for sleeping", function()
			local w = server(130)
			local p = w.h:Join()
			w.h:Advance(1)
			w.Puts(p, 0)
			w.Live(1.5)
			w.h:Call(p, "Kites.Stand", { x = 19 })
			expect(w.Kites:Of(p).x).toBe(Config.FAR)
			expect(w.h:Reject(p, "Kites.Stand", { x = 0 / 0 })).toBe("BadRequest")
			expect(w.Kites:Of(p).x).toBe(Config.FAR)
			local stars = w.Bag:Count(p, "star")
			-- A mountain catches nothing; and it does not stay one.
			w.Live(20, function()
				w.Size(p, 3)
			end)
			expect(w.Bag:Count(p, "star")).toBe(stars)
			expect(type(w.h:Reject(p, "Kites.Hold", {}))).toBe("string")
		end)
	end)

	describe("The day", function()
		it("has one breeze, at the hour of the hill", function()
			local w = server()
			local p = w.h:Join()
			w.h:Advance(1)
			w.Puts(p, 0)
			local blew = 0
			local was = false
			for _ = 1, Lands.DAY do
				w.h:Advance(1)
				local now = w.Kites:Now("toon")
				if now and not was and now.why == "breeze" then
					blew += 1
				end
				was = now and true or false
			end
			expect(blew).toBe(if t.Content("Opening").open("kites", w.h.kernel.Clock.Unix()) then 1 else 0)
		end)
	end)
end
