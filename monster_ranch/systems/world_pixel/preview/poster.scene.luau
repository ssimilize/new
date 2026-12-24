-- The poster of Pixel Land: the final boss stands on his castle and cries for joy because somebody has really come; a real thumb reaches in.
-- One look must say it, at 256 pixels too. python tools/shot.py world_pixel/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_pixel", "hero" } }, function() end)
	local Pixel = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldPixel
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("pixel", 0)
	Kit:Ready(Kit:Names("pixel"), 60)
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
			"pixel/" .. name,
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

	local Boss = out:require(Pixel.Boss)
	local boss = Boss.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 2)
	local foot = upright(36, -66, -196) * turn(-3, -11, 2)
	Boss.Pose(boss, foot, { look = "joy", hop = 0, left = { 27, 30 }, right = { 27, 27 } })
	Kit:Put("pixel/castle", foot * CFrame.new(0, -65 * 1.7, 0), { scale = 1.7, shadow = false })
	Kit:Put("pixel/hearts", foot * CFrame.new(0, 122, 20) * turn(0, 0, 3), { scale = 1.9, shadow = false })

	-- Who else is glad, and what comes from outside.
	put("slime", 70, -52, -104, 1.5, turn(0, -16, 0))
	put("bat", -52, -8, -190, 1.9, turn(0, 18, 0))
	put("platform", -124, -78, -300, 1.6, turn(0, 24, 0))
	put("cloud", -110, 78, -360, 2.6, turn(0, 14, 0))
	put("heart", 4, 74, -150, 1.9, turn(0, 8, -12))
	put("heart", 96, 18, -140, 1.3, turn(0, -14, 14))

	-- What one does here: up through the rings, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero in the colours of the first cartridge: red, white and blue-green.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFFD23C,
		tip = 0xFF8A3C,
		main = 0xF23C4E,
		second = 0xFFF4DE,
		accent = 0x1E5AD0,
		metal = 0xFFC22E,
		glow = 0x9FF4E6,
	}
	look.face = { eye = 0x1E9A98, eye2 = 0xC8FFF4, brow = 0xB04A1E, lash = 0x35203F, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi - 0.25, 0))
	hero:Pose("hop")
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
