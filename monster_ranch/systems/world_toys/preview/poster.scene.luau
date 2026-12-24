-- The poster of the Toy Room: a kitten as large as the room reaches for a hero who is as small as a toy. One look must say it, at 256
-- pixels too. python tools/shot.py world_toys/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_toys", "hero" } }, function() end)
	local Toys = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldToys
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toys", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 13.9, latitude = 57 }, 0)
	Kit:Ready(Kit:Names("toys"), 60)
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
			"toys/" .. name,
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
	local function toward(x: number, y: number, z: number, tx: number, ty: number, tz: number): CFrame
		local spot, goal = (eye * CFrame.new(x, y, z)).Position, (eye * CFrame.new(tx, ty, tz)).Position
		return CFrame.lookAt(spot, spot * 2 - goal)
	end

	-- The kitten: her head at the right, her paw in the air, beans to the lens.
	local Kitten = out:require(Toys.Kitten)
	local kitten = Kitten.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 2.5)
	Kitten.Pose(kitten, upright(54, -170, -250), toward(44, 14, -190, -4, 0, 0) * turn(0, 0, -7), {
		look = "big",
		meow = true,
		left = upright(4, -60, -118) * turn(-74, 17, 16), -- under her smile
	})

	-- The room.
	put("engine", 56, -67, -120, 1.25, turn(0, -42, 0))
	put("balloons", -84, 40, -190, 1.3)
	put("teddy", -84, 40 - 27 * 1.3, -188, 0.86)
	put("teddy_arm", -84 + 2.7, 40 - 27 * 1.3 + 5.2, -187, 0.86, turn(0, 0, -34))

	-- What one does here: up through the rings, star after star.
	for index, q in { { -30, -27, -80 }, { -25, 26, -92 }, { -30, 68, -140 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -26, 40, -104 }, { -28, 53, -122 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero in red, cream and sky blue.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0x5A3A6E,
		tip = 0xFF7FA8,
		main = 0x2F86E6,
		second = 0xFFF7E8,
		accent = 0xFFC22E,
		metal = 0xFFC22E,
		glow = 0x7FD8FF,
	}
	look.face = { eye = 0x7A4AD0, eye2 = 0xFFB0E0, brow = 0x4A2E5E, lash = 0x2E2A5E, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.15, -3.25, -8.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi - 0.25, 0))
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
