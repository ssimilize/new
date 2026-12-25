-- The letter of the prompt beside the numbers of the sizes, and a page nobody has painted yet:
-- python labs/hud/dry.py unpainted --size 844x390 --strip 3
return function(s)
	s:Play({ systems = {}, clients = { "hud" }, touch = false }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit = Hud.Kit
		Kit.Loom.Share = 5
		Hud:Put("ladder", function(info)
			return Kit.Ladder({ Line = "staticat", Size = 1, Free = 5, Centre = info.centre })
		end)
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
		c.localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(0, 3, 4)
		for n, x in { 14, 18 } do
			local off =
				Hud:Offer("bowl", { icon = "bowl", x = x, y = -4, z = 0, reach = 60, fn = function() end })
			s:Step(1.6)
			s:Shot("prompt_" .. n)
			off()
			s:Step(0.6)
		end
		s:Step(1)
		Kit.Loom.step = function() end -- a slow phone: nothing is painted yet
		c.kernel.Router:Open("Hud.Settings")
		s:Step(0.7)
		s:Shot("page")
	end)
end
