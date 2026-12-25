--[[
	What of the tree nobody can reach in the game this build plays, worked out from the files (scripts/closed leaves it out of a
	copy; core/tests/Closed.spec walks over what can be asked for):
		local gone, about = require("./lib/closed")(Loader, options?)
		    gone = { [key] = path }                keys as in lib/reads: "Systems.Decor.Works.foil", "~Core.Stage.Sky.Painters.deep"
		    about = { files = { [key] = path }, stays = { [key] = why }, recipes = { [name] = key of its file }, sizes = { [key] = bytes } }
		    options.open(land) -> boolean          content/Lands.open; the spec pretends with it that a land has opened
		    options.late = false                   as in the place for players: what opens later (Release.Later) counts as Off

	A LAND THAT OPENS BRINGS ITS THINGS BACK BY ITSELF. Nothing is listed here by hand: the rules below ask content/Lands (FIRST),
	content/Release (Off), content/Wardrobe (who sews what) and systems/dreams Places. Another land in Lands.FIRST, a system that
	leaves Release.Off, and the next build has its furniture, clothes, rows and recipes in it.

	Everything stays, except
	  of a system that is Off    what no file that stays requires. Its Contract and its Text are looked for by name and stay
	  clothes                    whose one source is a land that is closed (or a dream, when Dreams is Off), and what only they are sewn with
	  Decor.Works, Decor.Acts,   of a closed land. Those of a season belong to no land and stay
	  Toys.Works, Land.Rows
	  painters of skies          of a world that is no open land and no dream
	  recipes (Kit)              a file of which no thing is asked for: no file that stays says "world/name", "/name", the beginning of it, or
	                             (NEAR: those that put names together out of world and word) the word alone
	  What opens later (Release.Later) is Off in the place for players. Who asks for something of theirs with FindFirstChild("<System>")
	  knows that it may be missing, and does not keep it.

	In doubt a file stays: a word that only looks like a name keeps one too many, never one too few.
]]

local reads = require("./reads")

type Any = any

local PLACES = {
	{ "ReplicatedStorage", nil, "" },
	{ "StarterPlayer", "StarterPlayerScripts", "~" },
	{ "ServerScriptService", nil, "!" },
}
-- Who puts a recipe's name together out of a world and a word that stands alone in these files.
local NEAR = { "^[~!]?Systems%.Dreams%.?", "^[~!]?Systems%.Home%.?", "^Systems%.Caps%.Signs$" }
-- Tables of what was measured, and lists of all there is: they speak of a thing, but nobody asks for it because of them.
local TABLES = {
	"^Systems%.Home%.Measure$",
	"^Systems%.Mount%.Shapes$",
	"^Systems%.Mount%.Hulls$",
	"Sizes$",
	"%.Gallery$",
	"%.Text$",
	"^Packages%.Craft%.Index$",
	"^Systems%.Decor%.Kit%.index$",
	"^Systems%.Toys%.Kit%.index$",
}
-- The wardrobe's own tables: that a piece is in them says only that there is one.
local WARDROBE = { "^Content%.Wardrobe$", "^Systems%.HeroStudio%.", "^Systems%.Hero%w*%.Wear%." }
local SEWN = { "^%.Build%.", "^%.Live%.", "^%.Patterns%." } -- of the Hero systems: needed by a piece or by nobody

local function fits(list: { string }, key: string): boolean
	for _, pattern in list do
		if string.find(key, pattern) then
			return true
		end
	end
	return false
end

local function find(Loader: Any, open: ((string) -> boolean)?): (Any, Any)
	local Release, Lands = Loader.get("Content.Release"), Loader.get("Content.Lands")
	local Wardrobe, Worlds = Loader.get("Content.Wardrobe"), Loader.get("Content.Worlds")
	local Rows = Loader.get("Systems.HeroStudio.Rows")
	local opened = open or Lands.open
	local dreams: { [string]: boolean } = {}
	if not Release.Off.Dreams then
		for _, place in Loader.get("Systems.Dreams.Places").List do
			dreams[place.world] = true
		end
	end
	local function shut(land: string?): boolean
		return land ~= nil and Lands.ById[land] ~= nil and not opened(land)
	end

	-- ─── The tree ───────────────────────────────────────────────────────────────────
	local files: { [string]: string }, folders: { [string]: { string } } = {}, {}
	local runs: { [string]: boolean } = {}
	local function visit(node: Any, key: string)
		local class = node.ClassName
		if class == "ModuleScript" or class == "LocalScript" or class == "Script" then
			local path = node:GetFullName()
			files[key] = if Loader.has(path) then path else path .. "/init.luau"
			runs[key] = class ~= "ModuleScript"
		end
		folders[key] = {}
		for _, child in node:GetChildren() do
			if not string.find(child.Name, ".", 1, true) and child.ClassName ~= "StringValue" then -- specs lie beside packages
				local own = if key == ""
						or key == "~"
						or key == "!"
					then key .. child.Name
					else key .. "." .. child.Name
				table.insert(folders[key], own)
				visit(child, own)
			end
		end
	end
	for _, at in PLACES do
		local top = Loader.game:GetService(at[1])
		visit(if at[2] then top[at[2]] else top, at[3] :: string)
	end

	-- ─── The rules: false = closed, true = stays, nil = the files have to say ────────────────
	local function wear(path: string): boolean
		local row = Rows.ById[path]
		local way = row and row.wild
		if not way then
			return true -- it comes by itself (hidden)
		end
		local from = if way.kind == "set" then Wardrobe.Sets[row.set] else Wardrobe.ById[way.from or ""]
		return not (from and (shut(from.land) or (from.kind == "dream" and Release.Off.Dreams)))
	end
	local function rule(key: string): (string?, boolean?)
		local slot, id = string.match(key, "^Systems%.Hero%w*%.Wear%.(%w+)%.([%w_]+)$")
		if slot then
			return "wear", wear((slot :: string) .. "/" .. (id :: string))
		end
		for _, folder in { "Decor%.Works", "Decor%.Acts", "Toys%.Works", "Land%.Rows" } do
			local land = string.match(key, "^Systems%." .. folder .. "%.(%w+)$")
			if land then
				return "land", not shut(land)
			end
		end
		local world = string.match(key, "^~Core%.Stage%.Sky%.Painters%.(%w+)$")
		if world and Worlds.ById[world] then
			return "sky", dreams[world] == true or (Lands.ById[world] ~= nil and opened(world))
		elseif
			string.match(key, "^Systems%.%w+%.Kit$") or string.match(key, "^Systems%.%w+%.Kit%.[%w_]+$")
		then
			return "kit", nil
		end
		return nil, nil
	end

	-- ─── What is reached ────────────────────────────────────────────────────────────
	local stays: { [string]: string }, line = {}, {} :: { string }
	local function stay(key: string, why: string)
		if files[key] and not stays[key] then
			stays[key] = why
			table.insert(line, key)
			local up = string.match(key, "^(.*)%.[^.]+$")
			if up and files[up] then -- a module that has others in it
				stay(up, key)
			end
		end
	end
	local kits: { string }, recipes: { [string]: string }, made: { [string]: { string } } = {}, {}, {}
	for key in files do
		local side, system, rest = string.match(key, "^([~!]?)Systems%.(%w+)(.*)$")
		local what, yes = rule(key)
		if what == "kit" then
			table.insert(kits, key)
		elseif what then
			if yes then
				stay(key, what)
			end
		elseif runs[key] or not system then
			stay(key, "no system")
		elseif rest == ".Contract" or rest == ".Text" then
			stay(key, "looked for by name")
		elseif not Release.Off[system] then
			if
				not (string.match(system :: string, "^Hero") and side == "" and fits(SEWN, rest :: string))
			then
				stay(key, "its system runs")
			end
		end
	end
	table.sort(kits)
	for _, key in kits do
		made[key] = {}
		for name in Loader.get(key) do
			if type(name) == "string" and string.find(name, "/", 1, true) then
				table.insert(made[key], name)
				recipes[name] = key
			end
		end
		table.sort(made[key])
	end

	local FULL, HEADS, TAILS = {}, {}, {} -- what the files that stay say, each with the file that says it
	local ALONE, CLOSE = {}, {} -- words; those of NEAR
	local PIECES = {} -- "hat/crown", by somebody who is not the wardrobe itself
	local function learn(key: string, source: string)
		if fits(TABLES, key) then
			return
		end
		local near, foreign = fits(NEAR, key), not fits(WARDROBE, key)
		for _, text in string.gmatch(source, "([\"'`])([%w_/@{}%%%. ]*)%1") do
			if string.find(text, "/", 1, true) then
				text = string.gsub(text, "@.*$", "")
				FULL[text] = FULL[text] or key
				if foreign then
					PIECES[text] = PIECES[text] or key
				end
				local head = string.match(text, "^([%w_]+/[%w_]+)[{%%]")
				if head then
					HEADS[head] = HEADS[head] or key
				end
				local tail = string.match(text, "^/([%w_]+)$") or string.match(text, "[s}]/([%w_]+)$")
				if tail then
					TAILS[tail] = TAILS[tail] or key
				end
			elseif string.match(text, "^[%w_]+$") then
				ALONE[text] = ALONE[text] or key
				CLOSE[text] = CLOSE[text] or (if near then key else nil)
			end
		end
		for word in string.gmatch(source, "[{,\n]%s*([%a_][%w_]*) =") do
			ALONE[word] = ALONE[word] or key
			CLOSE[word] = CLOSE[word] or (if near then key else nil)
		end
	end
	-- Who asks for this recipe? Parts of it are asked for with an ending ("_far", "_2").
	local function asked(name: string): string?
		local world, word = string.match(name, "^(.-)/(.+)$")
		local words = if opened(world :: string) and Lands.ById[world]
				or not (Worlds.ById[world] or dreams[world :: string])
			then ALONE
			else CLOSE
		local rest: string? = word
		if FULL[name] then
			return FULL[name]
		end
		while rest and rest ~= "" do
			local short = (world :: string) .. "/" .. rest
			local by = HEADS[short]
				or HEADS[short .. "_"]
				or FULL[short .. "_"]
				or FULL[short]
				or TAILS[rest]
				or words[rest]
			if by then
				return by
			end
			rest = string.match(rest, "^(.+)_[^_]*$") or string.match(rest, "^(.-)%d+$")
		end
		return nil
	end

	-- What may be asked for by name only: { its own names }
	local named: { { Any } } = {}
	for _, key in kits do
		table.insert(named, { key, made[key], asked })
	end
	for key in files do
		local slot, id = string.match(key, "^Systems%.Hero%w*%.Wear%.(%w+)%.([%w_]+)$")
		if slot then
			table.insert(named, {
				key,
				{ (slot :: string) .. "/" .. (id :: string) },
				function(path)
					return PIECES[path]
				end,
			})
		end
		local folder = string.match(key, "^Systems%.(%w+)%.Works%.%w+$")
		if folder and Loader.has(files[key]) then
			local names = {}
			for name in Loader.get(key) do
				table.insert(names, name)
				recipes[name] = key
			end
			table.insert(named, {
				key,
				names,
				function(name)
					return FULL[name]
				end,
			})
		end
	end
	table.sort(named, function(a, b)
		return a[1] < b[1]
	end)
	repeat
		while #line > 0 do
			local key = table.remove(line) :: string
			local source = string.gsub(Loader.files[files[key]], "%-%-%[(=*)%[.-%]%1%]", "")
			source = string.gsub(source, "%-%-[^\n]*", "")
			learn(key, source)
			local fixed, loose = reads(source, key)
			for to in fixed do
				local other = string.match(to, "^Systems%.(%w+)")
				local later = other and Release.Off[other] and Release.Later[other]
				if
					not (
						later
						and not string.find(key, "Systems." .. other, 1, true)
						and string.find(source, 'FindFirstChild("' .. other .. '")', 1, true)
					)
				then
					stay(to, key)
				end
			end
			for folder in loose do
				for _, child in if folder ~= "Systems" then folders[folder] or {} else {} do
					if not rule(child) then
						stay(child, key)
					end
				end
			end
		end
		for _, one in named do
			for _, name in if stays[one[1]] then {} else one[2] do
				local by = one[3](name)
				if by then
					stay(one[1], by .. " asks for " .. name)
					break
				end
			end
		end
	until #line == 0

	local gone, sizes = {}, {}
	for key, path in files do
		sizes[key] = #Loader.files[path]
		if not stays[key] then
			gone[key] = path
		end
	end
	return gone, { files = files, stays = stays, recipes = recipes, sizes = sizes }
end

return function(Loader: Any, options: Any?): (Any, Any)
	local o = options or {}
	local Release = Loader.get("Content.Release")
	local late = Release.Late
	if o.late ~= nil then
		Release.Late = o.late
		Release.choose(Release.Set)
	end
	local ok, gone, about = pcall(find, Loader, o.open)
	if o.late ~= nil then
		Release.Late = late
		Release.choose(Release.Set)
	end
	if not ok then
		error(gone, 0)
	end
	return gone, about
end
