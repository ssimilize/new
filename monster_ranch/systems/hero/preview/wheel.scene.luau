-- The eight feelings round her, as the thumb sees them: on a horse in the field, first closed, then flying out, then there; the ninth; and the ear asks
-- whom she does not want to see.
-- python tools/shot.py hero/wheel --strip 2 --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = { "hud", "hero", "hero_studio" } }, function(c)
		local Players, Storage = game:GetService("Players"), game:GetService("ReplicatedStorage")
		local Hero = require(Players.LocalPlayer.PlayerScripts.Core.Hero)
		local Wheel = require(Players.LocalPlayer.PlayerScripts.Systems.Hero.Wheel)
		local Looks = require(Storage.Systems.Hero.Looks)
		c.kernel:Get("Hud").Kit.Loom.Share = 5
		s.Core.Stage.Light:Look("toon", 0)
		local ground = Instance.new("Part")
		ground.Anchored, ground.Size, ground.Position = true, Vector3.new(400, 2, 400), Vector3.new(0, -1, 0)
		ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
		ground.Parent = s.workspace
		local horse = s.Core.Critters.New({ line = "cindlet", form = 2, size = 8, own = true })
		horse:Place(CFrame.Angles(0, 2.6, 0))
		local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
		local ride = { critter = horse, size = 1, speed = 0, full = 22, turn = 0, vy = 0 }
		local studio
		local hud = setmetatable({ Hide = function() end }, { __index = c.kernel:Get("Hud") })
		local ctx = setmetatable({
			Get = function(_, name: string)
				return if name == "HeroStudio"
					then studio
					elseif name == "Hud" then hud
					else c.kernel:Get(name)
			end,
		}, { __index = c.kernel._systems.Hero.ctx })
		local walker = { Hero = hero }
		local wheel = Wheel.new(ctx, {
			Of = function()
				return walker
			end,
			Feels = function()
				return "dance"
			end,
			Feel = function() end,
			Do = function() end,
			Beside = function()
				return { { UserId = 501 }, { UserId = 502 }, { UserId = 503 } }
			end,
		})
		local function run(seconds: number)
			for _ = 1, math.ceil(seconds * 30) do
				hero:Place(hero:Rides(ride, 1 / 30) or horse.place)
				hero:Step(1 / 30)
				wheel:Step(1 / 30)
				s:Step(1 / 30)
			end
		end
		s:Camera(CFrame.lookAt(Vector3.new(0, 13, 27), Vector3.new(0, 6.5, 0)), 60)
		run(1.5)
		s:Shot("nothing on the glass")
		wheel:Toggle(true)
		run(0.14)
		s:Shot("it opens")
		run(0.7)
		s:Shot("eight feelings")
		wheel:Toggle(false)
		run(0.3)
		studio = { Moves = { Toggle = function() end } }
		wheel:Toggle(true)
		run(0.8)
		s:Shot("with her own dances")
		-- Three stand near. Their heads are drawn by the real studio.
		local real, wears =
			c.kernel:Get("HeroStudio"),
			{ Looks.storm, Looks.sakura or Looks.storm, Looks.star or Looks.storm }
		studio = {
			Portrait = real and real.Portrait,
			Look = function(_, user: number)
				return wears[user - 500]
			end,
		}
		wheel:_choose("hide")
		run(3)
		s:Shot("whom not to see")
	end)
end
