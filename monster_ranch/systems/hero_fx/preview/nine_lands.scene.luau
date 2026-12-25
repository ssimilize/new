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
	-- One row, bent a little towards us, so that nobody hides behind somebody.
	local middle = (#row + 1) / 2
	for i, set in row do
		local hero = P.hero(s, { set = set })
		local side = i - middle
		hero:Place(CFrame.new(side * 4.3, 0, -0.16 * side * side) * CFrame.Angles(0, math.rad(side * 2.6), 0))
		hero:Pose("stand")
		heroes[i] = hero
	end
	for _ = 1, 24 do
		for _, hero in heroes do
			hero:Step(1 / 30)
		end
	end
	s:Camera(CFrame.lookAt(V(0, 5, -31), V(0, 3.2, 0)), 36)
	s:Shot("the nine lands")
	s:Camera(CFrame.lookAt(V(0, 6, 31), V(0, 3.2, 0)), 36)
	s:Shot("from behind")
	s:Camera(CFrame.lookAt(V(-10, 14, 78), V(0, 3, 0)), 36)
	s:Shot("from afar")
end
