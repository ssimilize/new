-- The poster of the Robot Hangar: a robot as high as a church gives a fist bump to somebody who flies past, and a chick drives him.
-- One look must say it, at 256 pixels too. python tools/shot.py world_mecha/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_mecha", "hero" } }, function() end)
	local Mecha = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldMecha
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("mecha", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 14.8, latitude = 33 }, 0)
	Kit:Ready(Kit:Names("mecha"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(-44), 0)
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
			"mecha/" .. name,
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

	local Robot = out:require(Mecha.Robot)
	local robot = Robot.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 1.9)
	Robot.Pose(robot, upright(37, -50, -190) * turn(-4, -14, -5), {
		look = "awake",
		jaw = 0.9,
		jets = 1,
		chest = turn(-6, 10, 0),
		head = turn(-4, 6, 6),
		left = { lift = 1.3, out = 0.16, bend = 0.12 },
		right = { lift = -0.35, out = 0.75, bend = 1.2 },
		legs = { { lift = 0.5, bend = 0.9 }, { lift = -0.1, bend = 0.5 } },
		wings = 0.5,
	})

	-- The base, the mother ship, and eggs that want to come along.
	put("tower", -150, -150, -360, 1.1, turn(0, 24, 0))
	put("hen", 186, 128, -420, 0.9, turn(0, -34, 0))
	for _, q in { { -22, -58, -104, 14, 30 }, { -52, -44, -150, 26, 18 }, { 6, -84, -150, -10, 36 } } do
		put("egg", q[1], q[2], q[3], 1.2, turn(-20, q[4], -q[5]))
	end

	-- What one does here: up through the rings, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero as a pilot: coral, white and petrol.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0x2A3E8E,
		tip = 0x4FD6E8,
		main = 0xFF6238,
		second = 0xF7F6F2,
		accent = 0x12879A,
		metal = 0xFFC22E,
		glow = 0x86FFE6,
	}
	look.face = { eye = 0x1C86C8, eye2 = 0xBFF4FF, brow = 0x22307A, lash = 0x1C2145, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi + 0.32, 0))
	hero:Pose("hop")
	hero:Face("open") -- she has eyes for him alone
	hero:LookAt(upright(37, 30, -190).Position)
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
