-- The poster of Kaiju Bay: the most dreadful monster of all, who holds it up, and somebody who flies out of its mouth. One look must
-- say it, at 256 pixels too. python tools/shot.py world_kaiju/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	s:Play({ systems = {}, clients = { "world_kaiju", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("kaiju", 0)
	Kit:Ready(Kit:Names("kaiju"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(75), 0)
		* CFrame.Angles(math.rad(12), 0, 0)
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?)
		return Kit:Put("kaiju/" .. name, eye * CFrame.new(x, y, z) * (turn or CFrame.identity), {
			scale = scale,
			shadow = false,
		})
	end
	local function at(x: number, y: number, z: number): CFrame
		return eye * CFrame.new(x, y, z)
	end
	local A = CFrame.Angles

	-- The mask, its mouth wide open; behind it, much larger than any house, the pet who plays it.
	put("mask", 0, 44, -170, 4.4, A(0.1, 0, 0.03))
	put("mask_jaw", 0, -44, -166, 4.4, A(0.2, 0, -0.03))
	put("cat", 0, -62, -262, 5.4, A(0, 0, 0))
	put("face_happy", 0, -62, -262, 5.4) -- A sun of cardboard behind them all.
	for side = 0, 1 do
		put("burst", 0, 16, -330, 6.4, A(0, 0, side * math.pi + 0.12))
	end
	-- The other two of the crew.
	put("bun", -112, -92, -230, 4.4, A(0, 0.4, 0))
	put("face_gasp", -112, -92, -230, 4.4, A(0, 0.4, 0))
	put("duck", 114, -92, -230, 4.4, A(0, -0.4, 0))
	put("face_beak", 114, -92, -230, 4.4, A(0, -0.4, 0))

	-- The city at their feet, helicopters round its horns.
	put("house", -52, -72, -118, 2, A(0, 0.4, 0.08))
	put("roof", -56, -38, -118, 2, A(0.2, 0.5, 0.3))
	put("house", 54, -76, -120, 2, A(0, -0.4, -0.06))
	put("roof", 58, -42, -120, 2, A(0.2, -0.5, -0.32))
	for _, one in { { -72, 48, -140, 2.2, 0.7 }, { 76, 62, -150, 2, -0.7 } } do
		put("copter", one[1], one[2], one[3], one[4], A(0, one[5], 0))
		put("rotor", one[1], one[2] + 6 * one[4], one[3], one[4], A(0, 0.4, 0))
	end

	-- The hero comes out of the mouth, a fist up.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(0, -4.7, -9.4) * A(0, math.pi - 0.35, 0))
	hero:Pose("hop")
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(6, 9, 4)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	local fx = s.Core.Stage.Fx
	for _, spot in { { -30, 18, -60 }, { 30, 14, -56 }, { -16, -14, -30 }, { 15, 12, -30 } } do
		fx:Burst("confetti", at(spot[1], spot[2], spot[3]), {
			size = if spot[3] > -40 then 1.2 else 3,
			colour = Color3.fromRGB(246, 208, 150),
		})
	end
	for _ = 1, 10 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	s:Shot("poster")
end
