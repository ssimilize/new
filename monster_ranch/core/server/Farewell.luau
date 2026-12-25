--!strict
--[[
	Farewell: the sentence Roblox shows to somebody whose ranch could not be opened. The interface is not there yet, so the server says it
	in the language of her Roblox account: English, Spanish or Portuguese (content/Words).

		Farewell.say(localeId, english) -> text
]]

local Words = require(game:GetService("ReplicatedStorage").Content.Words) :: any

local Farewell = {}

function Farewell.say(localeId: string?, english: string): string
	local words = Words[string.sub(string.lower(localeId or "en"), 1, 2)]
	return words and words[english] or english
end

return Farewell
