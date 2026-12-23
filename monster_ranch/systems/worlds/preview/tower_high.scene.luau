-- The Tower screen: the upper half. python tools/shot.py worlds/tower_high --strip 3 --size 1136x640
local NAMES = { "Mia", "Theo", "Zuri", "Benni" }

return function(s)
	-- packs: the worlds that are seen; the others would only cost time. mates: how high they were, as z.
	local function show(label: string, packs: { string }, save: any, floor: number?, mates: { number }?)
		local clients = { "worlds" }
		for _, id in packs do
			table.insert(clients, "world_" .. id)
		end
		local c, h, player = s:Play({ systems = { "pets", "worlds" }, clients = clients }, function() end)
		local section = h:Section(player, "Worlds")
		for key, value in save do
			section[key] = value
			h.kernel.State:Dirty(player, { "profile", "Worlds", key })
		end
		for _, line in { "staticat", "budling", "bubblin" } do
			h:System("Pets"):Welcome(player, line)
		end
		for index, z in mates or {} do
			local mate = h:Join(700 + index, NAMES[index])
			local there = s.c.Instance.new("Player")
			there.Name, there.DisplayName, there.UserId = NAMES[index], NAMES[index], mate.UserId
			there.Parent = s.game:GetService("Players")
			h:System("Worlds"):Reach(mate, s.Content.Laws.metres(z))
		end
		h.kernel.State:FlushAll()
		s:Step(0.5)
		c.kernel.Router:Open("Worlds.Tower")
		s:Step(3, 1 / 10) -- the skies are painted meanwhile
		-- What stands in the small stages first; the whole worlds would take minutes here.
		local names = {}
		for _, thing in c.playerGui:GetDescendants() do
			if string.find(thing.Name, "^%l+/") and thing:FindFirstAncestorWhichIsA("ViewportFrame") then
				table.insert(names, thing.Name)
			end
		end
		s.Core.World.Kit:Ready(names, 40)
		s:Step(2, 1 / 10)
		if floor then
			c:Click(c.playerGui:FindFirstChild("Floor" .. floor, true))
			s:Step(0.6)
		end
		s:Shot(label)
	end
	local metres = s.Content.Laws.metres
	show("painted and film", { "foil", "painted", "film" }, { open = 7, best = metres(6.4) }, 6, { 5.2, 6.8 })
	show("fluff and moon", { "film", "fluff", "moon" }, { open = 9, best = metres(8.6) }, 8, { 7.5 })
	show(
		"above the Moon",
		{ "toon", "jelly", "clay" },
		{ open = 12, best = metres(11.4), medals = { night = 3, mirror = 1 } },
		10
	)
end
