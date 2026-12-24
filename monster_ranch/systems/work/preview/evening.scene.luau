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
	for _, line in { "budling", "inklet" } do
		Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
	end
	local function spot(x, z)
		return Home:Spot(p, x, z)
	end
	local function look(from, at, fov)
		local fx, fz = spot(from[1], from[3])
		local tx, tz = spot(at[1], at[3])
		local ground = real.Land:Height(tx, tz)
		s:Camera(
			CFrame.lookAt(Vector3.new(fx, ground + from[2], fz), Vector3.new(tx, ground + at[2], tz)),
			fov or 55
		)
	end
	local names = { "toon/work_thought", "toon/work_oven", "toon/work_mill", "toon/work_garden" }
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
	print("as a hill", Big:SetSize(p, Friends:Key(p, mama), 3))
	s:Step(3)
	look({ 60, 40, 190 }, { 0, 60, -20 }, 60)
	s:Step(1)
	s:Shot("Mama as a hill, and the thought above her has a door")
	-- Good night. The hours pass, and the light is in the cake now.
	h:Section(p, "Work").at -= 9 * 3600
	h:Advance(21)
	s:Step(3)
	look({ 60, 40, 190 }, { 0, 45, -20 }, 60)
	s:Step(1)
	s:Shot("in the morning")
	local _, cake = Home:Find(p, "made_cake")
	print("cake", cake and cake.size, "she", Big:Size(Friends:Key(p, mama)))
	if cake then
		look({ cake.x + 20, 118, cake.z + 60 }, { cake.x, 98, cake.z }, 50)
		s:Step(1)
		s:Shot("and who sleeps on top")
	end
end
