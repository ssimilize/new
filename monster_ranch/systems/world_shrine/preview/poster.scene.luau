-- The poster of Blossom Shrine: who comes through the gates, and who waits behind them. One look must say it, at 256 pixels
-- too. python tools/shot.py world_shrine/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	s:Play({ systems = {}, clients = { "world_shrine", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	local Ribbon = require(s.game:GetService("ReplicatedStorage").Systems.WorldShrine.Ribbon)
	s.Core.Stage.World("shrine", 0)
	Kit:Ready(Kit:Names("shrine"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it. The sun comes over the shoulder.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(35), 0)
		* CFrame.Angles(math.rad(24), 0, 0)
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?, colour: any?)
		local flat = CFrame.fromMatrix(
			(eye * CFrame.new(x, y, z)).Position,
			eye.XVector,
			Vector3.yAxis,
			eye.XVector:Cross(Vector3.yAxis)
		)
		return Kit:Put("shrine/" .. name, flat * (turn or CFrame.identity), {
			scale = scale,
			shadow = false,
			colour = colour,
		})
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new((eye * CFrame.new(x, y, z)).Position) * eye.Rotation
	end

	-- She, in a ring of herself, nine tails behind her head.
	local SIZE = 1.4
	local frame = at(0, 15, -214)
	local line = Ribbon.ring(frame, { radius = 47, long = Ribbon.LONG * SIZE, time = -0.4, aside = 0 })
	local places = Ribbon.lay(line, -0.4, {
		scale = SIZE,
		flat = true,
		head = function(own)
			local look = (eye.Position - own.Position).Unit
			local x = frame.UpVector:Cross(look).Unit
			return CFrame.fromMatrix(own.Position + frame.UpVector * 8, x, look:Cross(x), look)
				* CFrame.Angles(0.1, 0, 0.07)
		end,
	})
	for index, piece in Ribbon.PIECES do
		Kit:Put(piece.name, places[index], {
			scale = piece.scale * SIZE * (if piece.kind == "tail" then 1.1 else 1),
			shadow = false,
		})
	end

	-- The gates stand behind her, one in the other, or their beams hide her tails.
	put("gate", 0, -196, -330, 6.9)
	put("gate", 0, -214, -520, 7.6)

	-- The world: a pagoda, ponds in clouds, the cat, lanterns.
	for floor = 0, 2 do
		put("storey", -250, -130 + floor * 99, -470, 2, CFrame.Angles(0, 0.3 + floor * math.pi / 4, 0))
		put("window", -250, -130 + floor * 99, -470, 2, CFrame.Angles(0, 0.3 + floor * math.pi / 4, 0))
	end
	put("pond", -118, -96, -240, 1.1)
	put("pond", 118, -92, -240, 1.1)
	put("cat", 122, -100, -238, 3.8, CFrame.Angles(0, -0.62, 0))
	-- Its paw beside its face, or one sees neither.
	put("cat_arm", 122 - 25, -100 + 38, -238 + 2, 3.8, CFrame.Angles(0, -0.62, 0.5))
	put("branch", -112, 88, -150, 1.7, CFrame.Angles(0, 1.9, -0.25))
	put("branch", 114, 92, -154, 1.7, CFrame.Angles(0, -1.9, 0.3))
	put("lamp", -30, -27, -60, 2.2)
	put("lamp", 33, -22, -62, 2.4)
	put("lamp", 92, 26, -180, 4)
	put("lamp", -96, 8, -180, 3.6)

	-- The hero, in the middle of her ring, a fist up.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(0, -4.9, -9.1) * CFrame.Angles(0, math.pi - 0.35, 0))
	hero:Pose("hop")
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(6, 9, 4)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	local fx = s.Core.Stage.Fx
	for _, spot in { { -30, 22, -60 }, { 30, 10, -56 }, { 0, 34, -80 }, { -16, -14, -26 }, { 15, 12, -26 } } do
		fx:Burst("petals", at(spot[1], spot[2], spot[3]), {
			size = if spot[3] > -30 then 1.6 else 4,
			colour = Color3.fromRGB(255, 158, 196),
		})
	end
	for _ = 1, 10 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	s:Shot("poster")
end
