--[[
	Toys, server: who has which toy, hat and trail, and what is worn.
	Save      { toys, hats, trails = { [id] = true }, worn = { [line] = hat }, trail = id or false, pages = { world number } }
	Actions   Buy, Wear, Trail        Event   Gift        Topics    Bought, Given, Worn
	Hearts are counted and spent by Decor. Others see hats through Ranch (`hats` in a plot) and trails through Flight.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local Worlds = require(replicated.Content.Worlds)
local Config = require(replicated.Systems.Toys.Config)
local Rules = require(replicated.Systems.Toys.Rules)

local Server = {
	Name = "Toys",
	Dependencies = { "Pets", "Worlds", "Decor" },
	OptionalDependencies = { "Ranch", "Flight" },
	Profile = {
		Version = 1,
		Default = function()
			return { toys = {}, hats = {}, trails = {}, worn = {}, trail = false, pages = {} }
		end,
	},
}

local ctx, Pets, DecorServer

local function highest(player): number
	return math.min(#Worlds.List, ctx:GetSystem("Worlds"):Highest(player))
end

local function add(player, id: string)
	local shelf = Rules.shelf(id)
	ctx:Section(player)[shelf][id] = true
	ctx:Dirty(player, shelf, id)
end

function Server:Has(player, id: string): boolean
	return Rules.kind(id) ~= nil and Rules.has(ctx:Section(player), id)
end

-- Presents of other systems (seasons, the shop). False when she has it already, so the giver can think of something else.
function Server:Give(player, id: string, why: string?): boolean
	if not ctx:Section(player) or not Rules.kind(id) or self:Has(player, id) then
		return false
	end
	add(player, id)
	ctx.Net:Fire(player, "Gift", { ids = { id }, why = why or "gift" })
	ctx.Bus:Publish("Given", player, { id = id, why = why or "gift" })
	return true
end

function Server:Worn(player): { [string]: string }
	local save = ctx:Section(player)
	return if save then table.clone(save.worn) else {}
end

local function buy(player, args)
	if Server:Has(player, args.id) then
		return { hearts = DecorServer:Hearts(player) } -- bought already: the answer got lost, or two fingers
	end
	if not Rules.open(args.id, highest(player)) then
		ctx:Fail("Fly to its world first.")
	end
	if not DecorServer:SpendHearts(player, Rules.price(args.id), Rules.kind(args.id)) then
		ctx:Fail("Wishes and pats bring more hearts.")
	end
	add(player, args.id)
	ctx.Bus:Publish("Bought", player, { id = args.id })
	return { hearts = DecorServer:Hearts(player) }
end

local function wear(player, args)
	if not Pets:Has(player, args.line) then
		ctx:Fail("She does not live here yet.")
	end
	local save = ctx:Section(player)
	local hat = if args.hat == "none" then nil else args.hat
	if hat and not Server:Has(player, hat) then
		ctx:Fail("That one is still in the wagon.")
	end
	if save.worn[args.line] ~= hat then
		save.worn[args.line] = hat
		ctx:Dirty(player, "worn", args.line)
		ctx.Bus:Publish("Worn", player, { line = args.line, hat = hat or "none" })
	end
	return { line = args.line, hat = args.hat }
end

local function trail(player, args)
	if args.id ~= "none" and not Server:Has(player, args.id) then
		ctx:Fail("That one is still in the wagon.")
	end
	ctx:Section(player).trail = if args.id == "none" then false else args.id
	ctx:Dirty(player, "trail")
	return { trail = args.id }
end

local function presents(player)
	local save = ctx:Section(player)
	for _, page in ctx:GetSystem("Worlds"):Pages(player) do
		if Worlds.List[page] and not table.find(save.pages, page) then
			table.insert(save.pages, page)
			ctx:Dirty(player, "pages")
			Server:Give(player, Config.PAGE[Worlds.List[page].id], "page")
		end
	end
end

function Server.Init(context)
	ctx = context
	Pets, DecorServer = ctx:GetSystem("Pets"), ctx:GetSystem("Decor")
	ctx.Net:Handle("Buy", buy)
	ctx.Net:Handle("Wear", wear)
	ctx.Net:Handle("Trail", trail)
	ctx.Bus:Subscribe("Worlds.PageDone", presents)
end

function Server.Start()
	if ctx:HasSystem("Ranch") then
		ctx:GetSystem("Ranch"):RegisterVisitorView("hats", function(player)
			local worn = Server:Worn(player)
			return if next(worn) then worn else nil
		end)
	end
	if ctx:HasSystem("Flight") then
		ctx:GetSystem("Flight"):RegisterTrail("Toys", function(player)
			local save = ctx:Section(player)
			return save and save.trail or nil
		end)
	end
end

function Server.PlayerAdded(player)
	local save = ctx:Section(player)
	for line, hat in table.clone(save.worn) do
		if not Lines.ById[line] or not Rules.has(save, hat) then
			save.worn[line] = nil
		end
	end
	if save.trail and Rules.kind(save.trail) ~= "trail" then
		save.trail = false
	end
	presents(player)
end

return Server
