-- What visitors think of, side by side: a ride on his back, and three lands to sleep in. Can one read it?
-- python tools/shot.py village/thoughts --size 1136x640
return function(s)
	local c = s:Play({ systems = {}, clients = { "folk", "village" } })
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local middle = Vector3.new(0, 60, 600)
	c.character:PivotTo(CFrame.new(0, 3, 900))
	for index, name in { "umble_up", "umble_toon", "umble_plush", "umble_jelly" } do
		local at = CFrame.new(middle + Vector3.new((index - 2.5) * 9.4, 0, 0))
		s.Core.World.Kit:Put("village/thought", at, {})
		s.Core.World.Kit:Put("village/" .. name, at * CFrame.new(-1.25, -1.75, 0.9), { scale = 0.72 })
	end
	s.Core.World.Kit:Ready(nil, 60)
	s:Step(1 / 30)
	s:Camera(CFrame.lookAt(middle + Vector3.new(0, 1, 32), middle), 46)
	s:Shot("four thoughts")

	-- The real cloud, with somebody who stands ten studs from the lens, under the button of the team: small, round, beside the button.
	local scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Thought = c:require(scripts.Village.World.Thought)
	local ctx = setmetatable({
		Get = function(_, name)
			return c.kernel:Get(name)
		end,
	}, { __index = c.kernel.Core })
	local folder = c.Instance.new("Folder")
	folder.Parent = c.world.workspace
	local lens = CFrame.lookAt(Vector3.new(0, 70, 1200), Vector3.new(0, 69, 1100))
	s:Camera(lens, 60)
	for _, view in
		{
			{ -4.6, 2.2, -9, "ten studs from the lens" },
			{ 1, -1, -30, "thirty studs" },
			{ 6, -4, -90, "ninety studs" },
		}
	do
		local thought = Thought.new(
			ctx,
			folder,
			{ recipe = "toon/sunflower", thing = 1, body = 0.42, doll = { line = "budling", stuff = "ink" } }
		)
		for _ = 1, 40 do
			thought:Step(1 / 20, (lens * CFrame.new(view[1], view[2], view[3])).Position, 0)
			s:Step(1 / 20)
		end
		s.Core.World.Kit:Ready(nil, 30)
		s:Shot(view[4])
		thought:Destroy()
	end
end
