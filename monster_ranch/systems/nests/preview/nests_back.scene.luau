--[[
	The egg of two friends: on the back at four ages, knocking near a place it likes, and the corner at home with its beds.
	  python tools/shot.py nests_back --strip 3 --size 1136x640
]]
return function(s)
	local at = { x = -443, z = -588, r = 0 }
	local rows = {
		m1 = { line = "budling", stuff = "ink", coat = false, memories = { a = true, b = true, c = true } },
		m2 = { line = "staticat", stuff = "ink", coat = false, memories = { a = true, b = true, c = true } },
	}
	local nothing = function() end
	local stubs = {
		Big = {
			Size = function()
				return 1
			end,
			Pool = function()
				return 4
			end,
			May = function()
				return true
			end,
		},
		Friends = {
			Get = function(_, _, id)
				return rows[id]
			end,
			Join = function()
				return "m9"
			end,
			Remember = nothing,
		},
		Home = {
			Site = function()
				return { id = "s1", x = -407, z = -552 }
			end,
			Step = function()
				return 9
			end,
		},
		Land = {
			Spots = function()
				return {}
			end,
		},
		Mount = {
			Where = function()
				return at
			end,
			Near = function()
				return true
			end,
			Within = function()
				return {}
			end,
			Lead = function()
				return "m_1_1"
			end,
			Busy = nothing,
		},
	}
	local c, h, player = s:Play({
		systems = {
			"bag",
			"nests",
			"worlds",
			"pets",
			"decor",
			"flight",
			"seesaw",
			"ranch",
			"eggs",
			"hero_studio",
		},
		clients = { "nests", "hero", "hero_studio" },
		stubs = stubs,
	})
	local look = c.globals.CFrame.lookAt
	c.kernel.Core.UI.Hud:Mode("off")
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(400, 1, 400)
	ground.Position = Vector3.new(-443, -0.5, -588)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	local feet = c.globals.CFrame.new(-443, 0, -566)
	c.character:PivotTo(feet * c.globals.CFrame.new(0, 3, 0))
	local nests = h:System("Nests")
	local save = h:Section(player, "Nests")
	local function tell()
		h.kernel.State:Dirty(player, { "profile", "Nests" })
		h.kernel.State:FlushAll()
	end
	local ids = {}
	for index, line in { "budling", "inklet", "jellow", "bubblin", "twinklet", "pengling" } do
		ids[index] =
			nests:Give(player, { line = line, way = "gift", coat = if index == 4 then "candy" else nil })
	end
	h:Section(player, "Bag").stuff = { ink = 50, jelly = 60, plush = 90, moon = 44 }
	h.kernel.State:Dirty(player, { "profile", "Bag" })
	tell()
	assert(c:Request("Nests.Bed", { egg = ids[2], stuff = "jelly" }))
	h:Advance(2)
	assert(c:Request("Nests.Bed", { egg = ids[3], stuff = "moon" }))
	h:Advance(2)
	assert(c:Request("Nests.Carry", { egg = ids[1] }))
	for _ = 1, 120 do
		local hero = c.kernel:Get("Hero"):Mine()
		if hero and hero:Ready() then
			break
		end
		s:Step(0.25)
	end
	s.Core.World.Kit:Ready(nil, 40)
	-- From behind, as one always sees it.
	local names = { "just laid", "it looks out", "the land climbs up, with a cap", "ready" }
	for index, warm in { 0, 960, 1760, 2400 } do
		save.eggs[ids[1]].warm = { jelly = warm }
		save.eggs[ids[1]].cap = index >= 3 and "worn" or false
		tell()
		assert(c:Request("Nests.Carry", { egg = "none" }))
		s:Step(1.2)
		assert(c:Request("Nests.Carry", { egg = ids[1] }))
		s:Step(1.2)
		s.Core.World.Kit:Ready(nil, 20)
		s:Camera(feet * look(Vector3.new(2.6, 4.2, 9), Vector3.new(0, 2.4, 0)), 40)
		s:Step(0.4)
		s:Shot(names[index])
	end
	c.world:Run(function()
		c.kernel:Get("Nests"):Back():Knock(Vector3.new(1, 0, 0), 1)
	end)
	s:Step(0.12)
	s:Shot("it knocks")
	s:Camera(look(Vector3.new(-443, 17, -560), Vector3.new(-443, 0.5, -588)), 52)
	s:Step(0.5)
	s:Shot("the corner at home")
end
