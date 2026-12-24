-- What the later places make, beside the hero. python tools/shot.py made_more/more --strip 2 --size 1136x640
-- Where each moving part sits on its body (the recipes say it too): the chest's lid is shown a little open, the envelope
-- has the same wing twice, the second one turned half round.
local TOPS = {
	dinnerbell = { CFrame.new(0, 4.5, 0) },
	chest = { CFrame.new(0, 3.75, -2.1) * CFrame.Angles(math.rad(-30), 0, 0) },
	invitation = {
		CFrame.new(1.2, 1.2, -0.08),
		CFrame.new(-1.2, 1.2, -0.08) * CFrame.Angles(0, math.pi, 0),
	},
}

return function(s)
	local Works = require(game:GetService("ReplicatedStorage").Content.Works)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(600, 2, 600), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	s:Avatar(CFrame.new(0, 3, 4) * CFrame.Angles(0, math.pi, 0))
	for _, place in { "dye", "tower", "post" } do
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
				local at = CFrame.new(side * (if from == 0 then 2.8 else 7.4), 0, 0)
					* CFrame.Angles(0, -side * 0.2, 0)
				local id = Works.At[place][size].id
				local name = "toon/made_" .. id
				put(name, at)
				for _, hinge in TOPS[id] or {} do
					put(name .. "_top", at * hinge)
				end
			end
			Kit:Ready(names, 90)
			local far = if from == 0 then 13 else 31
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
