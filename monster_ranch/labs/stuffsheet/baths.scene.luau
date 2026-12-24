-- The nine baths (systems/land/src/shared/Kit/baths.luau), near and as one sees them across a field:  python tools/shot.py labs/stuffsheet/baths.scene.luau
return function(s)
	local Packages = game:GetService("ReplicatedStorage").Packages
	local Bake, Recipes = require(Packages.Craft.Bake), require(Packages.Craft.Recipes)
	local made = require(game:GetService("ReplicatedStorage").Systems.Land.Kit.baths)
	local list, models = {}, {}
	local ORDER = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
	for i, world in ORDER do
		local recipe = made[world .. "/bath"]
		local entry =
			{ name = world .. "/bath", world = world, make = recipe.make, landmark = true, order = 1 }
		local ok, result = pcall(Recipes.compute, entry)
		if not ok then
			print(world, "FAILED", result)
			continue
		end
		print(world, result.triangles, #result.pieces, table.concat(Recipes.judge(result), "; "))
		entry.at = CFrame.new(((i - 1) % 3 - 1) * 42, 0, -((i - 1) // 3) * 44)
		table.insert(list, entry)
	end
	local many, n = #list, 0
	Bake.new({
		slice = 5,
		atOnce = 1,
		next = function()
			n += 1
			return list[n]
		end,
		done = function(entry, instance, problem)
			if not instance then
				print(entry.name, "NOT BAKED", problem)
				many -= 1
				return
			end
			instance:PivotTo(entry.at)
			instance.Parent = workspace
			table.insert(models, instance)
		end,
	}):Go()
	for _ = 1, 200 do
		if #models >= many then
			break
		end
		s:Step(0.1)
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 74, 92), Vector3.new(0, 0, -42)), 46)
	s:Step(0.2)
	s:Shot("nine")
	s:Camera(CFrame.lookAt(Vector3.new(0, 13, 46), Vector3.new(0, 4, 0)), 72)
	s:Step(0.1)
	s:Shot("eye")
end
