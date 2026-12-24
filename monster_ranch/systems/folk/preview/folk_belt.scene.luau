--[[
	The rule of the week: twelve patches, the lanterns and the champions that wear it, and the belt with one, five and all twelve.
	  python tools/shot.py folk/folk_belt --strip 3 --size 1136x640
]]
return function(s)
	local c = s:Play({
		systems = { "bag", "worlds", "pets", "decor", "flight", "seesaw", "ranch", "eggs", "hero_studio" },
		clients = { "folk", "hero", "hero_studio" },
	})
	c.kernel.Core.UI.Hud:Mode("off")
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local at = Vector3.new(0, 0, 600)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(500, 1, 500)
	ground.Position = at - Vector3.new(0, 0.5, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	c.character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 0)))
	local me = s.game:GetService("Players").LocalPlayer
	local World = me.PlayerScripts.Systems.Folk.World
	local Belt, Body, Lanterns = c:require(World.Belt), c:require(World.Body), c:require(World.Lanterns)
	local Looks = c:require(s.game:GetService("ReplicatedStorage").Systems.Folk.Looks)
	local worn = {}
	local fake = setmetatable({
		Player = me,
		Store = {
			Get = function()
				return { ["u" .. me.UserId] = worn }
			end,
		},
		Get = function(_, name)
			return if name == "Hero" then c.kernel:Get("Hero") else nil
		end,
		Now = function()
			return 0
		end,
	}, { __index = c.kernel.Core })
	for _ = 1, 120 do
		local hero = c.kernel:Get("Hero"):Mine()
		if hero and hero:Ready() then
			break
		end
		s:Step(0.25)
	end
	local belts = Belt.new(fake)
	local ring = Lanterns.new(fake, "toon", at.X + 120, at.Z)
	ring:Turn(9, true)
	local bodies = {}
	for index, who in { "honk", "baa", "bean", "hold", "darn", "thimble", "moo", "custard", "octavio" } do
		local body = Body.new(c.kernel.Core, s.workspace, Looks[who])
		body:Place(CFrame.new(at + Vector3.new(-160 + index * 6.6, 0, 0)) * CFrame.Angles(0, math.pi, 0))
		body:Pin("folk/patch_" .. ({ 7, 9, 10 })[index % 3 + 1])
		bodies[index] = body
	end
	for n = 1, 12 do
		s.Core.World.Kit:Put(
			"folk/patch_" .. n,
			CFrame.new(at + Vector3.new(((n - 1) % 6 - 2.5) * 2.4, 4.4 - (n - 1) // 6 * 2.4, 60)),
			{}
		)
	end
	local function on(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			belts:Step(1 / 30)
			ring:Step(1 / 30)
			for _, body in bodies do
				body:Step(1 / 30)
			end
			s:Step(1 / 30)
		end
	end
	local function look(x, y, z, dx, dy, far, wide)
		local point = at + Vector3.new(x, y, z)
		s:Camera(CFrame.lookAt(point + Vector3.new(dx, dy, far), point), wide or 46)
	end
	on(0.2)
	s.Core.World.Kit:Ready(nil, 60)
	look(0, 3.2, 60, 0, 0, 11)
	on(0.4)
	s:Shot("the twelve")
	look(120, 4, 0, 0, 13, 48)
	on(1)
	s:Shot("the lanterns this week")
	look(-127, 4.4, 0, 0, 3, 38)
	on(1)
	s:Shot("the champions wear it")
	local hero = c.kernel:Get("Hero"):Mine():Feet().Position - at
	for _, list in { { 9 }, { 7, 9, 10, 1, 5 }, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 } } do
		worn = list
		look(hero.X, 2.6, hero.Z, 2.2, 1.2, -7, 40)
		on(0.7)
		s.Core.World.Kit:Ready(nil, 20)
		on(0.2)
		s:Shot("a belt of " .. #list .. ", from the front")
	end
	look(hero.X, 2.6, hero.Z, -2.2, 1.2, 7, 40)
	on(0.4)
	s:Shot("from behind")
	look(hero.X, 2.6, hero.Z, 6, 5, 40, 40)
	on(0.4)
	s:Shot("from across the square")
end
