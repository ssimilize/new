--[[
	Everybody of the folk, standing, laughing, ducking, running; the three knots.
	  python tools/shot.py folk_cast --strip 2 --size 1136x640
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
	local bodies = {}
	local eye = at + Vector3.new(0, 7, 21)
	for index, id in { "honk", "nib", "baa", "bean" } do
		local body = Body.new(c.kernel.Core, s.workspace, Looks[id])
		body:Place(
			CFrame.new(at + Vector3.new((index - 2.5) * 6.4 + (if index > 2 then 2.4 else 0), 0, 0))
				* CFrame.Angles(0, math.pi, 0)
		)
		body:Look(eye)
		bodies[id] = body
	end
	bodies.nib:Carry(1)
	bodies.nib:Knot(1)
	s.Core.World.Kit:Ready(nil, 60)
	local function on(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			for _, body in bodies do
				body:Step(1 / 30)
			end
			s:Step(1 / 30)
		end
	end
	s:Camera(CFrame.lookAt(at + Vector3.new(0, 7.5, 23), at + Vector3.new(0, 4.2, 0)), 46)
	on(1.5)
	s:Shot("the folk of Toon")
	bodies.honk:Mood("duck")
	bodies.nib:Carry(0)
	bodies.nib:Knot(3)
	bodies.nib:Wriggle(1)
	bodies.nib:Mood("laugh")
	bodies.baa:Mood("wave")
	bodies.bean:Mood("sulk")
	on(0.8)
	s:Shot("duck, laugh, wave, sulk")
	bodies.honk:Mood("puff")
	bodies.nib:Carry(1)
	bodies.nib:Knot(2)
	bodies.nib:Mood("calm")
	bodies.baa:Mood("sit")
	bodies.bean:Mood("cheer")
	bodies.nib:Go(14)
	bodies.honk:Go(9)
	bodies.nib:Look(nil)
	s:Camera(CFrame.lookAt(at + Vector3.new(-15, 6, 17), at + Vector3.new(-1, 4, 0)), 44)
	on(0.9)
	s:Shot("run, sit, cheer")
	s:Camera(CFrame.lookAt(at + Vector3.new(-3.2, 6, 12), at + Vector3.new(-3.2, 4, 0)), 40)
	bodies.nib:Go(0)
	bodies.nib:Look(at + Vector3.new(-3.2, 6, 12))
	on(1)
	s:Shot("Nib")
end
