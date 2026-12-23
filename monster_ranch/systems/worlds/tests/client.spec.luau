--[[
	Worlds, the client: floors break exactly on the beat, hold their breath once in a player's life, and the same thing
	happens on the way down; ten flights leave nothing behind. The real server of worlds, the way of the real sky.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Vector2, C = t.Roblox.Vector2, t.Roblox.CFrame.new
	local FRAME = 1 / 60

	local function world(options)
		options = options or {}
		local h = t.TestKernel.new({ systems = { "pets", "worlds" } })
		local p = h:Join()
		local save = h:Section(p, "Worlds")
		for key, value in options.save or {} do
			save[key] = value
			h.kernel.State:Dirty(p, { "profile", "Worlds", key })
		end
		h.kernel.State:FlushAll()
		local c = t.ClientHarness.new(h, p, {
			clients = { "worlds", "world_toon" },
			viewport = options.viewport or Vector2.new(568, 320),
			localeId = options.localeId,
		})
		c:Advance(1, FRAME)
		local heard = { Entered = {}, Opened = {} }
		for name, list in heard do
			c.kernel:_cue("Worlds." .. name):Connect(function(...)
				table.insert(list, (...))
			end)
		end
		return c, c.kernel:Get("Worlds"), heard
	end
	local function inside(c, fn: () -> any): any
		local out
		c.world:Run(function()
			out = fn()
		end)
		return out
	end
	local function way(c, top: number)
		local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
		local plot = Sky.plot(1)
		return Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = top,
		})
	end
	-- The climb as flight plays it: the course clock stands still while the client asks for a hold.
	local function climb(c, Worlds, path, options, each)
		inside(c, function()
			Worlds:Begin(path, options)
		end)
		local time, hold, holds = 0, 0, {}
		while time < path.Climb do
			if hold > 0 then
				hold -= FRAME
			else
				time += FRAME
			end
			local wants = inside(c, function()
				return Worlds:Climb(time)
			end)
			if wants then
				table.insert(holds, { t = time, seconds = wants })
				hold = wants
			end
			c.world:Frame(FRAME)
			if each then
				each(time)
			end
		end
		return holds
	end
	local function dive(c, Worlds, path, top: number)
		inside(c, function()
			path:Rocket(top)
			Worlds:Turn(path, math.floor(top) + 1)
		end)
		local time = 0
		while time < path.Dive do
			time += FRAME
			inside(c, function()
				Worlds:Fall(time)
			end)
			c.world:Frame(FRAME)
		end
		inside(c, function()
			Worlds:Home()
		end)
		c:Advance(2, FRAME)
	end

	describe("Worlds client", function()
		it("breaks known floors on the beat, without a hold", function()
			local c, Worlds, heard = world({ save = { open = 4, best = 1200 } })
			local bangs = {}
			local path, now = way(c, 3.4), 0
			local band = c.kernel.Core.Stage.Band
			local bang = band.Bang
			band.Bang = function(...)
				table.insert(bangs, now)
				return bang(...)
			end
			local holds = climb(c, Worlds, path, {}, function(time)
				now = time
			end)
			expect(#holds).toBe(0)
			expect(#bangs).toBe(3)
			for index = 1, 3 do
				local gate = path:Crossing(index + 1)
				local late = bangs[index] + FRAME - gate
				expect(late >= 0 and late <= 1.5 * FRAME).toBe(true)

				local beats = gate / Laws.BEAT
				expect(math.abs(beats - math.round(beats)) < 1e-4).toBe(true)
			end
			expect(#heard.Opened).toBe(0)
			expect(#heard.Entered).toBe(3)
			expect(heard.Entered[1].place).toBe(2)
			expect(heard.Entered[1].art).toBe("jelly")
			expect(heard.Entered[3].art).toBe("plush")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("holds its breath before a floor nobody broke yet, once, and shows the name", function()
			local c, Worlds, heard = world({ save = { open = 1 } })
			local seen = false
			local path = way(c, 2.4)
			local holds = climb(c, Worlds, path, {}, function()
				seen = seen or c.playerGui:FindFirstChild("NewWorld", true) ~= nil
			end)
			expect(#holds).toBe(2)
			for _, hold in holds do
				local beats = hold.seconds / Laws.BEAT
				expect(math.abs(beats - math.round(beats)) < 1e-4).toBe(true)
			end
			expect(seen).toBe(true)
			expect(#heard.Opened).toBe(2)
			expect(heard.Opened[1]).toBe(2)
			expect(#heard.Entered).toBe(2)
			-- A flight that opens nothing (a friend's plank, a test) never stops.
			dive(c, Worlds, path, 2.5)
			expect(#climb(c, Worlds, way(c, 2.4), { opens = false })).toBe(0)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("comes home through the same floors", function()
			local c, Worlds, heard = world({ save = { open = 4 } })
			local path = way(c, 3.4)
			climb(c, Worlds, path, {})
			table.clear(heard.Entered)
			dive(c, Worlds, path, 3.6)
			local list = {}
			for index, cue in heard.Entered do
				list[index] = cue.place
			end
			expect(table.concat(list, " ")).toBe("3 2 1")
			expect(Worlds:Here()).toBe(1)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("knows the rule of a zone and races through the worlds below it", function()
			local c, Worlds, heard = world({ save = { open = 11, best = Laws.metres(10.4) } })
			local path = way(c, 10.6)
			local holds = climb(c, Worlds, path, { rule = Worlds:Rule(11) })
			expect(#holds).toBe(0)
			local last = heard.Entered[#heard.Entered]
			expect(last.place).toBe(11)
			expect(last.rule).toBe("mirror")
			expect(Worlds:Rule(3) == nil).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("leaves nothing behind after ten flights", function()
			local c, Worlds = world({ save = { open = 3 } })
			local function count(): number
				return #c.world.workspace:GetDescendants() + #c.playerGui:GetDescendants()
			end
			local after = {}
			for round = 1, 10 do
				local path = way(c, 1.6)
				climb(c, Worlds, path, {})
				dive(c, Worlds, path, 1.7)
				c:Advance(1, FRAME)
				after[round] = count()
			end
			print("      Worlds: instances after each flight " .. table.concat(after, " "))
			expect(after[10] <= after[2]).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)

	describe("Tower screen", function()
		it("shows floors, shadows and the own flag, and who lives where", function()
			local c = world({ save = { open = 3, best = 610 } })
			c:Open("Worlds.Tower")
			c:Advance(0.6, FRAME)
			expect(c:HasText("Clay Canyon")).toBe(true)
			expect(c:HasText("Plush Hills")).toBe(false)
			expect(c:HasText("610 m")).toBe(true)
			c:Click(c.playerGui:FindFirstChild("Floor2", true))
			c:Advance(0.2, FRAME)
			local home = c.playerGui:FindFirstChild("Home", true)
			expect(c:HasText("Jelly Lagoon", home)).toBe(true)
			expect(home:FindFirstChild("bubblin", true) ~= nil).toBe(true)
			c:Click(c.playerGui:FindFirstChild("Floor4", true))
			c:Advance(0.2, FRAME)
			expect(c:HasText("Fly up to 1 km", home)).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
			local before = #c.playerGui:GetDescendants()
			for _ = 1, 3 do
				c:Close()
				c:Advance(0.6, FRAME)
				c:Open("Worlds.Tower")
				c:Advance(0.6, FRAME)
			end
			expect(#c.playerGui:GetDescendants() <= before).toBe(true)
		end)

		it("speaks Spanish and Portuguese", function()
			for locale, words in { ["es-mx"] = "Prados Toon", ["pt-br"] = "Campos Toon" } do
				local c = world({ save = { open = 11, best = Laws.metres(10.4) }, localeId = locale })
				c:Open("Worlds.Tower")
				c:Advance(0.5, FRAME)
				expect(c:HasText(words)).toBe(true)
				for place = 1, 13 do
					c:Click(c.playerGui:FindFirstChild("Floor" .. place, true))
					c:Advance(0.1, FRAME)
				end
				local gaps = inside(c, function()
					return c.kernel.Core.UI.Gaps()
				end)
				local list = {}
				for key, value in gaps do
					table.insert(list, tostring(if type(key) == "number" then value else key))
				end
				expect(table.concat(list, "; ")).toBe("")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		end)
	end)
end
