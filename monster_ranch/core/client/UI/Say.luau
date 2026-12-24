--[[
	Say: every text in the player's language. English is the key; Spanish and Portuguese come from each system's
	src/shared/Text.luau and the kit's own Words.luau: { es = { ["Feed"] = "Alimentar" }, pt = { ... } }.
	The names that come from content/ stand in content/Words.luau and win.

		Say.text("Reach %s", "100 m")        in the language of now (reads Prefs.Language, so it is Live-aware)
		Say.add(words)                       more lines
		Say.gaps()                           the English texts that were shown without a line in both languages
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Packages.Text)
local Num = require(ReplicatedStorage.Packages.Num)

local Env = require(script.Parent.Env)

local Say = {}

local words = { es = {}, pt = {} } :: { [string]: { [string]: string } }
local missing: { [string]: boolean } = {}

function Say.add(lines: any)
	for language, list in words do
		for english, line in lines[language] or {} do
			list[english] = line
		end
	end
end

-- The words of the kit and of every system in the game.
function Say.collect()
	Say.add(require(script.Parent.Words) :: any)
	local systems = ReplicatedStorage:FindFirstChild("Systems")
	for _, folder in if systems then systems:GetChildren() else {} do
		local module = folder:FindFirstChild("Text")
		if module and module:IsA("ModuleScript") then
			local ok, lines = pcall(require :: any, module)
			if ok and type(lines) == "table" then
				Say.add(lines)
			else
				warn(string.format("[UI] the words of %s do not load: %s", folder.Name, tostring(lines)))
			end
		end
	end
	-- Last, so that a name of content/ has one translation whatever a system says.
	Say.add(require(ReplicatedStorage.Content.Words) :: any)
end

function Say.language(): string
	return if Env.Prefs then Env.Prefs.Language() else "en"
end

local function fill(line: string, ...: any): string
	if select("#", ...) == 0 then
		return line
	end
	local ok, text = pcall(string.format, line, ...)
	return if ok then text else line
end

function Say.text(english: string, ...: any): string
	local language = Say.language()
	-- Nothing to translate in a number or a sign.
	if not string.find(english, "%a%a") or (words.es[english] and words.pt[english]) then
		local line = words[language] and words[language][english]
		return fill(line or english, ...)
	end
	missing[english] = true
	local line = words[language] and words[language][english]
	return fill(line or english, ...)
end

-- What a Text shows: "Feed", { "Reach %s", height }, a number, or a Live value or function giving one of these.
function Say.resolve(content: any): string
	if type(content) == "function" or (type(content) == "table" and getmetatable(content :: any) ~= nil) then
		content = content()
	end
	if type(content) == "table" then
		return Say.text(table.unpack(content))
	elseif type(content) == "number" then
		Say.language() -- the comma depends on it
		return Text.stars(content)
	end
	return if content == nil or content == "" then "" else Say.text(tostring(content))
end

function Say.gaps(): { string }
	local list = {}
	for english in missing do
		if not (words.es[english] and words.pt[english]) then
			table.insert(list, english)
		end
	end
	table.sort(list)
	return list
end

function Say.setLanguage(language: string)
	Text.SetLanguage(language)
	Num.SetLanguage(language)
end

return Say
