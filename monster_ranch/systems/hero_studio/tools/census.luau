-- What there is, by set and by slot, and what belongs to no set:   lune run systems/hero_studio/tools/census
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
Loader.setGlobal("warn", function() end)
local Rows = Loader.get("Systems.HeroStudio.Rows")
local Slots = Loader.get("Systems.HeroStudio.Slots")
print("pieces", #Rows.List)
for _, set in Rows.Sets do
	local out = {}
	for _, row in Rows.Set[set.id] do
		table.insert(
			out,
			row.slot .. "/" .. row.id .. ":" .. row.tier .. (if row.way.kind == "start" then "s" else "")
		)
	end
	print(string.format("%-14s %-9s %2d  %s", set.id, set.world, #out, table.concat(out, " ")))
end
print("--- without a set")
for _, slot in Slots.LIST do
	local out = {}
	for _, row in Rows.Slot[slot.id] do
		if not row.set then
			table.insert(
				out,
				row.id
					.. ":"
					.. row.tier
					.. (if row.way.kind == "start" then "s" elseif row.way.kind == "book" then "b" else "")
			)
		end
	end
	print(string.format("%-9s %3d of %3d  %s", slot.id, #out, #Rows.Slot[slot.id], table.concat(out, " ")))
end

-- In the open world: what each kind of source has to give, and what is wrong in content/Wardrobe (the spec says the same).
print("--- the open world")
local Wardrobe = Loader.get("Content.Wardrobe")
local kinds, seen = {}, {}
for _, from in Wardrobe.List do
	kinds[from.kind] = (kinds[from.kind] or 0) + #Rows.From[from.id]
	if #Rows.From[from.id] == 0 and not Wardrobe.COMING[from.pieces[1]] then
		print("nothing to give:", from.id)
	end
	if from.kind == "tailor" or from.kind == "shop" then
		print(from.id, #Rows.From[from.id])
	end
	for _, path in from.pieces do
		local row = Rows.ById[path]
		if Wardrobe.COMING[path] then
			print("to be sewn:", from.id, path)
		elseif not row or seen[path] then
			print("no such piece, or twice:", from.id, path)
		elseif Wardrobe.free(path, row.slot, row.tier, row.set) then
			print("free, and at", from.id, path)
		elseif row.set and Wardrobe.Sets[row.set] then
			print("comes with its set, and at", from.id, path)
		end
		seen[path] = true
	end
end
for _, row in Rows.List do
	if row.wild.kind == "start" or row.wild.kind == "set" then
		kinds[row.wild.kind] = (kinds[row.wild.kind] or 0) + 1
	elseif row.wild.lost then
		print("no place:", row.path)
	end
end
for kind, many in kinds do
	print(kind, many)
end
