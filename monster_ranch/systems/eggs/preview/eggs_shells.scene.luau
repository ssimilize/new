--[[
	Eggs:New: nine worlds, four sizes beside a player, the bands of the odds, weather on the shell, cracks.
	  python tools/shot.py eggs_shells --strip 3 --size 1136x640
]]
return function(s)
	local c = s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } })
	local Eggs = c.kernel:Get("Eggs")
	local Kit = s.Core.World.Kit
	local look = c.globals.CFrame.lookAt
	local UP = CFrame.new(0, 400, 0)
	c.kernel.Core.UI.Hud:Mode("off")
	local names = {}
	for _, name in Kit:Names() do
		if string.find(name, "/egg") then
			table.insert(names, name)
		end
	end
	Kit:Ready(names, 60)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(80, 1, 60)
	ground.CFrame = UP * CFrame.new(0, -0.5, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace

	local eggs = {}
	local function clear()
		for _, egg in eggs do
			egg:Destroy()
		end
		table.clear(eggs)
	end
	local function put(nest: number, size: number, x: number, z: number)
		local egg = Eggs:Make(nest, size)
		egg:Place(UP * CFrame.new(x, egg.Studs / 2, z) * CFrame.Angles(0, 0.15, 0))
		table.insert(eggs, egg)
		return egg
	end
	local function nine()
		for nest = 1, 9 do
			local front = nest > 5
			put(nest, 4, if front then (nest - 7.5) * 4.6 else (nest - 3) * 4.6, if front then 5.5 else -2.5)
		end
	end

	-- Every world, giant, with a player for size.
	s:Avatar(UP * CFrame.new(-11.4, 3, 4) * CFrame.Angles(0, math.pi - 0.4, 0))
	nine()
	s:Camera(UP * look(Vector3.new(0, 13, 25), Vector3.new(0, 1.2, 1)), 34)
	s:Step(1.3)
	s:Shot("nine")
	s:Step(0.35)
	s:Shot("nine_later")
	for index, egg in eggs do
		egg:Odds(0)
		egg:Odds(index - 1)
	end
	s:Step(0.12)
	s:Shot("bands_flare")
	s:Step(0.9)
	s:Shot("bands")
	clear()

	-- Four sizes.
	for size = 1, 4 do
		put(size * 2 - 1, size, size * 3.4 - 9, 0):Odds(0)
	end
	s:Avatar(UP * CFrame.new(-8.6, 3, 1) * CFrame.Angles(0, math.pi - 0.3, 0))
	s:Camera(UP * look(Vector3.new(0, 4.5, 15), Vector3.new(-0.6, 1.7, 0)), 40)
	s:Step(0.6)
	s:Shot("sizes")
	clear()

	-- Weather running over the shell, then for good.
	nine()
	local coats = { "thunder", "frost", "rainbow", "golden", "shadow", "candy", "comet", "aurora", "prism" }
	for index, egg in eggs do
		egg:Charge(coats[index])
	end
	s:Camera(UP * look(Vector3.new(0, 13, 25), Vector3.new(0, 1.2, 1)), 34)
	s:Step(0.25)
	s:Shot("charge")
	s:Step(1.2)
	s:Shot("charged")
	clear()
	nine()
	for index, egg in eggs do
		egg:Crack((index - 1) % 3 + 1)
	end
	s:Step(0.3)
	s:Shot("cracks")
	clear()
	s:Camera(UP * look(Vector3.new(0, 4.5, 15), Vector3.new(-0.6, 1.7, 0)), 40)
end
