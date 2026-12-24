--[[
	Gifts: a guest of the week brings something along (design/wild/NUMBERS.md 13.14). Held for the first time in its week, each of them
	leaves a thing for the home: a recipe of one open land, made of the stuff of the land it visits. Everybody gets the same from the
	same guest, and next week another one.

		local gifts = Gifts.new({ ctx, Wild })        hears Hold.Held by itself
		gifts:Of(line, land, now) -> id | nil         what it has with it
	Save      brought = { week = n, lines = { [line] = true } }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)

local Gifts = {}
Gifts.__index = Gifts

local MOST, LEAST = 26, 2 -- studs of half a width: neither a hall nor a crumb

function Gifts.new(env: any): any
	local self = setmetatable({ env = env, list = nil }, Gifts)
	env.ctx.Bus:Subscribe("Hold.Held", function(player, held)
		self:_held(player, held)
	end)
	return self
end

-- Every plain thing of the open lands, always in the same order.
function Gifts:_all(): { any }
	if not self.list then
		local Home = ReplicatedStorage.Systems.Home
		local Things = require(Home.Things) :: any
		self.list = {}
		for id in require(Home.Measure) :: any do
			local world = string.match(id, "^(%l+)/")
			local land = world and Lands.ById[world]
			local thing = land and Lands.open(land.id) and Things.get(id)
			if thing and thing.kind == "land" and thing.radius >= LEAST and thing.radius <= MOST then
				table.insert(self.list, { id = id, world = world })
			end
		end
		table.sort(self.list, function(a, b)
			return a.id < b.id
		end)
	end
	return self.list
end

function Gifts:Of(line: string, land: string, now: number): string?
	local list = {}
	for _, row in self:_all() do
		if row.world ~= land then
			table.insert(list, row.id)
		end
	end
	if #list == 0 then
		return nil
	end
	local n = Calendar.week(now) * 37 + table.find(Lines.List, Lines.ById[line]) * 53
	return list[n % #list + 1] .. "@" .. Lands.ById[land].stuff
end

function Gifts:_held(player: any, held: any)
	local ctx = self.env.ctx
	local who = held.key and self.env.Wild:Get(held.key)
	local Bag = ctx:GetSystem("Bag")
	if not who or not who.guest or not Bag or Bag:Room(player, "thing") < 1 then
		return -- no room: it keeps it until she has some
	end
	local save, week = ctx:Section(player), Calendar.week(ctx:Now())
	local brought = save.brought
	if brought.week ~= week then
		brought.week, brought.lines = week, {}
	elseif brought.lines[who.line] then
		return
	end
	local gift = self:Of(who.line, who.land, ctx:Now())
	if gift and Bag:Add(player, "thing", gift, 1, "guest") > 0 then
		brought.lines[who.line] = true
		ctx:Dirty(player, "brought")
	end
end

return Gifts
