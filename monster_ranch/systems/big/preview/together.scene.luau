-- Two friends, one on a yellow cat, one on a pink budling, on an open lawn: he lends me a light; then we fill one lolly together, his are in it,
-- mine fly in; his last one comes, and it is a hill.
-- python tools/shot.py big/together --strip 4 --size 844x390
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount", "bag", "hero", "hero_studio" },
		clients = { "big", "land", "friends", "mount", "hero", "hero_studio" },
	}, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local Things = require(s.game:GetService("ReplicatedStorage").Systems.Land.Things)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	function Big:Pool()
		return 5
	end
	s:PaintedSky()
	Land:SetWeather("toon", "clear", 1e5)
	for x = -768, 0, 256 do
		for z = 0, 512, 256 do
			local tile = Far.tile(x, z, 256, 48)
			tile.Parent = s.workspace
		end
	end
	local rock
	for _, row in Things.of("toon") do
		-- build/body/spots2 looked for it: sixty studs of lawn around it, two hundred towards the eye
		if
			row.recipe == "toon/lolly"
			and row.key
			and math.abs(row.x + 259) < 4
			and math.abs(row.z - 383) < 4
		then
			rock = row
		end
	end
	local sx, sz = math.sin(4.19), math.cos(4.19) -- towards the eye
	local function beside(ahead, side)
		return rock.x + sx * ahead + sz * side, rock.z + sz * ahead - sx * side
	end
	local X, Z = beside(18, 13)
	local function ground(x, z)
		return Vector3.new(x, Land:Height(x, z), z)
	end
	local friend = h:Join()
	s:Step(1)
	local Friends = h:System("Friends")
	local id = Friends:Join(friend, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	h:Call(friend, "Friends.Team", { ids = { id, "m1" } }) -- he rides the pink one
	local fx, fz = beside(18, -13)
	-- half to each other, half to the thing
	local his = math.atan2(fx - X, fz - Z) + 0.5
	Mount:Put(friend, fx, Land:Height(fx, fz), fz, "film", his)
	Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", math.atan2(X - fx, Z - fz) - 0.5)
	-- His Roblox body, which the engine would bring here: the world of a scene has only one player.
	local Players = s.game:GetService("Players")
	local model, root = Instance.new("Model"), Instance.new("Part")
	root.Name, root.Size, root.Anchored = "HumanoidRootPart", Vector3.new(2, 2, 1), true
	root.Transparency = 1
	root.CFrame = CFrame.new(ground(fx, fz) + Vector3.new(0, 3, 0)) * CFrame.Angles(0, his, 0)
	root.Parent = model
	Instance.new("Humanoid").Parent = model
	model.PrimaryPart = root
	model.Parent = s.workspace
	local other, records = Instance.new("Folder"), s._dump.records
	records[other].class = records[Players.LocalPlayer].class
	records[other].props.UserId, records[other].props.Character = friend.UserId, model
	other.Name = "Friend"
	other.Parent = Players
	local Hero = c.kernel:Get("Hero")
	for _ = 1, 40 do
		s:Step(0.25)
		local me, him = Hero:Mine(), Hero:Of(friend.UserId)
		if me and me:Ready() and him and him:Ready() then
			break
		end
	end
	local mine = c.kernel:Get("Big")
	mine:Tap(1)
	assert(Big:SetSize(friend, Mount:Lead(friend), 1))
	s:Step(4)
	local function shot(back: number, up: number, high: number, name: string)
		-- from the side where nothing stands: he is at one hand of it, I am at the other
		local eye = ground(rock.x + sx * back + sz * back * 0.12, rock.z + sz * back - sx * back * 0.12)
			+ Vector3.new(0, up, 0)
		s:Camera(CFrame.lookAt(eye, ground(rock.x, rock.z) + Vector3.new(0, high, 0)), 60) -- the eye of the ride takes it back in every step
		s:Shot(name)
	end
	assert(Big:Lend(friend, s.player, 1))
	s:Step(0.35)
	shot(46, 7, 9, "one of his for me")
	s:Step(2)
	Big:GiveBack(s.player, "u" .. friend.UserId)
	s:Step(2)
	assert(Big:SetSize(friend, rock.key, 2, true))
	s:Step(2)
	mine:Wish(rock.key, 3, rock.natural)
	s:Step(0.3)
	shot(46, 7, 12, "mine fly in")
	s:Step(1.8)
	assert(Big:SetSize(friend, rock.key, 3, true))
	s:Step(0.3)
	shot(46, 7, 14, "his last one comes")
	s:Step(2.7)
	shot(180, 26, 44, "a hill, by two")
	for _, problem in c:Problems() do
		print(problem)
	end
end
