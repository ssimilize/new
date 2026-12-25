--[[
	Bag, server: stars, stuffs, treats, pocketed things and dream things. The only purse of the game.

	Save      star = { all = n }, stuff = { [stuff id] = n }, treat = { [food id] = n }, thing = { [recipe] = n }, dream = { [id] = n },
	          dye = { [coat id] = n }
	          A recipe is "toon/cottage". Nothing at zero is kept.

	API
	  Bag:Add(player, kind, id, n, why) -> added       less than n when there is no room; what is too much of treat and dye
	                                                   becomes stitches (Land:Stitch)
	  Bag:Take(player, kind, id, n, why) -> boolean    all of it or nothing; topic Spent
	  Bag:Count(player, kind, id?) -> n                without id: of all of this kind
	  Bag:List(player, kind) -> { [id] = n }           a copy
	  Bag:Room(player, kind) -> n
	  Bag:RegisterRoom(name, fn(player, kind) -> more) a bigger home, a bigger bag
]]

local Providers = require(game:GetService("ReplicatedStorage").Packages.Providers)

local KINDS = { star = math.huge, stuff = 9999, treat = 30, thing = 12, dream = 99, dye = 40 } -- how many of a kind fit

local HEM = { treat = true, dye = true } -- what flies to the hem when it is full; a thing waits where it is

local Bag = {
	Name = "Bag",
	OptionalDependencies = { "Land" }, -- asked only while the game runs
	Profile = {
		Version = 1,
		Default = function()
			return { star = {}, stuff = {}, treat = {}, thing = {}, dream = {}, dye = {} }
		end,
	},
}

local ctx
local rooms = Providers.new("Bag.Room")

function Bag:RegisterRoom(name: string, fn)
	return rooms:Register(name, fn)
end

local function shelf(player: any, kind: string): { [string]: number }
	assert(KINDS[kind], "the bag has no " .. tostring(kind))
	return ctx:Section(player)[kind]
end

function Bag:Count(player: any, kind: string, id: string?): number
	local has = shelf(player, kind)
	if id then
		return has[id] or 0
	end
	local sum = 0
	for _, n in has do
		sum += n
	end
	return sum
end

function Bag:List(player: any, kind: string): { [string]: number }
	return table.clone(shelf(player, kind))
end

function Bag:Room(player: any, kind: string): number
	return KINDS[kind] + rooms:Sum(player, kind) - Bag:Count(player, kind)
end

local function change(player: any, kind: string, id: string, by: number)
	local has = shelf(player, kind)
	local now = (has[id] or 0) + by
	has[id] = if now > 0 then now else nil
	ctx:Dirty(player, kind) -- the whole shelf: an id may hold a slash, never a dot
end

function Bag:Add(player: any, kind: string, id: string, n: number, why: string): number
	assert(n >= 0 and n % 1 == 0, "whole numbers only")
	local added = math.max(0, math.min(n, Bag:Room(player, kind)))
	if added > 0 then
		change(player, kind, id, added)
		local got = { kind = kind, id = id, n = added, why = why }
		ctx.Net:Fire(player, "Got", got)
		ctx.Bus:Publish("Got", player, got)
	end
	-- Too much is a stitch (NUMBERS.md 21.27): treats and dye that find no room fly to the hem of the folded land.
	if n > added and HEM[kind] then
		local Land = ctx:GetSystem("Land")
		if Land and Land.Stitch then
			Land:Stitch(player, n - added, why)
			ctx.Net:Fire(player, "Hem", { kind = kind, n = n - added })
		end
	end
	return added
end

function Bag:Take(player: any, kind: string, id: string, n: number, why: string): boolean
	assert(n >= 0 and n % 1 == 0, "whole numbers only")
	if Bag:Count(player, kind, id) < n then
		return false
	end
	if n > 0 then
		change(player, kind, id, -n)
		ctx.Bus:Publish("Spent", player, { kind = kind, id = id, n = n, why = why })
	end
	return true
end

function Bag.Init(context)
	ctx = context
end

return Bag
