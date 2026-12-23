--[[
	Parts: shared lists that several work lanes add to, split into one file per lane.

	A base module (Api, Locale, a manifest, Config.Quests…) keeps its own content and then
	folds in every ModuleScript of a sibling folder, sorted by name. Two lanes therefore
	never edit the same file, and leaving a lane out is deleting its files:

	  Parts.All(parent, "QuestParts") -> { { name = "Fishing", value = <what the module returns> } }
	  Parts.Merge(target, source, label)   copies keys; a key that already exists is an error
	  Parts.Append(target, list)           adds list items at the end

	A missing folder is an empty list. The folders and who reads them: docs/ARCHITECTURE.md §9.
]]

local Parts = {}

export type Part = { name: string, value: any }

function Parts.All(parent: Instance, folderName: string): { Part }
	local folder = parent:FindFirstChild(folderName)
	local list: { Part } = {}
	if not folder then
		return list
	end
	local modules = {}
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			table.insert(modules, child)
		end
	end
	table.sort(modules, function(a, b)
		return a.Name < b.Name
	end)
	for _, module in modules do
		table.insert(list, { name = module.Name, value = require(module) })
	end
	return list
end

function Parts.Merge(target: { [any]: any }, source: { [any]: any }?, label: string)
	for key, value in source or {} do
		if target[key] ~= nil then
			error(string.format("[Parts] %s declares %s, which already exists", label, tostring(key)), 2)
		end
		target[key] = value
	end
end

function Parts.Append(target: { any }, list: { any }?)
	for _, item in list or {} do
		table.insert(target, item)
	end
end

return Parts
