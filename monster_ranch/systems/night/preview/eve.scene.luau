-- The evening before Suction Night: the hat on the bell by day, and the one who comes for it a day too early.
-- python tools/shot.py night/eve --size 568x320 --scale 1 --strip 3
return function(s)
	local RS = s.game:GetService("ReplicatedStorage")
	local Field, HomeRules = require(RS.Systems.Night.Field), require(RS.Systems.Home.Rules)
	local c, h, player = s:Play({
		systems = {
			"big",
			"bag",
			"land",
			"friends",
			"mount",
			"home",
			"ring",
			"wild",
			"story",
			"folk",
			"night",
		},
		clients = { "big", "land", "friends", "mount", "hud", "decor", "home", "folk", "night" },
	}, function(c)
		c:Advance(0.5)
	end)
	local Home, Mount, Land = h:System("Home"), h:System("Mount"), h:System("Land")
	h:Section(player, "Story").seen.mama = true -- the first film is long over
	Mount:Give(player, "film")
	h:Section(player, "Home").step = 3
	h.kernel.State:Dirty(player, { "profile", "Home" })
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("night"), 100)
	local hour = 15
	c.kernel:Get("Land").Hour = function()
		return hour
	end
	local site = Home:Site(player)
	local frame = HomeRules.frame(site)
	local function world(x, z, up)
		local at = frame:PointToWorldSpace(Vector3.new(x, 0, z))
		return Vector3.new(at.X, Land:Height(at.X, at.Z) + up, at.Z)
	end
	local bx, bz = Field.bell(Home:Pieces(player))
	local wx, wz = Home:Spot(player, bx + 14, bz + 22)
	Mount:Put(player, wx, Land:Height(wx, wz), wz, "scene")
	s:Step(3)
	s:Camera(CFrame.lookAt(world(bx + 6, bz + 17, 9), world(bx, bz, 7)), 55)
	s:Step(0.2)
	s:Shot("a hat that is not hers")
	hour = 20.6
	local function folder()
		return s.game:GetService("Workspace"):FindFirstChild("NightEarly")
	end
	local function him()
		local all = folder()
		for _, thing in if all then all:GetDescendants() else {} do
			if thing:IsA("BasePart") and thing.Transparency < 1 then
				return thing.Position
			end
		end
		return nil
	end
	local function look(name)
		local at = him()
		if not at then
			print("he is not there: " .. name)
			return
		end
		s:Camera(
			CFrame.lookAt(at + frame:VectorToWorldSpace(Vector3.new(9, 7, 15)), at + Vector3.new(0, 2.5, 0)),
			52
		)
		s:Step(0.1)
		s:Shot(name)
	end
	for _ = 1, 40 do
		s:Step(0.5, 0.125)
		if him() then
			break
		end
	end
	s:Step(2)
	look("over the hedge")
	local last, still, seen = him(), 0, 0
	for _ = 1, 200 do
		s:Step(0.25, 0.125)
		local at = him()
		if not at or not last then
			break
		end
		still = if (at - last).Magnitude < 0.6 then still + 1 else 0
		last = at
		if still == 4 then
			seen += 1
			look(if seen == 1 then "he hops for it" elseif seen == 2 then "he sucks at the mill" else "boing")
		end
	end
end
