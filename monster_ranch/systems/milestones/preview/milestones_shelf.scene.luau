-- The shelf on the ranch: nearly empty, half full with something new coming in, and the book.
return function(s)
	local Ranch, Sky = s.Content.Ranch, s.Content.Sky
	local plot = Sky.plot(1)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "milestones" },
		clients = { "pets", "eggs", "flight", "seesaw", "ranch", "milestones" },
		startTime = 86400 * 20000 + 3600,
		save = function(h, player)
			h:System("Pets"):Welcome(player, "staticat")
			h:System("Pets"):Welcome(player, "budling")
			local pets = h:Section(player, "Pets").pets
			pets.staticat.eaten = s.Content.Laws.eatenFor(130)
			pets.staticat.twins = 2
			h:Section(player, "Worlds").open = 3
			h:Section(player, "Worlds").best = 540
			h:Section(player, "Eggs").hatched = 12
			local save = h:Section(player, "Milestones")
			save.count = {
				flights = 31,
				run = 17,
				wishes = 2,
				stars = 2400,
				beats = 1,
				fevers = 2,
				duets = 1,
				toys = 1,
			}
		end,
	})
	c.character:PivotTo(plot * CFrame.new(Ranch.PAD + Vector3.new(5, 3, 4)))
	local function look(from, at, fov)
		s:Camera(plot * CFrame.lookAt(from, at), fov)
	end
	s:Step(3)
	look(Vector3.new(33, 9, -31), Vector3.new(50, 10, -50), 70)
	s:Step(0.2)
	s:Shot("shelf, early")
	-- Something new: a pet has grown, a legend hatched.
	local save = s.h:Section(s.player, "Milestones")
	for stat, value in { legends = 1, flights = 120, run = 31, eyes = 1, helps = 3, great = 1, births = 1 } do
		save.count[stat] = value
	end
	s.h:Section(s.player, "Pets").pets.staticat.eaten = s.Content.Laws.eatenFor(5200)
	s.h.kernel.Bus:Publish("Pets.Changed", s.player, { what = "fed" })
	s:Step(3.05)
	s:Shot("dropping in")
	s:Step(3)
	look(Vector3.new(28, 8, -26), Vector3.new(50, 12, -50), 70)
	s:Step(0.2)
	s:Shot("shelf, later")
	look(Vector3.new(41, 8, -39), Vector3.new(51, 7, -49), 70)
	s:Step(0.2)
	s:Shot("near")
	-- Everything won, and how it stands in the first look at the ranch.
	for stat, ladder in require(game:GetService("ReplicatedStorage").Systems.Milestones.Medals).ByStat do
		save.count[stat] = ladder.steps[math.max(1, #ladder.steps - (if #stat % 2 == 0 then 1 else 0))]
	end
	s.h.kernel.Bus:Publish("Pets.Changed", s.player, { what = "fed" })
	s:Step(9)
	look(Vector3.new(24, 9, -14), Vector3.new(48, 18, -52), 74)
	s:Step(0.2)
	s:Shot("nearly everything")
	s:Camera(c.kernel:Get("Ranch").View(plot), 70)
	s:Step(0.2)
	s:Shot("coming home")
	c.kernel.Router:Open("Milestones.Book")
	s:Step(1)
	s:Shot("book")
	c:Click(c.playerGui:FindFirstChild("Tile_flight", true))
	s:Step(0.8)
	s:Shot("book, in the air")
	c:Click(c.playerGui:FindFirstChild("Back", true))
	s:Step(0.5)
	c:Click(c.playerGui:FindFirstChild("Tile_height", true))
	s:Step(0.8)
	s:Shot("book, up high")
	c:Click(c.playerGui:FindFirstChild("Back", true))
	s:Step(0.5)
	c:Click(c.playerGui:FindFirstChild("Tile_codes", true))
	s:Step(0.8)
	s:Shot("codes")
end
