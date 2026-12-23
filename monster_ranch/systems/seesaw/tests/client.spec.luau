--[[
	Seesaw, the client: the launch is played from the first frame whatever the network does, the drum is judged on the
	moment of the touch, and nothing is left behind. The real servers; the other client halves are missing on purpose.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Rules = t.Shared("Seesaw", "Rules")
	local Lines = t.Content("Lines")
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 60
	local SIX = { "staticat", "budling", "inklet", "cometkit" }

	local function world(options)
		options = options or {}
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight", "seesaw" } })
		local p = h:Join()
		local lines = options.lines or { "staticat" }
		for _, line in lines do
			h:System("Pets"):Welcome(p, line)
		end
		if options.kg then
			for index, line in lines do
				h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(options.kg[index])
			end
		end
		if #lines > 1 then
			h:Section(p, "Seesaw").places = #lines
			h:Call(p, "Pets.Team", { jump = lines, fly = {} })
			h:Advance(1)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "seesaw" },
			viewport = options.viewport or Vector2.new(568, 320),
			touch = options.touch,
			network = options.network,
		})
		c:Advance(1.5, FRAME)
		return h, p, c, c.kernel:Get("Seesaw")
	end

	local function count(c): number
		return #c.world.workspace:GetDescendants() + #c.playerGui:GetDescendants()
	end

	-- Runs in the place of the client and hands back what came out.
	local function inside(c, fn: () -> any): any
		local out
		c.world:Run(function()
			out = fn()
		end)
		return out
	end

	local function mode(c): string
		return inside(c, function()
			return c.kernel.Core.UI.Hud.Current()
		end)
	end

	local function falls(c): { number }
		local out = {}
		for index, line in c:Store("profile.Pets.team.jump") do
			out[index] = Lines.ById[line].fall
		end
		return out
	end

	-- Everything the show says while it runs.
	local function listen(c)
		local heard = { Tapped = {}, Landing = {}, Leapt = {}, Launched = {}, Called = {}, Bought = {} }
		for name, list in heard do
			c.kernel:_cue("Seesaw." .. name):Connect(function(...)
				local note: any = { ... }
				note.at = c.world:Clock()
				table.insert(list, note)
			end)
		end
		return heard
	end

	local function tapJump(c)
		c:Click(c:Button("Jump"))
	end

	-- A finger that comes down `beside` seconds beside every landing.
	local function drum(c, landings: { number }, beside: (number) -> number)
		local centre = Vector2.new(200, 60)
		local began = c.world:Clock()
		for index, landing in landings do
			local wait = landing + beside(index) - (c.world:Clock() - began)
			c:Advance(wait, FRAME)
			local finger = c:Finger(centre)
			c:Advance(0.03, FRAME)
			finger:Up()
		end
	end

	describe("Seesaw client", function()
		it("starts in the frame of the tap, with a server that answers after a second", function()
			local _, _, c = world({ network = { lag = 1 } })
			c:Advance(3, FRAME)
			local heard = listen(c)
			tapJump(c)
			expect(#heard.Called).toBe(1)
			expect(mode(c)).toBe("show")
			expect(c.playerGui:FindFirstChild("Glass", true) ~= nil).toBe(true)
			local began = heard.Called[1].at
			c:Advance(3, FRAME)
			expect(#heard.Landing).toBe(1)
			expect(math.abs(heard.Landing[1].at - began - 2.55) < 0.02).toBe(true)
			expect(#heard.Launched).toBe(1)
			c:Advance(6, FRAME)
			expect(mode(c)).toBe("ranch")
			expect(c:Problems()).toEqual({})
		end)

		it("a drummer with a whole team gets a Full Beat, and the server agrees", function()
			local h, p, c = world({ lines = SIX, kg = { 20, 300, 60, 2500 } })
			local told
			h.kernel.Bus:Subscribe("Seesaw.Launched", function(_, detail)
				told = detail
			end)
			local heard = listen(c)
			local landings = Rules.timetable(falls(c)).landings
			tapJump(c)
			drum(c, landings, function(index)
				return if index % 2 == 0 then -0.04 else 0.05
			end)
			c:Advance(1, FRAME)
			expect(#heard.Tapped).toBe(#SIX)
			for _, tap in heard.Tapped do
				expect(tap[2]).toBe(1)
			end
			expect(heard.Launched[1][1].full).toBe(true)
			expect(told.full).toBe(true)
			expect(told.base).toBeCloseTo(heard.Launched[1][1].base, 6)
			expect(h:System("Flight"):Running(p)).toBe("jump")
			expect(c:Problems()).toEqual({})
		end)

		it("every landing is on the time table, held pictures or not", function()
			local _, _, c = world({ lines = SIX, kg = { 8000, 20, 3000, 90000 } })
			local heard = listen(c)
			local landings = Rules.timetable(falls(c)).landings
			tapJump(c)
			local began = heard.Called[1].at
			c:Advance(6, FRAME)
			expect(#heard.Landing).toBe(#SIX)
			for index, landing in landings do
				expect(math.abs(heard.Landing[index].at - began - landing) <= FRAME + 1e-3).toBe(true)
			end
		end)

		it("no tap flies too, and a tap too many does nothing", function()
			local h, p, c = world()
			local heard = listen(c)
			tapJump(c)
			c:Advance(1, FRAME)
			c:Finger(Vector2.new(200, 60)):Up()
			c:Advance(2.5, FRAME)
			expect(#heard.Tapped).toBe(0)
			expect(heard.Launched[1][1].beat).toBe(1)
			expect(h:System("Flight"):Running(p)).toBe("jump")
		end)

		it("the space bar drums as well; a late tap after the bang still counts", function()
			local _, _, c = world()
			local heard = listen(c)
			tapJump(c)
			c:Advance(2.55 + 0.1, FRAME)
			c:KeyDown("Space")
			c:Advance(0.05, FRAME)
			c:KeyUp("Space")
			expect(#heard.Launched).toBe(1)
			expect(heard.Tapped[1][2]).toBe(2)
			c:Advance(12, FRAME)
			expect(c:Problems()).toEqual({})
		end)

		it("a mouse and the button A of a pad drum too", function()
			for _, hand in { "mouse", "pad" } do
				local _, _, c = world({ touch = if hand == "mouse" then false else nil })
				local heard = listen(c)
				if hand == "pad" then
					c:UseGamepad(true)
				end
				tapJump(c)
				c:Advance(2.55, FRAME)
				if hand == "mouse" then
					c:Finger(Vector2.new(200, 60)):Up()
				else
					c:Press(t.Roblox.Enum.KeyCode.ButtonA)
				end
				c:Advance(0.1, FRAME)
				expect(#heard.Tapped).toBe(1)
				expect(heard.Tapped[1][2]).toBe(1)
				c:Advance(6, FRAME)
				expect(c:Problems()).toEqual({})
			end
		end)

		it("taps that come when the server has forgotten the launch change nothing", function()
			local h, p, c = world()
			tapJump(c)
			c:Advance(1, FRAME)
			c.network = { lag = 30 }
			c:Advance(22, FRAME)
			expect(mode(c)).toBe("ranch")
			c.network = {}
			c:Advance(14, FRAME)
			expect(h:System("Seesaw"):Busy(p)).toBe(false)
			tapJump(c)
			expect(mode(c)).toBe("show")
			c:Advance(8, FRAME)
			expect(mode(c)).toBe("ranch")
			expect(c:Problems()).toEqual({})
		end)

		it("a slow and lossy network loses no jump", function()
			for seed = 1, 4 do
				local h, p, c = world()
				c.network = { lag = 0.4, loss = 0.35, seed = seed }
				local told
				h.kernel.Bus:Subscribe("Seesaw.Launched", function(_, detail)
					told = detail
				end)
				tapJump(c)
				drum(c, { 2.55 }, function()
					return 0.01
				end)
				c:Advance(9, FRAME)
				expect(told ~= nil).toBe(true)
				expect(told.full).toBe(true)
				expect(h:System("Flight"):Running(p)).toBe("jump")
			end
		end)

		it("a refusal brings everybody home without a word that hurts", function()
			local _, _, c = world()
			local heard = listen(c)
			tapJump(c)
			c:Advance(6, FRAME)
			expect(mode(c)).toBe("ranch")
			-- The first flight still runs on the server: it says no.
			tapJump(c)
			expect(#heard.Called).toBe(2)
			c:Advance(2, FRAME)
			expect(mode(c)).toBe("ranch")
			expect(#heard.Launched).toBe(1)
			expect(c:HasText("You are still in the air.")).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("plays the launches of others, with bodies that are lent and handed back", function()
			local _, _, c, seesaw = world()
			local back, handle = nil, nil
			c.world:Run(function()
				local Critters = c.kernel.Core.Critters
				local mama = Critters.New({ line = "staticat", kg = 60000 })
				handle = seesaw:Launch({
					id = 77,
					seed = 1,
					by = "mama",
					jumpers = { { body = "bigmama", fall = 1.4, kg = 0 } },
					crew = {},
					ruler = 410,
					last = 3.4,
				}, {
					bodies = { mama },
					done = function(index, critter)
						back = { index, critter == mama, critter.gone }
						critter:Destroy()
					end,
				})
				expect(seesaw:Launch({ id = 78, jumpers = {}, crew = {} })).toBeNil()
			end)
			expect(handle ~= nil).toBe(true)
			c:Advance(7, FRAME)
			expect(back).toEqual({ 1, true, false })
			expect(mode(c)).toBe("ranch")
			expect(c:Problems()).toEqual({})
		end)

		it("ten launches later nothing is left over", function()
			local h, p, c, seesaw = world({ lines = SIX, kg = { 20, 300, 60, 40000 } })
			local function once(id: number)
				c.world:Run(function()
					local jumpers = {}
					for _, line in SIX do
						local kg = Laws.kg(h:Section(p, "Pets").pets[line].eaten)
						table.insert(jumpers, { line = line, fall = Lines.ById[line].fall, kg = kg })
					end
					seesaw:Launch({
						id = id,
						seed = 1,
						by = "x",
						jumpers = jumpers,
						crew = {},
						ruler = 100,
						last = 4,
					})
				end)
				c:Advance(3, FRAME)
				c:Finger(Vector2.new(200, 60)):Up()
				c:Advance(4.5, FRAME)
			end
			once(1)
			once(2)
			c:Advance(14, FRAME)
			local before = count(c)
			for id = 3, 12 do
				once(id)
			end
			c:Advance(14, FRAME)
			expect(count(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Seesaw on the ranch", function()
		it("the height follows the team and what is poured right now", function()
			local _, _, c, seesaw = world({ kg = { 39 } })
			local function metres(): number
				return inside(c, function()
					return seesaw:Height()
				end)
			end
			expect(metres()).toBeCloseTo(48.75, 6)
			c.world:Run(function()
				c.kernel:_cue("Pets.Poured"):Fire("staticat", 10, 80)
				return nil
			end)
			expect(metres()).toBeCloseTo(100, 6)
			expect(inside(c, function()
				return seesaw:Preview({ jump = { "staticat" }, fly = { "a" } }, { staticat = 90 })
			end)).toBeCloseTo(100, 6)
		end)

		it("a place that can be paid breathes, is bought with one tap, and is there at once", function()
			local h, p, c, seesaw = world({ lines = { "staticat" } })
			local function can(): boolean
				return inside(c, function()
					return seesaw:CanBuy()
				end)
			end
			expect(can()).toBe(false)
			h:System("Worlds"):Reach(p, 120)
			c:Advance(0.5, FRAME)
			expect(can()).toBe(false)
			expect(c.playerGui:FindFirstChild("Buy_place", true) ~= nil).toBe(true)
			h:System("Pets"):AddStars(p, 400, "test")
			c:Advance(0.5, FRAME)
			expect(can()).toBe(true)
			local heard = listen(c)
			-- Walking onto it does it too.
			local spot = c.world.workspace:FindFirstChild("Price", true)
			local root = c.character.PrimaryPart
			c.world:Run(function()
				root.CFrame = spot.CFrame + t.Roblox.Vector3.new(0, 3, 9)
			end)
			c:Advance(0.5, FRAME)
			expect(h:Section(p, "Seesaw").places).toBe(1)
			c.world:Run(function()
				root.CFrame = spot.CFrame + t.Roblox.Vector3.new(0, 3, 0)
			end)
			c:Advance(1, FRAME)
			expect(h:Section(p, "Seesaw").places).toBe(2)
			expect(heard.Bought[1][1]).toBe("place")
			expect(can()).toBe(false)
			expect(c.playerGui:FindFirstChild("Buy_place", true)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("a tap on the empty place buys it, one on a place too dear does not", function()
			local h, p, c = world()
			h:System("Worlds"):Reach(p, 120)
			c:Advance(0.5, FRAME)
			-- We stand far off at the tower: the camera looks at the ranch, the button hangs on the place.
			local function tap()
				c:Click(c.playerGui:FindFirstChild("Buy_place", true))
			end
			local spot = c.world.workspace:FindFirstChild("Price", true)
			c.world:Run(function()
				local at = spot.Position + t.Roblox.Vector3.new(0, 8, 20)
				c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.lookAt(at, spot.Position)
				c.character.PrimaryPart.CFrame =
					t.Roblox.CFrame.new(spot.Position + t.Roblox.Vector3.new(0, 3, 12))
			end)
			c:Advance(0.3, FRAME)
			tap()
			c:Advance(1, FRAME)
			expect(h:Section(p, "Seesaw").places).toBe(1)
			h:System("Pets"):AddStars(p, 400, "test")
			c:Advance(0.5, FRAME)
			tap()
			c:Advance(1, FRAME)
			expect(h:Section(p, "Seesaw").places).toBe(2)
			expect(c:Problems()).toEqual({})
		end)

		it("above the Moon the scale of the ruler moves on", function()
			local h, p, c = world({ kg = { 5e8 } })
			h:System("Worlds"):Reach(p, 3e7)
			c:Advance(1, FRAME)
			local pole = c.world.workspace:FindFirstChild("Ruler", true)
			expect(pole ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("costs little: at rest and in a launch", function()
			local _, _, c = world({ lines = SIX })
			-- The clock of the mock is game time: the step is timed from here, with the clock of the PC.
			local job
			for _, each in c.kernel.Steps._jobs do
				if each.name == "Seesaw.Seesaw" then
					job = each
				end
			end
			local calls, sum, step = 0, 0, job.fn
			job.fn = function(dt)
				local started = os.clock()
				step(dt)
				calls, sum = calls + 1, sum + os.clock() - started
			end
			local function cost(seconds: number): number
				calls, sum = 0, 0
				c:Advance(seconds, FRAME)
				expect(calls > seconds * 50).toBe(true)
				return sum / calls * 1000
			end
			local rest = cost(3)
			tapJump(c)
			local show = cost(4)
			-- 0.015 and 0.128 on the PC this was written on; the budget of a weak phone is 0.5 and 1.5.
			expect(rest < 0.5).toBe(true)
			expect(show < 1.5).toBe(true)
		end)
	end)
end
