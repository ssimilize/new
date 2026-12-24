-- The evening and the morning: thoughts over the places, Mama as a hill at the oven, and what stands there when one comes back.
-- python tools/shot.py work/evening --strip 2 --size 568x320
return function(s)
	local Real = require("../../tasks/tests/Real")
	local Works = require(game:GetService("ReplicatedStorage").Content.Works)
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	for _, list in { server, client } do
		table.insert(list, "home")
		table.insert(list, "work")
	end
	local c, h, p = s:Play({ systems = server, clients = client, save = Real.ready })
	local real = Real.new(h, c, p, 8)
	local Home, Big, Friends = h:System("Home"), h:System("Big"), h:System("Friends")
	Home:RegisterLights("film", function()
		return 6
	end)
	h:Section(p, "Home").step = 2
	Home:Add(p, "work_oven", 6, -2)
	Home:Add(p, "work_garden", -6, -18)
	local mama = Friends:Lead(p)
	real:Run(function()
		c.kernel:Get("Land"):Ask(nil, "clear")
	end)
	for _, line in { "budling", "inklet" } do
		Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
	end
	local function spot(x, z)
		return Home:Spot(p, x, z)
	end
	-- A film camera over the player's own; without arguments hers again.
	local film: any = nil
	local function look(from, at, fov)
		if film then
			film:Release(0)
			film = nil
		end
		if not from then
			return
		end
		local fx, fz = spot(from[1], from[3])
		local tx, tz = spot(at[1], at[3])
		local ground = real.Land:Height(tx, tz)
		local where =
			CFrame.lookAt(Vector3.new(fx, ground + from[2], fz), Vector3.new(tx, ground + at[2], tz))
		film = s.Core.Stage.Camera:Take({
			name = "film",
			priority = 90,
			blend = 0,
			step = function()
				return where, fov or 55
			end,
		})
	end
	local names = {
		"toon/work_moon",
		"toon/work_moon_lit",
		"toon/work_line",
		"toon/work_lantern",
		"toon/work_peg",
		"toon/work_thought",
		"toon/work_oven",
		"toon/work_mill",
		"toon/work_garden",
	}
	for _, place in { "garden", "mill", "oven" } do
		for size = 0, 3 do
			table.insert(names, "toon/made_" .. Works.At[place][size].id)
		end
	end
	s.Core.World.Kit:Ready(names, 90)
	local _, oven = Home:Find(p, "work_oven")
	real:Go(spot(oven.x, oven.z + 9))
	for index, says in { "a kitten thinks of a biscuit", "a horse of buns", "a house of a party cake" } do
		real:Size(index - 1)
		look({ oven.x + 6, 11, oven.z + 32 }, { oven.x, 7, oven.z })
		s:Step(2)
		s:Shot(says)
	end
	-- Shown, and then as large as the whole home can make her.
	real:Size(0)
	s:Step(1)
	c.world:Run(function()
		c.kernel:Get("Work"):Show("oven")
	end)
	s:Step(2.5)
	print("at the oven", h:System("Work"):Busy(p, mama), "lights of the home", Big:Free(p, "home"))
	local gx, gz = spot(0, 58)
	real:Go(gx, gz)
	s:Step(1)
	look({ -4, 7, 78 }, { -14, 4, 48 }, 60)
	s:Step(0.5)
	s:Shot("the lantern and the line beside the gate")
	local evening = c.kernel:Get("Work"):Evening()
	look()
	c.world:Run(function()
		evening:Open()
	end)
	s:Step(3)
	s:Shot("from the lantern: what will be there tomorrow")
	c.world:Run(function()
		evening:Slide("oven", 3)
	end)
	s:Step(3)
	s:Shot("Mama as a hill, and the thought has a door")
	c.world:Run(function()
		evening:Close(true)
	end)
	s:Step(1)
	-- Good night. She comes back in the morning.
	local save, session = h:Section(p, "Work"), h:Session(p, "Work")
	save.line = { pinwheel = 1, leaves = 3, buns = 2, flower = 1 }
	save.at -= 9 * 3600
	h:Advance(21)
	local _, cake = Home:Find(p, "made_cake")
	print("cake", cake and cake.size, "she", Big:Size(Friends:Key(p, mama)))
	real:Go(gx, gz)
	s:Step(2)
	session.morning = { works = { { place = "oven", size = 3 } }, short = false }
	h.kernel.State:Dirty(p, { "session", "Work" })
	h:System("Work"):Use(p, "buns")
	s:Step(3)
	s:Shot("in the morning something dark stands there")
	s:Step(3)
	s:Shot("and who sleeps on top")
	s:Step(4.5)
	s:Shot("everybody comes")
	s:Step(4)
	s:Shot("into my arms")
	s:Step(5)
	look({ -8, 8, 66 }, { -23, 4, 46 }, 55)
	s:Step(1)
	s:Shot("the line")
end
