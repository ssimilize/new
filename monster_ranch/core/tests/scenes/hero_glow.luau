-- Her pictures glow by themselves (core/client/Hero/Live): near, as somebody else sees her, and without memory for live
-- pictures (lit plastic). By day, by night, and from behind the ear, where flat colours lie.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Live = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero.Live)
	s.Core.Stage.Light:Look("toon", 0)
	local storm = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks).storm
	local heroes = {}
	local all = Live.ALL
	for i, how in { "own", "far", "own" } do
		Live.ALL = if i == 3 then 0 else all
		-- A look of its own for the third: a template belongs to a look.
		heroes[i] = Hero.New({ look = table.clone(storm), now = true, detail = how, own = i == 1 })
		heroes[i]:Place(CFrame.new((i - 2) * 7.4, 0, 0) * CFrame.Angles(0, math.rad(165), 0))
	end
	Live.ALL = all
	local function run(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			for _, hero in heroes do
				hero:Step(1 / 30)
			end
			s:Step(1 / 30)
		end
	end
	heroes[2]:Face("happy")
	run(0.6)
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.6, 24), Vector3.new(0, 2.8, 0)), 22)
	s:Shot("day")
	s:Camera(CFrame.lookAt(Vector3.new(-13.4, 3.4, -3.6), Vector3.new(-7.4, 4, 0)), 32)
	s:Shot("ear")
	s:Camera(CFrame.lookAt(Vector3.new(-7.4, 2.4, 7), Vector3.new(-7.4, 4, 0)), 32)
	s:Shot("chin")
	for zone = 1, 8 do
		local look = s.Core.Stage.Light.deep("toon", zone)
		if look.rule == "night" then
			s.Core.Stage.Light:Look(look, 0)
		end
	end
	run(0.3)
	print("strength at night", Live.strength())
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.6, 24), Vector3.new(0, 2.8, 0)), 22)
	s:Shot("night")
end
