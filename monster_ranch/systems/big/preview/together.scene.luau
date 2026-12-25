-- Two friends, each on a horse, fill one boulder: his lights are in it, mine fly in, they circle over it in two colours, a pale one says
-- what is missing; his last one comes, and it is a hill.
-- python tools/shot.py big/together --strip 4 --size 844x390
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount" },
		clients = { "big", "land", "friends", "mount" },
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
	for x = -512, 256, 256 do
		for z = 0, 512, 256 do
			local tile = Far.tile(x, z, 256, 48)
			tile.Parent = s.workspace
		end
	end
	local rock
	for _, row in Things.of("toon") do
		if
			row.recipe == "toon/boulder"
			and row.key
			and math.abs(row.x + 92) < 4
			and math.abs(row.z - 366) < 4
		then
			rock = row
		end
	end
	local X, Z = rock.x + 26, rock.z + 14
	local function ground(x, z)
		return Vector3.new(x, Land:Height(x, z), z)
	end
	local friend = h:Join()
	s:Step(1)
	local fx, fz = rock.x - 2, rock.z - 26
	Mount:Put(friend, fx, Land:Height(fx, fz), fz, "film", math.pi)
	Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", 1.2)
	-- His Roblox body, which the engine would bring here: the world of a scene has only one player.
	local Players = s.game:GetService("Players")
	local model, root = Instance.new("Model"), Instance.new("Part")
	root.Name, root.Size, root.Anchored = "HumanoidRootPart", Vector3.new(2, 2, 1), true
	root.Transparency = 1
	root.CFrame = CFrame.new(ground(fx, fz) + Vector3.new(0, 3, 0))
	root.Parent = model
	Instance.new("Humanoid").Parent = model
	model.PrimaryPart = root
	model.Parent = s.workspace
	local other, records = Instance.new("Folder"), s._dump.records
	records[other].class = records[Players.LocalPlayer].class
	records[other].props.UserId, records[other].props.Character = friend.UserId, model
	other.Name = "Friend"
	other.Parent = Players
	s:Step(2)
	local mine = c.kernel:Get("Big")
	mine:Tap(1)
	assert(Big:SetSize(friend, Mount:Lead(friend), 1))
	s:Step(4)
	assert(Big:SetSize(friend, rock.key, 2, true))
	s:Step(2)
	mine:Wish(rock.key, 3, rock.natural)
	local function shot(back: number, up: number, high: number, name: string)
		-- from the side where nothing stands: he is at one hand of the boulder, I am at the other
		local eye = ground(rock.x + back * 0.95, rock.z - back * 0.31) + Vector3.new(0, up, 0)
		s:Camera(CFrame.lookAt(eye, ground(rock.x, rock.z) + Vector3.new(0, high, 0)), 60) -- the eye of the ride takes it back in every step
		s:Shot(name)
	end
	s:Step(0.5)
	shot(66, 15, 13, "mine fly in")
	s:Step(1.6)
	shot(66, 15, 13, "one is missing for a hill")
	assert(Big:SetSize(friend, rock.key, 3, true))
	s:Step(0.5)
	shot(66, 15, 13, "his last one comes")
	s:Step(2.5)
	shot(190, 40, 55, "a hill, by two")
	for _, problem in c:Problems() do
		print(problem)
	end
end
