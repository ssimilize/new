--[[
	Homes: a ranch as somebody has it, for the scenes in preview/; the game never asks for it.

		local home, shows, rests = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
		local c, h, player, Ranch, plot = home({ pets = { { line, kg, rank, coat, gift } }, jump, fly, jar, pages, open, hours,
			eggs, wishes, mama = false (jumped today), clients, wait, cover = true (closed until everything stands: she greets),
			others = { [slot] = a row of global.Ranch.plots },
			hero = 1..3 (which of the first looks she wears; false: nobody's hero, the grey figure of the scenes) })

	The player is their hero, as in the game: s:Avatar(feet) puts her there.
]]
return function(s)
	local Laws, Sky = s.Content.Laws, s.Content.Sky
	local plot = Sky.plot(1)
	-- save = { pets = { { line, kg, rank, coat, gift } }, jump, fly, jar, pages, open, hours, eggs, wishes, mama, wind }
	local function home(save)
		local First
		local systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch" }
		local clients =
			table.clone(save.clients or { "pets", "worlds", "world_toon", "flight", "seesaw", "ranch" })
		local hero = save.hero ~= false
		for _, id in if hero then { "decor", "hero_studio" } else {} do
			table.insert(systems, id)
		end
		for _, id in if hero then { "hero", "hero_studio" } else {} do
			table.insert(clients, id)
		end
		local c, h, player = s:Play({ systems = systems, clients = clients }, function(c, h, player)
			First = c.world.game:GetService("ReplicatedFirst")
			First:SetAttribute("Covered", save.cover)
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
			if hero then
				local Look = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Look) :: any
				local wardrobe = h:Section(player, "HeroStudio")
				wardrobe.looks[1], wardrobe.on = Look.code(Look.first(save.hero or 2)), 1
				wardrobe.first = true
				for _, key in { "looks", "on", "first" } do
					h.kernel.State:Dirty(player, { "profile", "HeroStudio", key })
				end
			end
			h.kernel.Bus:Publish("Pets.Changed", player, {})
			local session = h:Session(player, "Ranch")
			ranch.pile = (session.rate or 0) * 3600 * (save.hours or 0)
			h.kernel.State:Dirty(player, { "profile", "Ranch", "pile" })
			for slot, row in save.others or {} do
				h.kernel.State:GlobalRoot("Ranch").plots["p" .. slot] = row
				h.kernel.State:DirtyGlobal({ "Ranch", "plots", "p" .. slot })
			end
			h.kernel.State:FlushAll()
			c:Advance(0.1)
		end)
		local Kit = s.Core.World.Kit
		Kit:Ready(Kit:Names("toon"), 100)
		for _, id in { "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
			for _, name in if save.pages or save.others then Kit:Names(id) else {} do
				if string.find(name, "keepsake", 1, true) then
					Kit:Ready({ name }, 20)
				end
			end
		end
		if save.cover then
			First:SetAttribute("Covered", false)
		end
		if hero then
			s.Avatar = function(_, feet)
				c.character:PivotTo(feet * CFrame.new(0, 3, 0))
				local mine = c.kernel:Get("Hero"):Mine()
				for _ = 1, 100 do
					if mine and mine:Ready() then
						break
					end
					s:Step(0.1)
					mine = c.kernel:Get("Hero"):Mine()
				end
				s:Step(0.1)
				return c.character
			end
		end
		s:Step(save.wait or 3)
		return c, h, player, c.kernel:Get("Ranch"), plot
	end

	-- Keepsakes at work: shows({ 1, 2, 3 }) takes a picture of each.
	local function shows(places)
		local pets = {}
		for index, line in
			{ "staticat", "budling", "inklet", "cometkit", "bubblin", "pebblet", "cindlet", "eclipsette" }
		do
			pets[index] = { line, 1 + index * index * 1.4, 0, nil, index % 3 }
		end
		local c, _, _, Ranch = home({
			pets = pets,
			jump = { "staticat" },
			open = 9,
			pages = { 1, 2, 3, 4, 5, 6, 7, 8, 9 },
			mama = false,
		})
		local keepsakes = Ranch:_parts().keepsakes
		for _, place in places do
			local at = plot * keepsakes.stands[place].at
			local me = at * CFrame.new(-6, 0, 10) * CFrame.Angles(0, math.rad(-30), 0)
			c.character:PivotTo(me * CFrame.new(0, 3, 0))
			s:Avatar(me)
			s:Step(0.2)
			c.world:Run(function()
				keepsakes:Touch(place)
			end)
			s:Step(4.3)
			s:Camera(
				CFrame.lookAt((at * CFrame.new(9, 10, 27)).Position, (at * CFrame.new(0, 3.5, 2)).Position),
				55
			)
			s:Step(0.1)
			s:Shot(keepsakes.stands[place].id)
			c.world:Run(function()
				keepsakes:End()
			end)
			s:Step(1.4)
		end
		return plot
	end

	-- A pet of this form at rest beside the player, close from the side of her face; with view also as the player sees her.
	-- line: which pet, the kitten when nothing is said.
	local function rests(ranch, form, size, view, line)
		local C = s.Core.Critters
		local at = plot
			* CFrame.new(if view then Vector3.new(52.4, 0, 9.2) else Vector3.new(51, 0, 13))
			* CFrame.Angles(0, math.rad(151), 0)
		local mole = ranch:_parts().odd.things.mole
		mole.goal, mole.wait = 0, 1e9 -- he pops up beside whoever stands still, and that is here
		local pet = C.New({
			line = line or "staticat",
			form = form,
			size = size,
			own = true,
			still = true,
			detail = "full",
		})
		pet:Place(at)
		s:Step(2)
		local middle = (at * CFrame.new(0, size * 0.42, -size * 0.12)).Position
		local close =
			CFrame.lookAt((at * CFrame.new(-size * 1.25, size * 0.62, -size * 1.7)).Position, middle)
		for _, act in { "sit", "lie", "sleep", "eat" } do
			s:Camera(close, 40)
			local handle = if act == "eat" then pet:Own("eat") else pet:Do(act)
			s:Step(if act == "eat" then 0.84 / (pet.pace * pet.mood.quick) else 2.6)
			s:Shot((if line then line .. " " else "") .. act .. ", close")
			if view then
				s:Camera(view, 70)
				s:Step(0.05)
				s:Shot(act .. ", as the player sees it")
			end
			handle:Stop()
			s:Step(1.6)
		end
		pet:Destroy()
		s:Step(0.3)
	end
	return home, shows, rests
end
