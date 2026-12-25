--[[
	Which modules a player does not get at joining (packages/Shelf), worked out from the files and from the list in
	core/server/ShelfList:
		local index, about = require("./lib/shelves")(Loader, list?)
		    index = { [key] = { needs = { key }, read?, soon? } }       what core/server/Shelves takes away
		    about = { units, stays = { [key] = why }, open = { "file: text" }, files = { [key] = path } }
	A module goes on a shelf only when no module that is sent needs it: everything reached from those by `require` of a fixed
	place stays, whatever the list says. What a shelved module requires, and is shelved as well, is in `needs` and arrives before it.
	A require of a place that is only known in the game keeps everything in that folder, except in a file the list calls a door:
	that one asks through Shelf.
]]

type Any = any

local PLACES = {
	{ "ReplicatedStorage", nil, "" },
	{ "StarterPlayer", "StarterPlayerScripts", "~" },
	{ "ServerScriptService", nil, "!" },
}

-- "script.Parent.Build" -> key, or the folder and `true` when the last step is only known in the game
local function place(text: string, own: string, names: { [string]: Any }): (string?, boolean)
	text = string.gsub(string.match(text, '^%s*script%s+and%s+(.-)%s+or%s+"[^"]*"%s*$') or text, "%s+", "")
	text = string.gsub(text, '^[^"]-[%.:]PlayerScripts%f[%W]', "PlayerScripts")
	local at: string?, loose, rest
	if string.match(text, "^script%f[^%w_]") then
		at, rest = own, string.sub(text, 7)
	elseif string.match(text, "^PlayerScripts%f[%W]") then
		at, rest = "~", string.sub(text, 14)
	else
		local service = string.match(text, '^game:GetService%("(%w+)"%)')
		if service then
			at = if service == "ReplicatedStorage"
				then ""
				elseif service == "ServerScriptService" then "!"
				elseif service == "Players" then "?"
				else nil
			rest = string.sub(text, #service + 20)
		else
			local word = string.match(text, "^[%a_][%w_]*")
			local known = word and names[word]
			if not known then
				return nil, false
			end
			at, loose, rest = known.at, known.loose, string.sub(text, #(word :: string) + 1)
		end
	end
	if not at then
		return nil, false
	end
	while rest ~= "" and not loose do
		local name = string.match(rest, "^%.([%w_]+)")
		local size = name and #name + 1
		if not name then
			for _, form in
				{ '^:WaitForChild%("([^"]+)"[^)]*%)', '^:FindFirstChild%("([^"]+)"[^)]*%)', '^%["([^"]+)"%]' }
			do
				local from, to, found = string.find(rest, form)
				if from then
					name, size = found, to
					break
				end
			end
		end
		if not name then
			if
				string.match(rest, "^:FindFirstChild%(")
				or string.match(rest, "^:WaitForChild%(")
				or string.match(rest, "^%[")
			then
				return at, true
			end
			return nil, false
		end
		rest = string.sub(rest, (size :: number) + 1)
		if name == "Parent" then
			local head, tail = string.match(at :: string, "^([~!]?)(.*)$")
			at = (head :: string) .. (string.match(tail :: string, "^(.*)%.[^.]*$") or "")
		elseif at == "?" then
			at = if name == "PlayerScripts" then "~" else "?"
		else
			at = if at == "" or at == "~" or at == "!" then (at :: string) .. name else at .. "." .. name
		end
	end
	return at, loose == true
end

-- What a file requires: { [key] = true }, { [folder] = true } of the loose ones, and the texts nobody understands.
local function reads(source: string, own: string): (Any, Any, { string })
	source = string.gsub(source, "%-%-%[(=*)%[.-%]%1%]", "")
	source = string.gsub(source, "%-%-[^\n]*", "")
	source = string.gsub(source, "%s*::%s*[%a_][%w_%.]*%??", "")
	source = string.gsub(source, "%(([%a_][%w_]*)%)", function(word)
		return if word == "script" or word == "require" then word else nil
	end)
	source = string.gsub(source, "%((game:GetService%b())%)", "%1")
	source = string.gsub(source, "%((script[%w_%.]*)%)([%.:%[])", "%1%2")
	source = string.gsub(source, "%(([%a_][%w_]*)%)([%.:%[])", "%1%2")
	local fixed, loose, open, names = {}, {}, {}, {}
	for line in string.gmatch(source, "[^\n]+") do
		local name, value = string.match(line, "^%s*local%s+([%a_][%w_]*)[^=]*=%s*(.-)%s*$")
		if name and value then
			local text = string.match(value, "and%s+(.+)$") or value -- `kit and kit:FindFirstChild(x)`
			text = string.gsub(string.gsub(text, "^if%s.-%sthen%s+", ""), "%s+else%s.*$", "")
			local at, free = place(text, own, names)
			names[name] = if at then { at = at, loose = free } else nil
		end
		for text in string.gmatch(line, "%f[%w_]require(%b())") do
			local inner = string.sub(text, 2, -2)
			local at, free = place(inner, own, names)
			if at and at ~= "?" then
				(if free then loose else fixed)[at] = true
			else
				table.insert(open, inner)
			end
		end
	end
	return fixed, loose, open
end

local function match(pattern: string, key: string): boolean
	local a, b = string.split(pattern, "."), string.split(key, ".")
	if #a ~= #b then
		return false
	end
	for i, word in a do
		if not string.match(b[i], "^" .. string.gsub(word, "%*", ".*") .. "$") then
			return false
		end
	end
	return true
end

return function(Loader: Any, list: Any?): (Any, Any)
	local rows = list or Loader.get("Core.ShelfList")
	local files: { [string]: string }, runs: { [string]: boolean } = {}, {}
	local folders: { [string]: { string } } = {}
	local function visit(node: Any, key: string)
		local class = node.ClassName
		if class == "ModuleScript" or class == "LocalScript" or class == "Script" then
			local path = node:GetFullName()
			files[key] = if Loader.has(path) then path else path .. "/init.luau"
			runs[key] = class ~= "ModuleScript"
		end
		local children = {}
		for _, child in node:GetChildren() do
			if not string.find(child.Name, ".", 1, true) and child.ClassName ~= "StringValue" then -- specs lie beside packages
				local own = if key == ""
						or key == "~"
						or key == "!"
					then key .. child.Name
					else key .. "." .. child.Name
				table.insert(children, own)
				visit(child, own)
			end
		end
		table.sort(children)
		folders[key] = children
	end
	for _, at in PLACES do
		local top = Loader.game:GetService(at[1])
		visit(if at[2] then top[at[2]] else top, at[3] :: string)
	end

	-- The units the list wants to take, and to which of them a module belongs.
	local units: { [string]: Any }, owner: { [string]: string } = {}, {}
	local function belongs(key: string, unit: string)
		owner[key] = unit
		for _, child in folders[key] or {} do
			belongs(child, unit)
		end
	end
	-- A row that speaks of every folder in a folder becomes one for each of them that does not stay.
	local every = {}
	for _, row in rows.List do
		if row.folders then
			for key, children in folders do
				for _, child in if match(row.at, key) then children else {} do
					if
						not files[child]
						and not table.find(row.stay or {}, string.match(child, "[^.]+$") :: string)
					then
						table.insert(every, { at = child, soon = row.soon, server = row.server })
					end
				end
			end
		else
			table.insert(every, row)
		end
	end
	local kept: { [string]: boolean } = {} -- by any row, whatever another one says
	for _, row in every do
		for key, children in folders do
			if row.stay and match(row.at, key) then
				for _, child in children do
					local name = string.match(child, "[^.]+$") :: string
					if row.stay == "all" or table.find(row.stay, name) then
						kept[child] = true
					end
				end
			end
		end
	end
	for _, row in every do
		row = table.clone(row)
		row.known = row.index and Loader.get(row.index)
		for key, children in folders do
			if match(row.at, key) then
				for _, child in children do
					local name = string.match(child, "[^.]+$") :: string
					local fits = if row.whole then true else files[child] ~= nil
					if row.known then -- a piece the wardrobe has not in its index yet is read by it at the start
						fits = fits and row.known[string.match(key, "[^.]+$") .. "/" .. name] ~= nil
					end
					if fits and not units[child] and not kept[child] then
						units[child] = { read = row.server == true, soon = row.soon == true }
						belongs(child, child)
					end
				end
			end
		end
	end

	local fixed, loose, open = {}, {}, {}
	for key, path in files do
		local a, b, c = reads(Loader.files[path], key)
		fixed[key], loose[key] = a, b
		if rows.Doors[string.sub(path, #Loader.root + 2)] then
			loose[key] = {}
		else
			for _, text in c do
				table.insert(open, string.sub(path, #Loader.root + 2) .. ": " .. text)
			end
		end
	end
	table.sort(open)

	-- What is sent, and all it needs.
	local stays: { [string]: string } = {}
	local line: { string } = {}
	local function stay(key: string, why: string)
		local unit = owner[key]
		if unit and not stays[unit] then
			stays[unit] = why
			local function all(at: string)
				if files[at] then
					table.insert(line, at)
				end
				for _, child in folders[at] or {} do
					all(child)
				end
			end
			all(unit)
		end
	end
	for key in files do
		if not owner[key] then
			table.insert(line, key)
		end
	end
	table.sort(line)
	while #line > 0 do
		local key = table.remove(line) :: string
		for to in fixed[key] do
			stay(to, key)
		end
		for folder in loose[key] do
			if owner[folder] then
				stay(folder, key)
			end
			for _, child in folders[folder] or {} do
				stay(child, key)
			end
		end
	end

	local index, count = {}, 0
	for unit, how in units do
		if not stays[unit] then
			local needs, seen = {}, { [unit] = true }
			for key, own in owner do
				if own == unit and files[key] then
					local function add(to: string)
						local other = owner[to]
						if other and not stays[other] and not seen[other] then
							seen[other] = true
							table.insert(needs, other)
						end
					end
					for to in fixed[key] do
						add(to)
					end
					for folder in loose[key] do
						for _, child in folders[folder] or {} do
							add(child)
						end
					end
				end
			end
			table.sort(needs)
			index[unit] = { needs = needs, read = how.read or nil, soon = how.soon or nil }
			count += 1
		end
	end
	return index, { units = units, stays = stays, open = open, files = files, owner = owner, count = count }
end
