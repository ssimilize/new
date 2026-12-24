-- The client spec of Plush with only some of its tests, and what happens in them step by step.   lune run scripts/test labs... is not for this:
--   python tools/slot.py look lune run scripts/runtime/worker -- labs/plush/red.spec.luau        writes build/plush_red.txt
local fs = require("@lune/fs")
local RobloxMock = require("../../scripts/runtime/RobloxMock")
return function(t)
	local Config = t.Shared("Plush", "Config")
	local out = {}
	local function say(...)
		table.insert(out, table.concat({ ... }, "  "))
		fs.writeFile("build/plush_red.txt", table.concat(out, "\n"))
	end
	local function world()
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "plush" } })
		local p = h:Join()
		local Big, Mount = h:System("Big"), h:System("Mount")
		for _, why in { "friend", "toon", "jelly", "clay", "plush" } do
			Big:Grant(p, why)
		end
		local c = t.ClientHarness.new(
			h,
			p,
			{ clients = { "big", "land", "friends", "mount", "hud", "world_plush", "plush" }, ground = false }
		)
		c:Advance(0.5)
		Big:SetSize(p, Mount:Lead(p), 1)
		local w = { h = h, p = p, c = c, Big = Big, Mount = Mount, Client = c.kernel:Get("Plush") }
		function w.put(x, z)
			local wx, wz = Config.at(x, z)
			Mount:Put(p, wx, h:System("Land"):Height(wx, wz), wz, "test")
			c:Advance(1)
		end
		function w.walk(dx, dz)
			RobloxMock.rawSet(
				c.character:FindFirstChildOfClass("Humanoid"),
				"MoveDirection",
				c.globals.Vector3.new(dx, 0, dz)
			)
			c:Advance(0.1)
		end
		function w.at()
			local at = c.kernel:Get("Mount"):Place().Position
			return string.format("%.0f %.1f %.0f", at.X - Config.LAND.x, at.Y, at.Z - Config.LAND.z)
		end
		return w
	end
	t.it("the flight on the cord", function()
		local w = world()
		local row = Config.ById.line_spools
		w.c.kernel.Cue:Subscribe("Big.Sized", function(...)
			say(
				"cue Big.Sized",
				tostring((...)),
				tostring((select(2, ...))),
				tostring((select(3, ...))),
				"mine " .. tostring(w.Client:Has())
			)
		end)
		w.put(row.x, row.z - 5)
		w.c.world:Run(function()
			w.Client:Grab("line_spools")
		end)
		w.c:Advance(0.3)
		for i = 1, 30 do
			w.walk(0, -1)
			local far = w.h:System("Plush"):Out("line_spools")
			say("walk " .. i, w.at(), "out " .. far, "mine " .. tostring(w.Client:Has()))
			if far > 0.9 then
				break
			end
		end
		w.Big:SetSize(w.p, w.Mount:Lead(w.p), 0)
		say("small, server cord " .. tostring(w.h:Session(w.p, "Plush").cord))
		for i = 1, 8 do
			w.walk(0, 0)
			say(
				"after " .. i,
				w.at(),
				"mine " .. tostring(w.Client:Has()),
				"size " .. w.c.kernel:Get("Mount"):Size()
			)
		end
		say("problems " .. #w.c:Problems(), tostring(w.c:Problems()[1]))
	end)
	t.it("her eyes", function()
		local w = world()
		w.put(Config.ById.whisker.x, Config.ById.whisker.z)
		Config.SEEK.rounds.small = { 0, 0, 3, 8, 2 }
		w.c.world:Run(function()
			w.Client:Grab("whisker")
		end)
		for i = 1, 90 do
			w.walk(if i < 30 then 1 else 0, 0)
			local round = w.h:Client(w.p).global.Plush.seek
			local names = {}
			for _, one in w.c.world.workspace:GetDescendants() do
				if string.find(one.Name, "sleeper", 1, true) then
					names[one.Name] = (names[one.Name] or 0) + 1
				end
			end
			local list = {}
			for name, n in names do
				table.insert(list, name .. " " .. n)
			end
			if i % 5 == 0 then
				say(
					"seek " .. i,
					w.at(),
					"clock "
						.. string.format(
							"%.1f %.1f",
							w.h.adapters.Clock.Unix(),
							w.c.kernel:Get("Plush") and 0
						),
					round and string.format("round began %s", tostring(round.began)) or "no round",
					table.concat(list, ", ")
				)
			end
		end
		say("problems " .. #w.c:Problems(), tostring(w.c:Problems()[1]))
	end)
end
