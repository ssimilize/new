-- The nine Hollows: each as one comes in, and with everything in it awake. python tools/shot.py hills/hollow --strip 2 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "world_plush", "world_jelly", "hills" } })
	local Hills = game:GetService("ReplicatedStorage").Systems.Hills
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hills
	local Config, Hollow = require(Hills.Config), require(Hills.Hollow)
	local Rooms = require(Hills.Rooms)
	local ctx = s.kernel:_context("Hills")
	local real, place = ctx.Get, CFrame.new()
	-- Only what the cave asks of its neighbours.
	function ctx.Get(self, name)
		if name == "Land" then
			return {
				Floor = function()
					return 0
				end,
			}
		elseif name == "Mount" then
			return {
				Place = function()
					return place
				end,
				Size = function()
					return 0
				end,
				World = function() end,
				Fling = function() end,
			}
		end
		return real(self, name)
	end
	for n, row in Config.Rows do
		s.Core.World.Kit:Ready(Rooms.names(row.key), 100)
		local cave = require(Client.Cave).new(ctx, row)
		if n == 1 then
			cave:Door(true, 0)
			local x, z, turn = Hollow.door(row)
			local door = CFrame.new(x, 0, z) * CFrame.Angles(0, turn, 0)
			s:Camera(CFrame.lookAt(door * Vector3.new(14, 9, 34), door * Vector3.new(0, 6, 0)), 55)
			s:Step(0.1)
			s:Shot("the door")
		end
		local frame = Hollow.frame(row)
		place = frame * CFrame.new(0, 0, 40)
		cave:Go(true)
		local kitten = s.Core.Critters.New({ line = "budling", form = 1, size = 2.4, still = true })
		local function look(name, from, to, fov)
			s:Camera(CFrame.lookAt(frame * from, frame * to), fov)
			s:Step(0.1)
			s:Shot(name)
		end
		kitten:Place(
			frame
				* CFrame.new(-4, if Hollow.DENS[row.key] then Hollow.DENS[row.key].height(-4, 26) else 0, 26)
		)
		cave:Step(ctx:Now(), {}, 100)
		look(row.name .. ", coming in", Vector3.new(0, 10, 48), Vector3.new(0, 13, -40), 74)
		-- Once round along the wall, and everything has heard her.
		for i = 0, 60 do
			local a = i / 60 * 2 * math.pi - math.pi / 2
			place = frame * CFrame.new(math.cos(a) * 32, 0, math.sin(a) * 32)
			cave:Step(ctx:Now(), {}, 100)
			s:Step(1 / 15)
		end
		local den = Hollow.DENS[row.key]
		local own = frame:PointToObjectSpace(place.Position)
		kitten:Place(place * CFrame.new(0, if den then den.height(own.X, own.Z) else 0, 0))
		cave.lit = ctx:Now()
		cave:Step(ctx:Now(), {}, 100)
		look(row.name .. ", awake", Vector3.new(20, 14, 22), Vector3.new(-10, 9, -30), 78)
		if Hollow.DENS[row.key] then
			-- What is only in this one: down the shaft, and the little one at its slipper.
			look(row.name .. ", down the shaft", Vector3.new(0, 13, -14), Vector3.new(0, -112, -26), 70)
			look(row.name .. ", the slipper", Vector3.new(-17, 9, 40), Vector3.new(-41, 4, 26), 64)
		end
		kitten:Destroy()
		cave:Destroy()
	end
end
