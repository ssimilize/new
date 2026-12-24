--[[
	Writes Index.luau: what Rows says of every piece, so that the game loads a piece only when somebody wears it. After a new piece,
	or another name, line, set, tier, channels, first, sound, icon, way or hidden in one:
		lune run systems/hero_studio/tools/index            writes it and says what is new
		lune run systems/hero_studio/tools/index -- --look  only says it
	One line a piece, sorted. (A new piece needs a number for the short code, too: tools/numbers.)
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init(ROOT)
Loader.setGlobal("warn", function() end)
local FILE = "systems/hero_studio/src/shared/Index.luau"

local Rows = Loader.get("Systems.HeroStudio.Rows")

local function write(value: any): string
	if type(value) == "table" then
		local out = {}
		if #value > 0 then
			for i, one in value do
				out[i] = write(one)
			end
		else
			local keys = {}
			for key in value do
				table.insert(keys, key)
			end
			table.sort(keys)
			for i, key in keys do
				out[i] = key .. " = " .. write(value[key])
			end
		end
		return if #out == 0 then "{}" else "{ " .. table.concat(out, ", ") .. " }"
	end
	return if type(value) == "string" then string.format("%q", value) else tostring(value)
end

local lines, broken = {}, 0
for path, file in Rows.files() do
	local fine, piece = pcall(Loader.require, file)
	if fine and type(piece) == "table" then
		table.insert(lines, string.format("\t[%q] = %s,", path, write(Rows.read(piece))))
	else
		broken += 1
		print("does not load, not in the index:", path, piece)
	end
end
table.sort(lines)

local before = {}
for _, line in string.split(string.gsub(fs.readFile(FILE), "\r", ""), "\n") do
	before[line] = true
end
local new = 0
for _, line in lines do
	if not before[line] then
		new += 1
		if new <= 20 then
			print("new or other:", string.match(line, '"([^"]+)"'))
		end
	end
end
print(#lines .. " pieces, " .. new .. " new or other, " .. broken .. " broken")
if process.args[#process.args] ~= "--look" then
	fs.writeFile(
		FILE,
		table.concat({
			"--!strict",
			"-- Made by `lune run systems/hero_studio/tools/index`: never by hand. What Rows says of each piece of the systems hero*.",
			"-- stylua: ignore",
			"return {",
			table.concat(lines, "\n"),
			"} :: { [string]: any }",
			"",
		}, "\n")
	)
end
