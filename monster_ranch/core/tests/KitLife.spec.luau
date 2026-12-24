-- World.Life: hundreds of small movements in one step, only where somebody looks, on the beat, and nothing left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V, C = t.Roblox.Vector3.new, t.Roblox.CFrame.new
	t.Loader.mount("core/tests/fixtures")
	t.Loader.Loose["core/client/World/Life.luau"] = true -- one test changes the names it sees

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		local World = c.kernel.Core.World
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(2)
		local camera = c.world.workspace.CurrentCamera
		camera.CFrame = C(0, 10, 0) -- looks along -z
		return c, World.Life, World
	end
	local function block(c, place, name: string?)
		local part = c.Instance.new("Part")
		part.Name = name or "Block"
		part.Anchored = true
		part.Size = V(4, 4, 4)
		part.CFrame = place
		part.Parent = c.world.workspace
		return part
	end
	-- How far a part gets from where it was, over some seconds.
	local function roams(c, part, seconds: number, dt: number?)
		local home, far, turned = part.CFrame, 0, 0
		for _ = 1, seconds / (dt or 1 / 60) do
			c.world:Frame(dt or 1 / 60)
			far = math.max(far, (part.Position - home.Position).Magnitude)
			turned = math.max(turned, math.acos(math.clamp(part.CFrame.YVector:Dot(home.YVector), -1, 1)))
		end
		return far, math.deg(turned)
	end

	describe("World.Life", function()
		it("moves as far as it was told, around its own place", function()
			local c, Life = client()
			local a, b = block(c, C(0, 10, -30)), block(c, C(5, 10, -30))
			Life:Add(a, { bob = 0.5, period = 2 })
			Life:Add(b, { sway = 8, period = 2 })
			local far = roams(c, a, 3)
			expect(far > 0.45 and far < 1.01).toBe(true)
			local _, turned = roams(c, b, 3)
			expect(turned > 4 and turned < 18).toBe(true)
			expect((a.Position - V(0, 10, -30)).Magnitude < 0.51).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("does not move two things alike, and keeps jumps on the beat", function()
			local c, Life = client()
			local a, b = block(c, C(0, 10, -30)), block(c, C(6, 10, -34))
			Life:Add(a, { bob = 1 })
			Life:Add(b, { bob = 1 })
			c.world:Frame(1 / 60)
			c.world:Frame(1 / 60)
			expect(math.abs(a.Position.Y - b.Position.Y) > 0.02).toBe(true)
			local x, y = block(c, C(-6, 10, -30)), block(c, C(-12, 10, -30))
			Life:Add(x, { hop = 2, period = 1 })
			Life:Add(y, { hop = 2, period = 1 })
			c.world:Frame(1 / 60)
			c.world:Frame(1 / 60)
			expect(math.abs(x.Position.Y - y.Position.Y) < 1e-4).toBe(true)
		end)

		it("leaves alone what is far or behind the camera", function()
			local c, Life = client()
			local far, behind, near =
				block(c, C(0, 10, -900)), block(c, C(0, 10, 80)), block(c, C(0, 10, -40))
			for _, part in { far, behind, near } do
				Life:Add(part, { bob = 1, period = 2 })
			end
			expect((roams(c, far, 2))).toBe(0)
			expect((roams(c, behind, 2))).toBe(0)
			expect(roams(c, near, 2) > 0.5).toBe(true)
			c.world.workspace.CurrentCamera.CFrame = C(0, 10, -860)
			expect(roams(c, far, 2) > 0.5).toBe(true)
		end)

		it("clay moves in twelve poses a second", function()
			local c, Life = client()
			local part = block(c, C(0, 10, -30), "clay/fx_tree")
			Life:Add(part, { spin = 1, period = 4 })
			local poses, last = 0, part.CFrame
			for _ = 1, 120 do
				c.world:Frame(1 / 60)
				if part.CFrame ~= last then
					poses += 1
					last = part.CFrame
				end
			end
			expect(poses >= 21 and poses <= 26).toBe(true)
		end)

		it("follows a thing of the kit when the plain one becomes the real one, and lamps run", function()
			local c, Life, World = client()
			local lamp = World.Kit:Put("foil/fx_lamp", C(0, 8, -30))
			Life:Add(lamp, { sway = 5, blink = 1, period = 2 })
			c:Advance(3, 1 / 60)
			local part = lamp:FindFirstChild("1")
			expect(part.ClassName).toBe("MeshPart")
			local far, turned = roams(c, part, 2)
			expect(far > 0 and turned > 1).toBe(true)
			local bulb
			for _, piece in lamp:GetChildren() do
				if piece:GetAttribute("Blink") then
					bulb = piece
				end
			end
			local changes, last = 0, bulb.Color
			for _ = 1, 240 do
				c.world:Frame(1 / 60)
				if bulb.Color ~= last then
					changes += 1
					last = bulb.Color
				end
			end
			expect(changes >= 3 and changes <= 8).toBe(true)
		end)

		it(
			"what was told to live elsewhere while it was still plain is there when it becomes real",
			function()
				local c, Life, World = client()
				local lamp = World.Kit:Put("foil/fx_lamp", C(0, 8, -30))
				Life:Add(lamp, { sway = 1, period = 2 }):Move(C(20, 8, -30))
				c:Advance(3, 1 / 60)
				local part = lamp:FindFirstChild("1")
				expect(part.ClassName).toBe("MeshPart")
				expect(math.abs(part.Position.X - 20) < 6).toBe(true)
			end
		)

		it("forgets what is destroyed, stopped or given back", function()
			local c, Life, World = client()
			World.Kit:Put("toon/fx_rock", C(0, 0, 0))
			c:Advance(2, 1 / 30)
			local gone, stopped = block(c, C(0, 10, -30)), block(c, C(5, 10, -30))
			local dropped = World.Kit:Put("toon/fx_rock", C(9, 10, -30))
			Life:Add(gone, { bob = 1 })
			local handle = Life:Add(stopped, { bob = 1 })
			Life:Add(dropped, { bob = 1 })
			c:Advance(0.5, 1 / 60)
			expect((Life:Count())).toBe(3)
			gone:Destroy()
			handle:Stop()
			World.Kit:Drop(dropped)
			c:Advance(1, 1 / 60)
			expect((Life:Count())).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("holds still with the picture and takes it easy with reduced motion", function()
			local c, Life = client()
			local part = block(c, C(0, 10, -30))
			Life:Add(part, { bob = 1, period = 2, phase = 0 })
			c:Advance(1, 1 / 60)
			c.kernel.Core.Stage.Freeze(0.1)
			c.world:Frame(1 / 60)
			c.world:Frame(1 / 60)
			local held = part.Position
			c.world:Frame(1 / 60)
			c.world:Frame(1 / 60)
			expect((part.Position - held).Magnitude < 1e-6).toBe(true)
			c:Advance(1, 1 / 60)
			c.kernel.Prefs.Motion(false)
			c:Advance(0.2, 1 / 60)
			local most = 0
			for _ = 1, 120 do
				c.world:Frame(1 / 60)
				most = math.max(most, math.abs(part.Position.Y - 10))
			end
			expect(most > 0.2 and most < 0.4).toBe(true)
		end)

		it("costs little for 400 things, and piles nothing up", function()
			local c, Life = client()
			for i = 1, 400 do
				local part = block(c, C(i % 20 * 3 - 30, 10, -12 - i // 20 * 1.8))
				Life:Add(part, { bob = 0.3, sway = 3 })
			end
			-- Without the mock's own BulkMoveTo, which is slower than the engine's.
			local moved = 0
			local own = Life._step
			local bulk = { CurrentCamera = c.world.workspace.CurrentCamera }
			function bulk:BulkMoveTo(parts)
				moved = #parts
			end
			getfenv(own).workspace = bulk -- Life is loaded loosely for this, see the top
			c:Advance(1, 1 / 60)
			t.Collect()
			local before = gcinfo()
			local meter = t.Quiet.Meter()
			local step = meter:Timed(function()
				Life:_step(1 / 60)
			end)
			for _ = 1, 600 do
				step()
			end
			local each = meter:Average()
			if moved < 390 then
				error(moved .. " parts moved")
			end
			t.Collect()
			if gcinfo() - before > 300 then -- one CFrame left behind per move would be 14 MB
				error(string.format("%d KB more", gcinfo() - before))
			end
			-- Interpreted, with Lune's slow CFrames; the engine is several times faster.
			if each >= 4 then
				error(string.format("%.2f ms a frame", each))
			end
		end)
	end)
end
