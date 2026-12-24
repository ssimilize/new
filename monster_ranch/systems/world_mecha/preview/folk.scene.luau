-- The robot, his crew and their hangar, near. python tools/shot.py world_mecha/folk --strip 3 --size 800x450
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_mecha" } }, function() end)
	local Mecha = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldMecha
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("mecha", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("mecha"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("mecha/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local Robot = out:require(Mecha.Robot)
	local robot = Robot.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return C(0, 900, 0)
		end,
	}, 1)
	local home = C(0, 900 + Robot.STAND, 0)
	Robot.Pose(robot, home * turn(0, 14, 0), {
		look = "awake",
		left = { lift = 0.1, out = 0.3, bend = 0.4 },
		right = { lift = 0.1, out = 0.3, bend = 0.4 },
		wings = 0.1,
	})
	shot("he stands", {}, V(0, 62, 172), V(0, 52, 0), 42)
	shot("from the side", {}, V(150, 80, 60), V(0, 54, 0), 42)
	shot("his head", {}, V(10, 96, 62), V(0, 96, 0), 42)
	Robot.Pose(robot, home * turn(-6, -20, 6), {
		look = "happy",
		jaw = 1,
		jets = 1,
		chest = turn(-6, 10, 0),
		head = turn(-14, 8, 0),
		left = { lift = -0.3, out = 0.6, bend = 0.7 },
		right = { lift = 2.7, out = -0.1, bend = 0.3 },
		legs = { { lift = 0.5, bend = 0.9 }, { lift = -0.1, bend = 0.4 } },
		wings = 0.5,
	})
	shot("he flies", {}, V(0, 40, 190), V(0, 62, 0), 42)
	Robot.Pose(robot, C(0, -4000, 0), { look = "low" })
	shot("marshal, pilot, egg, hatched", {
		{ "marshal", C(-22, 0, 0) * turn(0, 12, 0) },
		{ "robot_pilot", C(-4, 0, 6) * turn(0, 6, 0) },
		{ "egg", C(12, 9, 0) * turn(0, -10, 0) },
		{ "hatched", C(27, 8, 0) * turn(0, -16, 0) },
	}, V(2, 11, 52), V(2, 8, 0), 44)
	shot("tower, hen", {
		{ "tower", C(-70, -70, 0) * turn(0, 14, 0) },
		{ "hen", C(86, -40, 0) * turn(0, -26, 0) },
	}, V(0, 30, 280), V(0, 6, 0), 48)
	shot("platform, radar, tank, satellite", {
		{ "platform", C(-62, -24, 0) * turn(0, 20, 0) },
		{ "radar", C(6, -34, 10) * turn(0, 8, 0) },
		{ "tank", C(52, -34, 0) * turn(0, -14, 0) },
		{ "satellite", C(20, 40, 0) * turn(0, -16, 0), 0.8 },
	}, V(0, 14, 170), V(-4, 0, 0), 48)
	shot("gate, doors", {
		{ "gate", C(0, 30, -90) },
		{ "lamps_green", C(0, 30, -90) },
		{ "marshal", C(-68, 30, -86), 1.4 },
		{ "door", C(-28, -34, 0) * turn(-30, 0, 0) },
		{ "door_open", C(28, -34, 0) * turn(-30, 0, 0) },
	}, V(0, 0, 150), V(0, 4, 0), 50)
	shot("items", {
		{ "star", C(-11, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(-3, 1, 0) * turn(0, -10, 0) },
		{ "glow", C(9, 1, 0) * turn(0, -10, 0) },
		{ "mine", C(-11, -5, 0) * turn(0, 14, 0) },
		{ "nest", C(0, -9, 2) },
		{ "cell", C(10, -7, 0) },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
end
