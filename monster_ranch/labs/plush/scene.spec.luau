-- The steps of the picture scenes without their pictures: does the thing happen that the picture wants to show?
-- timeout 110 lune run scripts/runtime/worker -- labs/plush/scene.spec.luau        writes build/plush_scene.txt
local fs = require("@lune/fs")
local RobloxMock = require("../../scripts/runtime/RobloxMock")
return function(t)
	t.it("star, zip, washer", function()
		local Config = t.Shared("Plush", "Config")
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "plush" } })
		local p = h:Join()
		local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
		for _, why in { "friend", "toon", "jelly", "clay", "plush" } do
			Big:Grant(p, why)
		end
		local c = t.ClientHarness.new(
			h,
			p,
			{ clients = { "big", "land", "friends", "mount", "hud", "world_plush", "plush" }, ground = false }
		)
		c:Advance(0.5)
		local Client, out = c.kernel:Get("Plush"), {}
		local function walk(dx, dz, seconds)
			RobloxMock.rawSet(
				c.character:FindFirstChildOfClass("Humanoid"),
				"MoveDirection",
				c.globals.Vector3.new(dx, 0, dz)
			)
			c:Advance(seconds)
		end
		local function say(what)
			local here, S = Mount:Where(p), h:Client(p)
			local own = S.global.Plush
			local cord = {}
			for id, row in own.cords or {} do
				table.insert(cord, id .. string.format("=%.2f", row.out or -1))
			end
			table.insert(
				out,
				string.format(
					"%s at %.0f %.0f %.0f busy %s cord %s lining %s lit %s wash %s cords %s",
					what,
					here.x - Config.LAND.x,
					here.y,
					here.z - Config.LAND.z,
					tostring(Mount:Busy(p)),
					tostring(h:Session(p, "Plush").cord),
					tostring(h:Session(p, "Plush").lining),
					tostring((own.lit or 0) - h.adapters.Clock.Unix()),
					if own.wash then tostring(own.wash.began) else "-",
					table.concat(cord, " ")
				)
			)
			fs.writeFile("build/plush_scene.txt", table.concat(out, "\n"))
		end
		local function size(n)
			Big:SetSize(p, Mount:Lead(p), n)
		end
		local function put(x, z)
			local wx, wz = Config.at(x, z)
			Mount:Put(p, wx, Land:Height(wx, wz), wz, "scene")
			c:Advance(0.1)
		end
		local function grab(id)
			c.world:Run(function()
				Client:Grab(id)
			end)
			c:Advance(0.05)
		end
		local function let()
			c.world:Run(function()
				Client:Let()
			end)
		end
		size(0)
		put(Config.ById.star.x, Config.ById.star.z)
		grab("star")
		say("star grabbed")
		for i = 1, 5 do
			walk(1, 0, 0.3)
			say("star " .. i)
		end
		let()
		walk(0, 0, 0.6)
		say("star let")
		size(2)
		put(Config.ById.zip.x + 6, Config.ById.zip.z)
		grab("zip")
		walk(-1, 0, 2.6)
		say("zip 2.6")
		walk(-1, 0, 1)
		say("zip 3.6")
		let()
		size(1)
		put(-137, Config.ById.zip.z)
		walk(0, 0, 2)
		say("in?")
		size(1)
		local W = Config.WASH
		put(Config.ById.washer.x, Config.ById.washer.z)
		grab("washer")
		walk(0, -1, 1.4)
		say("washer handle")
		let()
		put(W.mouth.x, W.mouth.z)
		say("mouth")
		for i = 1, 10 do
			walk(0, 0, 1.5)
			say("wash " .. i)
		end
		walk(0, 0, 6)
		put(Config.HUG.x, Config.HUG.z)
		for i = 1, 6 do
			walk(0, 0, 1.5)
			say("hug " .. i)
		end
		put(Config.LIFT.x + 4, Config.LIFT.z)
		grab("mobile")
		walk(0, 1, 1.4)
		say("mobile")
		let()
		put(Config.LIFT.x + 4, Config.LIFT.z)
		for i = 1, 6 do
			walk(0, 0, 1.5)
			say("lift " .. i)
		end
		put(Config.ById.whisker.x, Config.ById.whisker.z)
		grab("whisker")
		for i = 1, 10 do
			walk(1, 0, 0.4)
			say("whisker " .. i .. " " .. tostring(h:Client(p).global.Plush.seek))
		end
	end)
end
