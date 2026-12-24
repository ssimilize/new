-- What the places make, beside the hero. python tools/shot.py made/made --strip 2 --size 1136x640
return function(s)
	local Works = require(game:GetService("ReplicatedStorage").Content.Works)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(600, 2, 600), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	s:Avatar(CFrame.new(0, 3, 4) * CFrame.Angles(0, math.pi, 0))
	local Places = require(game:GetService("ReplicatedStorage").Systems.Work.Places)
	for _, place in { "garden", "mill", "oven", "fetch", "press" } do
		for from = 0, 2, 2 do -- the small ones, then the great ones
			local made, names = {}, {}
			local function put(name, at)
				if Kit:Has(name) then
					table.insert(made, Kit:Put(name, at))
					table.insert(names, name)
				end
			end
			for size = from, from + 1 do
				local side = if size == from then -1 else 1
				local at = CFrame.new(side * (if from == 0 then 2.8 else 6.6), 0, 0)
					* CFrame.Angles(0, -side * 0.2, 0)
				for _, part in Places.picture(Works.At[place][size].id) do
					put(part.recipe, at * part.at)
				end
			end
			Kit:Ready(names, 90)
			local far = if from == 0 then 13 else 27
			s:Camera(
				CFrame.lookAt(
					Vector3.new(0, far * 0.36, far),
					Vector3.new(0, if from == 0 then 1.8 else 4.4, 0)
				),
				42
			)
			s:Step(0.2)
			s:Shot(place .. if from == 0 then ": kitten and horse" else ": house and hill")
			for _, thing in made do
				Kit:Drop(thing)
			end
		end
	end
end
