-- The stage on the plaza: a hero turns in the light, somebody gives a heart, and then the awakening.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Look = require(shared.Look)
	local star, guest = Look.first(2), Look.first(3)
	for of, set in { [star] = "encore", [guest] = "foxlantern" } do
		for _, row in require(shared.Rows).Set[set] do
			of.wear[row.slot] = row.id
		end
	end
	star.wear.pose = "star"
	local players = {}
	local c, h = s:Play({
		systems = {
			"pets",
			"worlds",
			"eggs",
			"flight",
			"seesaw",
			"ranch",
			"decor",
			"together",
			"hero_studio",
		},
		clients = {
			"pets",
			"flight",
			"seesaw",
			"ranch",
			"worlds",
			"world_toon",
			"together",
			"hero",
			"hero_studio",
		},
		startTime = 1798891200 - 600,
	}, function(_, h, player)
		players = { player, h:Join() }
		for _, p in players do
			h:System("Pets"):Welcome(p, "staticat")
		end
	end)
	require(shared.Gallery).quick(c)
	local shared_ = s.game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Spots = c:require(s.game:GetService("ReplicatedStorage").Systems.HeroStudio.Spots)
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local own = h:Section(players[1], "HeroStudio")
	for slot, id in star.wear do
		own.owned[slot .. "/" .. id] = true
	end
	own.first = true
	local at = Spots.STAGE * CFrame.new(0, 3, 0)
	c.character:PivotTo(at * CFrame.new(9, 0, 17))
	-- Somebody who watches, to the right before the stage.
	local there = c.Instance.new("Player")
	there.Name, there.DisplayName, there.UserId = players[2].Name, players[2].Name, players[2].UserId
	local body, root = c.Instance.new("Model"), c.Instance.new("Part")
	root.Name, root.Size, root.Anchored = "HumanoidRootPart", Vector3.new(2, 2, 1), true
	root.Transparency, root.Parent = 1, body
	c.Instance.new("Humanoid").Parent = body
	body.PrimaryPart = root
	body:PivotTo(at * CFrame.new(-7, 0, 14) * CFrame.Angles(0, -0.9, 0))
	body.Parent = c.world.workspace
	there.Character = body
	c.world:Run(function()
		there.Parent = s.game:GetService("Players")
		local walker = c:require(c.localPlayer.PlayerScripts.Core.Hero).Walker({
			character = body,
			look = c:require(shared_.Look).dress(guest),
			stage = c.kernel.Core.Stage,
			parent = c.world.workspace,
			own = true,
			now = true,
		})
		c.kernel:Get("HeroStudio").Context:OnStep(function(dt)
			walker:Step(dt)
		end, { name = "Watcher" })
	end)
	h:Call(players[1], "HeroStudio.Save", { outfit = 1, code = Look.code(star) })
	local Room = c:require(c.kernel:Get("HeroStudio").Portrait.Parent.Room)
	for _ = 1, 80 do
		s:Step(0.1)
		local ready = false
		c.world:Run(function()
			ready = Room.ready(c.kernel:Get("HeroStudio").Context)
		end)
		if ready then
			break
		end
	end
	h:Call(players[1], "HeroStudio.Show", { on = true })
	s:Step(1.3)
	s:Shot("in the light")
	h:Call(players[2], "HeroStudio.Love", { user = players[1].UserId })
	s:Step(0.55)
	s:Shot("a heart flies to her")
	s:Step(0.65)
	s:Shot("it has arrived")
	s:Step(2.2)
	s:Shot("her awakening")
	s:Step(4.6)
	s:Shot("the camera goes round")
	h:Call(players[1], "HeroStudio.Show", { on = false })
	h:Call(players[2], "HeroStudio.Show", { on = true })
	s:Step(1.4)
	c.world:Run(function()
		c.kernel.Core.Stage.Camera:Take({
			name = "Preview",
			priority = 99,
			blend = 0,
			step = function()
				return CFrame.lookAt(
					Spots.STAGE * Vector3.new(12, 9, 38),
					Spots.STAGE * Vector3.new(1, 6.5, 4)
				),
					55
			end,
		})
	end)
	s:Step(0.4)
	s:Shot("somebody else up there")
end
