--[[
	The shop of the folk: Chester in his suitcase, the hand of foam that says how many pieces she may still take, and the wave
	that means "on Saturday".
	  python tools/shot.py folk/folk_shop --strip 2 --size 1136x640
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
	c.character:PivotTo(c.globals.CFrame.new(at + Vector3.new(0, 3, 60)))
	local Kit = s.Core.World.Kit
	Kit:Put("folk/shop", CFrame.new(at), { parent = s.workspace, shadow = true })
	local Folk = c.kernel:Get("Folk")
	local body = Folk:Body(s.workspace, "chester")
	body:Place(CFrame.new(at + Vector3.new(-4.6, 0.5, 1.4)) * CFrame.Angles(0, math.pi - 0.35, 0))
	body:Look(at + Vector3.new(0, 7, 24))
	Kit:Ready(nil, 60)
	local function on(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			body:Step(1 / 30)
			s:Step(1 / 30)
		end
	end
	s:Camera(CFrame.lookAt(at + Vector3.new(6, 9, 27), at + Vector3.new(0, 6, 0)), 48)
	body:Hold("folk/many_3")
	body:Mood("show")
	on(1.2)
	s:Shot("three may be taken")
	s:Camera(CFrame.lookAt(at + Vector3.new(-3, 6.4, 15), at + Vector3.new(-3.6, 5.2, 1.4)), 42)
	body:Hold("folk/many_1")
	on(0.8)
	s:Shot("one is left")
	body:Hold(nil)
	body:Mood("wave")
	on(0.8)
	s:Shot("on Saturday again")
	s:Camera(CFrame.lookAt(at + Vector3.new(-16, 7, 10), at + Vector3.new(-2, 5, 0)), 46)
	body:Mood("laugh")
	on(0.6)
	s:Shot("from the side")
end
