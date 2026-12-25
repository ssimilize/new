-- Her own two hands, as one sees them when somebody small sits in them: carrying, stroking, scratching an ear, a treat, clapping.
-- python tools/shot.py hero/hands --strip 6 --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = {} })
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(600, 2, 600), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local LOOKS = {
		{ skin = 0xFFD9BE, hand = 0xFFD9BE, sleeve = 0xFF6F91, trim = 0xFFF1D6 },
		{ skin = 0x9A5B3C, hand = 0x9A5B3C, sleeve = 0x4FC3E8, trim = 0xFFE27A },
		{ skin = 0xFFD9BE, hand = 0xFFFAF0, sleeve = 0x3D4B8F, trim = 0xFF6F91 },
	}
	local SEAT = Vector3.new(0, 3.42, -4.6)
	local K = CFrame.fromMatrix(Vector3.zero, -Vector3.xAxis, -Vector3.zAxis, -Vector3.yAxis)
	local rad = math.rad
	local ALL = {
		{ pose = "cup", look = 1, line = "staticat" },
		{ pose = "stroke", look = 1, line = "staticat", at = Vector3.new(0.34, 1.02, 0.5), turn = 58 },
		{ pose = "scratch", look = 2, line = "mochibun", at = Vector3.new(0.42, 1.62, 0.28), turn = 78 },
		{ pose = "tickle", look = 3, line = "budling", at = Vector3.new(0.1, 0.5, 0.45), turn = 62 },
		{ pose = "offer", look = 2, line = "cindlet" },
		{ pose = "clap", look = 1 },
	}
	for i, one in ALL do
		local hands = Hero.Near.New({ now = true, colours = LOOKS[one.look] })
		local pet = one.line
			and s.Core.Critters.New({
				line = one.line,
				form = 1,
				size = 2,
				own = true,
				still = true,
				detail = "full",
			})
		if pet then
			local seat = SEAT + (if one.pose == "offer" then Vector3.new(0, -0.3, -1.1) else Vector3.zero)
			pet:Place(CFrame.new(seat) * CFrame.Angles(0, math.pi, 0))
			pet:Do("sit")
			pet:Mood(if one.pose == "offer" then "hungry" else "happy")
		end
		local eye = CFrame.lookAt(Vector3.new(0, 5.15, -0.45), SEAT + Vector3.new(0, 0.8, 0))
		s:Camera(eye, 50)
		local function each(dt: number)
			local bob = 0.02 * math.sin(i)
			for _, side in { -1, 1 } do
				local cup = CFrame.new(SEAT)
					* CFrame.new(side * 0.52, -0.02 + bob, 0.1)
					* CFrame.Angles(rad(8), rad(side * 24), rad(side * 10))
				if one.at and side == 1 then
					hands:Pose(1, one.pose, { pace = 0.6, press = 0.3, on = Hero.Near.Eggs(pet) })
					local touch = CFrame.new(SEAT + one.at)
						* CFrame.Angles(0, 0, rad(one.turn))
						* CFrame.Angles(rad(-10), 0, 0)
						* K
					hands:Touch(1, touch, 0.64)
				elseif one.pose == "offer" then
					hands:Pose(side, "offer")
					hands:Palm(
						side,
						cup * CFrame.new(side * 0.12, 0.05, -0.1) * CFrame.Angles(0, rad(-6 * side), 0)
					)
				elseif one.pose ~= "clap" then
					hands:Pose(side, "cup")
					hands:Palm(side, cup)
				end
			end
			if one.pose == "clap" then
				hands:Clap(CFrame.new(SEAT + Vector3.new(0, 0.5, 0.4)), 0.16, 1, 1)
			end
			hands:Step(dt)
		end
		for _ = 1, 40 do
			s:Step(1 / 30, 1 / 30)
			each(1 / 30)
		end
		s:Shot(one.pose)
		hands:Destroy()
		if pet then
			pet:Destroy()
		end
		s:Step(1 / 30)
	end
end
