-- The poster of Kaiju Bay: the most dreadful monster of all is a cat in a box, and somebody flies past its belly. One look must say it,
-- at 256 pixels too. python tools/shot.py world_kaiju/poster --strip 0 --size 1024x1024 --scale 1
local YAWS = { -30 } -- where the lens looks: with the low sun behind it, or everything that is cream turns grey

return function(s)
	s:Play({ systems = {}, clients = { "world_kaiju", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("kaiju", 0)
	Kit:Ready(Kit:Names("kaiju"), 60)
	s:Step(1)
	s:PaintedSky()
	local A = CFrame.Angles

	for index, yaw in YAWS do
		-- Everything hangs in front of one lens: x right, y up, z towards it.
		local eye = CFrame.new(300, 1000, 60 + 5000 * index)
			* CFrame.Angles(0, math.rad(yaw), 0)
			* CFrame.Angles(math.rad(9), 0, 0)
		local function at(x: number, y: number, z: number): CFrame
			return eye * CFrame.new(x, y, z)
		end
		local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?)
			return Kit:Put("kaiju/" .. name, at(x, y, z) * (turn or CFrame.identity), {
				scale = scale,
				shadow = false,
			})
		end

		-- The monster: a cat in a box, larger than the city, both paws up; a train in one of them. A sun of cardboard behind its head.
		local BIG, X, Y, Z = 8.8, 34, -146, -300
		local function pet(name: string, x: number, y: number, z: number, turn: any?)
			return put(name, X + x * BIG, Y + y * BIG, Z + z * BIG, BIG, turn)
		end
		pet("cat", 0, 0, 0)
		pet("face_happy", 0, 0, 0)
		pet("cat_arm", -6, 9.6, 1.4, A(0, 0, 0.7))
		pet("cat_arm", 6, 9.6, 1.4, A(0, 0, -0.42))
		put("loco", X + 9.6 * BIG, Y + 18.4 * BIG, Z + 40, 3.3, A(0.1, -1.05, 0.16))
		for side = 0, 1 do
			put("burst", X, 26, Z - 70, 4.7, A(0, 0, side * math.pi + 0.12))
		end

		-- The city at its feet: it holds on to its roofs. Helicopters round the horns, with their lamps on the box.
		local function house(x: number, y: number, z: number, scale: number, lean: number, up: number)
			put("house", x, y, z, scale, A(0, -x * 0.006, lean))
			put("roof", x + lean * 30, y + (13.4 + up) * scale, z, scale, A(0.18, -x * 0.008, lean * 5))
		end
		house(84, -100, -170, 2.1, -0.06, 3)
		house(36, -108, -190, 1.5, 0.05, 2)
		house(-88, -108, -180, 2.2, 0.07, 4)
		house(-36, -120, -210, 1.6, -0.05, 2.5)
		for _, one in { { -84, 74, -190, 2.1, 0.7 }, { 92, 92, -200, 1.7, -0.7 } } do
			put("copter", one[1], one[2], one[3], one[4], A(0, one[5], 0))
			put("rotor", one[1], one[2] + 6 * one[4], one[3], one[4], A(0, 0.4, 0))
		end

		-- The hero, off to say hello, a fist up, wings to the outside: the face of the monster stays free.
		local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
		local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
		local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
		hero:Place(at(-3.7, -5.9, -11.6) * A(0, math.pi + 0.5, 0) * A(0, 0, -0.14))
		hero:Pose("hop")
		hero:Wind(eye:VectorToWorldSpace(Vector3.new(-6, 9, 4)))
		s:Camera(eye, 62)
		for _ = 1, 40 do
			s:Step(1 / 30)
			hero:Step(1 / 30)
		end
		local fx = s.Core.Stage.Fx
		for _, spot in { { -46, 22, -110 }, { 58, 40, -120 } } do
			fx:Burst("confetti", at(spot[1], spot[2], spot[3]), {
				size = 3,
				colour = Color3.fromRGB(246, 208, 150),
			})
		end
		for _ = 1, 10 do
			s:Step(1 / 30)
			hero:Step(1 / 30)
		end
		s:Shot(if #YAWS == 1 then "poster" else "yaw " .. yaw)
	end
end
