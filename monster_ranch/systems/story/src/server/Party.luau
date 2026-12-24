--[[
	Party: two friends in the same first evening are on the bridge together (NUMBERS.md 22.2). Whoever stands there beside her friend of
	Roblox walks into that fight as a kitten; it stays the fight of the one who began it, and her own comes right after it.

		Party.new(ctx) -> party
		party:Friends(a, b) -> boolean                 friends on Roblox who do not hide from each other. Roblox takes a moment to say
		                                               so: until then no
		party:With(player, others, may) -> { player }  she, and up to MOST - 1 of the others who are her friends; may(other) = is she free
		party:Came(player, others)                     asks for all who are here, so that it is known when they get to the bridge
		party:Gone(player)
]]

local MOST = 4 -- in one fight (systems/ring Config.MOST)

local Party = {}
Party.__index = Party

function Party.new(ctx: any): any
	return setmetatable({ ctx = ctx, friends = {} :: { [any]: { [any]: boolean } } }, Party)
end

function Party:Friends(a: any, b: any): boolean
	local Hud = self.ctx:GetSystem("Hud")
	if a == b or Hud and Hud.Hidden and Hud:Hidden(a, b) then
		return false
	end
	local list = self.friends[a] or {}
	self.friends[a] = list
	if list[b] == nil then
		list[b] = false
		task.spawn(function()
			list[b] = self.ctx.Services.Players.IsFriendsWith(a, b.UserId) == true
		end)
	end
	return list[b]
end

function Party:With(player: any, others: { any }, may: (any) -> boolean): { any }
	local list = { player }
	for _, other in others do
		if #list < MOST and other ~= player and may(other) and self:Friends(player, other) then
			table.insert(list, other)
		end
	end
	return list
end

function Party:Came(player: any, others: { any })
	for _, other in others do
		self:Friends(player, other)
		self:Friends(other, player)
	end
end

function Party:Gone(player: any)
	self.friends[player] = nil
	for _, list in self.friends do
		list[player] = nil
	end
end

return Party
