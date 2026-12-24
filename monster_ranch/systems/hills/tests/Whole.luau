-- A whole Hill on the screen of the first of four players, with the true neighbours on both sides: from the gong until it sleeps again,
-- then down into its Hollow and out. One spec file for each Hill (client_*.spec.luau), so that they run side by side.
return function(t)
	local expect = t.expect
	local Config = t.Shared("Hills", "Config")
	local Hollow = t.Shared("Hills", "Hollow")
	local Vector3 = t.Roblox.Vector3
	local Bots = require("./bots")(t)
	local Whole = {}

	local function start(row, count)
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
			w.players[n] = { p = p, b = list[n], since = 0 }
		end
		local c = t.ClientHarness.new(h, w.players[1].p, {
			clients = { "big", "land", "friends", "mount", "hud", "world_toon", "hills" },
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
			local left = w.Hills:Next().at - h.kernel.Clock.Unix()
			h:Advance(left - 3)
			c:Advance(3.6)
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
		-- Down: walking up to the door is enough.
		local me = w.players[1]
		local key = w.Mount:Lead(me.p)
		-- The cub she was given is still in her hands, and nobody goes down with full hands.
		local Hold = w.h:System("Hold")
		if Hold:Now(me.p) then
			expect(w.Mount:Busy(me.p)).toBe("hold")
			Hold._over(me.p, true)
			c:Advance(1)
		end
		expect(w.Mount:Busy(me.p) or false).toBe(false)
		expect(c:Store("global.Hills.hollow").key).toBe(row.key)
		w.Big:SetSize(me.p, key, 0)
		me.b.x, me.b.z = row.door[1], row.door[2]
		w.put(me)
		c:Advance(3)
		expect(c:Store("session.Hills.hollow")).toBe(row.key)
		expect(w.Mount:Where(me.p).y < -60).toBe(true)
		c:Advance(4)
		expect(c:Store("session.Hills.hollow")).toBe(row.key) -- and she does not fall out again by herself
		local out = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE - 2)
		w.Mount:Put(me.p, out.X, out.Y, out.Z, "test")
		c:Advance(3)
		expect(c:Store("session.Hills.hollow")).toBe(false)
		expect(w.Mount:Where(me.p).y > -10).toBe(true)
		expect(c:Problems()).toEqual({})
	end

	return Whole
end
