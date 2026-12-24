-- She strokes her own monster, on her own feet: a kitten, a horse, a house, a hill. Each from the side, near, and from where one plays.
-- python tools/shot.py hero/fond --strip 4 --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = {} })
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Storage = game:GetService("ReplicatedStorage")
	local Looks = require(Storage.Systems.Hero.Looks)
	local Fond = require(Storage.Packages.Wear).Poses.Fond
	s.Core.Stage.Light:Look("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(900, 2, 900), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	-- { line, how large, where she stands: degrees from its nose over its right }
	for i, one in
		{ { "staticat", 2, 25 }, { "cindlet", 8, 70 }, { "mossbun", 26, 30 }, { "budling", 96, 15 } }
	do
		local home = CFrame.new((i - 1) * 200, 0, 0)
		local critter = s.Core.Critters.New({
			line = one[1],
			form = i,
			size = one[2],
			own = true,
			still = true,
			detail = "full",
		})
		critter:Place(home)
		critter:Mood("happy")
		local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
		hero.Floor = 0
		local a = math.rad(one[3])
		local way = Vector3.new(math.sin(a), 0, -math.cos(a))
		local function stand(far: number)
			hero:Place(CFrame.lookAlong(home.Position + way * far, -way))
		end
		-- As near as her arms are long, and a little nearer.
		stand(one[2])
		s:Step(0.1)
		local gap = hero:Side(critter)
		if not gap then
			error("run tools/flank first")
		end
		stand(one[2] - gap + Fond.REACH[i] - 0.4)
		local name = Fond.NAME[i]
		hero:Pose(name)
		hero:Do(name, {
			critter = critter,
			seconds = math.huge,
			at = function()
				local _, spot = hero:Side(critter)
				return spot
			end,
		})
		critter:Do("pet", { side = 1 })
		local function run(seconds: number)
			for _ = 1, math.ceil(seconds * 30) do
				hero:Step(1 / 30)
				s:Step(1 / 30)
			end
		end
		run(1.4)
		local at = hero:Feet().Position + Vector3.new(0, 2.6, 0) - way * 0.6
		local side = Vector3.new(-way.Z, 0, way.X)
		s:Camera(CFrame.lookAt(at + side * 8 + way * 2 + Vector3.new(0, 1.2, 0), at), 46)
		run(0.1)
		s:Shot(name .. " near")
		run(0.8)
		local wide = 9 + one[2] * 0.75
		s:Camera(
			CFrame.lookAt(
				at + (side * 0.7 + way) * wide + Vector3.new(0, wide * 0.3, 0),
				at + Vector3.new(0, one[2] * 0.25, 0)
			),
			52
		)
		run(0.1)
		s:Shot(name)
		hero:Destroy()
	end
end
