-- The Hollow: its door, the room, the socks, the picture. python tools/shot.py hills/hollow --strip 2 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "hills" } })
	local Hills = game:GetService("ReplicatedStorage").Systems.Hills
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hills
	local Config, Hollow = require(Hills.Config), require(Hills.Hollow)
	local ctx = s.kernel:_context("Hills")
	local row = Config.ByKey.g_toon_1
	local real = ctx.Get
	-- Only what the cave asks of its neighbours.
	local place = Hollow.frame(row) * CFrame.new(-12, 0, -22)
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
	s.Core.World.Kit:Ready({ "hollow/door", "hollow/room", "hollow/sock", "hollow/picture" }, 60)
	local cave = require(Client.Cave).new(ctx, row)
	cave:Door(true, 0)
	local x, z, turn = Hollow.door(row)
	local door = CFrame.new(x, 0, z) * CFrame.Angles(0, turn, 0)
	s:Camera(CFrame.lookAt(door * Vector3.new(14, 9, 34), door * Vector3.new(0, 6, 0)), 55)
	s:Step(0.1)
	s:Shot("the door")
	cave:Go(true)
	local frame = Hollow.frame(row)
	local kitten = s.Core.Critters.New({ line = "budling", form = 1, size = 2.4, still = true })
	kitten:Place(place)
	local function look(name, from, to, fov)
		s:Camera(CFrame.lookAt(frame * from, frame * to), fov)
		cave:Step(ctx:Now(), {}, 100)
		s:Step(0.1)
		s:Shot(name)
	end
	s:Step(1)
	look("coming in", Vector3.new(0, 10, 48), Vector3.new(0, 13, -40), 74)
	cave.lit = ctx:Now()
	look("the picture lights up, a shy one", Vector3.new(4, 8, 4), Vector3.new(-6, 11, -46), 72)
	look("the way out", Vector3.new(-10, 9, -30), Vector3.new(0, 8, 50), 74)
end
