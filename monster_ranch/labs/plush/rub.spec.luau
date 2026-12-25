-- To and fro before the big toe, as the client spec does it: where she comes to and what the server counts.
-- timeout 110 lune run scripts/runtime/worker -- labs/plush/rub.spec.luau
local RobloxMock = require("../../scripts/runtime/RobloxMock")
return function(t)
	t.it("rub", function()
		local Config = t.Shared("Plush", "Config")
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "plush" } })
		local p = h:Join()
		local Big, Mount = h:System("Big"), h:System("Mount")
		for _, land in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted" } do
			Big:Grant(p, land)
		end
		local c = t.ClientHarness.new(
			h,
			p,
			{ clients = { "big", "land", "friends", "mount", "hud", "world_plush", "plush" }, ground = false }
		)
		c:Advance(0.5)
		local folk
		local mother = h:System("Plush")._mother
		local step = mother.Step
		mother.Step = function(self, dt, all)
			folk = all[p]
			return step(self, dt, all)
		end
		Big:SetSize(p, Mount:Lead(p), 1)
		for _, start in { 20, 28 } do
			local x0, z0 = Config.at(Config.TOE.x + start, Config.TOE.z)
			Mount:Put(p, x0, h:System("Land"):Height(x0, z0), z0, "test")
			c:Advance(1)
			local side = -1
			for i = 1, 60 do
				local at = c.kernel:Get("Mount"):Place().Position
				local x, z = Config.at(Config.TOE.x + start, Config.TOE.z + side * 8)
				local dx, dz = x - at.X, z - at.Z
				local far = math.max(math.sqrt(dx * dx + dz * dz), 0.01)
				if far < 5 then
					side = -side
				end
				RobloxMock.rawSet(
					c.character:FindFirstChildOfClass("Humanoid"),
					"MoveDirection",
					c.globals.Vector3.new(dx / far, 0, dz / far)
				)
				c:Advance(0.1)
				if i % 3 == 0 then
					print(
						string.format(
							"%d %d at %.1f %.1f %.1f rubbed %.2f moves %s busy %s",
							start,
							i,
							at.X - Config.LAND.x,
							at.Y,
							at.Z - Config.LAND.z,
							folk and folk.rubbed or -1,
							tostring(folk and folk.moves),
							tostring(Mount:Busy(p))
						)
					)
				end
			end
		end
	end)
end
