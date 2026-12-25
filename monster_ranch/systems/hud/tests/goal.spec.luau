-- The way to the next goal when she cannot see it, and a size that must not shine when it cannot be taken.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function boot()
		local h = t.TestKernel.new({ systems = {} })
		local p = h:Join()
		local c = t.ClientHarness.new(
			h,
			p,
			{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(568, 320), touch = true }
		)
		c:Advance(1)
		local Hud = c.kernel:Get("Hud")
		return c, Hud, Hud.Kit
	end

	local function find(root, name)
		return root:FindFirstChild(name, true)
	end

	describe("The way to the next goal", function()
		-- She stands at (0, 0, 8) and the camera looks past her towards negative z.
		local function stage()
			local c, Hud, Kit = boot()
			local CF = t.Roblox.CFrame
			local camera = c.world.workspace.CurrentCamera
			camera.CameraType = t.Roblox.Enum.CameraType.Scriptable
			camera.CFrame = CF.new(0, 14, 34) * CF.Angles(0.12, 0, 0)
			local root = c.localPlayer.Character:FindFirstChild("HumanoidRootPart")
			root.CFrame = CF.new(0, 0, 8)
			Hud:Put("ladder", function(info)
				return Kit.Ladder({ Line = "cometkit", Size = 1, Free = 2, Centre = info.centre })
			end)
			Hud:Put("team", function()
				return Kit.Team({
					Rows = function()
						return {
							{ id = "a", line = "cometkit", size = 0 },
							{ id = "b", line = "bubblin", size = 0 },
							{ id = "c", line = "dawnling", size = 0 },
						}
					end,
				})
			end)
			c:Advance(1.5)
			local layer = c.playerGui.Hud.Layer
			local function pointer(x, z): any
				Hud:Goal(nil)
				Hud:Goal({ x = x, z = z, y = 0 })
				c:Advance(1)
				return find(layer, "Goal")
			end
			return c, Hud, layer, pointer, root
		end

		-- Nothing of the pointer lies on a thumb or on anything that can be pressed.
		local function free(Hud, frame)
			local x, y = frame.Position.X.Offset, frame.Position.Y.Offset
			local boxes = { { 0, 200, 130, 320 }, { 468, 225, 548, 305 } } -- Roblox's stick and jump button
			local layer = frame.Parent
			for _, id in { "ladder", "team", "map" } do
				for _, one in Hud:Find(id):GetDescendants() do
					if one:IsA("GuiButton") then
						local at, size = one.AbsolutePosition - layer.AbsolutePosition, one.AbsoluteSize
						table.insert(boxes, { at.X, at.Y, at.X + size.X, at.Y + size.Y })
					end
				end
			end
			for _, box in boxes do
				if x + 20 > box[1] and x - 20 < box[3] and y + 20 > box[2] and y - 20 < box[4] then
					return false
				end
			end
			return x >= 20 and x <= 548 and y >= 20 and y <= 300
		end

		it(
			"adds nothing while she can see the goal, and shows a light at the edge when she cannot",
			function()
				local c, Hud, _, pointer = stage()
				expect(pointer(0, -60)).toBeNil()
				local behind = pointer(0, 90)
				expect(behind ~= nil).toBe(true)
				expect(behind.Position.Y.Offset > 160).toBe(true)
				expect(free(Hud, behind)).toBe(true)
				local left = pointer(-400, -20)
				expect(left.Position.X.Offset < 200).toBe(true)
				expect(math.abs(left:FindFirstChild("Way").Rotation) > 135).toBe(true) -- the needle points left
				expect(free(Hud, left)).toBe(true)
				local right = pointer(400, -20)
				expect(right.Position.X.Offset > 340).toBe(true)
				expect(math.abs(right:FindFirstChild("Way").Rotation) < 45).toBe(true)
				expect(free(Hud, right)).toBe(true)
				-- all the way round: wherever it is, the pointer finds a free seat
				for turn = 0, 330, 30 do
					local a = math.rad(turn)
					local frame = pointer(math.cos(a) * 500, math.sin(a) * 500 + 8)
					if frame then
						expect(free(Hud, frame)).toBe(true)
					end
				end
				expect(pointer(0, -60)).toBeNil()
				expect(c:Problems()).toEqual({})
			end
		)

		it("shows it on a PC too, at the very edge and on no button", function()
			local h = t.TestKernel.new({ systems = {} })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(1920, 1080) }
			)
			c:Advance(1)
			local Hud = c.kernel:Get("Hud")
			local CF = t.Roblox.CFrame
			local camera = c.world.workspace.CurrentCamera
			camera.CameraType = t.Roblox.Enum.CameraType.Scriptable
			camera.CFrame = CF.new(0, 14, 34) * CF.Angles(0.12, 0, 0)
			c.localPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = CF.new(0, 0, 8)
			c:Advance(0.5)
			local layer = c.playerGui.Hud.Layer
			local scale = layer:FindFirstChildOfClass("UIScale")
			local wide = layer.AbsoluteSize.X / (scale and scale.Scale or 1)
			for _, row in { { -500, -20 }, { 500, -20 }, { 0, 200 } } do
				Hud:Goal(nil)
				Hud:Goal({ x = row[1], z = row[2], y = 0 })
				c:Advance(1)
				local frame = find(layer, "Goal")
				expect(frame ~= nil).toBe(true)
				local x = frame.Position.X.Offset
				expect(x >= 20 and x <= wide - 20).toBe(true)
				if row[1] < 0 then
					expect(x < wide * 0.2).toBe(true)
				elseif row[1] > 0 then
					expect(x > wide * 0.8).toBe(true)
				end
			end
			expect(c:Problems()).toEqual({})
		end)

		it("leads to one place until she is there, however often the story changes its mind", function()
			local c, Hud, layer, pointer, root = stage()
			local wide = layer.AbsoluteSize.X
			expect(pointer(-500, -20).Position.X.Offset < wide * 0.3).toBe(true)
			Hud:Goal({ x = 500, z = -20, y = 0 })
			c:Advance(1)
			expect(find(layer, "Goal").Position.X.Offset < wide * 0.3).toBe(true)
			root.CFrame = t.Roblox.CFrame.new(-495, 0, -20) -- there: now the next one counts
			Hud:Goal({ x = 500, z = -20, y = 0 })
			root.CFrame = t.Roblox.CFrame.new(0, 0, 8)
			c:Advance(1)
			expect(find(layer, "Goal").Position.X.Offset > wide * 0.5).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("steps aside for a film, for a pin that shows the way itself and when she is there", function()
			local c, Hud, layer, pointer, root = stage()
			expect(pointer(0, 90) ~= nil).toBe(true)
			Hud:Quiet("film", true)
			c:Advance(1)
			expect(find(layer, "Goal")).toBeNil()
			Hud:Quiet("film", false)
			c:Advance(1)
			expect(find(layer, "Goal") ~= nil).toBe(true)
			local mark = Hud:Mark("needle", { icon = "bolt", x = 0, y = 0, z = 100 })
			c:Advance(1)
			expect(find(layer, "Goal")).toBeNil()
			expect(find(layer, "Mark_needle") ~= nil).toBe(true)
			mark()
			c:Advance(1)
			expect(find(layer, "Goal") ~= nil).toBe(true)
			root.CFrame = t.Roblox.CFrame.new(0, 0, 80)
			c:Advance(1)
			expect(find(layer, "Goal")).toBeNil()
			root.CFrame = t.Roblox.CFrame.new(0, 0, 8)
			c:Advance(1)
			Hud:Goal(nil)
			c:Advance(1)
			expect(find(layer, "Goal")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Held hands", function()
		it("keep the ribbon that lets go on the glass", function()
			local c, Hud = boot()
			Hud:Quiet("hold", true)
			Hud:Door(function() end)
			c:Advance(1)
			expect(Hud:Find("wake").Visible).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("A size she cannot pay for", function()
		it("does not shine when somebody asks for its great moment: it shows the missing lights", function()
			local c, Hud = boot()
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local size, free = Live.Value(1), Live.Value(1) -- two lights: a house wants three
			local taken = {}
			Hud:Put("ladder", function(info)
				return Hud.Kit.Ladder({
					Line = "cometkit",
					Size = size,
					Free = free,
					Centre = info.centre,
					Tap = function(n)
						table.insert(taken, n)
					end,
				})
			end)
			c:Advance(1)
			local ladder = Hud:Find("ladder")
			local missing = find(ladder, "Light3").UIScale
			Hud:Lit(2)
			c:Advance(0.1, 1 / 30)
			expect(find(ladder, "Halo")).toBeNil()
			expect(math.abs(missing.Scale - 1) > 0.02).toBe(true) -- the hole answers
			c:Advance(3)
			expect(find(ladder, "Halo")).toBeNil()
			c:Click(find(ladder, "Size2"))
			c:Advance(0.1, 1 / 30)
			expect(taken).toEqual({})
			expect(math.abs(missing.Scale - 1) > 0.02).toBe(true) -- and answers the finger in a tenth of a second
			free(2) -- the third light comes: now it flares, and a tap takes it
			c:Advance(0.8)
			expect(find(ladder, "Halo") ~= nil).toBe(true)
			c:Click(find(ladder, "Size2"))
			c:Advance(0.1, 1 / 30)
			expect(taken).toEqual({ 2 })
			expect(c:Problems()).toEqual({})
		end)
	end)
end
