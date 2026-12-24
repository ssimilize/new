-- What happens to a horse under the toe, step by step.   python tools/slot.py look lune run scripts/runtime/worker -- labs/plush/probe.spec.luau
local fs = require("@lune/fs")
local RobloxMock = require("../../scripts/runtime/RobloxMock")
return function(t)
	t.it("toe", function()
		local Config = t.Shared("Plush", "Config")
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
		local out = {}
		local function say(what)
			local at, here = c.kernel:Get("Mount"):Place().Position, Mount:Where(p)
			local body = c.kernel:Get("Mount"):Body()
			table.insert(
				out,
				string.format(
					"%s client %.0f %.0f %.0f server %.0f %.0f %.0f body %.0f busy %s cord %s warnings %d",
					what,
					at.X - Config.LAND.x,
					at.Y,
					at.Z - Config.LAND.z,
					here.x - Config.LAND.x,
					here.y,
					here.z - Config.LAND.z,
					body and body.place.Position.Y or 0,
					tostring(Mount:Busy(p)),
					tostring(h:Session(p, "Plush").cord),
					#c:Problems()
				)
			)
			fs.writeFile("build/plush_probe.txt", table.concat(out, "\n"))
		end
		local x, z = Config.at(Config.TOE.x, Config.TOE.z)
		Mount:Put(p, x, h:System("Land"):Height(x, z), z, "test")
		say("put")
		c:Advance(1)
		say("after a second")
		for i = 1, 75 do
			local human = c.character:FindFirstChildOfClass("Humanoid")
			RobloxMock.rawSet(
				human,
				"MoveDirection",
				c.globals.Vector3.new(if i % 10 < 5 then 1 else -1, 0, 0)
			)
			c:Advance(0.1)
			if i % 3 == 0 then
				say(tostring(i))
			end
		end
	end)
end
