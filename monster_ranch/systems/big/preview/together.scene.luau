-- Two friends fill one boulder: his lights are in it, mine fly in and circle over it in two colours, a pale one says what is missing; his
-- last one comes, and it is a hill.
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
		return 4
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
	Mount:Put(friend, rock.x - 4, Land:Height(rock.x - 4, rock.z + 30), rock.z + 30, "film", 0)
	Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", 1.2)
	s:Step(6)
	local mine = c.kernel:Get("Big")
	assert(Big:SetSize(friend, rock.key, 2, true))
	s:Step(2)
	mine:Wish(rock.key, 3, rock.natural)
	local function shot(back: number, up: number, high: number, name: string)
		local eye = ground(rock.x + back * 0.55, rock.z + back * 0.84) + Vector3.new(0, up, 0)
		s:Camera(CFrame.lookAt(eye, ground(rock.x, rock.z) + Vector3.new(0, high, 0)), 60) -- the eye of the ride takes it back in every step
		s:Shot(name)
	end
	s:Step(0.5)
	shot(74, 17, 16, "mine fly in")
	s:Step(1.6)
	shot(74, 17, 16, "one is missing for a hill")
	assert(Big:SetSize(friend, rock.key, 3, true))
	s:Step(0.5)
	shot(74, 17, 16, "his last one comes")
	s:Step(2.5)
	shot(190, 40, 55, "a hill, by two")
	for _, problem in c:Problems() do
		print(problem)
	end
end
