-- The outfits of the lands where they are worn: on the back of Big Mama in the meadow, in all four sizes, the real client under one
-- thumb. Each moment first as the player sees it, then from near by. What cannot be recognised in the first picture may be simpler.
-- python tools/shot.py hero_wear/ride --strip 6 --size 844x390
local SETS = { "stillwet", "readyornot", "wobble" } -- the first release

return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount", "bag", "hero", "hero_studio" },
		clients = { "big", "land", "friends", "mount", "hud", "hero", "hero_studio" },
	}, function() end)
	local h, c = s.h, s.c
	local Land = h:System("Land")
	local Preview = require(s.game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local X, Z = -20, 250
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -256, 512, 256 do
			local tile = Far.tile(x, z, 256, if x > -300 and x < 260 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	local Server = h:System("Big")
	function Server:Pool()
		return 12
	end
	h:System("Mount"):Put(s.player, X, Land:Height(X, Z), Z, "film", 0)
	local Big, Hero = c.kernel:Get("Big"), c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.25)
		local mine = Hero:Mine()
		if mine and mine:Ready() and s.kernel:Get("Land"):Settled() then
			break
		end
	end
	local walker = Hero:Of() or error("nobody is here: HeroStudio did not come")
	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(x: number, z: number) -- the engine writes this property, a script may only read it
		s._dump.records[human].props.MoveDirection = if x == 0 and z == 0
			then Vector3.zero
			else Vector3.new(x, 0, z).Unit
	end
	local function near(name: string, side: number)
		local camera = s.workspace.CurrentCamera
		local was, field = camera.CFrame, camera.FieldOfView
		local hero = walker.Hero
		local k = hero._k
		local feet = hero:Feet()
		local middle = feet.Position + Vector3.new(0, 2.6 * k, 0)
		local turn = CFrame.Angles(0, math.rad(side), 0)
		local eye = middle + (feet.Rotation * turn):VectorToWorldSpace(Vector3.zAxis) * (11 * k)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, 2.5 * k, 0), middle), 45)
		s:Shot(name)
		camera.CFrame, camera.FieldOfView = was, field
		camera.CameraType = Enum.CameraType.Custom
	end

	local function wear(set: string)
		walker:Look(Preview.look(set))
		for _ = 1, 40 do
			s:Step(0.1)
			if walker.Hero:Ready() then
				break
			end
		end
		s:Step(0.4)
	end
	for _, moment in
		{
			{ "kitten", 0, false, 40 },
			{ "horse", 1, false, 150 },
			{ "horse, gallop", 1, true, 35 },
			{ "house", 2, false, 145 },
			{ "hill", 3, true, 35 },
		}
	do
		Big:Tap(moment[2])
		s:Step(2.6)
		for _, set in SETS do
			wear(set)
			if moment[3] then
				thumb(0.15, -1)
				s:Step(1.4)
			end
			s:Shot(set .. ", " .. moment[1])
			near(set .. ", near", moment[4])
			thumb(0, 0)
			s:Step(0.5)
		end
	end
	for _, problem in c:Problems() do
		print(problem)
	end
end
