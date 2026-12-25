--[[
	Great, server: what the works of the last places share: telling everybody, the washing line, and a great one in the yard.

		local great = Great.new(ctx, { Mount, Home, Big })
		great:tell(kind, player, row | nil)          global[kind]["u<id>"]
		great:atLine(player) -> boolean
		great:near(player, recipe, size, beyond) -> nil | why      is she beside her own piece of that size?
		great:shrink(player, recipe) -> boolean      true: it is small now (or gone); false: try again later
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeRules = require(replicated.Systems.Home.Rules)
local Config = require(replicated.Systems.Work.Config)

local Great = {}
Great.__index = Great

function Great.new(ctx: any, tools: any): any
	return setmetatable({ ctx = ctx, tools = tools }, Great)
end

function Great:tell(kind: string, player: any, row: any)
	local global, name = self.ctx:Global(), "u" .. player.UserId
	if row == nil and global[kind][name] == nil then
		return
	end
	global[kind][name] = row
	self.ctx:DirtyGlobal(kind, name)
end

function Great:atLine(player: any): boolean
	local x, z = self.tools.Home:Spot(player, Config.LINE.x, Config.LINE.z)
	return x ~= nil and self.tools.Mount:Near(player, x, z, Config.LINE.near)
end

function Great:near(player: any, recipe: string, size: number, beyond: number): string?
	local _, piece = self.tools.Home:Find(player, recipe)
	if not piece or piece.size < size or self.tools.Mount:Busy(player) then
		return "Not just now."
	end
	local x, z = self.tools.Home:Spot(player, piece.x, piece.z)
	if not x or not self.tools.Mount:Near(player, x, z, HomeConfig.ROUND[piece.size + 1] + beyond) then
		return "It is too far away."
	end
	return nil
end

function Great:shrink(player: any, recipe: string): boolean
	local slot, piece = self.tools.Home:Find(player, recipe)
	return not slot
		or piece.size == 0
		or self.tools.Big:SetSize(player, HomeRules.key(player.UserId, slot), 0)
end

return Great
