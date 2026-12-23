-- The client kernel, played through the real boot script and interface against a real server kernel.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness
	local BOARD = "FixtureCounter.Board"

	local function boot(options)
		local h = TestKernel.new({
			fixtures = "core/tests/fixtures",
			systems = { "fixture_counter", "fixture_bonus" },
		})
		local p = h:Join()
		return h, p, ClientHarness.new(h, p, options)
	end

	describe("Prefs", function()
		it("gives every system the same live preferences, taken from the device at first", function()
			local _, _, c = boot({ localeId = "pt-br" })
			local prefs = c.kernel.Prefs
			expect(prefs.Language()).toBe("pt")
			expect(prefs.Motion()).toBe(true)
			expect(prefs.Quality() >= 1 and prefs.Quality() <= 3).toBe(true)
		end)
	end)

	describe("A slow network", function()
		it("answers after the lag, and loses calls on the way there or back", function()
			local _, _, c = boot({ network = { lag = 0.25 } })
			local done: any = nil
			c.world:Run(function()
				local ok = c.kernel.Net:Request("FixtureCounter.Add", { amount = 1 })
				done = ok
			end)
			c:Advance(0.2)
			expect(done).toBeNil()
			c:Advance(0.1)
			expect(done).toBe(true)

			c.network = { lag = 0.1, loss = 0.5, seed = 3 }
			local answered, failed = 0, 0
			for _ = 1, 40 do
				c.world:Run(function()
					local ok = c.kernel.Net:Request("FixtureCounter.Add", { amount = 1 })
					if ok then
						answered += 1
					else
						failed += 1
					end
				end)
				c:Advance(1.5)
			end
			expect(answered + failed).toBe(40)
			expect(failed >= 10 and failed <= 30).toBe(true)
			-- Some of the failed ones were done all the same: only their answer was lost.
			local count = c.server:Section(c.player, "FixtureCounter").count
			expect(count > 1 + answered and count < 41).toBe(true)
		end)

		it("has the state again after a lost answer, whatever else gets lost", function()
			local h, p, c = boot()
			local function add()
				c.world:Run(function()
					c.kernel.Net:Request("FixtureCounter.Add", { amount = 1 })
				end)
			end
			local wrong = {}
			local ways = { "fine", "call", "answer" }
			for number = 0, 26 do
				-- The call itself, then the questions that ask for what it missed.
				local order =
					{ ways[number // 9 + 1], ways[number // 3 % 3 + 1], ways[number % 3 + 1], "answer" }
				local said = table.concat(order, " ")
				c.network = { lag = 0.1, order = order }
				add()
				if number % 2 == 0 then -- another one, while the first is still on its way
					add()
				end
				c:Advance(16)
				local have, is = c:Store("profile.FixtureCounter.count"), h:Section(p, "FixtureCounter").count
				if have ~= is then
					table.insert(wrong, string.format("%s: %s instead of %d", said, tostring(have), is))
				end
			end
			expect(table.concat(wrong, "; ")).toBe("")
		end)

		it("asks for what it missed once, and only then", function()
			local _, _, c = boot({ network = { order = { "answer" } } })
			local function count(name)
				local n = 0
				for _, action in c.requests or {} do
					n += if action == name then 1 else 0
				end
				return n
			end
			c.world:Run(function()
				c.kernel.Net:Request("FixtureCounter.Add", { amount = 1 })
			end)
			c:Advance(5)
			expect(count("Kernel.Again")).toBe(1)
			c:Request("FixtureCounter.Add", { amount = 1 })
			c:Advance(5)
			expect(count("Kernel.Again")).toBe(1)
		end)
	end)

	describe("Client", function()
		it("boots every system and gets the state", function()
			local _, _, c = boot()
			expect(c.kernel:SystemState("FixtureCounter")).toBe("ready")
			expect(c.kernel:SystemState("FixtureBonus")).toBe("ready")
			expect(c:Store("profile.FixtureCounter.count")).toBe(0)
			expect(c:Store("profile.FixtureCounter.secret")).toBeNil()
			expect(c.world.workspace.Ground.Position.Y + c.world.workspace.Ground.Size.Y / 2).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("changes the server with a click, and shows it", function()
			local h, p, c = boot()
			local screen = c:Open(BOARD)
			expect(c:HasText("Count 0", screen)).toBe(true)
			local button = c:Button("Add one", screen)
			expect(c:HitAt(button.AbsolutePosition + button.AbsoluteSize / 2)).toBe(button)
			c:Click(button)
			expect(h:Section(p, "FixtureCounter").count).toBe(1)
			expect(c:HasText("Count 1", screen)).toBe(true) -- no state message was needed
			expect(c:Problems()).toEqual({})
		end)

		it("is told by the cue of another system", function()
			local _, _, c = boot()
			c:Request("FixtureCounter.Add", { amount = 4 })
			expect(c.kernel:Get("FixtureBonus").heard).toEqual({ 4 })
		end)

		it("has the new state in the store before the request returns", function()
			local _, _, c = boot()
			local ctx = c.kernel:Get("FixtureBonus").ctx
			local seen
			c.world:Run(function()
				ctx.Net:Request("FixtureCounter.Add", { amount = 2 })
				seen = ctx.Store:Get("profile.FixtureCounter.count")
			end)
			expect(seen).toBe(2)
		end)

		it("gives the server's reason when a request is refused", function()
			local _, _, c = boot()
			local ok, reason = c:Request("FixtureCounter.Refuse")
			expect(ok).toBe(false)
			expect(reason).toBe("The counter is resting.")
		end)

		it("keeps the count over a rejoin, on a new client", function()
			local h, p, c = boot()
			c:Request("FixtureCounter.Add", { amount = 3 })
			local again = ClientHarness.new(h, h:Rejoin(p, 600))
			expect(again:HasText("Count 3", again:Open(BOARD))).toBe(true)
			expect(again:Problems()).toEqual({})
		end)

		it("makes undeclared names an error", function()
			local _, _, c = boot()
			local ctx = c.kernel:Get("FixtureBonus").ctx
			for _, use in
				{
					function()
						ctx.Net:Request("Nope")
					end,
					function()
						ctx.Net:On("FixtureCounter.Nope", function() end)
					end,
					function()
						ctx.Cue:Publish("Nope")
					end,
				}
			do
				expect(use).toThrow("is not declared in a Contract.luau")
			end
			expect(function()
				ctx.Cue:Publish("FixtureCounter.Added")
			end).toThrow("belongs to FixtureCounter")
		end)

		it("reports a request the transport would mangle", function()
			local _, _, c = boot()
			local mixed: any = { 1 }
			mixed.amount = 2
			c:Request("FixtureCounter.Add", mixed)
			expect(c:Problems()[1]).toContain("mixed table")
		end)
	end)

	describe("A broken client system", function()
		local function kernelWith(add)
			local h = TestKernel.new({ systems = {} })
			local c = ClientHarness.new(h, h:Join())
			local Contracts = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Contracts)
			local kernel = c:require(c.core.ClientKernel).new({ contracts = Contracts.new() })
			add(kernel, c)
			c.world:Run(function()
				kernel:Start()
			end)
			return kernel, c
		end

		it("is switched off alone, with what it had begun and what depends on it", function()
			local ticks = 0
			local kernel, c = kernelWith(function(kernel)
				kernel:AddSystem({
					Name = "Broken",
					Init = function(ctx)
						ctx:OnStep(function()
							ticks += 1
						end, { name = "Ghost" })
						error("boom")
					end,
				})
				kernel:AddSystem({ Name = "Child", Dependencies = { "Broken" } })
				kernel:AddSystem({ Name = "Fine", Screens = { "Missing" } })
			end)
			expect(kernel:SystemState("Broken")).toBe("failed")
			expect(kernel:SystemState("Child")).toBe("failed")
			expect(kernel:Get("Fine") ~= nil).toBe(true)
			c.world:Frame(0.1)
			expect(ticks).toBe(0)
			local text = table.concat(c:Problems(), "\n")
			expect(text).toContain("Broken.Init failed")
			expect(text).toContain("Screens/Missing.luau does not exist")
		end)
	end)

	describe("ctx:OnStep", function()
		it("runs every frame, or at its own rate with the true time passed in", function()
			local _, _, c = boot()
			local bonus = c.kernel:Get("FixtureBonus")
			bonus.frames = 0
			table.clear(bonus.slow)
			c:Advance(2)
			expect(bonus.frames).toBeAtLeast(20)
			expect(#bonus.slow).toBe(4)
			local total = 0
			for _, dt in bonus.slow do
				total += dt
			end
			expect(total).toBeNear(2, 0.11)
			expect(c.world.profiling).toBe(0)
			local rec = c.world.game:GetService("RunService")
			expect(#rec.RenderStepped._conns).toBe(1)
		end)

		it("stops with Disconnect and with the owner's Bin, and lists the costs", function()
			local _, _, c = boot()
			local bonus = c.kernel:Get("FixtureBonus")
			local names = {}
			for _, cost in bonus.ctx:StepCosts() do
				if string.find(cost.name, "Fixture", 1, true) then -- the core layers have jobs of their own
					table.insert(names, cost.name)
				end
			end
			table.sort(names)
			expect(names).toEqual({ "FixtureBonus.Frames", "FixtureBonus.Slow" })
			bonus.job.Disconnect()
			local frames, count = bonus.frames, bonus.ctx.Bin:Count()
			c:Advance(1)
			expect(bonus.frames).toBe(frames)
			bonus.job.Disconnect()
			expect(bonus.ctx.Bin:Count()).toBe(count)
			bonus.ctx.Bin:Destroy()
			for _, cost in bonus.ctx:StepCosts() do
				expect(string.find(cost.name, "Fixture", 1, true)).toBeNil()
			end
		end)

		it("reports a failing job once and runs the others", function()
			local _, _, c = boot()
			local bonus = c.kernel:Get("FixtureBonus")
			bonus.ctx:OnStep(function()
				error("boom")
			end, { name = "Bad" })
			local frames = bonus.frames
			c:Advance(1)
			expect(bonus.frames).toBeGreaterThan(frames)
			expect(#c:Problems()).toBe(1)
			expect(c:Problems()[1]).toContain("FixtureBonus.Bad failed")
		end)

		it("names a job that yields, and the others keep their turn in every frame", function()
			local _, _, c = boot()
			local bonus = c.kernel:Get("FixtureBonus")
			local before, slow, after = 0, 0, 0
			bonus.ctx:OnStep(function()
				before += 1
			end, { name = "Before" })
			bonus.ctx:OnStep(function()
				c.globals.task.wait(0.2)
				slow += 1
			end, { name = "Waits" })
			bonus.ctx:OnStep(function()
				after += 1
			end, { name = "After" })
			c:Advance(1, 1 / 20)
			expect(before).toBeAtLeast(19)
			expect(after).toBe(before)
			expect(slow).toBeAtLeast(10)
			expect(#c:Problems()).toBe(1)
			expect(c:Problems()[1]).toContain("FixtureBonus.Waits yields")
			c:ClearProblems()
		end)
	end)

	describe("ctx:Use", function()
		it("follows the store, runs once per patch set, and lets go with its scope", function()
			local _, _, c = boot()
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local ctx = c.kernel:Get("FixtureBonus").ctx
			local seen = {}
			local _, destroy = Live.Scope(function()
				local count = ctx:Use("profile.FixtureCounter.count")
				local adds = ctx:Use("session.FixtureCounter.adds")
				expect(ctx:Use("profile.FixtureCounter.count")).toBe(count) -- one value per path
				Live.Effect(function()
					table.insert(seen, tostring(count()) .. "/" .. tostring(adds()))
				end)
				return nil
			end)
			c:Request("FixtureCounter.Add", { amount = 5 })
			expect(seen).toEqual({ "0/nil", "5/1" })
			destroy()
			c:Request("FixtureCounter.Add", { amount = 1 })
			expect(#seen).toBe(2)
			expect(next(c.kernel.Store._live)).toBeNil()
		end)
	end)

	describe("Router", function()
		-- Two more screens, registered by hand.
		local function screens(c, log)
			local Instance = c.Instance
			for _, name in { "Test.One", "Test.Two" } do
				c.kernel.Router:Register(name, function()
					return {
						Build = function()
							table.insert(log, "build " .. name)
							return {
								Root = Instance.new("Frame"),
								Open = function(params)
									table.insert(log, "open " .. name .. " " .. tostring(params))
								end,
								Close = function()
									table.insert(log, "close " .. name)
								end,
							}
						end,
					}
				end, nil)
			end
		end

		it("builds on first open and shows one modal at a time", function()
			local _, _, c = boot()
			local log = {}
			screens(c, log)
			local router = c.kernel.Router
			expect(router:Root("Test.One")).toBeNil()
			c:Open("Test.One", 1)
			c:Open("Test.Two", 2)
			expect(router:Current()).toBe("Test.Two")
			expect(router:IsOpen("Test.One")).toBe(false)
			expect(c:IsShown(router:Root("Test.One"))).toBe(false)
			expect(c:IsShown(router:Root("Test.Two"))).toBe(true)
			c:Open("Test.Two", 3) -- again: closed first, so nothing starts twice
			c:Close()
			expect(router:Current()).toBeNil()
			expect(log).toEqual({
				"build Test.One",
				"open Test.One 1",
				"build Test.Two",
				"close Test.One",
				"open Test.Two 2",
				"close Test.Two",
				"open Test.Two 3",
				"close Test.Two",
			})
		end)

		it("takes the veil away with one close, also of a screen that was opened twice", function()
			local _, _, c = boot()
			screens(c, {})
			c:Open("Test.One", 1)
			c:Open("Test.One", 2)
			c:Advance(1, 1 / 30)
			local veil = c.playerGui.Dim:FindFirstChild("Dim", true) -- the button in the layer of the same name
			expect(veil.Visible).toBe(true)
			c:Close()
			c:Advance(1, 1 / 30)
			expect(veil.Visible).toBe(false)
		end)

		it("lets a system open its own screen without the prefix", function()
			local _, _, c = boot()
			local ctx = c.kernel._systems.FixtureCounter.ctx
			c.world:Run(function()
				ctx.Router:Toggle("Board")
			end)
			expect(ctx.Router:IsOpen("Board")).toBe(true)
			expect(ctx.Router:Current()).toBe(BOARD)
			c.world:Run(function()
				ctx.Router:Toggle(BOARD)
			end)
			expect(ctx.Router:IsOpen("Board")).toBe(false)
		end)

		it("leaves the look to the presenter: a late Hide never hides a screen opened again", function()
			local _, _, c = boot()
			local log, dones = {}, {}
			screens(c, {})
			local router = c.kernel.Router
			router.Presenter = {
				Show = function(_, info)
					table.insert(log, "show " .. info.name .. (if info.swap then " swap" else ""))
				end,
				Hide = function(_, info, done)
					table.insert(log, "hide " .. info.name .. (if info.swap then " swap" else ""))
					table.insert(dones, done)
				end,
			}
			c:Open("Test.One")
			c:Open("Test.Two")
			expect(log).toEqual({ "show Test.One", "hide Test.One swap", "show Test.Two swap" })
			expect(router:Root("Test.One").Visible).toBe(true) -- still animating out
			c:Open("Test.One")
			dones[1]()
			expect(router:Root("Test.One").Visible).toBe(true)
			dones[2]()
			expect(router:Root("Test.Two").Visible).toBe(false)
		end)

		it("falls back to Visible when the presenter fails", function()
			local _, _, c = boot()
			screens(c, {})
			c.kernel.Router.Presenter = {
				Hide = function()
					error("boom")
				end,
			}
			c:Open("Test.One")
			c:Close()
			expect(c.kernel.Router:Root("Test.One").Visible).toBe(false)
			expect(c:Problems()[1]).toContain("Presenter.Hide failed")
		end)

		it("warns about a screen that does not exist", function()
			local _, _, c = boot()
			c:Open("Nope.Nothing")
			expect(c:Problems()[1]).toContain("no screen registered named Nope.Nothing")
		end)
	end)

	describe("Input", function()
		it("presses the selected button with a gamepad and reads the stick", function()
			local h, p, c = boot()
			local screen = c:Open(BOARD)
			c:UseGamepad(true)
			c.world.game:GetService("GuiService").SelectedObject = c:Button("Add one", screen)
			c:Press("ButtonA")
			expect(h:Section(p, "FixtureCounter").count).toBe(1)
			local moved
			c.world.game:GetService("UserInputService").InputChanged:Connect(function(input)
				moved = input.Position.X
			end)
			c:Stick(-1, 0)
			expect(moved).toBe(-1)
		end)
	end)
end
