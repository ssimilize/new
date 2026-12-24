-- A ranch on flat ground: building with one thumb through the four sizes, then its workers, from near and from far.
-- python tools/shot.py home/ranch --strip 3 --size 568x320
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Rules = require(replicated.Systems.Home.Rules)
	local hour = 13
	local monsters = {
		m1 = { line = "staticat", stuff = "ink", coat = false, hat = false, name = "" },
		m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "" },
		m3 = { line = "cometkit", stuff = "ink", coat = false, hat = false, name = "" },
		m4 = { line = "inklet", stuff = "ink", coat = false, hat = false, name = "" },
	}
	local c = s:Play({
		systems = { "big", "bag", "home", "work" },
		clients = { "big", "bag", "home", "work" },
		stubs = {
			Land = {
				Height = function()
					return 0
				end,
				Hour = function()
					return hour
				end,
			},
			Mount = {
				Where = function()
					return nil
				end,
				Near = function()
					return false
				end,
				Lead = function()
					return nil
				end,
				Busy = function()
					return nil
				end,
			},
			Friends = {
				List = function()
					return { "m1", "m2", "m3", "m4" }
				end,
				Team = function()
					return {}
				end,
				Get = function(_, _, id)
					return monsters[id]
				end,
				Key = function(_, p, id)
					return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
				end,
				Of = function()
					return nil, nil
				end,
			},
		},
	}, function(c, h, player)
		local Bag, Home = h:System("Bag"), h:System("Home")
		Bag:Add(player, "star", "all", 5000, "test")
		Bag:Add(player, "stuff", "ink", 100, "test")
		Bag:Add(player, "thing", "toon/cottage", 3, "test")
		h:Section(player, "Home").step = 4
		for _, one in
			{
				{ "work_garden", 14, 8, 7 },
				{ "work_oven", 12, -12, 7 },
				{ "toon/sunflower", -26, 14, 0 },
				{ "toon_bouncer", -2, 24, 0 },
				{ "toon_fountain", 26, 22, 6 },
			}
		do
			local x, z = Rules.near(Home:Pieces(player), 4, one[1], one[2], one[3], 1)
			Home:Add(player, one[1], x, z, one[4])
		end
		for index, at in { { 10, 27 }, { 24, 25 }, { 25, 16 }, { 15, 12 }, { 9, 18 } } do
			Home:Add(player, if index % 2 == 0 then "toon/cottage" else "toon/sunflower", at[1], at[2], index)
		end
		Home:Call(player)
		local save = h:Section(player, "Work")
		save.places = {
			mill = { id = "m2", size = 0, since = 0 },
			garden = { id = "m1", size = 1, since = 0 },
			oven = { id = "m3", size = 1, since = 0 },
		}
		save.store = { crop = 5, flour = 2, treat = 3 }
		h:Advance(31)
		h.kernel.State:Dirty(player, { "profile", "Work" })
		h.kernel.State:FlushAll()
		c:Advance(0.1)
	end)
	-- The client half of the land: flat, and as late as the picture wants it.
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Land" then
			return {
				Height = function()
					return 0
				end,
				Hour = function()
					return hour
				end,
				Things = function()
					return {}
				end,
			}
		end
		return get(self, name)
	end
	local Kit = s.Core.World.Kit
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(4000, 2, 4000), Vector3.new(0, -0.96, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	Kit:Ready(Kit:Names("toon"), 100)
	-- The light of the hour, as the land makes it.
	local Air = require(replicated.Systems.Land.Air)
	s.Core.Stage.Light:Hours(function(base)
		return Air.light(base, hour)
	end)
	local home = c.kernel:Get("Home")
	local frame = Rules.frame(home:Mine())
	local function stand(x, z)
		c.character.PrimaryPart.CFrame = frame * CFrame.new(x, 3, z)
	end
	stand(-6, 20)
	s:Avatar(frame * CFrame.new(-6, 0, 20))
	s:Step(3)
	local function look(from, to, wide)
		s:Camera(frame * CFrame.lookAt(from, to), wide or 60)
		s:Step(0.05)
	end
	look(Vector3.new(4, 26, 58), Vector3.new(4, 3, 0))
	s:Shot("home")
	local function press(name)
		c:Click(s.gui:FindFirstChild(name, true) or error("nothing is called " .. name))
	end
	press("HomeBuild")
	s:Step(1.2)
	s:Shot("building")
	press("Shelf_toon/cottage")
	s:Step(1)
	s:Shot("out of the bag, as a kitten")
	for size = 1, 3 do
		press("HomeSize" .. size)
		s:Step(1.4)
		s:Shot("size " .. size)
	end
	press("HomeSize0")
	s:Step(1.4)
	s:Shot("a kitten again")
	press("HomeAway")
	s:Step(0.6)
	press("HomeMake")
	s:Step(0.8)
	s:Shot("what can be made")
	press("HomeDone")
	s:Step(1)
	look(Vector3.new(30, 12, 34), Vector3.new(6, 3, 0))
	for index = 1, 3 do
		s:Step(2.2)
		s:Shot("work " .. index)
	end
	look(Vector3.new(4, 7, 50), Vector3.new(14, 2, 18), 50)
	s:Step(3)
	s:Shot("visitors, and the village under the doorstep")
	hour = 22
	s:Step(1.2)
	look(Vector3.new(30, 14, 44), Vector3.new(4, 4, 0))
	s:Shot("night")
	look(Vector3.new(60, 60, 420), Vector3.new(0, 20, 0), 40)
	s:Step(0.5)
	s:Shot("from afar")
end
