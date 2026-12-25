--[[
	What a file requires, read from its text and not run (scripts/lib/shelves, scripts/lib/closed):
		local fixed, loose, open = require("./reads")(source, key)
		    fixed = { [key] = true }       modules at a fixed place
		    loose = { [folder] = true }    folders of which a name is taken that is only known in the game
		    open  = { text }               what nobody understands
	key: "Systems.Land.Rules" in ReplicatedStorage, "~Core.Router" in the scripts of a player, "!Core.Kernel" on the server.
]]

type Any = any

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
return function(source: string, own: string): (Any, Any, { string })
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
