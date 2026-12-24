-- One More, the scarf that grows (systems/hero_wear/src/shared/Build/OneMore): 1, 10, 25 and 50 hands while she stands, fifty at a run
-- and in a bow, and round the neck of a friend.
return function(s)
	local Systems = game:GetService("ReplicatedStorage").Systems
	local P = require(Systems.HeroFx.Preview)
	local OneMore = require(Systems.HeroWear.Build.OneMore)
	local V = Vector3.new
	local look = P.look("stillwet")
	for i = #look.pieces, 1, -1 do
		if
			string.find(look.pieces[i], "^neck")
			or string.find(look.pieces[i], "^wings")
			or string.find(look.pieces[i], "^cape")
		then
			table.remove(look.pieces, i)
		end
	end
	table.insert(look.pieces, "neck/onemore")
	local hero = P.hero(s, { set = "stillwet", look = look })
	local on = nil
	local at, turn = V(0, 0, 0), 0
	local function wear(hands: number)
		if on then
			on:Stop(true)
		end
		on = hero:Effect(OneMore.of(hands))
	end
	local function go(seconds: number, speed: number, bend: number)
		hero:Pose(if speed > 0 then "run" else "stand")
		P.run(s, hero, seconds, function(_, dt)
			turn += bend * dt
			local way = V(-math.sin(turn), 0, -math.cos(turn))
			at += way * speed * dt
			hero:Place(CFrame.new(at) * CFrame.Angles(0, turn, 0))
		end)
	end
	local function shot(name: string, from: Vector3, to: Vector3, lens: number?)
		local place = CFrame.new(at) * CFrame.Angles(0, turn, 0)
		s:Camera(CFrame.lookAt(place * from, place * to), lens or 40)
		s:Shot(name)
	end
	for _, hands in { 1, 10, 25 } do
		wear(hands)
		go(0.6, 14, 0)
		go(1.6, 0, 0)
		shot(hands .. " stands", V(-7, 4, 9), V(0, 1.8, 1.5))
	end
	wear(50)
	go(3, 17, 0)
	shot("50 runs", V(-13, 4, 5), V(0, 2, 6), 48)
	shot("50 runs, behind", V(1.5, 5.5, 22), V(0, 2, 0), 40)
	go(1.6, 17, 1.6)
	shot("50 in a bow", V(4, 9, 18), V(-1, 1, 3), 46)
	go(2.5, 0, 0)
	shot("50 stands", V(-10, 6, 12), V(0, 1, 4), 46)
	shot("near", V(-3.2, 3.6, 3.4), V(-0.3, 2.6, 0.5), 40)
	hero.Necks =
		{ { place = CFrame.new(at) * CFrame.Angles(0, turn, 0) * CFrame.new(2.4, 3.1, 0.4), r = 0.45 } }
	go(2.4, 0, 0)
	shot("round a neck", V(1.4, 5, 8.5), V(1, 2, 0.6), 42)
	hero:Pose("fly")
	hero.Floor, hero.Necks = nil, nil
	P.run(s, hero, 2, function(_, dt)
		at += V(0, if at.Y < 12 then 14 * dt else 0, -34 * dt)
		hero:Place(CFrame.new(at))
	end)
	turn = 0
	shot("50 flies", V(-14, 5, 5), V(0, 2, 6), 48)
end
