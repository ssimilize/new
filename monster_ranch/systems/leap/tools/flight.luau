-- One leap on bare ground: Toon over the seam to Fluff Peaks, or a Hill from Fluff Peaks over Toon to the lagoon.
-- The jump, the throw, the stars, down at a run. For the scenes of leap.
--   return require("../tools/flight")(size, stops)      stops = seconds of the pictures
return function(size: number, stops: { number })
	return function(s)
		s:Play({ systems = {}, clients = { "leap" } }, function() end)
		local Scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts
		local Shared = s.game:GetService("ReplicatedStorage")
		local Board, Flight = require(Scripts.Systems.Leap.Board), require(Scripts.Systems.Leap.Flight)
		local Rules, Hero = require(Shared.Systems.Leap.Rules), require(Scripts.Core.Hero)
		local Core = s.Core
		Core.Stage.World("toon", 0)
		local function field(z, colour)
			local part = Instance.new("Part")
			part.Anchored, part.Size, part.Position = true, Vector3.new(1300, 4, 650), Vector3.new(0, -2, z)
			part.Color, part.Material, part.Parent = colour, Enum.Material.SmoothPlastic, s.workspace
		end
		s.workspace.Ground:Destroy()
		field(-325, Color3.fromRGB(126, 200, 92))
		field(-975, Color3.fromRGB(236, 238, 250))
		field(-1625, Color3.fromRGB(214, 224, 246))
		field(325, Color3.fromRGB(126, 200, 92))
		field(975, Color3.fromRGB(90, 200, 190))
		field(1625, Color3.fromRGB(90, 190, 190))
		for i = if size == 3 then -60 else 1, 40 do
			local z = -560 - i * 26
			local what = if z > -650 then "toon/treehouse" else "fluff/tree"
			what = if Core.World.Kit:Has(what) then what else "toon/treehouse"
			Core.World.Kit:Put(
				what,
				CFrame.new((if i % 2 == 0 then 1 else -1) * (46 + (i * 37) % 90), 0, z),
				{ scale = 0.8 }
			)
		end
		local seesaw = if size == 3
			then { x = 28, y = 0, z = -700, seam = "fluff_toon", to = "toon", land = "fluff" }
			else { x = 28, y = 0, z = -600, seam = "fluff_toon", to = "fluff", land = "toon" }
		local side = Vector3.new(if size == 3 then -1 else 1, 0, 0)
		local board =
			Board.new(Core.World.Kit, CFrame.lookAlong(Vector3.new(28, 0, seesaw.z), side), s.workspace)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(22, 9, seesaw.z + 40 * side.X),
				Vector3.new(28, 8, seesaw.z - 20 * side.X)
			),
			66
		)
		local studs = ({ 2, 8, 26, 96 })[size + 1]
		local pet = Core.Critters.New({ line = "staticat", form = 3, size = studs, own = true })
		local looks = require(Shared.Systems.Hero.Looks)
		local hero = Hero.New({ look = looks.storm, now = true, own = true, stage = Core.Stage })
		hero.Floor = 0
		local host = {}
		function host.Player(_, cframe, pose)
			hero:Place(cframe)
			hero:Pose(pose)
		end
		function host.Seat()
			return pet:Local(if size == 3 then "head" else "back")
		end
		function host.Pet(_, cframe, tall, speed)
			if host.tall ~= tall then
				host.tall = tall
				pet:Resize(tall, 0)
			end
			pet:Place(cframe)
			if speed then
				pet:Drive(speed, 0)
			end
		end
		function host.Act(_, name, options)
			pet:Do(name, options)
		end
		local ground = {
			Height = function()
				return 0
			end,
			free = function()
				return true
			end,
		}
		local over = false
		local leap
		leap = Flight.new(
			{
				stage = Core.Stage,
				kit = Core.World.Kit,
				parent = s.workspace,
				ground = ground,
				host = host,
				steer = function() -- flies the stars
					local star = leap.course[leap.next]
					return if star then math.clamp((star.aside - leap.aside) / 3, -1, 1) else 0
				end,
			},
			board,
			{
				size = size,
				studs = studs,
				plan = function(off)
					return Rules.flight({ seesaw = seesaw, size = size, off = off, seed = 4, ground = ground })
				end,
				thrown = function() end,
				soon = function() end,
				done = function(_, stars)
					over = true
					print("landed with", stars, "stars after", leap.t)
				end,
			}
		)
		local clock = 0
		for index, stop in stops do
			while clock < stop do
				local dt = 1 / 30
				if not over then
					local now = leap.phase == "jump" and leap.t >= leap.jump - dt
					if now or (leap.phase == "air" and leap.t > 3.3 and leap.tricks == 0) then
						leap:Tap()
					end
					leap:Step(dt)
				end
				hero:Step(dt)
				s:Step(dt, dt)
				clock += dt
			end
			s:Shot(string.format("%d  %.1f s  %s %d stars", index, stop, leap.phase, leap.stars))
		end
	end
end
