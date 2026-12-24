-- The fire of somebody who has gone home: her three by day, when I come, at night, and after a good ring.
return function(s)
	local c = s:Play({ systems = {}, clients = { "folk" } })
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local at = Vector3.new(0, 0, 600)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(400, 1, 400)
	ground.Position = at - Vector3.new(0, 0.45, 0)
	ground.Color = c.globals.Color3.fromRGB(116, 219, 76)
	ground.Parent = s.workspace
	c.character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 160)))
	local World = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Folk.World
	local Fire = c:require(World.Fire)
	local ctx = c.kernel.Core
	local me = s.game:GetService("Players").LocalPlayer
	local fake = setmetatable({
		Player = me,
		Get = function()
			return nil
		end,
		Now = function()
			return 0
		end,
	}, { __index = ctx })
	local hour = 12
	local land = {
		Hour = function()
			return hour
		end,
		Height = function()
			return at.Y
		end,
	}
	fake.Get = function(_, name)
		return if name == "Land" then land else nil
	end
	local row = {
		x = at.X,
		z = at.Z,
		turn = 0,
		day = 1,
		coat = "candy",
		team = {
			{ line = "budling", stuff = "ink", coat = "golden" },
			{ line = "jellow", stuff = "jelly" },
			{ line = "staticat", stuff = "clay" },
		},
	}
	local fire = Fire.new(fake, row)
	fire:Jar(true)
	s.Core.World.Kit:Ready(nil, 60)
	local far = Vector3.new(at.X, at.Y, at.Z + 200)
	local function on(seconds, feet)
		for _ = 1, math.ceil(seconds * 30) do
			fire:Step(1 / 30, feet)
			s:Step(1 / 30)
		end
	end
	local function look(x, y, z, away)
		local eye = at + Vector3.new(x, y, z)
		s:Camera(CFrame.lookAt(eye + Vector3.new(away * 0.25, away * 0.36, away), eye), 46)
	end
	look(0, 3, -4, 34)
	on(6, far)
	s:Shot("a camp by day")
	on(2, at + Vector3.new(4, 0, 12))
	s:Shot("somebody comes")
	hour = 23
	look(0, 3, 0, 20)
	on(3, far)
	s:Shot("night")
	fire:Won(true)
	on(0.8, far)
	s:Shot("a good ring")
	hour = 15
	row = table.clone(row)
	row.team = {
		{ line = "cindlet", stuff = "ink" },
		{ line = "bubblin", stuff = "jelly" },
		{ line = "budling", stuff = "plush" },
	}
	fire:Row(row)
	fire:Count(4)
	on(2.2, at + Vector3.new(4, 0, 12))
	s:Shot("they pack up")
	on(2.4, at + Vector3.new(4, 0, 12))
	s:Shot("the next ones, the fourth in a row")
end
