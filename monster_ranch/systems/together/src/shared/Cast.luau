-- For the scenes only (a scene can require nothing beside it). Cast: a server with players and their pets for the scenes of together. cast(s, start, more?) -> c, h, players, parts
local LINES = { "budling", "pebblet", "bubblin", "mochibun", "drizzlet", "inklet" }
local WEIGHTS = { 900, 300, 5200, 60, 21000, 2400 }

return function(s, start: number, more: any?)
	more = more or {}
	local Laws = s.Content.Laws
	local players = {}
	local c, h = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together" },
		clients = more.clients or { "pets", "flight", "seesaw", "ranch", "worlds", "world_toon", "together" },
		startTime = start,
	}, function(c, h, player)
		players[1] = player
		for index = 2, more.count or 5 do
			players[index] = h:Join()
		end
		for index, p in players do
			h:System("Pets"):Welcome(p, LINES[index])
			h:Section(p, "Pets").pets[LINES[index]].eaten = Laws.eatenFor(WEIGHTS[index])
			h:Section(p, "Worlds").open = 4
			h:Section(p, "Worlds").best = 420
			for _, path in { { "Pets", "pets" }, { "Worlds", "open" }, { "Worlds", "best" } } do
				h.kernel.State:Dirty(p, { "profile", path[1], path[2] })
			end
		end
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	return c, h, players, c.kernel:Get("Together"):_parts()
end
