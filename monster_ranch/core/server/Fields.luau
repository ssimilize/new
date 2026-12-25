--!strict
--[[
	Fields: the fields of a custom event as Roblox takes them: CustomField01 to CustomField03 and nothing else.

		Fields.of({ line = "onceling", size = "2" }) -> { CustomField01 = "line onceling", CustomField02 = "size 2" }
]]

local Fields = {}

function Fields.of(fields: { [string]: any }?): { [string]: string }?
	if not fields then
		return nil
	end
	local names, out = {}, {}
	for name in fields do
		table.insert(names, name)
	end
	table.sort(names)
	for index = 1, math.min(#names, 3) do
		out["CustomField0" .. index] = names[index] .. " " .. tostring(fields[names[index]])
	end
	return out
end

return Fields
