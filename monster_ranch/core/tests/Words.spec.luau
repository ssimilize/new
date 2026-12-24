-- The names of content/ have a line in Spanish and Portuguese, and the open world says one English key in one way only.
local fs = require("@lune/fs")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Words, Release = t.Content("Words"), t.Content("Release")
	local LANGUAGES = { "es", "pt" }

	-- The Text of every system that runs in the open world: all but those of the old game.
	local texts: { { system: string, lines: any } } = {}
	local folders = fs.readDir(t.Root .. "/systems")
	table.sort(folders)
	for _, folder in folders do
		local name = string.gsub("_" .. folder, "_(%w)", string.upper)
		local old = table.find(Release.Only.sky, name) ~= nil
		if not old and fs.isFile(t.Root .. "/systems/" .. folder .. "/src/shared/Text.luau") then
			table.insert(texts, { system = folder, lines = t.Shared(name, "Text") })
		end
	end

	local function lineOf(language: string, english: string): string?
		local line = Words[language][english]
		if line then
			return line
		end
		for _, text in texts do
			local other = (text.lines[language] or {})[english]
			if other then
				return other
			end
		end
		return nil
	end

	local function names(): { string }
		local list = {}
		local function add(...: string)
			for _, name in { ... } do
				table.insert(list, name)
			end
		end
		for _, row in t.Content("Firsts").List do
			add(row.name)
		end
		for _, row in t.Content("Stuffs").List do
			add(row.name, row.text)
		end
		for _, row in t.Content("Coats").List do
			add(row.name, row.weather)
		end
		for _, row in t.Content("Powers").List do
			add(row.name, table.unpack(row.world))
		end
		for _, row in t.Content("Dreams").All do
			add(row.name)
		end
		for _, row in t.Content("Big").SIZES do
			add(row.name)
		end
		for _, row in t.Content("Foods").List do
			add(row.name)
		end
		for _, row in t.Content("Works").List do
			add(row.name, row.what)
		end
		for _, row in t.Content("Ways").List do
			add(row.sign, row.act)
		end
		for _, row in t.Content("Memories").List do
			add(row.name)
		end
		for _, row in t.Content("Lands").List do
			add(row.name)
		end
		return list
	end

	describe("Words", function()
		it("has every name of content in Spanish and Portuguese", function()
			local missing = {}
			for _, english in names() do
				for _, language in LANGUAGES do
					if not lineOf(language, english) then
						table.insert(missing, language .. ": " .. english)
					end
				end
			end
			expect(table.concat(missing, " | ")).toBe("")
		end)

		it("has the same keys in both languages", function()
			local lonely = {}
			for _, language in LANGUAGES do
				local other = if language == "es" then "pt" else "es"
				for english in Words[language] do
					if not Words[other][english] then
						table.insert(lonely, other .. ": " .. english)
					end
				end
			end
			table.sort(lonely)
			expect(table.concat(lonely, " | ")).toBe("")
		end)

		it("leaves no English key that two systems translate in two ways", function()
			local twice = {}
			for _, language in LANGUAGES do
				local seen: { [string]: { system: string, line: string } } = {}
				for _, text in texts do
					for english, line in text.lines[language] or {} do
						local first = seen[english]
						if not first then
							seen[english] = { system = text.system, line = line }
						elseif first.line ~= line and not Words[language][english] then
							table.insert(
								twice,
								`{language} "{english}": {first.system} "{first.line}", {text.system} "{line}"`
							)
						end
					end
				end
			end
			table.sort(twice)
			expect(table.concat(twice, " | ")).toBe("")
		end)

		it("keeps a short name short enough for its sign", function()
			local long = {}
			for _, english in names() do
				local length = utf8.len(english) :: number
				for _, language in LANGUAGES do
					local line = lineOf(language, english)
					if line and length <= 24 and (utf8.len(line) :: number) > 1.6 * length + 6 then
						table.insert(long, language .. ": " .. english .. " = " .. line)
					end
				end
			end
			expect(table.concat(long, " | ")).toBe("")
		end)
	end)
end
