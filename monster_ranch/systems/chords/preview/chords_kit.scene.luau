-- The things of chords by themselves, no land: quick.  python tools/shot.py chords_kit --strip 2 --size 1136x640
return function(s)
	local c = s:Play({ systems = {}, clients = {} })
	local Kit = s.Core.World.Kit
	local UP = CFrame.new(0, 400, 0)
	c.kernel.Core.UI.Hud:Mode("off")
	local names = {}
	for _, name in Kit:Names() do
		if string.find(name, "^chords/") or name == "odd/mirror" or name == "odd/hands" then
			table.insert(names, name)
		end
	end
	Kit:Ready(names, 60)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(500, 1, 500)
	ground.CFrame = UP * CFrame.new(0, -0.5, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	local function put(name, x, y, z, scale, colour)
		return Kit:Put("chords/" .. name, UP * CFrame.new(x, y, z), { scale = scale or 1, colour = colour })
	end
	local function shot(name, eye, at, wide)
		s:Camera(UP * c.globals.CFrame.lookAt(eye, at), wide)
		s:Step(0.3)
		s:Shot(name)
	end
	-- small ones, all about as large
	put("sash", -7.5, 1.4, 0, 1.6)
	put("cloudcap", -4.4, 0.6, 0, 2.2)
	put("twinegg", -1, 0, 0, 1.2)
	put("twinheart", 1.9, 1.5, 0, 1.6)
	put("suitcase", 5, 0, 0, 1.3)
	put("yawn", 8.6, 1.6, 0)
	shot("small", Vector3.new(0.5, 4.2, 16), Vector3.new(0.5, 1.4, 0), 42)
	put("camp", -13, 0, 60)
	put("puddle", 0, 0.1, 60, 1.3)
	put("molehill", 11, 0, 60, 1.4)
	shot("camp, puddle, molehill", Vector3.new(0, 11, 86), Vector3.new(0, 2, 60), 46)
	put("stage", 0, 0, -120)
	for n = 1, 3 do
		put(
			"cushion",
			-14 + n * 7,
			1.3,
			-112 + (n % 2) * 4,
			0.7,
			Color3.fromRGB(111 + 40 * n, 211, 242 - 50 * n)
		)
	end
	put("cushion4", 0, 1.3, -126)
	put("note0", -17, 0, -96)
	put("note3", 17, 0, -96)
	shot("stage and signs", Vector3.new(0, 24, -58), Vector3.new(0, 5, -114), 48)
	put("twinnest", 0, 0, -200)
	put("twinegg", 0, 1, -200, 6)
	put("twingate1", -32, 0, -204)
	put("twingate3", 32, 0, -204)
	shot("nest and gates", Vector3.new(0, 26, -130), Vector3.new(0, 11, -202), 52)
	-- two of odd, slimmed the same evening
	Kit:Put("odd/mirror", UP * CFrame.new(-2, 1, -300), { scale = 2 })
	Kit:Put("odd/hands", UP * CFrame.new(3.5, 1.5, -300), { scale = 2.4 })
	shot("mirror and hands", Vector3.new(0.6, 4.6, -289), Vector3.new(0.6, 2.4, -300), 46)
	put("twinnest", 0, 0, -400)
	shot("the nest", Vector3.new(0, 17, -372), Vector3.new(0, 1.5, -400), 50)
end
