-- For whoever sews (systems/hero_wear): a set, or a few pieces, in seconds and without a browser: LOOK=<set> or LOOK=<set>:neck/a,cape/b
-- LOOK_VIEWS=front,quarter,side,back,behind,run,fly,fall,tuck      lune run systems/hero_fx/tools/film zz_look 5 420 <out>
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local V = Vector3.new
	local env = s.Env or {}
	local rows = string.split(env.LOOK or "stillwet", ";")
	local views = string.split(env.LOOK_VIEWS or "front,quarter,side,back,run", ",")
	local hero: any = nil
	for _, row in rows do
		local set, more = string.match(row, "^(%w+):?(.*)$")
		local look = P.look(set)
		if more ~= "" then
			for _, path in string.split(more, ",") do
				local slot = string.match(path, "^(%w+)/")
				for i = #look.pieces, 1, -1 do
					local own = string.match(look.pieces[i], "^(%w+)/")
					if
						own == slot
						or (own == "wings" or own == "cape" or own == "pack") and slot == "cape"
					then
						table.remove(look.pieces, i)
					end
				end
				table.insert(look.pieces, path)
			end
		end
		if hero then
			hero:Look(look, true)
		else
			hero = P.hero(s, { set = set, look = look })
		end
		local function from(a: Vector3, b: Vector3, lens: number?)
			s:Camera(CFrame.lookAt(a, b), lens or 44)
		end
		for _, view in views do
			-- run, fly, fall, tuck: the pose of that name, seen from behind at the side
			local pose = table.find({ "run", "fly", "fall", "tuck" }, view)
			hero:Pose(if pose then view else "stand")
			P.run(s, hero, if pose then 0.9 else 0.5)
			local mid = V(0, 3.3, 0)
			if view == "front" then
				from(V(0, 3.2, -9.6), mid)
			elseif view == "quarter" then
				from(V(-6, 3.6, -7.4), mid)
			elseif view == "side" then
				from(V(9.6, 3.2, 0), mid)
			elseif view == "back" then
				from(V(0, 3.4, 9.6), mid)
			elseif view == "behind" then
				from(V(-5, 5.2, 8), mid)
			elseif view == "top" then
				from(V(0, 11.5, 4), mid)
			elseif view == "near" then
				from(V(-1.6, 3.9, -5), V(0, 3.2, 0))
			else
				from(V(-6, 3.8, 8), mid)
			end
			s:Shot(row .. " " .. view)
		end
	end
end
