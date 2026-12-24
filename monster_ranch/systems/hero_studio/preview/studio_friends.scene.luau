-- She and her pets on a postcard: she takes the pose with them.
return function(s)
	local Ranch, Sky, Laws = s.Content.Ranch, s.Content.Sky, s.Content.Laws
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Look = require(shared.Look)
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
			"hero_studio",
		},
		clients = { "pets", "ranch", "postcards", "hero", "hero_studio" },
		startTime = 86400 * 20000 + 3600,
		save = function(h, player)
			for line, kg in { staticat = 140, budling = 34, bubblin = 60, inklet = 25 } do
				h:System("Pets"):Welcome(player, line)
				h:Section(player, "Pets").pets[line].eaten = Laws.eatenFor(kg)
				h:Section(player, "Pets").pets[line].shown = Laws.form(kg)
			end
			h:Section(player, "Worlds").open = 7
			local look = Look.first(2)
			look.wear.wings = "starfeather"
			h:System("HeroStudio"):Give(player, "wings/starfeather", "test")
			h:Section(player, "HeroStudio").looks[1] = Look.code(look)
		end,
	})
	c.character:PivotTo(plot * CFrame.new(Ranch.MEADOW + Vector3.new(-6, 3, -4)))
	s:Step(3)
	for _ = 1, 120 do
		local hero = c.kernel:Get("Hero"):Mine()
		if hero and hero:Ready() then
			break
		end
		s:Step(0.25)
	end
	local function click(name, seconds)
		c:Click(c.playerGui:FindFirstChild(name, true))
		s:Step(seconds or 0.6)
	end
	c.kernel:Get("Postcards"):OpenMore()
	s:Step(3.5)
	click("Photo_Pose")
	for _, pose in { "wave", "proud", "dance", "sleep" } do
		click("Pose_" .. pose, 1.3)
		s:Shot(pose)
	end
end
