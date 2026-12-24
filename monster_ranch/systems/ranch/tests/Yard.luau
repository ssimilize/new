--[[
	Yard: what the client specs of the ranch share.

		local Yard = require("./Yard")(t)
		local h, p, c, ranch, parts = Yard.world({ lines, before = fn(h, p), wait, systems, clients, viewport, network, localeId, touch, sky = true: by the clock,
			cover = true: the loading cover lies over the screen until Yard.lift(c) })
		Yard.stand(c, spot)      the player stands there, in the frame of the plot       Yard.named(c, name) -> instance
		Yard.count(c) -> number  instances in the world and on the screen                Yard.inside(c, fn) runs in the client
]]
return function(t)
	local Sky = t.Content("Sky")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local Yard = { FRAME = 1 / 60 }

	function Yard.world(options: any?)
		local o = options or {}
		local h = t.TestKernel.new({
			systems = o.systems or { "pets", "worlds", "eggs", "flight", "seesaw", "ranch" },
		})
		local p = h:Join()
		for _, line in o.lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		if o.before then
			o.before(h, p)
		end
		h:Advance(o.wait or 0)
		if o.cover then
			-- As the server does it: the first message is the loaded save, not an empty one with changes after it.
			local at = t.TestKernel.FoldStatesAt
			t.TestKernel.FoldStatesAt = 1
			h:Client(p)
			t.TestKernel.FoldStatesAt = at
		end
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "ranch" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = o.touch,
			network = o.network,
			localeId = o.localeId,
			noBoot = o.cover,
		})
		if o.cover then
			c.world.game:GetService("ReplicatedFirst"):SetAttribute("Covered", true)
			c:Boot() -- the cover lies there before anything of the game runs
		end
		c:Advance(o.settle or 1.5, Yard.FRAME)
		local ranch = c.kernel:Get("Ranch")
		local parts = ranch:_parts()
		if not o.sky then
			-- Noon and no weather, whatever the clock of this computer says.
			Yard.inside(c, function()
				parts.air:Hour("day")
				parts.air:Weather(false)
			end)
		end
		return h, p, c, ranch, parts
	end

	function Yard.lift(c)
		c.world.game:GetService("ReplicatedFirst"):SetAttribute("Covered", false)
	end

	function Yard.stand(c, spot)
		local plot = Sky.plot(c:Store("session.Ranch.plot"))
		c.character.PrimaryPart.CFrame = plot * CFrame.new(spot + Vector3.new(0, 3, 0))
	end

	function Yard.inside(c, fn: () -> any): any
		local out
		c.world:Run(function()
			out = fn()
		end)
		return out
	end

	function Yard.named(c, name: string): any
		for _, root in { c.playerGui, c.world.workspace } do
			local found = root:FindFirstChild(name, true)
			if found then
				return found
			end
		end
		return nil
	end

	function Yard.count(c): number
		-- Without the pool of effects: a fish that jumps just now is no leak, and core counts that pool itself.
		local pool = c.world.workspace:FindFirstChild("StageFx", true)
		return #c.world.workspace:GetDescendants()
			+ #c.playerGui:GetDescendants()
			- (if pool then #pool:GetDescendants() else 0)
	end

	function Yard.heard(c, name: string): { any }
		local list = {}
		c.kernel:_cue(name):Connect(function(...)
			table.insert(list, { ... })
		end)
		return list
	end

	return Yard
end
