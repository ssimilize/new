--[[
	The square in the week of each rule that ring has built: the sign on the posts, and the board in the middle that acts it out.
	  python tools/shot.py folk/folk_rules --strip 4 --size 568x320 --limit 900
]]
return function(s)
	local c = s:Play({ systems = {}, clients = { "hud", "folk" } })
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local at = Vector3.new(0, 0, 600)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(400, 1, 400)
	ground.Position = at - Vector3.new(0, 0.5, 0)
	ground.Color = c.globals.Color3.fromRGB(116, 219, 76)
	ground.Material = c.globals.Enum.Material.Grass
	ground.Parent = s.workspace
	c.character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 34)))
	local me = s.game:GetService("Players").LocalPlayer
	local shared = s.game:GetService("ReplicatedStorage")
	local Laws = c:require(shared.Systems.Ring.Laws)
	local Turns = c:require(shared.Systems.Folk.Turns)
	local Lanterns = c:require(me.PlayerScripts.Systems.Folk.World.Lanterns)
	-- What a system gets as its ctx, for somebody who stands outside of one.
	local ctx = setmetatable({
		Get = function(_, name)
			return c.kernel:Get(name)
		end,
	}, { __index = c.kernel.Core })
	local ring = Lanterns.new(ctx, "toon", at.X, at.Z)
	s.Core.World.Kit:Ready(nil, 60)
	s:Camera(CFrame.lookAt(at + Vector3.new(6, 12, 44), at + Vector3.new(0, 5, 0)), 60)
	for n in Turns.List do
		if Turns.cup(n) and Laws.ByCup[Turns.cup(n)] then
			ring:Turn(n, true)
			for _ = 1, 40 do
				ring:Step(1 / 30)
				s:Step(1 / 30)
			end
			s:Shot("rule " .. n)
		end
	end
end
