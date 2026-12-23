-- RobloxMock: the stand-in for the engine must be as strict as the engine, or a green spec means nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness

	describe("RobloxMock", function()
		local function world()
			local h = TestKernel.new({ systems = {} })
			local c = ClientHarness.new(h, h:Join(), { noBoot = true })
			return c.globals, c
		end

		it("rejects the API mistakes Roblox rejects", function()
			local g = world()
			local frame = g.Instance.new("Frame")
			local function fails(fn, pattern)
				local ok, err = pcall(fn)
				expect(ok).toBe(false)
				if pattern and not string.find(tostring(err), pattern, 1, true) then
					error("expected error containing " .. pattern .. ", got " .. tostring(err))
				end
			end
			fails(function()
				frame.NotAProperty = 1
			end, "not a valid member")
			fails(function()
				return frame.NotAProperty
			end, "not a valid member")
			fails(function()
				frame.Size = g.Vector2.new(1, 1)
			end, "UDim2 expected")
			fails(function()
				frame.Visible = nil
			end, "boolean expected")
			fails(function()
				frame.AbsoluteSize = g.Vector2.new(1, 1)
			end, "read only")
			fails(function()
				frame.AutomaticSize = g.Enum.Font.GothamBold
			end, "Enum.AutomaticSize")
			fails(function()
				g.Instance.new("NotAClass")
			end, "Unable to create")
			fails(function()
				g.Instance.new("Workspace")
			end, "Unable to create")
			fails(function()
				frame:SetAttribute("bad", {})
			end, "not a supported attribute type")
			fails(function()
				frame.Parent = frame
			end, "own ancestor")
			frame:Destroy()
			fails(function()
				frame.Parent = g.workspace
			end, "locked")
			fails(function()
				g.game
					:GetService("TweenService")
					:Create(g.Instance.new("Frame"), g.TweenInfo.new(1), { Visible = "yes" })
			end, "type mismatch")
			-- Valid code passes: enum by name, UDim2 maths, attributes.
			local ok = g.Instance.new("TextLabel")
			ok.TextXAlignment = "Left"
			ok.Size = g.UDim2.fromOffset(10, 10) + g.UDim2.fromScale(1, 0)
			ok:SetAttribute("count", 3)
			expect(ok.TextXAlignment).toBe(g.Enum.TextXAlignment.Left)
			expect(ok:GetAttribute("count")).toBe(3)
		end)

		it("runs task timers and signals on the virtual clock", function()
			local g, c = world()
			local log = {}
			c.world:Run(function()
				g.task.delay(2, function()
					table.insert(log, "delay")
				end)
				g.task.spawn(function()
					g.task.wait(1)
					table.insert(log, "wait")
				end)
			end)
			c:Advance(0.5)
			expect(#log).toBe(0)
			c:Advance(1)
			expect(log).toEqual({ "wait" })
			c:Advance(1)
			expect(log).toEqual({ "wait", "delay" })
		end)

		it("reports errors thrown in game threads", function()
			local g, c = world()
			local button = g.Instance.new("TextButton")
			button.Activated:Connect(function()
				error("boom")
			end)
			c:Click(button)
			expect(#c.world.errors).toBe(1)
			expect(string.find(c.world.errors[1], "boom", 1, true) ~= nil).toBe(true)
		end)

		it("knows the engine's newer classes and properties", function()
			local g = world()
			local shadow = g.Instance.new("UIShadow")
			shadow.BlurRadius = g.UDim.new(0, 8)
			shadow.Offset = g.UDim2.fromOffset(0, 4)
			local stroke = g.Instance.new("UIStroke")
			stroke.BorderStrokePosition = g.Enum.BorderStrokePosition.Inner
			stroke.BorderOffset = g.UDim.new(0, 2)
			stroke.StrokeSizingMode = g.Enum.StrokeSizingMode.ScaledSize
			local corner = g.Instance.new("UICorner")
			corner.TopLeftRadius = g.UDim.new(0, 8)
			corner.BottomRightRadius = g.UDim.new(0, 0)
			g.Instance.new("UIGradient").Type = g.Enum.GradientType.Radial
			g.Instance.new("ColorGradingEffect").TonemapperPreset = g.Enum.TonemapperPreset.Default
		end)

		it("keeps scripts out of what only the place file may hold", function()
			local g = world()
			local lighting = g.game:GetService("Lighting")
			expect(lighting.LightingStyle).toBe(g.Enum.LightingStyle.Realistic)
			expect(function()
				lighting.LightingStyle = g.Enum.LightingStyle.Soft
			end).toThrow("cannot write 'LightingStyle'")
			expect(function()
				g.Instance.new("SurfaceAppearance").ColorMapContent = g.Content.none
			end).toThrow("cannot write 'ColorMapContent'")
			expect(function()
				g.Instance.new("MeshPart").RenderFidelity = g.Enum.RenderFidelity.Performance
			end).toThrow("cannot write 'RenderFidelity'")
		end)

		it("aims a CFrame the way the engine does", function()
			local g = world()
			local V, C = g.Vector3, g.CFrame
			local function near(a, b)
				expect((a - b).Magnitude < 1e-4).toBe(true)
			end
			local at = V.new(1, 2, 3)
			for _, look in
				{ V.new(0, 0, -1), V.new(0, 0, 1), V.new(3, -2, 1), V.new(0, -1, 0), V.new(0, 1, 0) }
			do
				for _, cf in { C.lookAt(at, at + look), C.lookAlong(at, look), C.new(at, at + look) } do
					expect(g.typeof(cf)).toBe("CFrame")
					near(cf.Position, at)
					near(cf.LookVector, look.Unit)
					near(cf.RightVector:Cross(cf.UpVector), -look.Unit)
					expect(cf.UpVector.Y > -1e-4).toBe(true)
				end
			end
			near(C.lookAt(at, at - V.zAxis).RightVector, V.xAxis)
			near((C.new(1, 2, 3) * C.Angles(0, math.pi / 2, 0)).LookVector, -V.xAxis)
		end)

		it("has the 2D particle emitter from the overlay, checked like any class", function()
			local g = world()
			local emitter = g.Instance.new("ParticleEmitter2D")
			expect(emitter:IsA("Instance")).toBe(true)
			expect(emitter.Enabled).toBe(true)
			expect(emitter.EmissionMode).toBe(g.Enum.ParticleEmitter2DEmissionMode.Point)
			emitter.EmissionMode = g.Enum.ParticleEmitter2DEmissionMode.BoundingBox
			emitter.EmissionMode = "Point"
			expect(g.typeof(emitter.EmissionMode)).toBe("EnumItem")
			emitter.TextureContent = g.Content.fromUri("rbxassetid://1")
			emitter.Rate = 0
			emitter.Parent = g.Instance.new("Frame")
			emitter:Emit(5)
			emitter:Clear()
			for key, value in
				{ Rate = "5", SpreadAngle = g.Vector2.new(), EmissionMode = "Circle", Texture = "x" }
			do
				expect((pcall(function()
					emitter[key] = value
				end))).toBe(false)
			end
			expect(#emitter:Clone():GetChildren()).toBe(0)
		end)
	end)
end
