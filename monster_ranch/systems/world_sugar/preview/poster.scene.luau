-- The poster of the Sugar Kingdom: a pudding who is king laughs until his cherry flies, and somebody flies past him through doughnuts.
-- One look must say it, at 256 pixels too. python tools/shot.py world_sugar/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_sugar", "hero" } }, function() end)
	local Sugar = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldSugar
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("sugar", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 13.9, latitude = 57 }, 0)
	Kit:Ready(Kit:Names("sugar"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(-4), 0)
		* CFrame.Angles(math.rad(12), 0, 0)
	local function upright(x: number, y: number, z: number): CFrame
		return CFrame.fromMatrix(
			(eye * CFrame.new(x, y, z)).Position,
			eye.XVector,
			Vector3.yAxis,
			eye.XVector:Cross(Vector3.yAxis)
		)
	end
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?): any
		return Kit:Put(
			"sugar/" .. name,
			upright(x, y, z) * (turn or CFrame.identity),
			{ scale = scale, shadow = false }
		)
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new((eye * CFrame.new(x, y, z)).Position) * eye.Rotation
	end
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end

	local King = out:require(Sugar.King)
	local king = King.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 2.35)
	King.Pose(king, upright(40, -76, -190) * turn(2, -14, 0), {
		squash = 0.97,
		lean = 0.13,
		look = "laugh",
		left = 0.75,
		right = 1.05,
		hop = 0.7,
	})
	put("tier", 40, -76 - 21.6 * 2.7, -190, 2.7, turn(0, 10, 0))

	-- His kingdom and his guard.
	put("castle", -128, -78, -330, 1.25, turn(0, 24, 0))
	put("cone", -86, -104, -200, 1.15, turn(0, 24, 0))
	put("guard", -20, -66, -128, 1.05, turn(0, 16, 6))
	put("captain", 55, -62, -112, 1.35, turn(0, -24, -5))

	-- What one does here: up through the doughnuts, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero in cherry, mint and cream.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFF8FB4,
		tip = 0xFFE08A,
		main = 0xE8304E,
		second = 0xFFF7E8,
		accent = 0x4FCFAE,
		metal = 0xFFC22E,
		glow = 0x9FF0D8,
	}
	look.face = { eye = 0x2FA98F, eye2 = 0xC8FFE8, brow = 0xB8486E, lash = 0x5A2A3E, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi + 0.32, 0))
	hero:Pose("hop")
	hero:Face("open") -- she has eyes for him alone
	hero:LookAt(upright(40, 20, -180).Position)
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(4, 10, -7)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	-- The renderer draws small shadows as grey specks: a poster has none.
	for _, one in workspace:GetDescendants() do
		if one:IsA("BasePart") then
			one.CastShadow = false
		end
	end
	s:Shot("poster")
end
