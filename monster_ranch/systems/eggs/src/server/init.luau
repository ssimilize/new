--[[
	Eggs, server: the draw, the promise, the weather a player finds and the shell that waits to be opened.

	Save      hatched, misses (counting eggs since the last legendary), shell = Shell | false,
	          prints = { [world id] = paw prints of twins }
	Actions   Open                 Topics   Drawn
	API       README.md. Draw runs inside the landing of a flight: it never yields.
]]

local replicated = game:GetService("ReplicatedStorage")
local Coats = require(replicated.Content.Coats)
local Lines = require(replicated.Content.Lines)
local Providers = require(replicated.Packages.Providers)
local shared = replicated.Systems.Eggs
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Weather = require(shared.Weather)
local Places = require(replicated.Content.Worlds).List

local Eggs = {
	Name = "Eggs",
	Dependencies = { "Pets", "Worlds" },
	Profile = {
		Version = 1,
		Default = function()
			return { hatched = 0, misses = 0, shell = false, prints = {} }
		end,
	},
}

local ctx, Pets, Worlds
local better = Providers.new("Eggs.Odds")

function Eggs.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Worlds = ctx:GetSystem("Worlds")

	ctx.Net:Handle("Open", function(player)
		local save = ctx:Section(player)
		if save.shell then
			save.shell = false
			ctx:Dirty(player, "shell")
		end
	end)
end

-- ─── Nests and weather ───────────────────────────────────────────────────────────────

-- Who lives on the ranch, by line. Read only.
local function home(player): { [string]: any }
	local here = {}
	for _, id in Pets:Lines(player) do
		here[id] = Pets:Get(player, id)
	end
	return here
end

function Eggs:Size(place: number): number
	return Rules.size(place)
end

function Eggs:MayPick(_player, nest: number, place: number): boolean
	return nest % 1 == 0 and nest >= 1 and nest <= Rules.highestNest(place)
end

function Eggs:DefaultNest(player, place: number): number
	return Rules.defaultNest(place, home(player))
end

-- Paw prints on a nest, 0 to 8; nil when there is nothing left they could bring.
function Eggs:Prints(player, nest: number): number?
	return Rules.prints(nest, home(player), ctx:Section(player).prints)
end

-- Coat over a nest for this player. `seen` = what the client saw: right for some seconds after a change.
-- `storm`: the climb ended under Storm Season.
function Eggs:Weather(player, place: number, seen: string?, storm: boolean?): string?
	local who = {
		open = Worlds:Highest(player),
		hatched = ctx:Section(player).hatched,
		coats = Pets:Coats(player),
		storm = storm,
	}
	local now = ctx:Exact()
	local coat = Weather.over(place, now, who)
	if seen and seen ~= coat and Weather.over(place, now - Config.GRACE, who) == seen then
		return seen
	end
	return coat
end

function Eggs:CoatShare(player): number
	return Pets:Coats(player) * Coats.EACH
end

-- ─── The draw ────────────────────────────────────────────────────────────────────────

export type Order = {
	nest: number,
	size: number,
	glow: number,
	coat: string | false,
	counts: boolean,
	line: string?, -- fixed, no draw
}

-- fn(player, order) -> factor for rare and legendary; all of them are multiplied.
function Eggs:RegisterOdds(name: string, fn)
	return better:Register(name, fn)
end

-- A twin presses her paw onto the nest of her world. Returns how many there are now, or false when it collects none or was
-- full already: then hers is kept for the next eight.
local function printed(player, save, line: string, new: boolean): number | false
	local world = Lines.ById[line].world
	local nest = Rules.nest(line)
	if new or not Rules.prints(nest, home(player), save.prints) then
		return false
	end
	local before = Rules.counted(nest, save.prints)
	save.prints[world] = math.min(before + 1, 2 * Config.PRINTS)
	return if before < Config.PRINTS then before + 1 else false
end

-- Eight prints did their work.
local function used(save, nest: number)
	local left = Rules.counted(nest, save.prints) - Config.PRINTS
	save.prints[Places[nest].id] = if left > 0 then left else nil
end

-- An egg came home: draws what is in it and lets her move in. The shell stays until the player opened it.
function Eggs:Draw(player, order: Order): Rules.Shell
	local save = ctx:Section(player)
	local nest = Rules.highestNest(order.nest)
	local line = order.line
	local called, dressed = false, false
	local here = home(player)
	if not line then
		local rarity = Rules.due(nest, here, save.prints)
		if rarity then
			-- Eight twins have called her. A promised legendary is due again with the next egg.
			used(save, nest)
			called = true
		elseif order.counts and Rules.promise(save.misses) == 1 then
			local twin = Rules.twin(nest, here)
			rarity = #Lines.Rarities
			if rarity == twin then
				rarity = Rules.instead(twin) -- the promise holds: the next egg is due again
			end
		else
			local factor = math.clamp(better:Product(player, order), 0, 1000)
			local odds = Rules.chances(nest, order.size, order.glow, here, save.prints, factor)
			rarity = Rules.rarity(odds, ctx.Rng:Next())
		end
		line = Rules.line(nest, rarity)
		dressed = Rules.dressed(nest, here, save.prints)
	end
	local rarity = Lines.ById[line].rarity
	local coat = if order.coat and Coats.ById[order.coat] then order.coat else nil
	local gift = false
	if dressed then
		-- A storm that is new to her is the new coat, and the prints wait for the next egg. So they do for a legendary who has
		-- every coat: nobody takes her place.
		local coats = Rules.wardrobe(line, here)
		local pet = here[line]
		if #coats > 0 and not (coat and not (pet and table.find(pet.coats, coat))) then
			coat = ctx.Rng:Pick(coats)
			gift = true
			used(save, nest)
		end
	end
	local welcome = Pets:Welcome(player, line, coat)
	local prints = printed(player, save, line, welcome.new)

	local shell: Rules.Shell = {
		line = line,
		rarity = rarity,
		new = welcome.new,
		twins = welcome.twins,
		family = welcome.family,
		up = welcome.up,
		coat = coat or false,
		newCoat = welcome.newCoat,
		size = order.size,
		nest = nest,
		prints = prints,
		called = called,
		gift = gift,
	}
	save.hatched += 1
	if rarity == #Lines.Rarities then
		save.misses = 0
	elseif order.counts then
		save.misses += 1
	end
	save.shell = shell
	ctx:Dirty(player, "hatched")
	ctx:Dirty(player, "misses")
	ctx:Dirty(player, "prints")
	ctx:Dirty(player, "shell")
	ctx.Bus:Publish("Drawn", player, table.clone(shell))
	return table.clone(shell)
end

-- Drawn and not opened yet.
function Eggs:Shell(player): Rules.Shell | false
	local save = ctx:Section(player)
	return if save and save.shell then table.clone(save.shell) else false
end

function Eggs:Hatched(player): number
	local save = ctx:Section(player)
	return if save then save.hatched else 0
end

return Eggs
