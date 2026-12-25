-- Ten seconds, one take, in the real world: she goes a few steps, turns round and calls her monster with her hand; it comes; two noses;
-- she strokes it; it grows under her hand to a house, and she goes on. Nobody poses her: Hero:Do("fond") and a tap on the ladder.
-- python tools/shot.py hero/love --strip 6 --gif --size 640x360 --scale 1 --limit 1800
return function(s)
	local names = { "big", "land", "friends", "mount", "bag", "hero", "hero_studio" }
	local clients = { "big", "land", "friends", "mount", "hud", "hero", "hero_studio" }
	s:Play({ systems = names, clients = clients }, function() end)
	local h, c = s.h, s.c
	local Land = h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local X, Z = -20, 250
	s:PaintedSky()
	for x = -256, 256, 256 do
		for z = 0, 512, 256 do
			local tile = Far.tile(x, z, 256, if x == 0 and z == 256 or x == -256 and z == 256 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	local Purse = h:System("Big")
	function Purse:Pool()
		return 12
	end
	h:System("Mount"):Put(s.player, X, Land:Height(X, Z), Z, "film", 1)
	local Big, Mount, Hero = c.kernel:Get("Big"), c.kernel:Get("Mount"), c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.25)
		local mine = Hero:Mine()
		if mine and mine:Ready() and s.kernel:Get("Land"):Settled() then
			break
		end
	end
	local walker = Hero:Of()
	if not walker then
		error("nobody is here: HeroStudio did not come")
	end
	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(x: number, z: number)
		s._dump.records[human].props.MoveDirection = Vector3.new(x, 0, z)
	end
	Big:Tap(1)
	s:Step(2)
	print("size", Mount:Size(), "off", Mount:Foot(true))
	s:Step(1.6)

	-- One camera beside the two, a little nearer when it is quiet and far back for the house.
	local eye, look, field = nil, nil, 40
	local RATE = 10 -- pictures a second
	local function film(seconds: number, side: number, away: number, up: number)
		for _ = 1, math.ceil(seconds * RATE) do
			s:Step(1 / RATE)
			local critter = Mount:Body()
			local her = walker.Hero:Feet().Position + Vector3.new(0, 2.8, 0)
			local it = critter.place.Position + Vector3.new(0, math.min(critter.height, 26) * 0.45, 0)
			local middle = her:Lerp(it, 0.45)
			local way = (it - her) * Vector3.new(1, 0, 1)
			way = if way.Magnitude > 0.1 then way.Unit else Vector3.new(0, 0, -1)
			local want = middle + (CFrame.Angles(0, math.rad(side), 0) * way) * away + Vector3.new(0, up, 0)
			eye = if eye then eye:Lerp(want, 0.19) else want
			look = if look then look:Lerp(middle, 0.26) else middle
			s:Camera(CFrame.lookAt(eye, look), field)
			s:Shot(string.format("%s, %s", walker._gesture or walker.Doing, walker.Hero:Deeds() or ""))
		end
	end
	thumb(0.25, 0.97)
	film(0.55, 80, 15, 1.5)
	thumb(0, 0)
	film(0.5, 80, 15, 1.5)
	print("fond", Hero:Do("fond"))
	film(1.6, 80, 13, 1)
	film(3.2, 75, 11, 0.6)
	Big:Tap(2)
	film(1.2, 70, 24, 1)
	film(2.9, 60, 26, 0)
	for _, problem in c:Problems() do
		print(problem)
	end
end
