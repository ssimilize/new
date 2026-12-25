-- Under the map, the Hills of a land: which she knows, who of hers has beaten one alone, which one the gong is for, and the way there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The Hills under the map", function()
		it("show what she has done with each, and a tap plants the light on the way", function()
			local h = t.TestKernel.new({ systems = {} })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(568, 320), touch = true }
			)
			local Hud = c.kernel:Get("Hud")
			Hud.Knows = function(_, id)
				return id == "toon"
			end
			Hud.Where = function()
				return t.Roblox.Vector3.new(0, 0, 0)
			end
			c.kernel.Store:ApplyPatches({
				{
					"profile.Hills",
					{
						helped = { g_toon_1 = 2 },
						beat = {},
						paws = { g_toon_1 = { staticat = true, budling = true } },
					},
				},
				{ "global.Hills", { coming = "g_toon_2" } },
			})
			c.kernel.Router:Open("Hud.Map")
			c:Advance(1)
			local function find(name)
				return c.playerGui:FindFirstChild(name, true)
			end
			local Config = t.Shared("Hills", "Config")
			local of = {}
			for _, row in Config.Rows do
				if row.land == "toon" then
					of[row.n] = assert(find("Hill_" .. row.key), "no patch for " .. row.key)
					-- on the glass, and large enough for a thumb
					local at, size = of[row.n].AbsolutePosition, of[row.n].AbsoluteSize
					expect(at.Y + size.Y <= 320 and size.X >= 40 and size.Y >= 40).toBe(true)
				end
			end
			expect(#of >= 2).toBe(true)
			-- The first: two of her families beat one like it alone. Their colours, a gold paw, six places still empty.
			local one = of[1]
			expect(one:FindFirstChild("GoldPaw", true) ~= nil).toBe(true)
			expect(one:FindFirstChild("Paw_staticat", true) ~= nil).toBe(true)
			expect(one:FindFirstChild("Paw_budling", true) ~= nil).toBe(true)
			expect(one:FindFirstChild("Empty3", true) ~= nil and one:FindFirstChild("Empty8", true) ~= nil).toBe(
				true
			)
			expect(one:FindFirstChild("Calls", true)).toBeNil()
			-- The second: the gong is for it, and she has never met it.
			expect(of[2]:FindFirstChild("Calls", true) ~= nil).toBe(true)
			expect(of[2]:FindFirstChild("GoldPaw", true)).toBeNil()
			expect(of[2]:FindFirstChild("Empty1", true) ~= nil).toBe(true)
			-- A land nobody has told her of shows none.
			c:Click(find("Land_plush"))
			c:Advance(0.5)
			expect(find("Hill_g_plush_1")).toBeNil()
			expect(find("Hill_g_toon_1")).toBeNil()
			c:Click(find("Land_toon"))
			c:Advance(0.5)
			c:Click(find("Hill_g_toon_1"))
			c:Advance(1)
			expect(c.kernel.Router:Current()).toBeNil()
			local door, flag = Config.Rows[1].door, nil
			for _, mark in Hud:Marks() do
				if mark.icon == "flag" then
					flag = mark
				end
			end
			expect(flag ~= nil and flag.x == door[1] and flag.z == door[2]).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
