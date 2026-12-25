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
		local remove = Hud:Put("tray", function()
			local list = {}
			for n, icon in { "bag", "gift", "home" } do
				list[n] = Kit.Card({
					Name = "Card" .. n,
					Size = UDim2.fromOffset(66, 66),
					LayoutOrder = n,
					Kind = if n == 2 then "main" else nil,
					Badge = if n == 3 then "12" else nil,
					Children = {
						Kit.Icon(icon, {
							Size = 34,
							On = if n == 2 then "main" else "page",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.45),
						}),
					},
				})
			end
			return s.Core.UI.Row({ Gap = 8, Children = list })
		end)
		s:Step(1.6)
		s:Shot("cards")
		remove()
		s:Step(1)
		Kit.Loom.step = function() end -- a slow phone: nothing is painted yet
		c.kernel.Router:Open("Hud.Settings")
		s:Step(0.7)
		s:Shot("page")
	end)
end
