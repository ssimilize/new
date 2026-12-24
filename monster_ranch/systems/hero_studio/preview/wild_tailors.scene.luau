-- The tailors of the first three lands, each before his shop, and close by.
-- python tools/shot.py hero_studio/wild_tailors --strip 2 --size 568x320
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Tailors = require(replicated.Systems.HeroStudio.Tailors)
	local c = s:Play({ systems = {}, clients = { "folk" } })
	c.kernel.Core.UI.Hud:Mode("off")
	local Body = c:require(c.localPlayer.PlayerScripts.Systems.Folk.World.Body)
	local Kit = s.Core.World.Kit
	local at = Vector3.new(0, 0, 900)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size = true, Vector3.new(900, 2, 900)
	ground.Position = at - Vector3.new(0, 1.25, 0)
	ground.Material = Enum.Material.SmoothPlastic
	ground.Parent = workspace
	c.character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 60)))
	local place = CFrame.new(at)
	for _, land in { { "jelly", "FFD9E6" }, { "plush", "9ADBC0" }, { "toon", "7FCF62" } } do
		local row = Tailors.ById[land[1]]
		ground.Color = Color3.fromHex(land[2])
		s.Core.Stage.Light:Look(land[1], 0)
		local things = {
			Kit:Put(row.things.shop, place, { parent = workspace }),
			Kit:Put(row.things.roof, place, { parent = workspace, shadow = true }),
		}
		for _, x in { -5.2, 0, 5.2 } do
			local z = if x == 0 then -5.2 else -2.4
			table.insert(
				things,
				Kit:Put(row.things.spool, place * CFrame.new(x, 0.3, z), { parent = workspace })
			)
		end
		local body = Body.new(s.Core, workspace, row.look)
		body:Place(place * CFrame.new(-5.6, 0.3, 4) * CFrame.Angles(0, math.rad(208), 0))
		local eye = at + Vector3.new(4, 7, 26)
		body:Look(eye)
		body:Mood("wave")
		Kit:Ready(nil, 60)
		for _ = 1, 40 do
			body:Step(1 / 30)
			s:Step(1 / 30)
		end
		s:Camera(CFrame.lookAt(at + Vector3.new(13, 9, 40), at + Vector3.new(0, 8.4, 0)), 42)
		s:Step(0.1)
		s:Shot(land[1] .. ": the shop")
		s:Camera(CFrame.lookAt(at + Vector3.new(1, 6.4, 18), at + Vector3.new(-4.4, 4.6, 4)), 42)
		s:Step(0.1)
		s:Shot(land[1] .. ": the tailor")
		body:Destroy()
		for _, thing in things do
			Kit:Drop(thing)
		end
	end
end
