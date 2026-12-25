-- What the one dark hole says (an egg, the book, the giant's lamp, a sash), then the light that shows the way to a goal
-- behind her, to her left and to her right; then the ladder as it rests at home.
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit, Live = Hud.Kit, s.Packages.Live
		Kit.Loom.Share = 5
		local size, free = Live.Value(2), Live.Value(4) -- seven lights, a hill wants eight
		Hud:Put("ladder", function(info)
			return Kit.Ladder({
				Line = "dawnling",
				Size = size,
				Free = free,
				Centre = info.centre,
				Tap = size,
			})
		end)
		Hud:Put("team", function()
			return Kit.Team({
				Rows = function()
					return {
						{ id = "a", line = "dawnling", size = 2 },
						{ id = "b", line = "bubblin", size = 0 },
						{ id = "c", line = "cometkit", size = 0 },
					}
				end,
			})
		end)
		local function go(seconds)
			for _ = 1, math.floor(seconds * 60 + 0.5) do
				s:Step(1 / 60)
			end
		end
		go(1.6)
		for _, icon in { "egg", "book", "flame", "crown" } do
			Kit.Fits({ icon = icon, pool = 7 })
			go(0.7)
			s:Shot("seven and one hole, " .. icon)
		end
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.new(0, 14, 34) * CFrame.Angles(0.12, 0, 0)
		for _, row in { { "behind", 0, 120 }, { "left", -400, -20 }, { "right", 400, -20 } } do
			Hud:Goal(nil)
			Hud:Goal({ x = row[2], y = 0, z = row[3] })
			go(1.2)
			s:Shot("the goal is " .. row[1])
		end
		-- At home, after eight quiet seconds: only the body she is.
		Hud:Goal(nil)
		Kit.Fits(nil)
		c.kernel._systems.Home = {
			state = "ready",
			module = {
				Where = function()
					return c.localPlayer.Character.HumanoidRootPart.Position
				end,
			},
		}
		go(10)
		s:Shot("at home, quiet")
	end)
end
