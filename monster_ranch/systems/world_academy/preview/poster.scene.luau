-- The poster of the Star Academy: the professor, an owl as high as a tower, has woken up: WHO? The hero flies past him with a full bag of stars.
-- One look must say it, at 256 pixels too. python tools/shot.py world_academy/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_academy", "hero" } }, function() end)
	local Academy = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldAcademy
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("academy", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 13.9, latitude = 57 }, 0)
	Kit:Ready(Kit:Names("academy"), 60)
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
			"academy/" .. name,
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

	local Owl = out:require(Academy.Owl)
	local owl = Owl.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 2.7)
	local foot = upright(38, -74, -196) * turn(-3, -11, 3)
	Owl.Pose(owl, foot, { look = "wide", turn = 0.06, wings = 0.62, hat = 0.1 })
	Kit:Put("academy/books", foot * CFrame.new(0, -92 * 1.5, 0), { scale = 1.5, shadow = false })

	-- The class, and what else flies about.
	put("pupil", 70, -54, -104, 1.3, turn(0, -20, 0))
	put("candle", 8, -56, -128, 1.5, turn(0, 10, 0))
	put("candle", -56, -2, -190, 1.6, turn(0, 16, 0))
	put("school", -112, -72, -330, 1.05, turn(0, 20, 0))
	for _, b in { { -86, 74, -260, 24 }, { -118, 98, -300, 30 }, { 112, 92, -300, -30 } } do
		put("book_left", b[1], b[2], b[3], 1.9, turn(-34, b[4], 0) * turn(0, 0, -26))
		put("book_right", b[1], b[2], b[3], 1.9, turn(-34, b[4], 0) * turn(0, 0, 26))
	end

	-- What one does here: up through the rings, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero as a pupil: velvet, cream and gold.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xE8743C,
		tip = 0xFFC86A,
		main = 0x7A4FC0,
		second = 0xFFF4DE,
		accent = 0xFFC94A,
		metal = 0xFFC22E,
		glow = 0x9FF4E6,
	}
	look.face = { eye = 0x1E9A98, eye2 = 0xC8FFF4, brow = 0xB04A1E, lash = 0x35203F, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi + 0.32, 0))
	hero:Pose("hop")
	hero:Face("open") -- she has eyes for him alone
	hero:LookAt((foot * CFrame.new(0, 96, 10)).Position)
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
