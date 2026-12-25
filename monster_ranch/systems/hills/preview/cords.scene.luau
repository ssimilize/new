-- The cord of each of the three lands where it hangs, over the true land and the true beds: from the edge, from below, while she pulls, and pulled.
-- python tools/shot.py hills/cords --strip 5 --size 568x320 --limit 1200
return function(s)
	local RS = s.game:GetService("ReplicatedStorage")
	s:Play({
		systems = { "big", "land" },
		clients = { "big", "land", "world_toon", "world_plush", "world_jelly", "hills" },
	})
	local Scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Cord, Cords = require(Scripts.Hills.Cord), require(RS.Systems.Hills.Cords)
	local Beds = require(RS.Systems.Story.Config).BEDS
	local Far = require(Scripts.Land.Far)
	local client = s.c.kernel
	local Land, Kit = client:Get("Land"), s.Core.World.Kit
	local ctx = client:_context("Hills")
	Land:RegisterTop("jelly_bell", require(RS.Systems.Jelly.Place).face) -- as systems/jelly does: over the lagoon one stands on Medusa
	s:PaintedSky()
	Land:Ask(11, "clear")
	local kitten = s.Core.Critters.New({ line = "budling", form = 1, size = 2.4, still = true })
	for _, row in Cords.List do
		local tiles = Instance.new("Folder")
		local x0, z0 = row.x // 256 * 256, row.z // 256 * 256
		for x = x0 - 768, x0 + 768, 256 do
			for z = z0 - 768, z0 + 768, 256 do
				local far = math.sqrt((x + 128 - row.x) ^ 2 + (z + 128 - row.z) ^ 2)
				if far < 900 then
					Far.tile(x, z, 256, if far < 330 then 64 else 24).Parent = tiles
				end
			end
		end
		tiles.Parent = s.workspace
		local sea = Instance.new("Part")
		sea.Anchored, sea.Size = true, Vector3.new(2048, 0.4, 2048)
		sea.Position = Vector3.new(row.x, Land:Water(row.x, row.z) - 0.2, row.z)
		sea.Color, sea.Transparency = Color3.fromRGB(38, 176, 224), 0.25
		sea.Parent = tiles
		local beds = {}
		for n, bed in Beds[row.land] do
			local y = math.max(Land:Height(bed.x, bed.z), Land:Water(bed.x, bed.z))
			beds[n] = Kit:Put(
				row.land .. "/bed_" .. n,
				CFrame.new(bed.x, y, bed.z) * CFrame.Angles(0, bed.yaw or 0, 0)
			)
		end
		local cord = Cord.new(ctx, row)
		local foot = cord.foot
		local me, size = foot + Vector3.new(60, 0, 60), 0
		local state = {
			shows = true,
			down = false,
			grown = 0,
			lit = 2 + 4 + 32 + 512, -- four of the ten are hers
			all = 0,
			spent = false,
			wonder = nil,
			flowers = 0,
			hands = {},
			free = 0,
		}
		local function wait(seconds)
			for _ = 1, math.ceil(seconds * 15) do
				cord:Step(ctx:Now(), 1 / 15, me, size, state)
				s:Step(1 / 15)
			end
		end
		local function look(name, from, to, fov)
			s:Camera(CFrame.lookAt(foot + from, foot + to), fov or 70)
			for _ = 1, 60 do
				wait(0.1)
				if Land:Settled() then
					break
				end
			end
			Kit:Ready(nil, 30)
			wait(0.2)
			s:Shot(row.land .. ", " .. name)
		end
		look("four hearts of ten", Vector3.new(30, 6, 96), Vector3.new(0, 84, 0), 74)
		state.down, state.grown, state.lit = true, 1, Cords.ALL
		look("ten threads", Vector3.new(210, 120, 330), Vector3.new(0, 45, 0), 70)
		look("from below", Vector3.new(20, 5, 62), Vector3.new(0, 40, 0), 74)
		me, state.hands = foot + Vector3.new(6, 0, 11), { 1, 2, 3 }
		state.all = Cords.ALL
		kitten:Place(CFrame.lookAt(me, me + Vector3.new(-1, 0, 2)))
		wait(1.2)
		look("a kitten pulls", Vector3.new(10, 9, 52), Vector3.new(0, 23, 0), 66)
		me, state.flowers, state.hands = foot + Vector3.new(60, 0, 60), 5, {}
		cord.pulled, cord.rang = ctx:Now(), false
		wait(1.5)
		look("it wakes the land", Vector3.new(120, 60, 200), Vector3.new(0, 60, 0), 70)
		cord:Destroy()
		for _, one in beds do
			Kit:Drop(one)
		end
		tiles:Destroy()
	end
end
