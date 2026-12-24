-- The nine Hollows: each as one comes in, and with everything in it awake. python tools/shot.py hills/hollow --strip 2 --size 960x540
local V = Vector3.new
-- What is only in the finished ones.
local VIEWS = {
	g_toon_1 = {
		{ "down the shaft", V(0, 13, -14), V(0, -112, -26), 70 },
		{ "the slipper", V(-17, 9, 40), V(-41, 4, 26), 64 },
	},
	g_toon_2 = {
		{ "up her ear", V(9, 4, -4), V(-1, 60, -21), 80 },
		{ "down from the daisy", V(9, 99, -12), V(-1, 60, -21), 80 },
	},
	g_toon_3 = {
		{ "the easel", V(3, 9, -8), V(0, 14, -34), 70 },
		{ "the page", V(14, 7, 20), V(-8, 6, -14), 74 },
		{ "from above", V(0, 38, 16), V(0, 0, -6), 80 },
	},
	g_jelly_1 = {
		{ "the window", V(0, 17, -6), V(0, -112, -15), 70 },
		{ "a shelf", V(-20, 16, 14), V(-46, 13, 10), 60 },
		{ "the ducks", V(0, 6, 20), V(-4, 40, -6), 80 },
	},
}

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
		for _, view in VIEWS[row.key] or {} do
			look(row.name .. ", " .. view[1], view[2], view[3], view[4])
		end
		kitten:Destroy()
		cave:Destroy()
	end
end
