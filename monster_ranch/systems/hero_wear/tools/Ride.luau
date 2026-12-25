-- The outfits of the lands where they are worn: on the back of Big Mama in the meadow, the real client under one thumb. Each moment
-- first as the player sees it, then from near by. What cannot be recognised in the first picture may be simpler. Used by the scenes ride
-- and ride_sizes: few moments each, or the picture takes longer than it may.
return function(s, moments: { { any } })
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
	-- An entrance, or the short awakening one has in the flight, up there on its back: a picture at each of these seconds, as the player
	-- sees it. What is told so far below must be large and simple.
	local function play(set: string, effect: { any })
		local hero = walker.Hero
		local kind = effect[1]
		local show, piece
		if kind == "awakening" then
			local Versions = require(s.game:GetService("ReplicatedStorage").Systems.HeroFx.Versions)
			piece = hero.Make.piece("awakening/" .. set)
			show = hero:Awaken(Versions.of(piece, "flight"))
		else
			piece = hero.Make.piece(kind .. "/" .. set)
			show = hero:Effect(kind .. "/" .. set)
		end
		local clock = 0
		for i = 2, #effect do
			while clock < effect[i] - 0.001 do
				local dt = math.min(1 / 30, effect[i] - clock)
				s:Step(dt)
				clock += dt
			end
			s:Shot(string.format("%s, %s %.1f", set, kind, clock))
		end
		s:Step(math.max(0, math.min(piece.seconds or 2, 4) - clock))
		if show and show.Stop then
			show:Stop()
		end
		s:Step(0.6)
	end
	-- { set, name, size 0-3, gallops, side one looks from for the near picture, { "entrance" | "awakening", seconds, ... }? }
	for _, one in moments do
		Big:Tap(one[3])
		s:Step(2.6)
		wear(one[1])
		if one[4] then
			thumb(0.15, -1)
			s:Step(1.4)
		end
		if one[6] then
			play(one[1], one[6])
			continue
		end
		s:Shot(one[1] .. ", " .. one[2])
		near(one[1] .. ", near", one[5])
		thumb(0, 0)
		s:Step(0.5)
	end
	for _, problem in c:Problems() do
		print(problem)
	end
end
