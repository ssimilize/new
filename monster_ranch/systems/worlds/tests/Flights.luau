--[[
	Flights: what the client specs of worlds share: a client with its server, a way of the real sky, the climb and the dive as
	flight plays them. local fly = require("./Flights")(t)
]]
return function(t)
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

	return {
		world = world,
		inside = inside,
		way = way,
		climb = climb,
		dive = dive,
		Laws = Laws,
		FRAME = FRAME,
	}
end
