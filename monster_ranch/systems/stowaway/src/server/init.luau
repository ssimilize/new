--[[
	Stowaway, server: who rides along in whose fur, and the bath. Rules and way of the leaf: shared/Rules. Messages: shared/Contract.luau.

	Save      lands = { [land] = true }      walked through since the last bath        hill = land where she last stood as a hill | false
	          line = family of the one that sits there now | false      (it stays, also over night)
	Session   row = false | { line, from, slips, level, wet }    as soon as she stands as a hill: the leaf runs.
	                      level = the size at which it sits on her; she is smaller = it is in the water and waits
	Hears     Big.Sized

	API
	  Stowaway:Itch(player, line?) -> boolean       somebody sits there from now on (scenes, story)
	  Stowaway:Now(player) -> row | false

	The laziest cheat: none is worth it. She has no action; size, place and time are known here, and a way rests for two hours (wild).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Stowaway.Config)
local Rules = require(ReplicatedStorage.Systems.Stowaway.Rules)

local WAY = "stowaway"

local Stowaway = {
	Name = "Stowaway",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Wild" },
	OptionalDependencies = { "Nests" },
	Profile = {
		Version = 1,
		Default = function()
			return { lands = {}, hill = false, line = false }
		end,
	},
}

local ctx: any
local Big: any, Land: any, Mount: any, Friends: any, Wild: any

local function set(player: any, row: any)
	ctx:Session(player).row = row
	ctx:DirtySession(player, "row")
end

function Stowaway:Now(player: any): any
	return ctx:Session(player).row
end

function Stowaway:Itch(player: any, line: string?): boolean
	local save, at = ctx:Section(player), Mount:Where(player)
	local land = save.hill or at and Land:At(at.x, at.z)
	if save.line or not land then
		return false
	end
	local from = Config.FROM[land] or Config.FROM.toon
	local wish = nil
	for _, one in if line then { line } else from do
		wish = wish or Friends:Wish(player, { one }, land)
	end
	save.line = if wish then wish.line else line or from[1]
	save.lands = {}
	ctx:Dirty(player, "line")
	ctx:Dirty(player, "lands")
	return true
end

local function wet(player: any): (boolean, any)
	local at = Mount:Where(player)
	return at ~= nil and Land:Floor(at.x, at.z) < Config.WET, at
end

-- In her hands: a new friend, or its egg when she knows them all, or a heart when that has no room.
local function found(player: any, row: any, at: any)
	local save = ctx:Section(player)
	save.line = false
	ctx:Dirty(player, "line")
	set(player, false)
	local land = Land:At(at.x, at.z)
	local wish = Friends:Wish(player, { row.line }, land)
	local Nests = ctx:GetSystem("Nests")
	local egg, heart = false, false
	Wild:Rest(player, WAY) -- before it gives: an answer asked twice never gives two, and Wild opens the way again when there is no room
	if wish then
		Wild:Give(player, WAY, wish, 0)
	else
		local weather = Land:Weather(land)
		egg = Nests ~= nil
			and Nests:Give(
					player,
					{ line = row.line, coat = if weather ~= "clear" then weather else nil, way = WAY }
				)
				~= nil
		if not egg then
			heart = true
			Wild:Give(player, WAY, { line = row.line, known = true }, 0)
		end
	end
	local stuff = if wish then wish.stuff else Lands.ById[land].stuff
	ctx.Net:Fire(player, "Found", { line = row.line, stuff = stuff, egg = egg, heart = heart })
	ctx.Bus:Publish("Found", player, { line = row.line, stuff = stuff })
end

local function sized(player: any, size: number, was: number)
	local row = ctx:Session(player).row
	if not row then
		return
	elseif was < row.level and size == row.level then
		-- It climbs up again and starts at the tail.
		row.from = ctx:Exact()
		set(player, row)
		return
	elseif was ~= row.level or size >= was then
		return
	end
	local inside, at = wet(player)
	if not inside then
		return -- on dry land it only holds on tighter, and waits for its size
	end
	if size == row.level - 1 and Rules.kind(row, ctx:Exact()) then
		row.level, row.slips, row.from = size, 0, ctx:Exact()
		if size == 0 then
			found(player, row, at)
		else
			set(player, row)
		end
	else
		row.slips += 1
		set(player, row)
		ctx.Net:Fire(player, "Slip", { level = row.level })
	end
end

local function look()
	for _, player in ctx:Players() do
		local at, lead = Mount:Where(player), Mount:Lead(player)
		local save, session = ctx:Section(player), ctx:Session(player)
		if not at or not lead then
			continue
		end
		local land, size = Land:At(at.x, at.z), Big:Size(lead)
		if not Lands.open(land) then
			continue -- over a folded one
		end
		if not save.line and not save.lands[land] then
			save.lands[land] = true
			ctx:Dirty(player, "lands")
		end
		if size == 3 and save.hill ~= land then
			save.hill = land
			ctx:Dirty(player, "hill")
		end
		if not save.line and size == 3 then
			local n = 0
			for _ in save.lands do
				n += 1
			end
			if n >= Config.LANDS and Big:Pool(player) >= Config.LIGHTS and Wild:Ready(player, WAY) then
				Stowaway:Itch(player)
			end
		end
		if save.line and size == 3 and not session.row then
			set(player, { line = save.line, from = ctx:Exact(), slips = 0, level = 3, wet = false })
		end
		local row = session.row
		if row then
			local inside = wet(player)
			if row.wet ~= inside then
				row.wet = inside
				set(player, row)
			end
		end
	end
end

function Stowaway.Init(context)
	ctx = context
	Big, Land, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	Friends, Wild = ctx:GetSystem("Friends"), ctx:GetSystem("Wild")
	ctx.Bus:Subscribe("Big.Sized", function(player, news)
		if player and ctx:Session(player) and news.key == Mount:Lead(player) then
			sized(player, news.size, news.was)
		end
	end)
	ctx:Every(1, look)
end

function Stowaway.PlayerAdded(player: any)
	set(player, false)
end

return Stowaway
