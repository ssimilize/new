-- The finger that shows her the next body is a hint and no sign that stands there; and the ladder folds when she is at home.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Her body", function()
		it(
			"shows the next one once, for six seconds, when it helps, and no more after three times",
			function()
				local Grow = t.Shared("Hud", "Grow")
				local shown, up = 0, false
				local grow = Grow.new(function(size)
					expect(size).toBe(1)
					shown, up = shown + 1, true
					return function()
						up = false
					end
				end)
				local function run(seconds, facts)
					local now = { light = true, home = false, busy = false, done = 0 }
					for name, value in facts or {} do
						now[name] = value
					end
					for _ = 1, seconds * 4 do
						grow(0.25, 1, now)
					end
				end
				run(30, { light = false })
				run(30, { home = true })
				run(30, { busy = true }) -- somebody talks, builds or fights
				run(30, { done = 3 })
				expect(shown).toBe(0)
				run(1)
				expect({ shown, up }).toEqual({ 1, true })
				run(6)
				expect(up).toBe(false)
				run(280)
				expect(shown).toBe(1) -- not again for five minutes
				run(30)
				expect(shown).toBe(2)
				run(1, { home = true }) -- she walks in: gone at once
				expect(up).toBe(false)
			end
		)

		it("counts how often she has taken a larger body, to three", function()
			local h = t.TestKernel.new({ systems = { "hud" }, stubs = { Big = {} } })
			local p = h:Join()
			local function sized(key, was, size)
				h.kernel.Bus:Publish("Big.Sized", p, { key = key, was = was, size = size })
			end
			local mine = "m_" .. p.UserId .. "_1"
			sized("h_" .. p.UserId .. "_3", 0, 1) -- a toy at home
			sized(mine, 1, 2) -- she was large already
			expect(h:Section(p, "Hud").grown).toBe(0)
			for _ = 1, 5 do
				sized(mine, 0, 1)
			end
			expect(h:Section(p, "Hud").grown).toBe(3)
		end)

		it("folds the ladder to the body she is, after eight quiet seconds at home, and opens it", function()
			local h = t.TestKernel.new({ systems = {} })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(568, 320), touch = true }
			)
			c:Advance(1)
			local Hud = c.kernel:Get("Hud")
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local free, taps = Live.Value(3), {}
			Hud:Put("ladder", function(info)
				return Hud.Kit.Ladder({
					Line = "cometkit",
					Size = 1,
					Free = free,
					Centre = info.centre,
					Tap = function(size)
						table.insert(taps, size)
					end,
				})
			end)
			local ladder = Hud:Find("ladder")
			local function seen()
				local faces = {}
				for size = 0, 3 do
					if ladder:FindFirstChild("Size" .. size, true).Visible then
						table.insert(faces, size)
					end
				end
				return faces
			end
			c:Advance(12)
			expect(seen()).toEqual({ 0, 1, 2, 3 }) -- out in the world it stays
			local Vector3 = t.Roblox.Vector3
			local root = c.localPlayer.Character:FindFirstChild("HumanoidRootPart")
			c.kernel._systems.Home = {
				state = "ready",
				module = {
					Where = function()
						return Vector3.new(root.Position.X + 20, 0, root.Position.Z)
					end,
				},
			}
			local low = ladder:FindFirstChild("Size0", true).Position
			local own = ladder:FindFirstChild("Size1", true).Position
			c:Advance(2)
			expect(seen()).toEqual({ 1 })
			expect(ladder:FindFirstChild("Size1", true).Position).toEqual(low) -- it rests in the lowest seat
			expect(ladder:FindFirstChild("Light3", true).Visible).toBe(false)
			c:Click(ladder:FindFirstChild("Size1", true)) -- the first touch only opens it
			c:Advance(1)
			expect(seen()).toEqual({ 0, 1, 2, 3 })
			expect(ladder:FindFirstChild("Size1", true).Position).toEqual(own)
			expect(taps).toEqual({})
			c:Advance(10)
			expect(seen()).toEqual({ 1 })
			free(5) -- something has changed: a size may help
			c:Advance(1)
			expect(seen()).toEqual({ 0, 1, 2, 3 })
			c:Advance(10)
			Hud.Kit.Stir() -- a size key
			c:Advance(1)
			expect(seen()).toEqual({ 0, 1, 2, 3 })
			c:Advance(10)
			local back = Hud:Finger("tap", 2)
			c:Advance(1)
			expect(seen()).toEqual({ 0, 1, 2, 3 })
			back()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
