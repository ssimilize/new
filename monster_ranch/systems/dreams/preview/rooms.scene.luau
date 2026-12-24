-- Every room of a dream, four rooms a place, from above the shoulder of whoever comes in, with a horse for scale and the sleeper as the sky.
--   python tools/shot.py dreams/rooms --strip 4 --size 568x320 --scale 1
return function(s)
	local Shared = s.game:GetService("ReplicatedStorage").Systems.Dreams
	local Rooms, Config, Make = require(Shared.Rooms), require(Shared.Config), require(Shared.Make)
	local PLACES = { "halls", "toon", "neon" }
	local clients = { "dreams" }
	for _, id in PLACES do
		table.insert(clients, "world_" .. id)
	end
	s:Play({ systems = {}, ground = false, clients = clients }, function() end)
	local World = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Dreams.World
	local Floor, Sleeper = require(World.Floor), require(World.Sleeper)
	local Rng = s.Packages.Rng
	local ctx = { World = s.Core.World, Stage = s.Core.Stage, Critters = s.Core.Critters }
	local V = Vector3.new
	local horse = s.Core.Critters.New({ line = "staticat", form = 2, size = 8, stuff = "ink" })
	local great
	local plain = s.workspace:FindFirstChild("Ground") -- of the mock; a dream hangs in the air
	if plain then
		plain:Destroy()
	end
	for index, kind in Rooms.List do
		local place = PLACES[(index - 1) // 4 + 1]
		if index % 4 == 1 then
			s.Core.Stage.World(place, 0)
			s.Core.World.Kit:Ready(s.Core.World.Kit:Names(place), 60)
			s:PaintedSky()
		end
		local rng = Rng.new(index)
		local room = Rooms.make(kind.id, rng, 0.4)
		room.x, room.z, room.turn, room.look, room.index = 0, 85, 0, index * 991, 1
		local made = {
			floor = 1,
			rooms = { room },
			start = { x = 0, z = 125, turn = 0 },
			doors = { x = 0, z = -85, turn = 0 },
		}
		if not great then
			great = Sleeper.new(ctx, { line = "staticat", stuff = "ink" }, made, 0, 0)
			s:Step(1.2) -- until she lies
		end
		local floor = Floor.new(ctx, { place = place, made = made, x = 0, z = 0, slot = 1, now = true })
		floor:Step(0, { x = 0, z = 0, size = 3 })
		-- Every second room is seen with its toy grown.
		local toy = floor:Of("toy")[1]
		if toy and index % 2 == 1 then
			floor:Toy(toy, room.toy.needs)
		end
		local x, z = Make.point(room, 6, 14)
		horse:Place(CFrame.new(x, Config.HIGH, z))
		s:Camera(CFrame.lookAt(V(0, Config.HIGH + 58, 185), V(0, Config.HIGH + 50, 0)), 66) -- the sleeper is the picture, not the floor
		s:Step(0.1)
		s:Shot(kind.id .. " " .. place)
		floor:Destroy()
	end
end
