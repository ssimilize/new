--[[
	Prints every English text of the pieces, sets and slots that has no Spanish or Portuguese yet.
		lune run systems/hero_studio/tools/words
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
Loader.setGlobal("warn", function() end)
local function get(name)
	return Loader.get("Systems.HeroStudio." .. name)
end
local Rows, Slots = get("Rows"), get("Slots")
local fine, Text = pcall(get, "Text")
local own = if fine then Text else { es = {}, pt = {} }
local others = { es = {}, pt = {} }
for _, system in { "HeroHair", "HeroWear", "HeroWings", "HeroFx", "Hero" } do
	local has, words = pcall(function()
		return Loader.get("Systems." .. system .. ".Text")
	end)
	for language, list in if has then words else {} do
		for key, value in list do
			others[language][key] = value
		end
	end
end
local seen = {}
local function say(text)
	if text and not seen[text] then
		seen[text] = true
		if not ((own.es[text] or others.es[text]) and (own.pt[text] or others.pt[text])) then
			print(text)
		end
	end
end
for _, row in Rows.List do
	say(row.name)
	say(row.line)
end
for _, set in Rows.Sets do
	say(set.name)
	say(set.idea)
end
for _, slot in Slots.LIST do
	say(slot.name)
end
