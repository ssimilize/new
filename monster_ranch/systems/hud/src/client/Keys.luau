--[[
	Keys: what stands on a key. A KeyCode is a place on the American keyboard; on a French one the letter there is another.
		Keys.letter(code) -> string      Keys.typing() -> boolean: she plays with keys now, not with a finger or a pad
]]

local UserInputService = game:GetService("UserInputService")

local Keys = {}

-- The row of numbers is a row of numbers everywhere, also where it types & and é without shift.
local DIGITS = { One = "1", Two = "2", Three = "3", Four = "4" }

function Keys.letter(code: Enum.KeyCode): string
	if DIGITS[code.Name] then
		return DIGITS[code.Name]
	end
	local ok, text = pcall(function()
		return (UserInputService :: any):GetStringForKeyCode(code)
	end)
	return if ok and type(text) == "string" and string.find(text, "%S") then string.upper(text) else code.Name
end

function Keys.typing(Env: any): boolean
	return not Env.Pad() and UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
end

return Keys
