-- The things of the worlds come and go: from the ranch through three worlds and home, with the real packs, over a slow
-- line. Never more than 64 MB, and nothing plain to be seen once the ranch stands. Then all the way to the Moon.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V, C = t.Roblox.Vector3.new, t.Roblox.CFrame.new
	local PACKS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
	local LIMIT = 64

	local function game()
		local packs = {}
		for index, id in PACKS do
			packs[index] = "world_" .. id
		end
		local h = t.TestKernel.new({ systems = { "things" } })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = packs })
		local server = require("../lib/ServerKit")(c, h, math.huge)
		for _ = 1, 24 do -- a server that has been there for a while
			c:Advance(5, 1 / 30)
			if server.Kit.Folder:GetAttribute("Done") then
				break
			end
		end
		assert(server.Kit.Folder:GetAttribute("Done"), "the server's kit is not done")
		c:Boot()
		c.network.lag = 0.25
		local world = c.kernel.Core.World
		local log = { most = 0, plain = {}, worst = 0 }
		local function frame(dt: number, where: string)
			c:Advance(dt, dt)
			local sample = world.Kit.Memory:Report().sample
			log.most = math.max(log.most, if sample then sample.tags.Kit else 0)
			local plain = world.Kit:Plain()
			if plain > 0 then
				log.plain[where] = (log.plain[where] or 0) + 1
			end
			log.worst = math.max(log.worst, plain)
		end
		local function wait(seconds: number, where: string)
			for _ = 1, seconds * 30 do
				frame(1 / 30, where)
			end
		end
		local function fly(top: number)
			local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
			local path = Sky.way({ from = V(222, 8, 0), to = V(214, 1, 6), top = top })
			local camera = c.world.workspace.CurrentCamera
			world.Stack:On(path)
			for time = 0, path.Climb, 1 / 30 do
				camera.CFrame = path:Up(time) * C(0, 6, 22)
				world.Stack:Show(path:UpZ(time), time)
				frame(1 / 30, "up " .. math.floor(path:UpZ(time)) + 1)
			end
			path:Rocket(top)
			world.Stack:On(path, true)
			for time = 0, path.Dive, 1 / 30 do
				camera.CFrame = path:Down(time) * C(0, 6, 22)
				world.Stack:Show(path:DownZ(time), time)
				frame(1 / 30, "down " .. math.floor(path:DownZ(time)) + 1)
			end
			world.Stack:On(nil)
			world.Stack:Show(0)
		end
		return c, world, server, log, wait, fly
	end
	local function tell(log): string
		local out = {}
		for where, frames in log.plain do
			table.insert(out, where .. ": " .. frames)
		end
		table.sort(out)
		return table.concat(out, ", ")
	end

	describe("The kit, world by world", function()
		it(
			"flies through three worlds and home, waits, and flies to the Moon: under 64 MB, and nothing plain",
			function()
				local c, world, server, log, wait, fly = game()
				local function megabytes(): number
					return world.Kit.Memory:Report().sample.tags.Kit
				end
				world.Stack:Show(0)
				wait(3, "arriving") -- all of the ranch comes over the line; until then it is plain
				log.plain = {}
				wait(27, "ranch")
				fly(3.5)
				wait(5, "home")
				expect(tell(log)).toBe("")
				expect(log.most <= LIMIT).toBe(true)
				expect(server.Given > 300).toBe(true) -- it did come from the server
				-- Nobody has seen the worlds for some minutes: they go, and the server takes its copies back.
				local full = megabytes()
				for _ = 1, 105 do
					c:Advance(2, 1)
				end
				expect(megabytes() < full - 10).toBe(true)
				expect(server.Taken > 100).toBe(true)
				expect(#c.playerGui:FindFirstChild("Kit"):GetChildren()).toBe(server.Given - server.Taken)
				-- And all nine of them, one after the other: more than fits at once.
				fly(8.6)
				wait(5, "home")
				expect(tell(log)).toBe("")
				expect(log.most <= LIMIT).toBe(true)
				expect(log.most > 50).toBe(true)
				expect(world.Kit.Memory:Report().breaches).toBe(0)
				local problems = {}
				for _, problem in c:Problems() do
					if not string.find(problem, "was not baked", 1, true) then -- a recipe with a mistake: Kit.spec names it
						table.insert(problems, problem)
					end
				end
				expect(problems).toEqual({})
			end
		)
	end)
end
