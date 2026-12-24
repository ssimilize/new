--[[
	The house that breathes (way 13, design/wild/WAYS.md): one of the eight cottages of the washing street is no house. Somebody has pulled it
	on like a coat and holds its breath whenever one looks too long. Whoever takes the Big out of it has found it: it turns round,
	blushes, and waits for somebody of its own size who sits down with it (Ways.Turn). A real house just gets small; that is a slip,
	and after the second one it has to sneeze.

	Session ways.house = the row of Ways and   key = the house (Land)   wrong = n   sneezes = true | nil
	Each player has her own; another day, or after it has got away, it wears another house.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Rules = require(Shared.Rules)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local House = {}

local WAY = "house"
local NEAR = 70 -- studs from which one can take the Big out of a house

local ctx: any
local shelf: any

local function houses(): { any }
	local spot, list = Config.WAYS[WAY].spot, {}
	local land = Rules.world(spot)
	for _, row in shelf.Land:Things(land.x, land.z, spot.reach) do
		if string.match(row.recipe, "/cottage$") then
			table.insert(list, row)
		end
	end
	table.sort(list, function(a, b)
		return a.key < b.key
	end)
	return list
end

-- Which house it wears for her today.
function House.Pick(player: any, row: any)
	local list = {}
	for _, one in houses() do
		if shelf.Big:Size(one.key) == one.natural and one.key ~= row.key then
			table.insert(list, one)
		end
	end
	if #list == 0 then
		return
	end
	local rng = Rng.new(Rng.hash(`house {player.UserId} {Rules.day(ctx:Exact())} {row.tries or 0}`))
	row.key, row.wrong, row.sneezes = list[1 + math.floor(rng:Next() * #list)].key, 0, nil
	ctx:DirtySession(player, "ways")
end

local SHAKES = 1 -- seconds a real one stays small
local back: { any } = {}

local function sized(player: any, news: any)
	local row = player and shelf.Ways.Of(player, WAY)
	if not row or not row.key or row.wait or news.size >= (news.was or 9) then
		return
	end
	local thing = shelf.Land:Thing(news.key)
	if
		not thing
		or not string.match(thing.recipe, "/cottage$")
		or not shelf.Mount:Near(player, thing.x, thing.z, NEAR)
	then
		return
	end
	if news.key == row.key then
		shelf.Ways.Turn(player, WAY, thing.x, thing.z, 0)
	elseif news.was == thing.natural then
		row.wrong += 1
		-- a real house shakes itself and is large again: its light may not fill the hand she still needs
		table.insert(back, { player = player, key = news.key, at = ctx:Exact() + SHAKES })
		row.sneezes = row.wrong >= 2 or nil
		ctx:DirtySession(player, "ways")
	end
end

-- It has waited and nobody of its size came: tomorrow's house already today, and it breathes deeper.
function House.Look()
	for index = #back, 1, -1 do
		local one = back[index]
		if ctx:Exact() >= one.at then
			table.remove(back, index)
			if ctx:Section(one.player) then
				shelf.Big:GiveBack(one.player, one.key)
			end
		end
	end
	for _, player in ctx:Players() do
		local row = shelf.Ways.Of(player, WAY)
		if not row then
			continue
		elseif row.wait then
			row.turned = true
		elseif row.turned then
			row.turned = nil
			shelf.Ways.Slip(player, WAY)
			House.Pick(player, row)
		elseif not row.key or shelf.Big:Size(row.key) ~= shelf.Land:Thing(row.key).natural then
			-- none yet, or somebody else has made it small
			House.Pick(player, row)
		end
	end
end

function House.Init(context: any, itsShelf: any)
	ctx, shelf = context, itsShelf
	table.clear(back)
	ctx.Bus:Subscribe("Big.Sized", sized)
	ctx:Every(1, House.Look)
end

return House
