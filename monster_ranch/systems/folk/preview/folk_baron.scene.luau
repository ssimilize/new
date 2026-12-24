--[[
	Baron Most on foot: in each land one part of him is far too large, and small when his problem is put right.
	  python tools/shot.py folk/folk_baron --strip 2 --size 1136x640
]]
return function(s)
	local c = s:Play({ systems = {}, clients = { "folk" } })
	c.kernel.Core.UI.Hud:Mode("off")
	local at = Vector3.new(0, 0, 600)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(300, 1, 300)
	ground.Position = at - Vector3.new(0, 0.45, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	c.character:PivotTo(c.globals.CFrame.new(at + Vector3.new(0, 3, 40)))
	local Body = c:require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Folk.World.Body)
	local Looks = c:require(s.game:GetService("ReplicatedStorage").Systems.Folk.Looks)
	local Cast = c:require(s.game:GetService("ReplicatedStorage").Systems.Folk.Cast)
	local eye = at + Vector3.new(0, 7, 24)
	local bodies = {}
	for index, land in { "toon", "plush", "jelly", "small" } do
		local body = Body.new(c.kernel.Core, s.workspace, Looks.baron)
		body:Place(CFrame.new(at + Vector3.new((index - 2.5) * 9, 0, 0)) * CFrame.Angles(0, math.pi, 0))
		body:Look(eye)
		local row = Cast.Barons[land]
		if row then
			body:Grow(row.part, row.large)
		end
		body:Mood(({ "brim", "puff", "calm", "sulk" })[index])
		bodies[index] = body
	end
	s.Core.World.Kit:Ready(nil, 60)
	local function on(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			for _, body in bodies do
				body:Step(1 / 30)
			end
			s:Step(1 / 30)
		end
	end
	s:Camera(CFrame.lookAt(at + Vector3.new(0, 9, 34), at + Vector3.new(0, 6, 0)), 46)
	on(1.5)
	s:Shot("hat, slippers, nose, and as small as he is")
	s:Camera(CFrame.lookAt(at + Vector3.new(-26, 8, 16), at + Vector3.new(-9, 5, 0)), 46)
	for _, body in bodies do
		body:Look(nil)
	end
	bodies[2]:Go(8)
	on(0.7)
	s:Shot("from the side, walking in slippers")
end
