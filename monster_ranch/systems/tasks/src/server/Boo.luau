--[[
	Boo, server: hears that a kitten has become big, and looks who stood there with its back to it. One loud answer from all of them,
	stars and a treat for the first; the same one is worth nothing twice in a game day, and after TWICE of them it is only fun.

		Save  boo = { day, n }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Foods = require(ReplicatedStorage.Content.Foods)
local Boo = require(ReplicatedStorage.Systems.Tasks.Boo)
local Rules = require(ReplicatedStorage.Systems.Tasks.Rules)

local Server = {}

local ctx: any
local shelf: any
local known: { [string]: boolean } = {} -- [user:key] = it was worth something today
local today = -1

local function pay(player: any, it: any, size: number, at: any): number
	local day = Rules.day(shelf.Now())
	local mine, who = ctx:Section(player).boo, player.UserId .. ":" .. it.key
	if mine.day ~= day then
		mine.day, mine.n = day, 0
	end
	if today ~= day then
		today = day
		table.clear(known)
	end
	if known[who] or mine.n >= Boo.TWICE then
		return 0
	end
	known[who] = true
	mine.n += 1
	ctx:Dirty(player, "boo")
	local stars = Boo.stars(it, size)
	local Bag = ctx:GetSystem("Bag")
	Bag:Add(player, "star", "all", stars, "boo")
	local foods = {}
	for _, food in Foods.List do
		if food.world == shelf.Land:At(at.x, at.z) then
			table.insert(foods, food.id)
		end
	end
	if #foods > 0 then
		Bag:Add(player, "treat", foods[it.id % #foods + 1], 1, "boo")
	end
	return stars
end

local function sized(player: any, news: any)
	local Wild = shelf.Wild
	if not player or news.was ~= 0 or not news.size or news.size < 1 or not Wild then
		return
	elseif shelf.Mount:Lead(player) ~= news.key or shelf.Mount:Busy(player) or not ctx:Section(player) then
		return
	end
	local at = shelf.Mount:Where(player)
	if not at then
		return
	end
	local first = nil
	for _, it in Wild:Near(at.x, at.z, 60) do
		if news.size > it.size and Boo.look(at, it) == "boo" then
			first = first or it
			Wild:Tell(it.key, Boo.start(it.id), Boo.JUMP)
			ctx:After(Boo.JUMP, function()
				Wild:Tell(it.key, "giggle", Boo.GIGGLE)
			end)
		end
	end
	if first then
		ctx.Net:Fire(player, "Boo", {
			x = first.x,
			z = first.z,
			studs = first.studs,
			stars = pay(player, first, news.size, at),
		})
	end
end

function Server.Init(context: any, itsShelf: any)
	ctx, shelf = context, itsShelf
	table.clear(known)
	ctx.Bus:Subscribe("Big.Sized", sized)
end

return Server
