--[[
	What comes onto a shell from outside: the ten patterns of the weather and the three cracks, each on another world's egg.
	  python tools/shot.py eggs_marks --size 1136x640
]]
return function(s)
	local WORLDS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon", "toon" }
	local COATS =
		{ "thunder", "frost", "rainbow", "golden", "shadow", "candy", "comet", "aurora", "ember", "prism" }
	local Coats = require(game:GetService("ReplicatedStorage").Content.Coats)
	local Kit = s.Core.World.Kit
	local UP = CFrame.new(0, 400, 0)
	s.Core.Stage.World("toon", 0)
	local function place(index: number): CFrame
		return UP
			* CFrame.new(((index - 1) % 5 - 2) * 4.6, if index > 5 then -5.6 else 0, 0)
			* CFrame.Angles(0, 0.2, 0)
	end
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	local names = {}
	for index, coat in COATS do
		local colour
		for _, row in Coats.List do
			if row.id == coat then
				colour = Color3.new(1, 1, 1):Lerp(row.colour, 0.45)
			end
		end
		local shell = WORLDS[index] .. "/egg"
		Kit:Put(shell, place(index), { parent = folder, colour = colour })
		Kit:Put("toon/egg_" .. coat, place(index), {
			parent = folder,
			scale = ({ clay = 1.06, fluff = 1.09, painted = 1.05 })[WORLDS[index]] or 1.01,
		})
		table.insert(names, shell)
		table.insert(names, "toon/egg_" .. coat)
	end
	Kit:Ready(names, 60)
	s:Camera(UP * CFrame.lookAt(Vector3.new(0, 0.5, 25), Vector3.new(0, -2.6, 0)), 30)
	s:Step(0.1)
	s:Shot("coats")
	folder:ClearAllChildren()
	for index = 1, 10 do
		local crack = "toon/egg_crack" .. (index - 1) % 3 + 1
		Kit:Put(WORLDS[index] .. "/egg", place(index), { parent = folder })
		Kit:Put(crack, place(index), {
			parent = folder,
			scale = ({ clay = 1.06, fluff = 1.09, painted = 1.05 })[WORLDS[index]] or 1.01,
		})
		if (index - 1) % 3 == 2 then
			Kit:Put("toon/egg_rays", place(index), { parent = folder })
		end
	end
	Kit:Ready({ "toon/egg_crack1", "toon/egg_crack2", "toon/egg_crack3", "toon/egg_rays" }, 60)
	s:Step(0.1)
	s:Shot("cracks")
end
