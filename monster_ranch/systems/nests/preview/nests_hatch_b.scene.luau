-- Three taps, and who comes out where.  python tools/shot.py nests_hatch_b --strip 4 --size 1136x640
local WHICH = { "plush", "foil", "painted" }
return function(s)
	local at = { x = 0, z = 0, r = 0 }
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
			List = function()
				return { "m1", "m2" }
			end,
			Lead = function()
				return "m1"
			end,
			Team = function()
				return { "m1", "m2" }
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
			Weather = function()
				return "clear"
			end,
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
	c.kernel.Core.UI.Hud:Mode("off")
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(400, 1, 400)
	ground.Position = Vector3.new(0, -0.5, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	local feet = c.globals.CFrame.new(0, 0, 0)
	c.character:PivotTo(feet * c.globals.CFrame.new(0, 3, 0))
	local nests = h:System("Nests")
	local save = h:Section(player, "Nests")
	local function tell()
		h.kernel.State:Dirty(player, { "profile", "Nests" })
		h.kernel.State:FlushAll()
	end
	-- Nine lands: the full show once, then only what comes out of the others.
	local Lands = s.Content.Lands
	Lands.choose() -- the folded ones too
	local PICK =
		{ toon = "budling", jelly = "jellow", clay = "mudpuff", plush = "mochibun", foil = "brassling" }
	PICK.painted, PICK.film, PICK.fluff, PICK.moon = "mossbun", "boolet", "yetikit", "twinklet"
	for _ = 1, 120 do
		local hero = c.kernel:Get("Hero"):Mine()
		if hero and hero:Ready() then
			break
		end
		s:Step(0.25)
	end
	local Nests = c.kernel:Get("Nests")
	local first = true
	for _, land in Lands.List do
		if not table.find(WHICH, land.id) then
			continue
		end
		at.x, at.z = land.x, land.z
		ground.Position = Vector3.new(at.x, -0.5, at.z)
		c.character:PivotTo(c.globals.CFrame.new(at.x, 3, at.z))
		local id = nests:Give(player, { line = PICK[land.id], way = "gift" })
		save.eggs[id].warm = { [land.id] = 4800 }
		tell()
		assert(c:Request("Nests.Carry", { egg = id }))
		s:Step(1.5)
		s.Core.World.Kit:Expect(
			{ land.id .. "/egg", land.id .. "/egg_cup", land.id .. "/egg_top", "toon/egg_crack3" },
			60
		)
		s.Core.World.Kit:Ready(nil, 40)
		s:Step(1)
		c.world:Run(function()
			Nests:Open(id)
		end)
		local function on(seconds, name)
			s:Step(seconds)
			if first or name then
				local camera = s.workspace.CurrentCamera
				print(land.id, name, camera.CameraType.Name, camera.CFrame.Position, camera.FieldOfView)
				s:Shot(land.id .. ": " .. (name or ""))
			end
		end
		if first then
			on(0.35, "off the back")
			on(0.65, "it stands")
		else
			s:Step(1)
		end
		for tap = 1, 3 do
			c:Finger(Vector2.new(500, 300)):Up()
			if first then
				on(0.25, "tap " .. tap)
				s:Step(0.35)
			else
				s:Step(0.6)
			end
		end
		on(0.12, "out")
		on(0.5, "its own way")
		on(0.7, "still")
		on(1.4, "that is me")
		s:Step(6)
		first = false
	end
end
