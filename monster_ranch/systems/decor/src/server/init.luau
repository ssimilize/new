--[[
	Decor, server: the chest of pieces, where they stand, hearts to spend, favourite foods.

	Save      spent (hearts); owned[id] = count; placed.s<n> = { id, x, z, turn }; seen = { open, pages } what brought
	          its presents already; loved[line] = food
	Global    plots.p<n>.decor = placed, through Ranch:RegisterVisitorView
	Actions   Buy, Place, Move, Away, Treat        Event   Gift
	Topics    Bought, Given, Placed, Loved
	API       README.md. Hearts are never taken from a pet: what is spent is counted here.
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Worlds = require(replicated.Content.Worlds)
local shared = replicated.Systems.Decor
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Server = {
	Name = "Decor",
	Dependencies = { "Pets", "Worlds" },
	OptionalDependencies = { "Ranch" },
	Profile = {
		Version = 1,
		Default = function()
			return { spent = 0, owned = {}, placed = {}, seen = { open = 0, pages = {} }, loved = {} }
		end,
	},
}

local ctx, Pets, Highest

-- ─── Hearts ──────────────────────────────────────────────────────────────────────────

function Server:Hearts(player): number
	local save = ctx:Section(player)
	if not save then
		return 0
	end
	local pets = {}
	for _, line in Pets:Lines(player) do
		pets[line] = Pets:Get(player, line)
	end
	return Rules.hearts(pets, save.spent)
end

-- All of it or nothing.
function Server:SpendHearts(player, count: number, why: string): boolean
	local save = ctx:Section(player)
	if not save or type(count) ~= "number" or count ~= math.floor(count) or count < 0 then
		return false
	end
	local have = self:Hearts(player)
	if have < count then
		return false
	end
	save.spent += count
	ctx:Dirty(player, "spent")
	ctx.Analytics.Economy(player, false, "Hearts", count, have - count, why)
	return true
end

-- ─── The chest ───────────────────────────────────────────────────────────────────────

function Server:Count(player, id: string): number
	local save = ctx:Section(player)
	return if save then save.owned[id] or 0 else 0
end

local function add(player, id: string, count: number)
	local save = ctx:Section(player)
	save.owned[id] = math.min(Config.OWNED, (save.owned[id] or 0) + count)
	ctx:Dirty(player, "owned", id)
end

-- Presents of other systems (seasons, the shop). Returns how many she has now.
function Server:Give(player, id: string, count: number?, why: string?): number
	local save = ctx:Section(player)
	if not save or not Decor.ById[id] then
		return 0
	end
	add(player, id, math.max(1, math.floor(count or 1)))
	ctx.Net:Fire(player, "Gift", { ids = { id }, why = why or "gift" })
	ctx.Bus:Publish("Given", player, { id = id, why = why or "gift" })
	return save.owned[id]
end

function Server:Placed(player): Rules.Placed
	local out = {}
	for slot, spot in ctx:Section(player).placed do
		out[slot] = table.clone(spot)
	end
	return out
end

local function buy(player, args)
	local row = Decor.ById[args.id]
	if Server:Count(player, args.id) > args.have then
		return { count = Server:Count(player, args.id), hearts = Server:Hearts(player) } -- bought already, the answer got lost
	end
	if row.hearts <= 0 then
		ctx:Fail("You find it on the road of its season.")
	end
	if not Rules.open(args.id, Highest(player)) then
		ctx:Fail("Fly to its world first.")
	end
	if Server:Count(player, args.id) >= Config.OWNED then
		ctx:Fail("Your chest is full of those.")
	end
	if not Server:SpendHearts(player, row.hearts, "decor") then
		ctx:Fail("Wishes and pats bring more hearts.")
	end
	add(player, args.id, 1)
	ctx.Bus:Publish("Bought", player, { id = args.id })
	return { count = Server:Count(player, args.id), hearts = Server:Hearts(player) }
end

-- ─── The grass ───────────────────────────────────────────────────────────────────────

local function put(player, slot: string, id: string, args)
	local save = ctx:Section(player)
	local spot = { id = id, x = args.x, z = args.z, turn = args.turn }
	save.placed[slot] = spot
	ctx:Dirty(player, "placed", slot)
	return { slot = slot, x = spot.x, z = spot.z, turn = spot.turn }
end

local function place(player, args)
	local save = ctx:Section(player)
	for slot, spot in save.placed do
		if spot.id == args.id and spot.x == args.x and spot.z == args.z and spot.turn == args.turn then
			return { slot = slot, x = spot.x, z = spot.z, turn = spot.turn } -- it stands there already, the answer got lost
		end
	end
	if Rules.count(save.placed, args.id) >= Server:Count(player, args.id) then
		ctx:Fail("That one is not in your chest.")
	end
	local slot = Rules.slot(save.placed)
	if not slot then
		ctx:Fail("The ranch is full. Put something away first.")
	end
	if not Rules.fits(save.placed, args.id, args.x, args.z) then
		ctx:Fail("Something stands there already.")
	end
	local answer = put(player, slot, args.id, args)
	ctx.Bus:Publish("Placed", player, { id = args.id })
	return answer
end

local function move(player, args)
	local save = ctx:Section(player)
	local spot = save.placed[args.slot]
	if not spot then
		ctx:Fail("That one is not on the grass.")
	end
	if not Rules.fits(save.placed, spot.id, args.x, args.z, args.slot) then
		ctx:Fail("Something stands there already.")
	end
	return put(player, args.slot, spot.id, args)
end

local function away(player, args)
	local save = ctx:Section(player)
	if save.placed[args.slot] then -- asked twice is not a mistake
		save.placed[args.slot] = nil
		ctx:Dirty(player, "placed", args.slot)
	end
	return { slot = args.slot }
end

-- ─── Presents of the worlds ──────────────────────────────────────────────────────────

-- What the open worlds and the full pages have not brought yet.
local function presents(player)
	local save, WorldsServer = ctx:Section(player), ctx:GetSystem("Worlds")
	local highest = Highest(player)
	if save.seen.open < highest then
		local ids = {}
		for index = save.seen.open + 1, highest do
			local id = Config.WELCOME[Worlds.List[index].id]
			add(player, id, 1)
			table.insert(ids, id)
		end
		save.seen.open = highest
		ctx:Dirty(player, "seen")
		ctx.Net:Fire(player, "Gift", { ids = ids, why = "world" })
	end
	for _, page in WorldsServer:Pages(player) do
		if Worlds.List[page] and not table.find(save.seen.pages, page) then
			table.insert(save.seen.pages, page)
			ctx:Dirty(player, "seen")
			local ids = Config.PAGE[Worlds.List[page].id]
			for _, id in ids do
				add(player, id, 1)
			end
			ctx.Net:Fire(player, "Gift", { ids = table.clone(ids), why = "page" })
		end
	end
end

-- ─── Food ────────────────────────────────────────────────────────────────────────────

local function treat(player, args)
	if not Pets:Has(player, args.line) then
		ctx:Fail("She does not live here yet.")
	end
	if not Rules.grows(args.food, Highest(player)) then
		ctx:Fail("Fly to its world first.")
	end
	local save, taste = ctx:Section(player), Rules.taste(args.line, args.food)
	local first = taste == "love" and save.loved[args.line] == nil
	if first then
		save.loved[args.line] = args.food
		ctx:Dirty(player, "loved", args.line)
		Pets:AddHearts(player, args.line, 1)
		ctx.Bus:Publish("Loved", player, { line = args.line, food = args.food })
	end
	return { taste = taste, first = first, hearts = Server:Hearts(player) }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Server.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Highest = function(player): number
		return math.min(#Worlds.List, ctx:GetSystem("Worlds"):Highest(player))
	end
	for name, fn in { Buy = buy, Place = place, Move = move, Away = away, Treat = treat } do
		ctx.Net:Handle(name, fn)
	end
	ctx.Bus:Subscribe("Worlds.Opened", presents)
	ctx.Bus:Subscribe("Worlds.PageDone", presents)
end

function Server.Start()
	if ctx:HasSystem("Ranch") then
		ctx:GetSystem("Ranch"):RegisterVisitorView("decor", function(player)
			local placed = Server:Placed(player)
			return if next(placed) then placed else nil
		end)
	end
end

function Server.PlayerAdded(player)
	local save = ctx:Section(player)
	local tidy = Rules.tidy(save.placed, save.owned)
	if Rules.count(tidy) ~= Rules.count(save.placed) then
		save.placed = tidy -- what cannot stand any more lies in the chest
	end
	presents(player)
end

return Server
