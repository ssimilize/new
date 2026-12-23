-- The photo mode: the group, poses, papers of the worlds, stickers, the shot.
return function(s)
	local Ranch, Sky, Laws = s.Content.Ranch, s.Content.Sky, s.Content.Laws
	local plot = Sky.plot(1)
	local c = s:Play({
		systems = {
			"pets",
			"worlds",
			"eggs",
			"flight",
			"seesaw",
			"ranch",
			"decor",
			"milestones",
			"postcards",
		},
		clients = { "pets", "eggs", "flight", "seesaw", "ranch", "milestones", "postcards" },
		startTime = 86400 * 20000 + 3600,
		save = function(h, player)
			for line, kg in
				{ staticat = 140, budling = 34, bubblin = 60, cometkit = 900, inklet = 25, mochibun = 3200 }
			do
				h:System("Pets"):Welcome(player, line)
				h:Section(player, "Pets").pets[line].eaten = Laws.eatenFor(kg)
				h:Section(player, "Pets").pets[line].shown = Laws.form(kg)
			end
			h:Section(player, "Worlds").open = 7
			h:Section(player, "Worlds").best = 9540
			h:Section(player, "Eggs").hatched = 12
			h:Section(player, "Postcards").stamps = { p1 = 1, p2 = 1 }
		end,
	})
	c.character:PivotTo(plot * CFrame.new(Ranch.MEADOW + Vector3.new(-6, 3, -4)))
	s:Avatar(plot * CFrame.new(Ranch.MEADOW + Vector3.new(-6, 0, -4)) * CFrame.Angles(0, math.pi, 0))
	s:Step(3)
	local function find(name)
		return c.playerGui:FindFirstChild(name, true)
	end
	local function click(name, seconds)
		c:Click(find(name))
		s:Step(seconds or 0.6)
	end
	c.kernel:Get("Postcards"):OpenMore()
	s:Step(3)
	s:Shot("everybody looks")
	click("Photo_Pose")
	click("Pose_cheer", 0.8)
	s:Shot("cheer")
	click("Photo_Papers")
	click("Paper_2", 0.6)
	s:Shot("Lagoon")
	click("Photo_Stickers")
	click("Sticker_star", 0.2)
	click("Sticker_heart", 0.2)
	click("Sticker_crown", 0.4)
	s:Shot("stickers")
	for index = 3, 7 do
		click("Photo_Papers", 0.3)
		click("Paper_" .. index, 0.5)
		if index % 2 == 0 then
			click("Photo_Near", 1)
		end
		click("Photo_Papers", 0.3)
		s:Shot(s.Content.Worlds.List[index].name)
	end
	click("Photo_Shoot", 0.55)
	s:Shot("the stamp has fallen")
	s:Step(2)
	s:Shot("afterwards")
end
