-- Every room of a dream in one place, seen from where one comes in. python tools/shot.py dreams/rooms --strip 4 --size 960x540
return function(s)
	local Shared = s.game:GetService("ReplicatedStorage").Systems.Dreams
	local Rooms, Floor = require(Shared.Rooms), nil
	s:Play({ systems = {}, clients = { "world_halls", "dreams" } }, function() end)
	Floor = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Dreams.World.Floor)
	local Rng = s.Packages.Rng
	s.Core.Stage.World("halls", 0)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("halls"), 60)
	s:PaintedSky()
	local ctx = { World = s.Core.World, Stage = s.Core.Stage }
	for index, kind in Rooms.List do
		local rng = Rng.new(index)
		local room = Rooms.make(kind.id, rng, 0.4)
		room.x, room.z, room.turn, room.look, room.index = 0, 85, 0, index * 991, 1
		local made = {
			floor = 1,
			rooms = { room },
			start = { x = 0, z = 125, turn = 0 },
			doors = { x = 0, z = -89, turn = 0 },
		}
		local floor = Floor.new(ctx, { place = "halls", made = made, x = 0, z = 0, slot = 1, now = true })
		floor:Step(0, { x = 0, z = 0, size = 3 })
		s:Camera(CFrame.lookAt(Vector3.new(34, 66, 178), Vector3.new(0, 4, 0)), 55)
		s:Step(0.1)
		s:Shot(kind.id)
		floor:Destroy()
	end
end
