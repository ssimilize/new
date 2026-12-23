-- The body without clothes, from four sides and bent: gaps, tones, ink.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local look = { colours = { skin = 0xFFD6B8 }, pieces = {}, body = { suit = 0xF4F0FF } }
	local v = Vector3.new
	local POSES = {
		{ leftshoulder = v(0, 0, -14), rightshoulder = v(0, 0, 14) },
		{
			leftshoulder = v(150, 0, -20),
			rightshoulder = v(40, 0, 40),
			rightelbow = v(80),
			leftelbow = v(30),
			lefthip = v(60),
			leftknee = v(-80),
		},
	}
	local heroes = {}
	for i, turn in { 180, 140, 90, 0 } do
		heroes[i] = {
			hero = Hero.New({ look = look }),
			at = CFrame.new((i - 1) * 3.6, 0, 0) * CFrame.Angles(0, math.rad(turn), 0),
		}
	end
	for _, piece in heroes[1].hero.Pieces do
		print(piece.name, piece.triangles, piece.ink)
	end
	for p, angles in POSES do
		for _, one in heroes do
			one.hero:Angles(angles)
			one.hero:Place(one.at)
		end
		s:Camera(CFrame.lookAt(Vector3.new(5.4, 3, 12), Vector3.new(5.4, 1.9, 0)), 32)
		s:Step(0.1)
		s:Shot("pose " .. p)
	end
end
