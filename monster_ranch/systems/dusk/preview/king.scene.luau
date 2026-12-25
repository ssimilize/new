-- King Pudding comes to Toon Meadows at dusk. python tools/shot.py dusk/king --strip 4 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "dusk" } })
	local Config = require(game:GetService("ReplicatedStorage").Systems.Dusk.Config)
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Dusk
	local King, Table = require(Client.Figures.King), require(Client.Table)
	local Wishes = require(game:GetService("ReplicatedStorage").Systems.Dusk.Wishes)
	local ctx, V = s.kernel:_context("Dusk"), Vector3.new
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = Color3.fromRGB(99, 201, 69)
		end
	end
	local names = King.Names()
	for _, name in Table.Names() do
		table.insert(names, name)
	end
	s.Core.World.Kit:Ready(names, 200)
	local king = King.new(ctx, Config.Giants[1].scale)
	local board = Table.new(ctx, function()
		return 0
	end)
	local see = { x = 0, z = 0, fx = 0, fz = -1, since = 0, step = 1, share = 0.3, spot = 2, wish = "cherry" }
	local folk = {}
	for i, row in { { "mossbun", 1, 2.4 }, { "pengling", 2, 8 }, { "staticat", 3, 20 }, { "wyrmlet", 3, 44 } } do
		folk[i] = s.Core.Critters.New({ line = row[1], form = row[2], size = row[3], still = true })
	end
	local function run(seconds, how)
		for _ = 1, seconds * 10 do
			local now = ctx:Now()
			local one = table.clone(how)
			one.now, one.squash, one.hop, one.share =
				now, one.squash or 1 + 0.03 * math.sin(now * 9), one.hop or 0, one.share or 0
			king:Pose(CFrame.new(0, how.high or 0, 0), one)
			board:Step(0.1, now, if how.mood == "wish" then see else nil)
			for i, pet in folk do
				local x, z
				if see.wish == "wobble" then
					x, z = Wishes.seat(see, i * 2)
				elseif see.wish == "race" then
					x, z = Wishes.star(see, now - 0.5 - i * 0.3)
				elseif see.wish == "tower" then
					if i > 1 then -- three houses, each over the one before her
						x, z = Wishes.plate(see, i - 1)
						local y = Wishes.top(see, x, z, now)
						pet:Place(CFrame.lookAt(V(x, y, z), V(0, y, 0)))
						continue
					end
					x, z = Wishes.plate(see, 2)
					x += 44
				elseif see.wish == "hug" then
					x, z = 40 * i - 100, 116
				else
					x, z = Wishes.cake(see, i)
					x, z = x * 1.12, z * 1.12
				end
				pet:Place(CFrame.lookAt(V(x, 0, z), V(0, 0, 0)))
			end
			s:Step(0.1)
		end
	end
	local function shot(name, from, look, fov)
		s:Camera(CFrame.lookAt(from, look), fov or 55)
		s:Step(1 / 60)
		s:Shot(name)
	end
	run(1.5, { mood = "wish", bare = true })
	shot("his cherry is lost", V(70, 60, 270), V(0, 36, 0))
	shot("a kitten looks under the cakes", V(-40, 9, 190), V(-20, 34, 0), 70)
	see = table.clone(see)
	see.wish, see.step, see.share = "wobble", 2, 0.8
	run(2.5, { mood = "wish", share = 0.8 })
	shot("houses wobble with him", V(-120, 90, 250), V(0, 30, 0))
	see = table.clone(see)
	see.wish, see.step, see.share = "race", 3, 0.4
	run(2.5, { mood = "wish", share = 0.4 })
	shot("horses chase the star", V(160, 80, 220), V(0, 30, 0))
	see = table.clone(see)
	see.wish, see.step = "hug", 4
	run(2.5, { mood = "wish", open = 1 })
	shot("he wants to be hugged by somebody as large as he is", V(140, 50, 250), V(0, 36, 30))
	see = table.clone(see)
	see.wish, see.step, see.mood, see.plates = "tower", 5, "wish", 3
	local at = ctx:Now()
	see.lifts = { { on = true, at = at }, { on = true, at = at }, { on = true, at = at } }
	run(1.6, { mood = "wish", open = 0.2 })
	shot("wafers rise under three houses", V(150, 40, 210), V(0, 34, 60), 62)
	run(3, { mood = "wish", open = 1 })
	shot("together they are as tall as he is", V(-190, 60, 170), V(0, 46, 70), 60)
	shot("a kitten at the foot of it", V(60, 5, 214), V(0, 52, 60), 74)
	run(1, { mood = "joy", high = 30, squash = 1.14 })
	shot("his joy", V(-60, 24, 260), V(0, 60, 0), 62)
end
