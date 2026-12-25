-- Fingers on the world: UI.Touch and UI.Glass, played with a finger, a mouse, a pad and keys.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local PHONE = Vector2.new(568, 320)
	-- The middle of the picture as fingers count: from below Roblox's own bar, like AbsolutePosition.
	local BAR = Vector2.new(0, 58)
	local CENTRE = PHONE / 2 - BAR

	local function boot(options)
		local h = TestKernel.new({ fixtures = "core/tests/fixtures", systems = { "fixture_counter" } })
		options = options or {}
		options.viewport = options.viewport or PHONE
		local c = ClientHarness.new(h, h:Join(), options)
		local camera = c.world.workspace.CurrentCamera
		camera.CFrame = CFrame.new(0, 5, 20) -- looks along -Z
		camera.FieldOfView = 70
		return c, c.kernel.Core.UI
	end

	local function block(c, at, size: number?)
		local part = c.Instance.new("Part")
		part.Anchored = true
		part.Size = Vector3.one * (size or 2)
		part.Position = at
		part.Parent = c.world.workspace
		return part
	end

	-- Everything a thing hears, in order.
	local function listener()
		local log = {}
		local function note(name: string)
			return function(value)
				table.insert(log, if value == nil then name else name .. " " .. tostring(value))
			end
		end
		return log, { Do = note("tap"), Hold = note("hold"), Stroke = note("rub"), Press = note("press") }
	end

	local function thing(c, UI, at, more: any?)
		local log, options = listener()
		options.At = at
		for key, value in more or {} do
			options[key] = value
		end
		local stop
		c.world:Run(function()
			stop = UI.Touch(options)
		end)
		c:Advance(0.1)
		return log, stop
	end

	describe("A thing of the world", function()
		it("is looked at every fourth frame when it is far, in every frame when it is near", function()
			local c, UI = boot()
			local far, near = block(c, Vector3.new(0, 5, -80)), block(c, Vector3.new(0, 5, 0))
			thing(c, UI, far, { Name = "Far" })
			thing(c, UI, near, { Name = "Near" })
			local moves = { Far = 0, Near = 0 }
			for name in moves do
				local button = c.playerGui:FindFirstChild(name, true)
				local last = button.Position
				for _ = 1, 12 do
					far.Position += Vector3.xAxis
					near.Position += Vector3.xAxis * 0.1
					c:Advance(1 / 60, 1 / 60)
					moves[name] += if button.Position ~= last then 1 else 0
					last = button.Position
				end
			end
			expect(moves.Near).toBe(12)
			expect(moves.Far >= 2 and moves.Far <= 6).toBe(true)
		end)

		it("is touched where it stands, never smaller than a thumb", function()
			local c, UI = boot()
			local log = thing(c, UI, block(c, Vector3.new(0, 5, -60)), { Name = "Far" })
			local button = c.playerGui:FindFirstChild("Far", true)
			expect(button.Visible).toBe(true)
			expect(button.AbsoluteSize.X >= 44 - 1e-3).toBe(true)
			local finger = c:Finger(CENTRE)
			expect(finger.Button).toBe(button)
			expect(log).toEqual({ "press true" })
			c:Advance(0.1)
			finger:Up()
			expect(log).toEqual({ "press true", "press false", "tap" })
			expect(c:Problems()).toEqual({})
		end)

		it(
			"moves with it, and is gone behind the camera, far away, beside the picture and when it says no",
			function()
				local c, UI = boot()
				local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
				local on = Live.Value(true)
				local part = block(c, Vector3.new(0, 5, 0))
				thing(c, UI, part, { Name = "Thing", On = on, Far = 100 })
				local button = c.playerGui:FindFirstChild("Thing", true)
				local before = button.Position.X.Offset
				part.Position = Vector3.new(4, 5, 0)
				c:Advance(0.1)
				expect(button.Position.X.Offset > before + 20).toBe(true)
				for _, at in { Vector3.new(0, 5, 40), Vector3.new(0, 5, -200), Vector3.new(90, 5, 0) } do
					part.Position = at
					c:Advance(0.3)
					expect(button.Visible).toBe(false)
				end
				part.Position = Vector3.new(0, 5, 0)
				c:Advance(0.3)
				expect(button.Visible).toBe(true)
				on(false)
				c:Advance(0.3)
				expect(button.Visible).toBe(false)
				on(true)
				c.world:Run(function()
					UI.Hud:Mode("flight")
				end)
				c:Advance(0.3)
				expect(button.Visible).toBe(false)
			end
		)

		it("is held until the finger lifts, wherever that is", function()
			local c, UI = boot()
			local log = thing(c, UI, block(c, Vector3.new(0, 5, 0)))
			local finger = c:Finger(CENTRE)
			c:Advance(0.4)
			expect(log).toEqual({ "press true", "hold true" })
			finger:Move(CENTRE + Vector2.new(200, 0))
			c:Advance(0.5)
			expect(log).toEqual({ "press true", "hold true" })
			finger:Up()
			expect(log).toEqual({ "press true", "hold true", "hold false", "press false" })
		end)

		it("is stroked by a finger that rubs", function()
			local c, UI = boot()
			local log = thing(c, UI, block(c, Vector3.new(0, 5, 0), 8))
			local finger = c:Finger(CENTRE)
			for index = 1, 10 do
				finger:Move(CENTRE + Vector2.new(if index % 2 == 0 then 12 else -12, 0))
				c:Advance(0.1)
			end
			finger:Up()
			expect(table.find(log, "rub 1") ~= nil and table.find(log, "rub 5") ~= nil).toBe(true)
			expect(table.find(log, "hold true")).toBeNil()
			expect(table.find(log, "tap")).toBeNil()
		end)

		it("gives the touch to the nearer one, and to a higher order over it", function()
			local c, UI = boot()
			local far = thing(c, UI, block(c, Vector3.new(0, 5, -20), 6))
			local near = thing(c, UI, block(c, Vector3.new(0, 5, 5)))
			c:Finger(CENTRE):Up()
			expect(#far).toBe(0)
			expect(#near).toBe(3)
			local over = thing(c, UI, block(c, Vector3.new(0, 5, -10)), { Order = 2 })
			c:Finger(CENTRE):Up()
			expect(#near).toBe(3)
			expect(#over).toBe(3)
		end)

		it("belongs to E and X when the player stands at it", function()
			local c, UI = boot({ touch = false })
			local root = c.character.HumanoidRootPart.Position
			local log = thing(c, UI, block(c, root + Vector3.new(0, 0, -6)), { Icon = "bowl" })
			local away = thing(c, UI, block(c, root + Vector3.new(0, 0, -40)))
			c:Advance(0.1)
			c:Press("E")
			expect(log).toEqual({ "press true", "press false", "tap" })
			expect(c:HasText("E")).toBe(true)
			c:KeyDown("ButtonX")
			c:Advance(0.5)
			c:KeyUp("ButtonX")
			expect(log[5]).toBe("hold true")
			expect(log[6]).toBe("hold false")
			expect(#log).toBe(7)
			expect(#away).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("has no key while the HUD shows only something else, and a finger still reaches it", function()
			local c, UI = boot({ touch = false })
			local root = c.character.HumanoidRootPart.Position
			local log = thing(c, UI, block(c, root + Vector3.new(0, 0, -6)), { Icon = "bowl", Name = "Mole" })
			UI.Hud:Only("spec", { "jump" })
			c:Advance(0.1)
			c:Press("E")
			expect({ #log, c:HasText("E") }).toEqual({ 0, false })
			UI.Hud:Only("spec", { "jump", "Mole" })
			c:Advance(0.1)
			c:Press("E")
			expect({ #log, c:HasText("E") }).toEqual({ 3, true })
			UI.Hud:Only("spec", { "jump" })
			c:Advance(0.1)
			expect(c:HasText("E")).toBe(false)
			UI.Hud:Only("spec", nil)
			expect(c:Problems()).toEqual({})
		end)

		it("leaves nothing behind", function()
			local c, UI = boot()
			local layer = c.playerGui.Touch
			local before = #layer:GetDescendants()
			for _ = 1, 5 do
				local log, stop = thing(c, UI, block(c, Vector3.new(0, 5, 0)))
				c:Finger(CENTRE)
				stop()
				expect(log[2]).toBe("press false")
			end
			expect(#layer:GetDescendants()).toBe(before)
		end)
	end)

	describe("The whole screen", function()
		local function glass(c, UI, keys: any?)
			local log, stop = {}, nil
			c.world:Run(function()
				stop = UI.Glass({
					Keys = keys,
					Down = function(finger)
						table.insert(log, "down " .. tostring(finger.Key))
					end,
					Move = function(finger)
						table.insert(log, finger.Moved)
					end,
					Up = function()
						table.insert(log, "up")
					end,
				})
			end)
			c:Settle()
			return log, stop
		end

		it("lets go of what a pad held when it is unplugged, and of nothing else", function()
			local c, UI = boot()
			local log = glass(c, UI, { "Space", "ButtonA" })
			c:UseGamepad(true)
			c:KeyDown("Space")
			c:KeyDown("ButtonA")
			c:UseGamepad(false)
			expect(log).toEqual({ "down Space", "down ButtonA", "up" })
			c:KeyUp("Space")
			expect(#log).toBe(4)
		end)

		it("hears every finger and how far it went, in thumb pixels", function()
			for _, size in { PHONE, PHONE * 2 } do
				local c, UI = boot({ viewport = size })
				local log = glass(c, UI)
				local finger = c:Finger(size / 2 - BAR)
				finger:Move(size / 2 - BAR + Vector2.new(30, -10) * UI.Hud.scale(size))
				finger:Up()
				expect(log[1]).toBe("down nil")
				expect(log[2].X).toBeCloseTo(30, 3)
				expect(log[2].Y).toBeCloseTo(-10, 3)
				expect(log[3]).toBe("up")
			end
		end)

		it("hears its keys, not the others", function()
			local c, UI = boot()
			local log = glass(c, UI, { "Space", "ButtonA" })
			c:Press("Space")
			c:Press("F")
			c:Press("ButtonA")
			expect(log).toEqual({ "down Space", "up", "down ButtonA", "up" })
		end)

		it("lies over the things of the world, and the newest over the others", function()
			local c, UI = boot()
			local below = thing(c, UI, block(c, Vector3.new(0, 5, 0)))
			local first = glass(c, UI)
			local second, stop = glass(c, UI)
			c:Finger(CENTRE):Up()
			expect(#below + #first).toBe(0)
			expect(#second).toBe(2)
			c:Finger(CENTRE)
			stop()
			expect(second[4]).toBe("up") -- a finger that is still down is lifted
			c:Finger(CENTRE):Up()
			expect(#first).toBe(2)
		end)

		it("works with the mouse", function()
			local c, UI = boot({ touch = false })
			local log = glass(c, UI)
			local finger = c:Finger(CENTRE)
			finger:Move(CENTRE + Vector2.new(10, 0))
			finger:Up()
			expect(#log).toBe(3)
			c:Mouse(CENTRE) -- without a button it is no finger
			expect(#log).toBe(3)
		end)
	end)
end
