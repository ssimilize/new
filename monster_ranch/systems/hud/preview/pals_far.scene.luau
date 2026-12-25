-- My friend calls from 260 studs away: her lantern and her face stand over the hills, her card at the top; one tap, and I am beside her.
-- python tools/shot.py hud/pals_far --strip 2 --size 568x320
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount", "bag", "home", "hud", "hero", "hero_studio" },
		clients = { "big", "land", "friends", "mount", "home", "hud", "hero", "hero_studio" },
	}, function() end)
	local h, c, me = s.h, s.c, s.player
	local Mount, Land = h:System("Mount"), h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local her = h:Join()
	local friends = h.adapters.friends
	friends[me.UserId], friends[her.UserId] = { [her.UserId] = true }, { [me.UserId] = true }
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -512, 512, 256 do
			Far.tile(x, z, 256, if x > -300 and x < 260 then 64 else 24).Parent = s.workspace
		end
	end
	Mount:Put(me, 60, Land:Height(60, 560), 560, "film", 0)
	local z = 300
	while Land:Water(20, z) > Land:Height(20, z) - 4 do -- not in the brook
		z += 12
	end
	Mount:Put(her, 20, Land:Height(20, z), z, "film", 0)
	local Hero = c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.25)
		local walker = Hero:Mine()
		if walker and walker:Ready() and c.kernel:Get("Land"):Settled() then
			break
		end
	end
	s:Step(6)
	local function faces()
		for _, one in c.playerGui:GetDescendants() do
			local user = one:IsA("GuiObject")
				and one.ClassName:find("Image")
				and string.match(one.Image, "id=(%d+)")
			if user then
				one.Image = "rbxasset://textures/face.png"
				one.BackgroundColor3 = Color3.fromHSV(0.27, 0.35, 1)
			end
		end
	end
	h:Invoke(her, "Hud.Call", {})
	s:Step(1.5)
	faces()
	s:Shot("she calls")
	c.kernel:Get("Hud"):Go(her.UserId)
	s:Step(3)
	faces()
	s:Shot("beside her")
	for _, problem in c:Problems() do
		print(problem)
	end
end
