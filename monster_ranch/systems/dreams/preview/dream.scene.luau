-- The first seconds of two dreams with nothing in common, as one rides them: bare tile, the world coming up, the sleeper as the sky; the last
-- picture is the second room: the way has turned, the sleeper has come along.
--   python tools/shot.py dreams/dream --strip 4 --size 568x320 --scale 1
return function(s)
	local Shared = s.game:GetService("ReplicatedStorage").Systems.Dreams
	local Config, Make, Past, Places, Wishes =
		require(Shared.Config),
		require(Shared.Make),
		require(Shared.Past),
		require(Shared.Places),
		require(Shared.Wishes)
	s:Play({
		systems = {},
		ground = false,
		clients = { "world_halls", "world_deep", "world_sugar", "world_plush", "world_pirate", "dreams" },
	}, function() end)
	local World = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Dreams.World
	local Floor, Sleeper, Wish, Memory, Trouble =
		require(World.Floor),
		require(World.Sleeper),
		require(World.Wish),
		require(World.Memory),
		require(World.Trouble)
	local ctx = { World = s.Core.World, Stage = s.Core.Stage, Critters = s.Core.Critters, UI = s.Core.UI }
	local V = Vector3.new
	local plain = s.workspace:FindFirstChild("Ground") -- of the mock; a dream hangs in the air
	if plain then
		plain:Destroy()
	end
	local DREAMS = {
		{
			place = "sugar",
			trouble = "bolt",
			wish = "sock",
			seed = 11,
			line = "staticat",
			stuff = "ink",
			past = "pirate",
		},
		{
			place = "deep",
			trouble = "blackhole",
			wish = "moon",
			seed = 29,
			line = "mochibun",
			stuff = "plush",
			past = "sugar",
		},
	}
	for _, dream in DREAMS do
		local row = {
			seed = dream.seed,
			place = dream.place,
			trouble = dream.trouble,
			wish = dream.wish,
			first = 1,
			floor = 1,
			found = 0,
			wished = false,
			kit = {
				lights = 12,
				team = {
					{ hold = 3, stuff = "ink" },
					{ hold = 2, stuff = "clay" },
					{ hold = 2, stuff = "plush" },
				},
			},
			sleepers = {
				{
					line = dream.line,
					stuff = dream.stuff,
					past = { { kind = "swim", land = dream.past, size = 1 } },
				},
			},
		}
		local place = Places.ById[row.place]
		local made = Make.floor(row, 1, nil)
		s.Core.Stage.World(place.world, 0)
		s.Core.World.Kit:Ready(s.Core.World.Kit:Names(place.world), 60)
		s:PaintedSky()
		local past = Past.of(row, made)
		local floor = Floor.new(ctx, {
			place = row.place,
			made = made,
			x = 0,
			z = 0,
			slot = 1,
			wish = Wishes.ById[row.wish],
			past = past,
		})
		s.Core.World.Kit:Ready({
			Wishes.ById[row.wish].thing,
			Places.ById[dream.past].world .. "/" .. Places.ById[dream.past].near[1],
		}, 60)
		local sleeper = Sleeper.new(ctx, row.sleepers[1], made, 0, 0)
		local wish = Wish.new(ctx, floor, 0)
		local memory = Memory.new(ctx, floor, row, past)
		local trouble = Trouble.new(ctx, made, floor)
		local pet = s.Core.Critters.New({ line = dream.line, form = 2, size = 8, stuff = dream.stuff })
		local seconds, right, ahead = 0, 0, -30
		local index = 1
		for shot, till in { 0.4, 2.6, 5, 11 } do
			if shot == 4 then
				index, ahead = 2, -20
			end
			while seconds < till do
				local dt = 0.1
				seconds += dt
				ahead += dt * 26
				local x, z = Make.point(made.rooms[index], right, math.min(ahead, 40))
				local me = {
					x = x,
					y = Config.HIGH,
					z = z,
					size = 1,
					tall = 8,
					room = index,
					still = 0,
					at = V(x, Config.HIGH, z),
					off = V(0, 0, 0),
				}
				floor:Step(dt, { x = x, z = z, size = 1 })
				sleeper:Step(dt, seconds, index)
				wish:Step(dt, seconds, row, me)
				memory:Step(dt, me)
				trouble:Step(dt, seconds, me, { up = 0 })
				local look = CFrame.Angles(0, -made.rooms[index].turn * math.pi / 2, 0)
				pet:Place(CFrame.new(me.at) * look)
				-- Behind her, a little above: the camera of riding.
				local eye = CFrame.new(me.at + V(0, 4, 0)) * look
				s:Camera(
					CFrame.lookAt(
						(eye * CFrame.new(3, 11, 30)).Position,
						(eye * CFrame.new(0, 6, -20)).Position
					),
					70
				)
				s:Step(dt)
			end
			s:Shot(row.place .. shot)
		end
		pet:Destroy()
		trouble:Destroy()
		memory:Destroy()
		sleeper:Destroy()
		floor:Destroy()
	end
end
