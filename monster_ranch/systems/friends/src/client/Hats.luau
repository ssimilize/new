-- Hats.piece(id) -> what the critters call it (core/client/Critters/Wear), or nil when nobody has made it yet. id = content/Toys, "toon_party".
local Players = game:GetService("Players")

local Hats = {}

function Hats.piece(id: any): string?
	local name = if type(id) == "string" then string.match(id, "_(.+)$") else nil
	local Wear = require((Players.LocalPlayer :: any).PlayerScripts.Core.Critters.Wear) :: any
	return if name and Wear.HATS[name] then name else nil
end

return Hats
