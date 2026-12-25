-- Nine people in the outfits of nine lands stand together: a child should name each land. From the front, from behind, and from afar.
-- LOOK_ROW=stillwet,wobble,... others than the nine      lune run systems/hero_fx/tools/film nine_lands 1 1500 nine
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local V = Vector3.new
	local env = s.Env or {}
	local row = string.split(
		env.LOOK_ROW or "stillwet,wobble,readyornot,byhand,dontletgo,nearlydone,taketwo,tumbledry,fallsup",
		","
	)
	local heroes: { any } = {}
	local ahead = math.ceil(#row / 2)
	for i, set in row do
		local hero = P.hero(s, { set = set })
		local front = i <= ahead
		local place = if front then i - (ahead + 1) / 2 else i - ahead - (#row - ahead + 1) / 2
		hero:Place(CFrame.new(place * 5.2, 0, if front then 0 else 4.6))
		hero:Pose("stand")
		heroes[i] = hero
	end
	for _ = 1, 24 do
		for _, hero in heroes do
			hero:Step(1 / 30)
		end
	end
	s:Camera(CFrame.lookAt(V(0, 7.5, -26), V(0, 3.1, 1.6)), 40)
	s:Shot("the nine lands")
	s:Camera(CFrame.lookAt(V(0, 9, 31), V(0, 3.1, 2)), 40)
	s:Shot("from behind")
	s:Camera(CFrame.lookAt(V(-16, 12, 70), V(0, 3, 2)), 40)
	s:Shot("from afar")
end
