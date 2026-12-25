-- Plush Hills on the screen with the true neighbours: a thumb takes a cord, walks, turns small.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Plush", "Config")

	local function start(size, x, z)
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "plush" } })
		local p = h:Join()
		local Big, Mount = h:System("Big"), h:System("Mount")
		for _, land in
			{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
		do
			Big:Grant(p, land)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "land", "friends", "mount", "hud", "world_plush", "plush" },
			ground = false,
		})
		c:Advance(0.5)
		local w: any = { h = h, p = p, c = c, Mount = Mount, Client = c.kernel:Get("Plush") }
		function w.size(to)
			expect((Big:SetSize(p, Mount:Lead(p), to))).toBe(true)
		end
		function w.put(px, pz)
			local wx, wz = Config.at(px, pz)
			Mount:Put(p, wx, h:System("Land"):Height(wx, wz), wz, "test")
			c:Advance(1)
		end
		function w.walk(dx, dz, seconds)
			local human = c.character:FindFirstChildOfClass("Humanoid")
			RobloxMock.rawSet(human, "MoveDirection", c.globals.Vector3.new(dx, 0, dz))
			c:Advance(seconds)
		end
		-- In small steps: the server takes its step at the end of each walk. Until fn says something, or the time is over.
		function w.till(dx, dz, seconds, fn)
			for _ = 1, math.ceil(seconds * 10) do
				w.walk(dx, dz, 0.1)
				local said = fn()
				if said then
					return said
				end
			end
			return nil
		end
		function w.at()
			return c.kernel:Get("Mount"):Place().Position
		end
		-- Where she is and what the server thinks of it, for whoever reads a red line.
		function w.say(what)
			local at, own, out = w.at(), h:Session(p, "Plush"), {}
			for id, cord in h:Client(p).global.Plush.cords or {} do
				table.insert(out, id .. " " .. tostring(cord.out))
			end
			local x, z = at.X - Config.LAND.x, at.Z - Config.LAND.z
			return string.format(
				"%s: at %.0f %.0f %.0f size %d busy %s cord %s mine %s lining %s cords [%s]",
				what,
				x,
				at.Y,
				z,
				Big:Size(Mount:Lead(p)),
				tostring(Mount:Busy(p)),
				tostring(own.cord),
				tostring(w.Client:Has()),
				tostring(own.lining),
				table.concat(out, ", ")
			)
		end
		function w.grab(id)
			c.world:Run(function()
				w.Client:Grab(id)
			end)
		end
		function w.let()
			c.world:Run(function()
				w.Client:Let()
			end)
		end
		w.size(size)
		w.put(x, z)
		return w
	end

	describe("Plush on the screen", function()
		it("takes the washing line, walks it taut, and turned small it flies", function()
			local row = Config.ById.line_spools
			local w = start(1, row.x, row.z - 5) -- behind the line stand the spools
			w.c.world:Run(function()
				w.Client:Grab("line_spools")
			end)
			w.c:Advance(0.3)
			expect(w.h:Session(w.p, "Plush").cord).toBe("line_spools")
			local most = 0
			for _ = 1, 40 do
				w.walk(0, -1, 0.1)
				most = math.max(most, w.h:System("Plush"):Out("line_spools"))
				if most > 0.9 then
					break
				end
			end
			assert(most > 0.9, w.say("the line came only " .. most))
			local before = w.at().Y
			w.size(0)
			local flies = w.till(0, 0, 1, function()
				return w.at().Y > before + 4
			end)
			assert(flies, w.say("no flight from " .. before))
			expect(w.Client:Has()).toBe(nil)
			w.c:Advance(3)
			expect(w.c:Problems()).toEqual({})
		end)

		it("is kicked by the foot into the heap of cloud, and rides on from there", function()
			local w = start(1, Config.TOE.x + 24, Config.TOE.z)
			local high, side = 0, -1
			for _ = 1, 90 do
				-- To and fro before the toe, as a thumb does it: always towards a spot eight studs to this or that side of it.
				local x, z = Config.at(Config.TOE.x + 24 + side * 8, Config.TOE.z)
				local dx, dz = x - w.at().X, z - w.at().Z
				local far = math.max(math.sqrt(dx * dx + dz * dz), 0.01)
				if far < 5 then
					side = -side
				end
				w.walk(dx / far, dz / far, 0.1)
				-- While the foot has her, the land moves her body, not her own legs.
				local body = w.c.kernel:Get("Mount"):Body()
				high = math.max(high, body and body.place.Position.Y or 0)
			end
			assert(high > 90, w.say("no kick, only " .. high .. " high"))
			w.walk(0, 0, 2)
			expect(w.Mount:Busy(w.p)).toBe(nil)
			expect(w.c:Problems()).toEqual({})
		end)

		it("goes round in the washing machine and comes out plush", function()
			local w = start(1, Config.ById.washer.x, Config.ById.washer.z)
			w.grab("washer")
			for _ = 1, 20 do
				w.walk(0, -1, 0.1)
			end
			assert(w.h:Client(w.p).global.Plush.wash, w.say("the door is shut"))
			w.let()
			w.walk(0, 0, 0.2)
			w.put(Config.WASH.mouth.x, Config.WASH.mouth.z)
			assert(w.Mount:Busy(w.p) == "wash", w.say("not in the drum"))
			w.c:Advance(Config.WASH.door + 7 * Config.WASH.round + 1)
			expect(w.Mount:Busy(w.p)).toBe(nil)
			expect(w.Mount:Stuff(w.p)).toBe("plush")
			expect(w.c:Problems()).toEqual({})
		end)

		it("falls into the lining, turns out a pocket, and is back on the quilt", function()
			local L = Config.LINING
			local w = start(1, -150, -9)
			local other = w.h:Join()
			for _, land in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				w.h:System("Big"):Grant(other, land)
			end
			-- The zip stands open: somebody large was here a moment ago.
			expect((w.h:System("Big"):SetSize(other, w.Mount:Lead(other), 3))).toBe(true)
			local row = Config.ById.zip
			local ox, oz = Config.at(row.x + 6, row.z)
			w.Mount:Put(other, ox, w.h:System("Land"):Height(ox, oz), oz, "test")
			w.h:Call(other, "Plush.Grab", { cord = "zip" })
			for i = 1, 12 do
				local x, z = Config.at(row.x - i * 12, row.z)
				w.Mount:Put(other, x, w.h:System("Land"):Height(x, z), z, "test")
				w.c:Advance(0.25)
			end
			assert(
				w.h:Session(w.p, "Plush").lining,
				w.say("she does not fall, zip " .. w.h:System("Plush"):Out("zip"))
			)
			w.c:Advance(2)
			expect(math.abs(w.at().Y - L.y) < 9).toBe(true)
			local pocket = Config.ById.pocket_2
			local x, z = Config.at(pocket.x, pocket.z - 4)
			w.Mount:Put(w.p, x, L.y, z, "test")
			w.c:Advance(0.5)
			w.c.world:Run(function()
				w.Client:Grab("pocket_2")
			end)
			local pays = w.till(0, -1, 4, function()
				return w.h:System("Bag"):Count(w.p, "star") > 0
			end)
			assert(pays, w.say("the pocket pays nothing"))
			w.size(2)
			w.c:Advance(1)
			expect(w.h:Session(w.p, "Plush").lining).toBe(false)
			expect(w.at().Y > 0).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("sees her open her eyes when she seeks, and they are shut again after it", function()
			local w = start(1, Config.ById.whisker.x, Config.ById.whisker.z)
			-- A short one: a mock second is a real one. The client has its own copy of the numbers, so both must hear of it.
			local own = w.c:require(w.c.world.game:GetService("ReplicatedStorage").Systems.Plush.Config)
			local long, short = Config.SEEK.rounds.small, { 0, 0, 3, 8, 2 }
			Config.SEEK.rounds.small, own.SEEK.rounds.small = short, short
			local function awake()
				for _, one in w.c.world.workspace:GetDescendants() do
					if one.Name == "plush/sleeper_wake" then
						return true
					end
				end
				return false
			end
			w.c.world:Run(function()
				w.Client:Grab("whisker")
			end)
			local round = w.till(1, 0, 4, function()
				return w.h:Client(w.p).global.Plush.seek
			end)
			w.c.world:Run(function()
				w.Client:Let()
			end)
			w.till(0, 0, 5, function()
				return awake()
			end)
			local open = awake()
			for i = 1, 24 do
				w.walk(if i % 4 < 2 then 1 else -1, 0, 0.5)
				if not w.h:Client(w.p).global.Plush.seek then
					break
				end
			end
			Config.SEEK.rounds.small, own.SEEK.rounds.small = long, long
			assert(round, w.say("nobody wakes her"))
			assert(open, w.say("her eyes stay shut"))
			w.walk(0, 0, 0.5)
			expect(awake()).toBe(false)
			expect(w.c:Problems()).toEqual({})
		end)

		it("sits up, and she sledges down the quilt from her lap to Toon", function()
			local w = start(1, 200, 0)
			local Slope, SLOPE = t.Shared("Plush", "Slope"), Config.SLOPE
			local Wonders, clock = t.Content("Wonders"), w.h.adapters.Clock
			local function things()
				local count = {}
				for _, one in w.c.world.workspace:GetDescendants() do
					count[one.Name] = (count[one.Name] or 0) + 1
				end
				return count
			end
			local lies = w.at().Y
			-- The quilt stands only 48 seconds instead of three minutes, on both sides: long enough for one ride.
			local own = w.c:require(w.c.world.game:GetService("ReplicatedStorage").Systems.Plush.Config)
			local long, short = Config.SEEK.rounds.week, table.clone(Config.SEEK.rounds.week)
			short[2] = 48
			Config.SEEK.rounds.week, own.SEEK.rounds.week = short, short
			Wonders.Force("plush", clock.Unix() - Config.SEEK.rounds.week[1] - 1)
			w.walk(0, 0, SLOPE.rises - 0.5)
			-- The quilt has taken her up with it.
			local lifted = w.at().Y
			local there = things()
			local run = w.till(0, 0, 5, function()
				return w.h:Client(w.p).global.Plush.sledges["u" .. w.p.UserId]
			end)
			assert(run, w.say("nobody pulls her up"))
			expect(lifted > lies + 25).toBe(true)
			expect((there["plush/slope"] or 0) >= 16 and (there["plush/sleeper_sit"] or 0) == 1).toBe(true)
			local pulled, all = Slope.long(run)
			w.walk(0, 0, 0.5)
			local body = w.c.kernel:Get("Mount"):Body()
			local high = 0
			w.till(0, 0, pulled, function()
				high = math.max(high, body.place.Position.Y)
				return nil
			end)
			expect(high > SLOPE.top.up - 25).toBe(true)
			-- A finger before the third seam: at once here, a moment later on the server.
			local crest = run.began + pulled + SLOPE.sits + Slope.crest(1, 3)
			w.till(0, 0, 20, function()
				return clock.Unix() > crest - 0.3
			end)
			w.c.world:Run(function()
				expect(w.Client:Tap()).toBe(true)
			end)
			w.walk(0, 0, 0.4)
			expect(w.h:Client(w.p).global.Plush.sledges["u" .. w.p.UserId].hops.k3).toBe(true)
			w.walk(0, 0, math.max(run.began + all - clock.Unix(), 0) + 1)
			expect(w.Mount:Busy(w.p)).toBe(nil)
			expect(w.at().X > (Config.at(SLOPE.foot.x, 0))).toBe(true)
			-- Down it comes again, and nothing of it stays.
			w.till(0, 0, 30, function()
				return clock.Unix() > run.began + short[2]
			end)
			local left = things()["plush/slope"]
			Config.SEEK.rounds.week, own.SEEK.rounds.week = long, long
			Wonders.Force(nil)
			expect(left).toBe(nil)
			expect(w.c:Problems()).toEqual({})
		end)

		it("is gone when one leaves the land", function()
			local w = start(1, -480, 292)
			local function balls()
				local n = 0
				for _, one in w.c.world.workspace:GetChildren() do
					n += if one:IsA("Part") and one:FindFirstChildOfClass("Beam") then 1 else 0
				end
				return n
			end
			expect(balls() > 0).toBe(true)
			w.put(1300, 0)
			expect(balls()).toBe(0)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
