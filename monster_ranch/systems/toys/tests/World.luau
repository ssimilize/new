--[[
	World: what the client specs of the toys share.
		local World = require("./World")(t)
		local h, p, c, toys, parts = World.start({ lines, hearts, viewport, localeId, network, settle })
		World.finger(c, spot) -> Vector2     where a place of the plot is on the screen
		World.inside(c, fn)   World.heard(c, cue) -> list   World.clean(c)   World.named(c, name)
]]
return function(t)
	local expect = t.expect
	local Sky = t.Content("Sky")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local World = { FRAME = 1 / 30 }

	function World.start(options: any?)
		local o = options or {}
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys" },
		})
		local p = h:Join()
		for _, line in o.lines or { "staticat", "cindlet" } do
			h:System("Pets"):Welcome(p, line)
		end
		h:System("Pets"):AddHearts(p, "staticat", o.hearts or 0)
		if o.before then
			o.before(h, p)
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets", "decor", "toys" },
			viewport = o.viewport or Vector2.new(568, 320),
			network = o.network,
			localeId = o.localeId,
		})
		c:Advance(1.5, World.FRAME)
		World.stand(c, Vector3.new(4, 0, 0))
		local toys = c.kernel:Get("Toys")
		return h, p, c, toys, toys:_parts()
	end

	function World.plot(c)
		return Sky.plot(c:Store("session.Ranch.plot"))
	end

	function World.stand(c, spot)
		c.character.PrimaryPart.CFrame = World.plot(c) * CFrame.new(spot + Vector3.new(0, 3, 0))
	end

	function World.finger(c, spot)
		local at = c.world.workspace.CurrentCamera:WorldToScreenPoint(World.plot(c) * spot)
		return Vector2.new(at.X, at.Y)
	end

	function World.inside(c, fn: () -> any): any
		local out
		c.world:Run(function()
			out = fn()
		end)
		return out
	end

	function World.heard(c, cue: string)
		local list = {}
		c.kernel:_cue(cue):Connect(function(...)
			table.insert(list, { ... })
		end)
		return list
	end

	function World.named(c, name: string): any
		return c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name, 2)
	end

	function World.clean(c)
		expect(table.concat(c:Problems(), " ; ")).toBe("")
		expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
	end

	function World.count(c): number
		local pool = c.world.workspace:FindFirstChild("StageFx", true)
		return #c.world.workspace:GetDescendants()
			+ #c.playerGui:GetDescendants()
			- (if pool then #pool:GetDescendants() else 0)
	end

	return World
end
