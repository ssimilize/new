-- A whole Hill on the screen of the first of four players, with the true neighbours on both sides: from the gong until it sleeps again,
-- and its Hollow is open. One spec file for each Hill (client_*.spec.luau), so that they run side by side.
return function(t)
	local expect = t.expect
	local Config = t.Shared("Hills", "Config")
	local Bots = require("./bots")(t)
	local known = require("./Known")
	local Whole = {}

	local function start(row, count, time, more)
		local h = t.TestKernel.new({
			startTime = time,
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
			},
		})
		local w: any = { h = h, players = {}, row = row }
		w.Hills, w.Mount, w.Big = h:System("Hills"), h:System("Mount"), h:System("Big")
		local list = Bots.new(count, 3, 4, function(n)
			return n % 3
		end, row)
		for n = 1, count do
			local p = h:Join()
			w.Big:Grant(p, "friend")
			w.Big:Grant(p, "toon")
			h:Invoke(p, "Story.Seen", { step = "mama" }) -- the film of the first minute holds whoever has not seen it
			known(h, p)
			w.players[n] = { p = p, b = list[n], since = 0 }
		end
		local clients = { "big", "land", "friends", "mount", "hud", "world_" .. row.land, "hills" }
		table.move(more or {}, 1, #(more or {}), #clients + 1, clients)
		local c = t.ClientHarness.new(h, w.players[1].p, {
			clients = clients,
			ground = false,
		})
		w.c = c
		c:Advance(1)
		function w.put(one)
			w.Mount:Put(one.p, one.b.x, h:System("Land"):Height(one.b.x, one.b.z), one.b.z, "test")
		end
		function w.beat()
			local see, now = w.Hills:Awake(), h.kernel.Clock.Unix()
			for _, one in w.players do
				local b, key = one.b, w.Mount:Lead(one.p)
				if see then
					Bots.play(b, see, row, now, 0.25)
					if b.moved > 0 then
						w.put(one)
					end
					if b.size ~= w.Big:Size(key) then
						w.Big:SetSize(one.p, key, b.size)
					end
					one.since += 0.25
					if b.pull > 0 and one.since > 0.7 then
						one.since = 0
						h:Call(one.p, "Hills.Pull", { ms = 700 })
					end
				end
			end
			c:Advance(0.25, 0.125)
		end
		function w.gong()
			w.Hills:Want(nil, row.land, row.n, Config.EVERY)
			c:Advance(1)
			for _ = 1, 4 do -- a wonder may push it back while one waits
				local left = w.Hills:Next().at - h.kernel.Clock.Unix()
				if left <= 4 then
					break
				end
				h:Advance(left - 3)
			end
			c:Advance(3.6)
			assert(w.Hills:Awake(), "the gong has woken nobody")
		end
		return w
	end

	local function count(c)
		local n = 0
		for _, one in c.world.workspace:GetChildren() do
			if string.match(one.Name, "^Hill") or string.match(one.Name, "^Hollow") then
				n += 1
			end
		end
		return n
	end

	Whole.start = start

	function Whole.play(row)
		local w = start(row, 4)
		local c, seen = w.c, {}
		w.gong()
		expect(c:Store("global.Hills.awake").mood).toBe("wake")
		expect(count(c) > 0).toBe(true)
		for _ = 1, 1800 do
			local see = w.Hills:Awake()
			if not see then
				break
			end
			seen[see.mood .. see.size] = true
			w.beat()
		end
		expect(w.Hills:Awake()).toBe(nil)
		for _, what in
			{
				"wake3",
				"itch3",
				"laugh3",
				"run2",
				"laugh2",
				"run1",
				"laugh1",
				"hide0",
				"feast0",
				"home3",
			}
		do
			if not seen[what] then
				error("never seen: " .. what)
			end
		end
		c:Advance(2)
		expect(c:Problems()).toEqual({})
		expect(c:Store("global.Hills.hollow").key).toBe(row.key)
	end

	return Whole
end
