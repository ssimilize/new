-- Everything that is folded, beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, Paper = require(HeroFx.Preview), require(HeroFx.Build.Paper)
	local A = CFrame.Angles
	P.board(s, "paperwind", function(kit)
		local function at(x, y)
			return CFrame.new(-x, y, 0)
		end
		for i = 1, 3 do
			Paper.crane(kit, i)
				:Put(at(-6.6 + i * 2.9, 2.9) * A(0.3, 0.6 - 0.5 * i, 0), 1.05, ({ 0.75, 1.05, 0.2 })[i])
			Paper.plane(kit, i):Put(at(4.4 + i * 1.6, 3) * A(-0.7, 0.8, 0), 1)
		end
		for i, fold in { 0, 0.35, 0.8, 1, 1.5, 1.95 } do
			Paper.sheet(kit, (i - 1) % 3 + 1):Put(at(-8 + i * 2.2, 0.4) * A(-0.9, 0.3, 0), 0.9, fold)
		end
		local list = {}
		for i = 1, 5 do
			table.insert(
				list,
				{ Paper.doll(kit, i), -8 + i * 2.05, -4.6, 0.8, A(0, if i % 2 == 0 then 0.35 else -0.35, 0) }
			)
		end
		table.insert(list, { Paper.gust(kit), 5.6, -1.4, 1.5, A(-0.35, 0.4, 0) })
		table.insert(list, { Paper.curl(kit), 5.8, -3.8, 1.1 })
		return list
	end, 10)
end
