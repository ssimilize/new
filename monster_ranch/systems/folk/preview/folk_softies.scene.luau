--[[
	The champions of Plush Hills and Jelly Lagoon: standing, and in the moods that tell what they will do; and their six prizes.
	  python tools/shot.py folk/folk_softies --strip 2 --size 1136x640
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
	local eye = at + Vector3.new(0, 7, 28)
	for index, id in { "tuck", "hold", "darn", "thimble", "moo", "custard", "octavio", "drip" } do
		local body = Body.new(c.kernel.Core, s.workspace, Looks[id])
		body:Place(CFrame.new(at + Vector3.new((index - 4.5) * 5.4, 0, 0)) * CFrame.Angles(0, math.pi, 0))
		body:Look(eye)
		bodies[id] = body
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
	s:Camera(CFrame.lookAt(at + Vector3.new(0, 7.5, 32), at + Vector3.new(0, 4.4, 0)), 44)
	on(1.5)
	s:Shot("the champions of Plush and Jelly")
	bodies.hold:Mood("hug")
	bodies.darn:Mood("point")
	bodies.thimble:Mood("puff")
	bodies.moo:Mood("laugh")
	bodies.custard:Mood("duck")
	bodies.octavio:Mood("juggle")
	on(0.8)
	s:Shot("hug, point, brave, laugh, nerves, juggling")
	s:Camera(CFrame.lookAt(at + Vector3.new(-24, 9, 16), at + Vector3.new(-3, 4, 0)), 44)
	on(0.1)
	s:Shot("from the side")
	for _, body in bodies do
		body:Destroy()
	end
	bodies = {}
	local Kit = s.Core.World.Kit
	local list = {
		"plush/prize_hug",
		"plush/prize_socks",
		"plush/prize_pin",
		"jelly/prize_ring",
		"jelly/prize_pudding",
		"jelly/prize_balls",
	}
	for index, name in list do
		Kit:Put(
			name,
			CFrame.new(at + Vector3.new((index - 3.5) * 9.6, 0, 0)),
			{ parent = s.workspace, shadow = true }
		)
	end
	s:Camera(CFrame.lookAt(at + Vector3.new(0, 15, 42), at + Vector3.new(0, 3.4, 0)), 44)
	on(0.5)
	s:Shot("what they give away")
end
