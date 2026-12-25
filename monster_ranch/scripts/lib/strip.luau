--[[
	A script without what only people read: comments, indentation, blanks at the ends of lines. Every line keeps its number, so an error in
	the game names the same line as the file; strings stay as they are, and so do the lines that speak to the compiler (`--!native`).
		local strip = require("./lib/strip")
		local short = strip(source)           the text; whoever writes it to a file asks strip.same first
		strip.same(source, short)             true when the compiler makes the same thing of both, line numbers included
		strip.unchecked(short)                with `--!nocheck` in its head: Studio, which reads the types of every script when it
		                                      opens a place, passes this one over
]]

local luau = require("@lune/luau")

local Strip = {}

-- The end of a string that begins at `at` with this mark: the place of its last character.
local quoted: (source: string, at: number, mark: string) -> number

-- The end of { ... } inside a string in backticks.
local function braced(source: string, at: number): number
	local depth, place = 0, at
	while true do
		local found = string.find(source, "[{}\"'`]", place)
		if not found then
			return #source
		end
		local mark = string.sub(source, found, found)
		if mark == "{" then
			depth += 1
		elseif mark == "}" then
			depth -= 1
			if depth == 0 then
				return found
			end
		else
			found = quoted(source, found, mark)
		end
		place = found + 1
	end
end

function quoted(source: string, at: number, mark: string): number
	local place, stops = at + 1, if mark == "`" then "[\\`{]" else "[\\" .. mark .. "]"
	while true do
		local found = string.find(source, stops, place)
		if not found then
			return #source
		end
		local char = string.sub(source, found, found)
		if char == mark then
			return found
		end
		place = if char == "{" then braced(source, found) + 1 else found + 2
	end
end

function Strip.text(source: string): string
	local out, code = {}, {}
	local from, place = 1, 1
	local function flush()
		if #code > 0 then
			local text = string.gsub(table.concat(code), "[ \t\r]*\n[ \t\r]*", "\n")
			table.insert(out, text)
			table.clear(code)
		end
	end
	while true do
		local at = string.find(source, "[%-\"'`%[]", place)
		if not at then
			break
		end
		local mark = string.sub(source, at, at)
		if mark == "-" then
			if string.sub(source, at + 1, at + 1) ~= "-" then
				place = at + 1
				continue
			end
			local _, open, level = string.find(source, "^%[(=*)%[", at + 2)
			local stop: number
			if open then
				local _, last = string.find(source, "]" .. (level :: string) .. "]", open + 1, true)
				stop = last or #source
			else
				stop = (string.find(source, "\n", at, true) or #source + 1) - 1
			end
			if not open and string.sub(source, at + 2, at + 2) == "!" then
				place = stop + 1
				continue
			end
			table.insert(code, string.sub(source, from, at - 1))
			local _, lines = string.gsub(string.sub(source, at, stop), "\n", "")
			-- a comment in the middle of a line stood between two words
			table.insert(code, if lines > 0 then string.rep("\n", lines) elseif open then " " else "")
			from, place = stop + 1, stop + 1
		else
			local stop: number
			if mark == "[" then
				local _, open, level = string.find(source, "^%[(=*)%[", at)
				if not open then
					place = at + 1
					continue
				end
				local _, last = string.find(source, "]" .. (level :: string) .. "]", open + 1, true)
				stop = last or #source
			else
				stop = quoted(source, at, mark)
			end
			table.insert(code, string.sub(source, from, at - 1))
			flush()
			table.insert(out, string.sub(source, at, stop))
			from, place = stop + 1, stop + 1
		end
	end
	table.insert(code, string.sub(source, from))
	flush()
	return (string.gsub(string.gsub(table.concat(out), "^[ \t]+", ""), "[ \t]+$", ""))
end

-- The first line before the code that is free or already says how to check becomes the mark: no line may move.
function Strip.unchecked(source: string): string
	local at = 1
	while at <= #source do
		local stop = string.find(source, "\n", at, true) or #source + 1
		local line = string.gsub(string.sub(source, at, stop - 1), "\r$", "")
		if line == "" or line == "--!strict" or line == "--!nonstrict" then
			return string.sub(source, 1, at - 1) .. "--!nocheck" .. string.sub(source, stop)
		elseif string.sub(line, 1, 3) ~= "--!" then
			break
		end
		at = stop + 1
	end
	return source
end

local HOW = { optimizationLevel = 1, debugLevel = 1, coverageLevel = 0 }
function Strip.same(source: string, short: string): boolean
	local ok, a, b = pcall(function()
		return luau.compile(source, HOW), luau.compile(short, HOW)
	end)
	return ok and a == b
end

return setmetatable(Strip, {
	__call = function(_, source: string): string
		return Strip.text(source)
	end,
})
