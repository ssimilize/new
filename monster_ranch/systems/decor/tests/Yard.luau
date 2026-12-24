--[[
	Yard: what the client specs of the decor share.

		local Yard = require("./Yard")(t)
		local h, p, c, decor, parts = Yard.world({ lines, before = fn(h, p), placed = { id, ... }, clients, viewport, touch, network, localeId,
			more = { system, ... } })
		Yard.put(h, p, id, x, z)      the player gets one and it stands there         Yard.stand(c, spot)   Yard.count(c)
		Yard.inside(c, fn)            runs in the client                              Yard.heard(c, "Decor.Played") -> list
]]
return function(t)
	local Sky = t.Content("Sky")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local Yard = { FRAME = 1 / 30 }

	function Yard.put(h, p, id: string, x: number, z: number, turn: number?)
		h:System("Decor"):Give(p, id)
		h:Call(p, "Decor.Place", { id = id, x = x, z = z, turn = turn or 0 })
		h:Advance(1)
	end

	function Yard.world(options: any?)
		local o = options or {}
		local systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor" }
		for _, id in o.more or {} do
			table.insert(systems, id)
		end
		local h = t.TestKernel.new({ systems = systems })
		local p = h:Join()
		for _, line in o.lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		if o.before then
			o.before(h, p)
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "pets", "decor" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = o.touch,
			network = o.network,
			localeId = o.localeId,
		})
		c:Advance(o.settle or 1.5, Yard.FRAME)
		local decor = c.kernel:Get("Decor")
		return h, p, c, decor, decor:_parts()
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
		return c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name, 2)
	end

	function Yard.count(c): number
		local pool = c.world.workspace:FindFirstChild("StageFx", true)
		return #c.world.workspace:GetDescendants()
			+ #c.playerGui:GetDescendants()
			- (if pool then #pool:GetDescendants() else 0)
	end

	-- How often each name is there, and which became more.
	function Yard.names(c): { [string]: number }
		local out = {}
		for _, root in { c.world.workspace, c.playerGui } do
			for _, one in root:GetDescendants() do
				if not one:FindFirstAncestor("StageFx") then
					local name = one.ClassName
						.. " "
						.. (one.Parent and one.Parent.Name or "")
						.. "/"
						.. one.Name
					out[name] = (out[name] or 0) + 1
				end
			end
		end
		return out
	end

	function Yard.more(before, after): string
		local list = {}
		for name, count in after do
			if count > (before[name] or 0) + 1 then
				table.insert(list, name .. " " .. (before[name] or 0) .. ">" .. count)
			end
		end
		table.sort(list)
		return table.concat(list, " ; ")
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
