--[[
	Walk, server: who is on the way, to which bed, and how fast. Where he is just then everybody works out alone (shared/Walk).

	Save      bed = where he sleeps when not at home in Toon | false, patches = { [land] = true }: the lands he has slept in, walks = n
	Global    walks = { [u<user>] = row }     it stays while he lies in a bed (Walk.when says "done"), so the ranch is drawn there; false =
	                                          he sleeps at home                 wait = { [u<user>] = land }: he yawns, soon he goes
	Hears     Home.Rises: his first walk, by himself, to the nearest open land

	API       Walk:Row(player) -> row | nil           Walk:Land(player) -> where the ranch is
	          Walk:On(player) -> { player }           who is on his back while he is up
	          Walk:Frame(player, now?) -> CFrame | nil          the ranch, when it is not at home (the client has the same)
	          Walk:Go(player, land) -> "goes" | "soon" | nil, why        Walk:Show(player, land)   scenes: also when he is asleep

	Decided here (the pages leave it open or ask for more than the first release needs)
	  * He costs no lights: whoever has eight has woken him (home), more is not asked. So nothing has to be lent and given back.
	  * A full land: whoever has slept there longest, ten minutes at least and with nobody at home, goes back to Toon by himself.
	  * Two never meet: the second waits until his way is free. The plank from gate to gate comes later.
	  * He stands still only for a Hill that is awake close by.

	Cheats    Tail lets her be fast for three seconds, behind a giant who walks. Go is worth nothing to a cheat; Hum counts only on deck.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Line = require(ReplicatedStorage.Systems.Walk.Line)
local Rules = require(ReplicatedStorage.Systems.Walk.Walk)

local Walk = {
	Name = "Walk",
	Dependencies = { "Big", "Home", "Land", "Mount", "Hills" },
	Profile = {
		Version = 1,
		Default = function()
			return { bed = false, patches = {}, walks = 0 }
		end,
	},
}

local MOST = 4 -- on their feet at once
local APART = 140 -- studs between two who walk
local PATIENCE = 90 -- so long he waits for a free way
local GUEST = 600 -- so long everybody may sleep in a bed, whoever wants it
local CHOOSE = 20 -- the first time: so long after he got up she may say where to
local STARE = 700 -- so near a Hill that is awake he stops to look

local ctx, Home, Land, Mount, Hills
local hums: { [any]: boolean } = {}
local waits: { [any]: { land: string, since: number, first: boolean? } } = {}
local known: { [any]: { state: string, site: string } } = {}
local ground: (number, number) -> number

local function name(player: any): string
	return "u" .. player.UserId
end

local function deck(player: any): string
	return "h_" .. player.UserId .. "_0"
end

local function set(player: any, row: any)
	ctx:Global().walks[name(player)] = row
	ctx:DirtyGlobal("walks", name(player))
end

-- The lands he has slept in are sewn on his flanks for all to see.
local function sewn(player: any): { string }
	local list = {}
	for _, land in Lands.List do
		if ctx:Section(player).patches[land.id] then
			table.insert(list, land.id)
		end
	end
	return list
end

local function yawns(player: any, land: string | false)
	if (ctx:Global().wait[name(player)] or false) ~= land then
		ctx:Global().wait[name(player)] = land
		ctx:DirtyGlobal("wait", name(player))
	end
end

function Walk:Row(player: any): any
	return ctx:Global().walks[name(player)] or nil
end

-- The bed he lies in or is on the way to; at home his own place in Toon.
local function place(player: any): string?
	local row = Walk:Row(player)
	if row then
		return (Line.of(row.path) :: any).to.id
	end
	local site = Home:Site(player)
	return site and site.id
end

local function landOf(id: string?): string
	for _, bed in Lands.BEDS do
		if bed.id == id then
			return bed.land
		end
	end
	return "toon"
end

function Walk:Land(player: any): string
	return landOf(place(player))
end

function Walk:Frame(player: any, now: number?): CFrame?
	local row = Walk:Row(player)
	return row and Rules.deck(row, now or ctx:Exact(), ground) or nil
end

function Walk:On(player: any): { any }
	local list, now, row = {}, ctx:Exact(), Walk:Row(player)
	if not row or not Rules.up(row, now) then
		return list
	end
	local frame = Rules.deck(row, now, ground)
	for _, other in ctx:Players() do
		local at = Mount:Where(other)
		if at then
			local p = frame:PointToObjectSpace(Vector3.new(at.x, at.y, at.z))
			if p.Y > -6 and p.Y < 200 and Rules.back(p.X, p.Z) then
				table.insert(list, other)
			end
		end
	end
	return list
end

local function ids(list: { any }): { number }
	local out = {}
	for i, player in list do
		out[i] = player.UserId
	end
	return out
end

-- ─── Which bed, and is the way free ──────────────────────────────────────────────────

local function taken(id: string, by: any): any
	for _, player in ctx:Players() do
		if player ~= by and Walk:Row(player) and place(player) == id then
			return player
		end
	end
	return nil
end

-- The nearest free bed of that land; whose = who would have to go home for it.
local function bed(player: any, land: string): (string?, any)
	local from = place(player)
	if land == "toon" then
		return (Home:Site(player) :: any).id, nil
	end
	local best, near, whose, oldest = nil :: string?, math.huge, nil, ctx:Exact() - GUEST
	local late: string? = nil
	for _, row in Lands.BEDS do
		if row.land ~= land then
			continue
		end
		local other = taken(row.id, player)
		if not other then
			local way = Line.of(from .. ">" .. row.id)
			if way and way.length < near then
				best, near = row.id, way.length
			end
		else
			local theirs = Walk:Row(other)
			local lay = Rules.till(theirs)
			lay = lay and math.max(lay, known[other].since or 0) -- his player has just come back: from then on
			local site = Home:Site(other)
			local at = Mount:Where(other)
			local to = (Line.of(theirs.path) :: any).to
			local here = at and (at.x - to.x) ^ 2 + (at.z - to.z) ^ 2 < 160 ^ 2
			if lay and lay < oldest and site and not here and known[other].state == "rests" then
				late, whose, oldest = row.id, other, lay
			end
		end
	end
	if best then
		return best, nil
	end
	return late, whose
end

-- Does somebody who is on his feet come too close to this row before one of them lies?
local function free(player: any, row: any): boolean
	local now, count = ctx:Exact(), 0
	local till = Rules.till(row) or now
	for _, other in ctx:Players() do
		local theirs = if other ~= player then Walk:Row(other) else nil
		if theirs and Rules.when(theirs, now).act ~= "done" then
			count += 1
			for t = now, till, 3 do
				local a, b = Rules.when(row, t), Rules.when(theirs, t)
				if b.act == "done" then
					break
				end
				local ax, az = Line.at(Line.of(row.path) :: any, a.s)
				local bx, bz = Line.at(Line.of(theirs.path) :: any, b.s)
				if (ax - bx) ^ 2 + (az - bz) ^ 2 < APART * APART then
					return false
				end
			end
		end
	end
	return count < MOST
end

local function sets(player: any, to: string)
	local row = Rules.row(place(player) .. ">" .. to, ctx:Exact() + 0.6)
	row.sewn = sewn(player)
	set(player, row)
	yawns(player, false)
	waits[player] = nil
	known[player] = { state = "leaves", site = (Home:Site(player) :: any).id }
	-- Saved from the first step: whoever leaves now wakes there.
	ctx:Section(player).bed = if landOf(to) == "toon" then false else to
	ctx:Dirty(player, "bed")
	ctx.Bus:Publish("Left", player, { land = landOf(to), bed = to })
end

-- He goes if he can. "full" = no bed there at all.
local function try(player: any, land: string, patient: boolean): string
	local to, whose = bed(player, land)
	if not to or to == place(player) then
		return "full"
	end
	local row = Rules.row(place(player) .. ">" .. to, ctx:Exact() + 0.6)
	if patient and not free(player, row) then
		return "soon"
	end
	if whose then
		local home = (Home:Site(whose) :: any).id
		local back = Rules.row(to .. ">" .. home, ctx:Exact() + 0.6)
		if not free(whose, back) then
			return "soon"
		end
		sets(whose, home)
	end
	sets(player, to)
	return "goes"
end

function Walk:Go(player: any, land: string): (string?, string?)
	local row = Walk:Row(player)
	if not Home:Site(player) or Home:Giant(player) < 3 then
		return nil, "He is still asleep."
	elseif row and Rules.when(row, ctx:Exact()).act ~= "done" then
		return nil, "He is on his way."
	elseif not Lands.open(land) then
		return nil, "That land is still under its cloud."
	elseif Walk:Land(player) == land then
		return nil, "He is lying there already."
	end
	local how = try(player, land, true)
	if how == "full" then
		return nil, "All beds are taken there."
	elseif how == "soon" then
		waits[player] = { land = land, since = ctx:Exact() }
		yawns(player, land)
	end
	return how
end

-- For scenes in Studio: he goes, asleep or not.
function Walk:Show(player: any, land: string): string
	return try(player, land, false)
end

-- ─── Every second ────────────────────────────────────────────────────────────────────

-- Back in the game: he lies where he had gone to, or beside it, or at home.
local function returns(player: any)
	local save, site = ctx:Section(player), (Home:Site(player) :: any).id
	known[player] = { state = "rests", site = site, since = ctx:Exact() }
	local to: string? = nil
	if save.bed and Line.place(save.bed) and Lands.open(landOf(save.bed)) then
		to = save.bed
		if taken(save.bed, player) then
			to = nil
			for _, row in Lands.BEDS do
				if row.land == landOf(save.bed) and not taken(row.id, player) then
					to = row.id
				end
			end
		end
	end
	if to then
		set(player, Rules.row(site .. ">" .. to, 0))
	end
	if save.bed ~= (to or false) then
		save.bed = to or false
		ctx:Dirty(player, "bed")
	end
end

local function lies(player: any, on: { any })
	local save, to = ctx:Section(player), place(player) :: string
	local land = landOf(to)
	local first = not save.patches[land]
	save.walks += 1
	ctx:Dirty(player, "walks")
	if first then
		save.patches[land] = true
		ctx:Dirty(player, "patches", land)
	end
	known[player].state = "rests"
	if land == "toon" then
		set(player, false)
	end
	ctx:RequestSave(player)
	ctx.Bus:Publish("Lay", player, { land = land, bed = to, first = first, on = ids(on) })
end

local function pace(player: any, row: any, now: number, on: { any })
	local see, want = Hills:Awake(), Rules.PACE
	local loud = 0
	for _, other in on do
		loud += if hums[other] then 1 else 0
	end
	if #on > 0 and loud * 2 >= #on then
		want = Rules.HUM
	end
	if see and see.leg then
		local at = Rules.pose(row, now, ground)
		if (see.leg.x1 - at.X) ^ 2 + (see.leg.z1 - at.Z) ^ 2 < STARE ^ 2 then
			want = 0
		end
	end
	if row.set[#row.set][2] ~= want then
		Rules.pace(row, now, want)
		set(player, row)
	end
end

local function each(player: any, now: number)
	local site = Home:Site(player)
	if not site then
		return
	elseif not known[player] then
		returns(player)
		if Home:Giant(player) == 3 and ctx:Section(player).walks == 0 then
			waits[player] = { land = "", since = now, first = true } -- he got up and never got away
		end
	end
	local row, one = Walk:Row(player), known[player]
	if row and one.state ~= "rests" then
		local when, on = Rules.when(row, now), Walk:On(player)
		if when.act == "done" then
			lies(player, on)
		elseif when.act == "walk" then
			if one.state == "leaves" then
				one.state = "walks"
				ctx.Bus:Publish("Stood", player, { on = ids(on) })
			end
			pace(player, row, now, on)
		end
	end
	local wait = waits[player]
	if wait and now >= wait.since and not Mount:Busy(player) then
		local land = wait.land
		if land == "" then
			-- The first time: wherever it is nearest.
			local near = math.huge
			for _, open in Lands.List do
				if open.id ~= "toon" and Lands.open(open.id) then
					local to, whose = bed(player, open.id)
					local way = to and not whose and Line.of(place(player) .. ">" .. to)
					if way and way.length < near then
						land, near = open.id, way.length
					end
				end
			end
		end
		local how = if land == "" then "full" else try(player, land, now - wait.since < PATIENCE)
		if how == "full" and not wait.first then
			waits[player] = nil
			yawns(player, false)
		elseif how == "soon" then
			yawns(player, land)
		end
	end
end

function Walk.Init(context)
	ctx = context
	Home, Land = ctx:GetSystem("Home"), ctx:GetSystem("Land")
	Mount, Hills = ctx:GetSystem("Mount"), ctx:GetSystem("Hills")
	hums, waits, known = {}, {}, {}
	local global = ctx:Global()
	global.walks, global.wait = {}, {}
	ground = function(x, z)
		return Land:Height(x, z)
	end

	Home:RegisterFrame("walk", function(player, now)
		return Walk:Frame(player, now)
	end)
	Home:RegisterStep("walk", function(player, to)
		return if to >= 3 and ctx:Section(player).walks == 0
			then "He has not carried you anywhere yet."
			else nil
	end)
	-- Home plays how he stirs. Then she may choose on the cushions; if she does not, he is off by himself.
	ctx.Bus:Subscribe("Home.Rises", function(player)
		waits[player] = { land = "", since = ctx:Exact() + CHOOSE, first = true }
	end)
	ctx.Net:Handle("Go", function(player, args)
		local how, why = Walk:Go(player, args.land)
		if not how then
			ctx:Fail(why :: string)
		end
		return { soon = how == "soon" }
	end)
	ctx.Net:Handle("Hum", function(player, args)
		hums[player] = args.on or nil
		return {}
	end)
	-- Any giant who is on his feet, whoever's he is.
	ctx.Net:Handle("Tail", function(player, args)
		local at, now = Mount:Where(player), ctx:Exact()
		for _, other in ctx:Players() do
			local row = if other.UserId == args.user then Walk:Row(other) else nil
			if row and at and Rules.when(row, now).act == "walk" and not Mount:Busy(player) then
				local p = Rules.deck(row, now, ground):PointToObjectSpace(Vector3.new(at.x, at.y, at.z))
				if p.Z < -Rules.BEHIND and p.Z > -210 and math.abs(p.X) < 90 then
					Mount:Lend(player, { studs = Rules.THROW }, 3)
					return { up = true }
				end
			end
		end
		return { up = false }
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			if ctx:Section(player) then
				each(player, now)
			end
		end
	end)
end

function Walk.PlayerAdded(player)
	Mount:Frames(deck(player), function(now)
		local row = Walk:Row(player)
		return if row and Rules.up(row, now) then Rules.deck(row, now, ground) else nil
	end, Rules.ROOM)
end

function Walk.PlayerRemoving(player)
	Mount:Frames(deck(player), nil)
	hums[player], waits[player], known[player] = nil, nil, nil
	set(player, nil)
	yawns(player, false)
	ctx:Global().wait[name(player)] = nil
end

return Walk
