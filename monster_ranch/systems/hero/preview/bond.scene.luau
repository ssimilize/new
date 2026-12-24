-- The bond, in the real world with the real thumb: she pulls the light out of a mushroom, pours it into her kitten, is thrown up as it
-- becomes a horse, gallops, is thrown up again by the house and stands on its head. Each moment twice: as the player sees it, and
-- from near by, where a rider who is glued on would show.
-- python tools/shot.py hero/bond --strip 6 --size 640x360
return function(s)
	local names = { "big", "land", "friends", "mount", "bag", "hero", "hero_studio" }
	local clients = { "big", "land", "friends", "mount", "hud", "hero", "hero_studio" }
	s:Play({ systems = names, clients = clients }, function() end)
	local h, c = s.h, s.c
	local Land = h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local X, Z = -20, 250
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -256, 512, 256 do
			local tile = Far.tile(x, z, 256, if x > -300 and x < 260 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	local function pool(n: number)
		local Big = h:System("Big")
		function Big:Pool()
			return n
		end
	end
	pool(0)
	h:System("Mount"):Put(s.player, X, Land:Height(X, Z), Z, "film", 0)
	local Big, Mount, Hero = c.kernel:Get("Big"), c.kernel:Get("Mount"), c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.25)
		local mine = Hero:Mine()
		if mine and mine:Ready() and Land and s.kernel:Get("Land"):Settled() then
			break
		end
	end
	local walker = Hero:Of()
	if not walker then
		error("nobody is here: HeroStudio did not come")
	end
	print("rides", walker:Riding(), "line", Mount:Lead())
	-- The next mushroom that is a horse, else anything that is one.
	local at = Mount:Place().Position
	local best, way = nil, math.huge
	for _, name in { "mush", "" } do
		Mount:Solids():Near(at.X, at.Z, 60, function(thing)
			local tag = thing.tag and (thing.tag.on or thing.tag)
			if tag and tag.key and (tag.natural or 0) >= 1 and tag.natural <= 2 then
				local far = (Vector3.new(thing.x, 0, thing.z) - at * Vector3.new(1, 0, 1)).Magnitude
				if far < way and string.find(tostring(thing.recipe or tag.recipe or ""), name) then
					best, way = tag, far
				end
			end
		end)
		if best then
			break
		end
	end
	print("thing", best and best.key, best and best.natural, way)

	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(x: number, z: number) -- the engine writes this property, a script may only read it
		s._dump.records[human].props.MoveDirection = if x == 0 and z == 0
			then Vector3.zero
			else Vector3.new(x, 0, z).Unit
	end
	local function both(name: string, side: number?, away: number?, up: number?)
		s:Shot(name)
		local camera = s.workspace.CurrentCamera
		local was, field = camera.CFrame, camera.FieldOfView
		local hero = walker.Hero
		local k = hero._k
		local feet = hero:Feet()
		local middle = feet.Position + Vector3.new(0, 2.6 * k, 0)
		local turn = CFrame.Angles(0, math.rad(side or 120), 0)
		local eye = middle
			+ (feet.Rotation * turn):VectorToWorldSpace(Vector3.new(0, 0, 1)) * ((away or 11) * k)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, (up or 2) * k, 0), middle), 45)
		s:Shot(name .. ", near")
		camera.CFrame, camera.FieldOfView = was, field
		camera.CameraType = Enum.CameraType.Custom
	end

	both("a kitten")
	pool(1)
	if best then
		Big:Wish(best.key, 0, best.natural)
	end
	s:Step(0.45)
	both("she pulls it out of the mushroom", 70)
	s:Step(0.75)
	both("and has it", 70)
	s:Step(1.2)
	pool(12)
	Big:Tap(1)
	s:Step(0.1)
	both("into her kitten")
	s:Step(0.3)
	both("a horse!")
	s:Step(0.75)
	both("caught")
	thumb(0.1, -1)
	s:Step(1.8)
	both("gallop", 90, 14)
	thumb(0.8, -1)
	s:Step(0.7)
	both("into the bend", 150, 14)
	thumb(0, 0)
	s:Step(1.2)
	Big:Tap(2)
	s:Step(0.45)
	both("a house!", 130, 14)
	s:Step(1.8)
	both("she stands on its head", 140, 14)
	Big:Tap(3)
	s:Step(0.5)
	both("a hill!", 130, 14)
	thumb(0, -1)
	s:Step(2.4)
	both("as on the bow of a ship", 150, 14)
	thumb(0, 0)
	Big:Tap(0)
	s:Step(0.4)
	both("and small again", 130, 14)
	s:Step(1.6)
	both("home", 120)
	for _, problem in c:Problems() do
		print(problem)
	end
end
