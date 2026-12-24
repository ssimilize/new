-- What one sees of it: the cushions beside the gate, his body, the ranch and I on his back.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Walk", "Walk")
	local HomeRules = t.Shared("Home", "Rules")
	local Vector3, CFrame = t.Roblox.Vector3, t.Roblox.CFrame

	describe("The walk on the screen", function()
		it("a cushion tells him where to go, and he carries me", function()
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
					"walk",
				},
			})
			local p = h:Join()
			h:Invoke(p, "Story.Seen", { step = "mama" })
			h:Section(p, "Home").giant.at = 3
			h:Section(p, "Walk").walks = 1
			h.kernel.State:Dirty(p, { "profile", "Home", "giant" })
			local c = t.ClientHarness.new(h, p, {
				clients = { "big", "bag", "land", "friends", "mount", "hud", "home", "world_toon", "walk" },
				ground = false,
			})
			c:Advance(1)
			local Server, Mount, Home = h:System("Walk"), h:System("Mount"), h:System("Home")
			local Client = c.kernel:Get("Walk")
			local site = Home:Site(p)
			local frame = HomeRules.frame(site)
			local function height(x, z)
				return h:System("Land"):Height(x, z)
			end
			local function stand(x, z)
				local at = frame * CFrame.new(x, 0, z)
				Mount:Put(p, at.X, height(at.X, at.Z), at.Z, "test")
			end
			stand(0, 20)
			c:Advance(1.5)
			local function count(name)
				local n = 0
				for _, d in c.world.workspace:GetDescendants() do
					n += if string.find(d.Name, name, 1, true) then 1 else 0
				end
				return n
			end
			expect(count("umble_pad")).toBe(2) -- plush and jelly
			local edge = t.Shared("Home", "Config").STEPS[1].edge + 8
			stand(math.sin(math.rad(21)) * edge, math.cos(math.rad(21)) * edge)
			c:Advance(3)
			local row = Server:Row(p)
			expect(row ~= nil).toBe(true)
			expect(Client:Frame(p.UserId) ~= nil).toBe(true)
			stand(0, 10)
			c:Advance(12)
			local up = Server:Frame(p) * Vector3.new(0, 0.5, 0)
			Mount:Put(p, up.X, up.Y, up.Z, "test")
			c:Advance(4)
			expect(count("umble_body")).toBe(1)
			expect(count("umble_pad")).toBe(0)
			expect(Rules.when(row, h.kernel.Clock.Unix()).act).toBe("walk")
			-- I stood still and am still in the middle of him.
			expect(c.kernel:Get("Mount"):Deck()).toBe("h_" .. p.UserId .. "_0")
			local at = Client:Frame(p.UserId):PointToObjectSpace(c.kernel:Get("Mount"):Place().Position)
			expect(math.abs(at.X) < 3 and math.abs(at.Z) < 3 and math.abs(at.Y) < 3).toBe(true)
			expect(#Server:On(p)).toBe(1)
			-- Down on the meadow, his tail drags past; I touch it and am up there again.
			local tip = Client:Giant(p.UserId).tip
			expect(tip ~= nil).toBe(true)
			Mount:Put(p, tip.X, height(tip.X, tip.Z), tip.Z, "test")
			c:Advance(4)
			expect(c.kernel:Get("Mount"):Deck()).toBe("h_" .. p.UserId .. "_0")
			expect(#Server:On(p)).toBe(1)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
