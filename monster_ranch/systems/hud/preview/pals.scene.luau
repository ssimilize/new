-- A friend calls from far away, one answers, one has come: the three cards. python labs/hud/dry.py pals --size 568x320 --strip 3
-- The photographer has no pictures of Roblox players: everybody wears the oldest face there is, on a colour of her own.
local function faces(c)
	for _, one in c.playerGui:GetDescendants() do
		local user = one:IsA("GuiObject")
			and one.ClassName:find("Image")
			and string.match(one.Image, "id=(%d+)")
		if user then
			one.Image = "rbxasset://textures/face.png"
			one.BackgroundColor3 = Color3.fromHSV(tonumber(user) * 0.37 % 1, 0.35, 1)
		end
	end
end

return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, player)
		local Hud = c.kernel:Get("Hud")
		Hud.Kit.Loom.Share = 5
		Hud.Where = function()
			return Vector3.new(120, 0, 200)
		end
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
		c.kernel.Store:ApplyPatches({
			{ "session.Hud", { pals = { u71 = { x = -420, y = 0, z = -300, why = false } } } },
		})
		s:Step(1)
		for _, one in { { "came", 9 }, { "come", 15 }, { "yes", 4 } } do
			c.kernel.Net:_tell("Hud.Pal", { user = 71, kind = one[1] })
			s:Step(1.2)
			faces(c)
			s:Shot(one[1])
			s:Step(one[2])
		end
		local _ = player
	end)
end
