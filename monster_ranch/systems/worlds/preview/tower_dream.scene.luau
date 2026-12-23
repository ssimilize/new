-- The Tower on a day with a dream: which floor wears it, and what comes tomorrow. Whether a dream is finished does not
-- matter here. python tools/shot.py worlds/tower_dream --strip 2 --size 1136x640
return function(s)
	local function show(label: string, save: any, day: number)
		local c, h, player = s:Play({
			systems = { "pets", "worlds" },
			clients = { "worlds", "world_toon", "world_jelly", "world_shrine" },
		}, function() end)
		local Dreams = c:require(s.game:GetService("ReplicatedStorage").Content.Dreams)
		Dreams.List = Dreams.All
		local section = h:Section(player, "Worlds")
		for key, value in save do
			section[key] = value
			h.kernel.State:Dirty(player, { "profile", "Worlds", key })
		end
		h.kernel.State:FlushAll()
		c.kernel.Core.World.Stack:Wear(day, save.open)
		s:Step(0.5)
		c.kernel.Router:Open("Worlds.Tower")
		s:Step(3, 1 / 10) -- the skies are painted meanwhile
		local names = {}
		for _, thing in c.playerGui:GetDescendants() do
			if string.find(thing.Name, "^%l+/") and thing:FindFirstAncestorWhichIsA("ViewportFrame") then
				table.insert(names, thing.Name)
			end
		end
		s.Core.World.Kit:Ready(names, 40)
		s:Step(2, 1 / 10)
		s:Shot(label)
	end
	show("second floor", { open = 2, best = 300 }, 20800)
	show("the day after", { open = 3, best = 610 }, 20801)
end
