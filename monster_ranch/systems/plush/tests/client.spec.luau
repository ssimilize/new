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
		function w.at()
			return c.kernel:Get("Mount"):Place().Position
		end
		w.size(size)
		w.put(x, z)
		return w
	end

	describe("Plush on the screen", function()
		it("takes the washing line, walks it taut, and turned small it flies", function()
			local row = Config.ById.line_spools
			local w = start(1, row.x, row.z + 5)
			w.c.world:Run(function()
				w.Client:Grab("line_spools")
			end)
			w.c:Advance(0.3)
			expect(w.h:Session(w.p, "Plush").cord).toBe("line_spools")
			local most = 0
			for _ = 1, 40 do
				w.walk(0, 1, 0.1)
				most = math.max(most, w.h:System("Plush"):Out("line_spools"))
				if most > 0.9 then
					break
				end
			end
			expect(most > 0.9).toBe(true)
			local before = w.at().Y
			w.size(0)
			w.walk(0, 0, 0.3)
			expect(w.at().Y > before + 4).toBe(true)
			expect(w.Client:Has()).toBe(nil)
			w.c:Advance(3)
			expect(w.c:Problems()).toEqual({})
		end)

		it("is kicked by the foot into the heap of cloud, and rides on from there", function()
			local w = start(1, Config.TOE.x, Config.TOE.z)
			local high = 0
			for i = 1, 70 do
				w.walk(if i % 10 < 5 then 1 else -1, 0, 0.1)
				high = math.max(high, w.at().Y)
			end
			expect(high > 90).toBe(true)
			w.walk(0, 0, 2)
			expect(w.Mount:Busy(w.p)).toBe(nil)
			expect(w.c:Problems()).toEqual({})
		end)

		it("goes round in the washing machine and comes out plush", function()
			local w = start(1, Config.ById.washer.x, Config.ById.washer.z)
			w.h:Call(w.p, "Plush.Grab", { cord = "washer" })
			for _ = 1, 20 do
				w.walk(0, -1, 0.1)
			end
			w.h:Call(w.p, "Plush.Let")
			w.walk(0, 0, 0.2)
			w.put(Config.WASH.mouth.x, Config.WASH.mouth.z)
			expect(w.Mount:Busy(w.p)).toBe("wash")
			w.c:Advance(Config.WASH.door + 7 * Config.WASH.round + 1)
			expect(w.Mount:Busy(w.p)).toBe(nil)
			expect(w.Mount:Stuff(w.p)).toBe("plush")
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
