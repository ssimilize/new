-- Which recipes every system's Kit holds, for packages/Craft/Recipes.Index: { [system] = { [module] = { [name] = landmark } } }
return function(Loader: any): { [string]: { [string]: { [string]: boolean } } }
	local out = {}
	for _, system in Loader.game:GetService("ReplicatedStorage").Systems:GetChildren() do
		local kit = system:FindFirstChild("Kit")
		if not kit then
			continue
		end
		local modules = kit:GetChildren()
		if kit:IsA("ModuleScript") then
			table.insert(modules, kit)
		end
		for _, module in modules do
			local ok, recipes = pcall(Loader.require, module)
			if module:IsA("ModuleScript") and ok and type(recipes) == "table" then
				local names = {}
				for name, recipe in recipes :: any do
					names[name] = type(recipe) == "table" and recipe.landmark == true
				end
				out[system.Name] = out[system.Name] or {}
				out[system.Name][module.Name] = names
			end
		end
	end
	return out
end
