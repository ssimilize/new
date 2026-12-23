--[[
	Writes Numbers.luau: every piece that has no place yet gets the next one of its slot. Never moves or removes a place.
		lune run systems/hero_studio/tools/numbers            says what is new and writes it
		lune run systems/hero_studio/tools/numbers -- --look  only says it
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init(ROOT)
Loader.setGlobal("warn", function(...)
	print("note", ...)
end)
local FILE = "systems/hero_studio/src/shared/Numbers.luau"
local MOST = 62 -- six bits, less 0 and 63

local Rows = Loader.get("Systems.HeroStudio.Rows")
local Slots = Loader.get("Systems.HeroStudio.Slots")
local Numbers = Loader.get("Systems.HeroStudio.Numbers")

local fresh = {}
local out = {}
for _, slot in Slots.LIST do
	local list = table.clone(Numbers[slot.id] or {})
	for _, row in Rows.Slot[slot.id] do
		if not table.find(list, row.id) and #list < MOST then
			table.insert(list, row.id)
			table.insert(fresh, row.path)
		end
	end
	if #list > 0 then
		table.insert(out, string.format('\t%s = { "%s" },', slot.id, table.concat(list, '", "')))
	end
end
print(#fresh .. " new: " .. table.concat(fresh, " "))
if process.args[#process.args] ~= "--look" and #fresh > 0 then
	local text = fs.readFile(FILE)
	local head = string.match(text, "^(.-return {\n)")
	fs.writeFile(FILE, head .. table.concat(out, "\n") .. "\n} :: { [string]: { string } }\n")
	process.exec("stylua", { FILE })
end
