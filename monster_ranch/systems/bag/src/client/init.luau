--[[
	Bag, client.  Bag:Count(kind, id?) -> n
	Still to come: what you got flies to its place (event Got), the basket, the pocket.
]]

local Bag = { Name = "Bag" }

local ctx: any

function Bag:Count(kind: string, id: string?): number
	local sum = 0
	for key, n in ctx.Store:Get("profile.Bag." .. kind) or {} do
		sum += if id == nil or id == key then n else 0
	end
	return sum
end

function Bag.Init(context)
	ctx = context
end

return Bag
