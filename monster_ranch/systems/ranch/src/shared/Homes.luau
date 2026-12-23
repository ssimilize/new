--[[
	Homes: a ranch as somebody has it, for the scenes in preview/; the game never asks for it.

		local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
		local c, h, player, Ranch, plot = home({ pets = { { line, kg, rank, coat, gift } }, jump, fly, jar, pages, open, hours,
			eggs, wishes, mama = false (jumped today), clients, wait })
]]
return function(s)
	local Laws, Sky = s.Content.Laws, s.Content.Sky
	local plot = Sky.plot(1)
	-- save = { pets = { { line, kg, rank, coat, gift } }, jump, fly, jar, pages, open, hours, eggs, wishes, mama, wind }
	return function(save)
		local c, h, player = s:Play({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch" },
			clients = save.clients or { "pets", "worlds", "world_toon", "flight", "seesaw", "ranch" },
		}, function(c, h, player)
			local pets, worlds = h:Section(player, "Pets"), h:Section(player, "Worlds")
			local ranch, seesaw = h:Section(player, "Ranch"), h:Section(player, "Seesaw")
			for _, row in save.pets do
				h:System("Pets"):Welcome(player, row[1], row[4])
				local pet = pets.pets[row[1]]
				pet.rank = row[3] or 0
				pet.eaten = Laws.eatenFor(row[2], pet.rank)
				pet.gift, pet.hearts = row[5] or 0, 40
				pet.shown = Laws.form(row[2])
			end
			pets.team.jump, pets.team.fly = save.jump, save.fly or {}
			pets.jar = save.jar or 0
			seesaw.places, seesaw.seats = math.max(1, #save.jump), #(save.fly or {})
			worlds.open = save.open or 1
			worlds.pages = save.pages or {}
			worlds.best = Laws.metres(math.max(0.3, (save.open or 1) - 0.4))
			h:Section(player, "Eggs").hatched = save.eggs or 0
			h:Section(player, "Flight").last = save.last or 0
			ranch.wishes = save.wishes or {}
			ranch.mama = if save.mama == false then 1e6 else 0
			for section, keys in
				{
					Pets = { "pets", "team", "jar" },
					Seesaw = { "places", "seats" },
					Worlds = { "open", "pages", "best" },
					Ranch = { "wishes", "mama" },
					Eggs = { "hatched" },
					Flight = { "last" },
				}
			do
				for _, key in keys do
					h.kernel.State:Dirty(player, { "profile", section, key })
				end
			end
			h.kernel.Bus:Publish("Pets.Changed", player, {})
			local session = h:Session(player, "Ranch")
			ranch.pile = (session.rate or 0) * 3600 * (save.hours or 0)
			h.kernel.State:Dirty(player, { "profile", "Ranch", "pile" })
			h.kernel.State:FlushAll()
			c:Advance(0.1)
		end)
		local Kit = s.Core.World.Kit
		Kit:Ready(Kit:Names("toon"), 100)
		s:Step(save.wait or 3)
		return c, h, player, c.kernel:Get("Ranch"), plot
	end
end
