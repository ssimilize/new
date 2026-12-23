--[[
	Worlds, server: which places are open, the best height, pages and medals.

	Save      open, best, pages = { place }, medals[rule] = 1..3, today = { day, metres }: the highest flight of this UTC day
	Global    best["u" .. userId] = metres of everybody who is here, for the marks on the Tower screen
	Actions   none: a player opens a world by flying there, never by asking
	Events    PageDone, Medal          Topics   Opened, Record, PageDone, Medal
	Hears     Pets.Arrived (is a page complete?), Flight.Landed (medals)
	API       README.md
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local SkyRules = require(replicated.Content.SkyRules)
local shared = replicated.Systems.Worlds
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Worlds = {
	Name = "Worlds",
	Dependencies = { "Pets" },
	Profile = {
		Version = 1,
		Default = function()
			return { open = 1, best = 0, pages = {}, medals = {} }
		end,
	},
}

local ctx, Pets

-- The page of a place gets its last picture; `quiet` when a rejoin finds it.
local function checkPage(player, place: number, quiet: boolean?)
	local save = ctx:Section(player)
	if table.find(save.pages, place) then
		return
	end
	local done = Rules.pageDone(place, function(line)
		return Pets:Has(player, line)
	end)
	if done then
		table.insert(save.pages, place)
		ctx:Dirty(player, "pages")
		if not quiet then
			ctx.Bus:Publish("PageDone", player, { place = place })
			ctx.Net:Fire(player, "PageDone", { place = place })
		end
	end
end

function Worlds.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")

	ctx.Bus:Subscribe("Pets.Arrived", function(player)
		for place = 1, Laws.WORLDS do
			checkPage(player, place)
		end
	end)

	ctx.Bus:Subscribe("Flight.Landed", function(player, result)
		local save = ctx:Section(player)
		for rule, seen in result.rules do
			local medal = Rules.medal(seen.caught, seen.of)
			if SkyRules.ById[rule] and medal > (save.medals[rule] or 0) then
				save.medals[rule] = medal
				ctx:Dirty(player, "medals", rule)
				ctx.Bus:Publish("Medal", player, { rule = rule, medal = medal })
				ctx.Net:Fire(player, "Medal", { rule = rule, medal = medal })
			end
		end
	end)
end

-- The mark of somebody on the tower all others see; nil takes it away.
local function mark(player, metres: number?)
	local id = "u" .. player.UserId
	local all = ctx:Global()
	all.best = all.best or {}
	all.best[id] = metres
	ctx:DirtyGlobal("best", id)
end

function Worlds.PlayerAdded(player)
	mark(player, ctx:Section(player).best)
	for place = 1, Laws.WORLDS do
		checkPage(player, place, true)
	end
end

function Worlds.PlayerRemoving(player)
	mark(player, nil)
end

-- ─── API ─────────────────────────────────────────────────────────────────────────────

function Worlds:Highest(player): number
	local save = ctx:Section(player)
	return if save then save.open else 1
end

function Worlds:Best(player): number
	local save = ctx:Section(player)
	return if save then save.best else 0
end

export type Reached = { opened: { number }, record: boolean, before: number }

-- A flight that opens worlds stands at its top. Only flight calls this, once a flight.
function Worlds:Reach(player, metres: number): Reached
	local save = ctx:Section(player)
	local reached: Reached = { opened = {}, record = false, before = save.best }
	if type(metres) ~= "number" or not (metres > 0) then
		return reached
	end
	metres = math.min(metres, Laws.floor(Laws.LAST_PLACE))
	reached.opened = Rules.opened(save.open, metres)
	reached.record = metres > save.best
	local today, day = save.today, ctx:Day()
	if not today or today.day ~= day or metres > today.metres then
		save.today = { day = day, metres = metres }
		ctx:Dirty(player, "today")
	end
	if reached.record then
		save.best = metres
		ctx:Dirty(player, "best")
		mark(player, metres)
	end
	if #reached.opened > 0 then
		save.open = reached.opened[#reached.opened]
		ctx:Dirty(player, "open")
	end
	if reached.record then
		ctx.Bus:Publish("Record", player, { metres = metres, before = reached.before })
	end
	for _, place in reached.opened do
		ctx.Bus:Publish("Opened", player, { place = place })
	end
	return reached
end

function Worlds:HasPage(player, place: number): boolean
	local save = ctx:Section(player)
	return save ~= nil and table.find(save.pages, place) ~= nil
end

function Worlds:Pages(player): { number }
	return table.clone(ctx:Section(player).pages)
end

-- What one star caught there is worth to this player.
function Worlds:StarValue(player, place: number): number
	return Laws.starValue(place) * (if self:HasPage(player, place) then Config.PAGE else 1)
end

-- Id of the sky rule that holds in a place, nil in a world.
function Worlds:Rule(place: number): string?
	local rule = SkyRules.ofZone(Laws.zone(place))
	return if rule then rule.id else nil
end

return Worlds
