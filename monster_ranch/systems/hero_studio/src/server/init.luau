--[[
	HeroStudio, server: which pieces a player has, the eight outfits, what is worn.
	Save      { looks = { code or false }, on, owned = { [path] = true }, first, wish = path or false, bag = { path },
	            throws, got, day, left, loved, given }      throws .. left are the pace of the parcels: shared/Rules
	Global    looks = { ["u" .. id] = code }: what everybody here wears        stage: the show, Show.luau
	Actions   Save, Wear, Buy, Wish, Unpack, Move, Show, Love, Shine      Events   Got, Moved      Topics   Changed, Got
	A look comes in as a short code and is read, cleaned and written again here: colours and pieces that do not exist or are not
	owned never get into a save.
	Where pieces come from: in the open world Wild.luau (content/Wardrobe), in the old game Parcels.luau. Bag says which it is.
	API       Has(player, path)  Code(player) -> code  Give(player, path, why?) -> new?  Earn(player, source) -> new?: "wonder/toon"
	Needs no other system: whatever is not there gives nothing.
]]

local replicated = game:GetService("ReplicatedStorage")
local shared = replicated.Systems.HeroStudio
local Config = require(shared.Config)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Parcels = require(script.Parcels)
local Show = require(script.Show)
local Wild = require(script.Wild)

local Server = {
	Name = "HeroStudio",
	OptionalDependencies = {
		-- the open world
		"Bag",
		"Mount",
		"Friends",
		"Story",
		"Hills",
		"Dreams",
		"Clouds",
		"Folk",
		-- the old game
		"Decor",
		"Worlds",
		"Ranch",
		"Flight",
	},
	Profile = {
		Version = 1,
		Default = function()
			local looks = {}
			for i = 1, Config.LOOKS do
				looks[i] = false
			end
			return {
				looks = looks,
				on = 1,
				owned = {},
				first = false,
				wish = false,
				bag = {},
				throws = 0,
				got = 0,
				day = 0,
				left = 0,
				loved = 0,
				given = { day = 0, users = {} },
				since = 0, -- when she came to the open world for the first time
				fresh = {}, -- [path] = true: came to her, and she has not worn it yet
				hands = {}, -- tailor, shop = { at, left }: Rules.hands
			}
		end,
	},
}

local ctx, show
local from: any -- Wild or Parcels: who gives pieces

-- Everybody here sees what she wears now. Every phone dresses her anew for it, so at most once a second: the last look wins.
local told: { [any]: number }, late: { [any]: boolean } = {}, {}
local function tell(player: any)
	local now = ctx:Exact()
	if now - (told[player] or -1) < 1 then
		late[player] = true
		return
	end
	told[player], late[player] = now, nil
	ctx:Global().looks["u" .. player.UserId] = Server:Code(player)
	ctx:DirtyGlobal("looks", "u" .. player.UserId)
end

function Server:Has(player, path: string): boolean
	return Rules.owns(ctx:Section(player), path)
end

-- What she wears as a short code. Never nil for somebody who is here.
function Server:Code(player): string?
	local save = ctx:Section(player)
	return save and Look.code(Rules.look(save))
end

-- Whoever comes back after hours is told of a piece when the first two minutes are over: they belong to her friends, to what was
-- made meanwhile and to the giant. It is hers at once all the same. In her first evening nothing waits.
local ASKED = { tailor = true, shop = true, hearts = true, parcel = true, test = true } -- she pressed for it a moment ago
local came: { [any]: number }, later: { [any]: { () -> () } } = {}, {}
local function announce(player: any, say: () -> ())
	if came[player] and ctx:Exact() - came[player] < Config.AWAY.quiet then
		later[player] = later[player] or {}
		table.insert(later[player], say)
	else
		say()
	end
end

-- A piece from anywhere: a parcel, a season, a milestone. False when she has it already or it does not exist.
function Server:Give(player, path: string, why: string?): boolean
	local save = ctx:Section(player)
	if not save or not Rows.ById[path] or Rules.owns(save, path) then
		return false
	end
	save.owned[path], save.fresh[path] = true, true
	ctx:Dirty(player, "owned", path)
	ctx:Dirty(player, "fresh")
	if save.wish == path then
		save.wish = false
		ctx:Dirty(player, "wish")
	end
	local paths = { path }
	-- The last piece of a set brings what only the whole one has.
	local set = Rows.ById[path].set
	for _, more in if set then Rules.whole(save, set) else {} do
		save.owned[more], save.fresh[more] = true, true
		ctx:Dirty(player, "owned", more)
		table.insert(paths, more)
	end
	for _, one in paths do
		ctx.Bus:Publish("Got", player, { path = one, why = if one == path then why or "gift" else "set" })
	end
	-- What she has just asked for is answered at once.
	if ASKED[why or "gift"] then
		ctx.Net:Fire(player, "Got", { paths = paths, why = why or "gift" })
	else
		announce(player, function()
			ctx.Net:Fire(player, "Got", { paths = paths, why = why or "gift" })
		end)
	end
	return true
end

-- A source of content/Wardrobe has something for her: the next piece she lacks from there. False when she has all of them.
function Server:Earn(player, id: string): boolean
	return from.earn(player, id)
end

local function save(player, args)
	local look = Look.read(args.code)
	if not look then
		ctx:Fail("That is not a hero code.")
	end
	local own = ctx:Section(player)
	local clean, dropped = Look.clean(look, Rules.can(own))
	local code = Look.code(clean)
	local changed = own.looks[args.outfit] ~= code or own.on ~= args.outfit
	own.looks[args.outfit], own.on = code, args.outfit
	if not own.first then
		own.first = true -- whoever likes who she is has chosen, too
		ctx:Dirty(player, "first")
		if from.come then
			ctx:After(
				0.1,
				function() -- what she did before she met Gulp (her very first friend) has a piece as well
					if ctx:Section(player) then
						from.come(player, ctx:Section(player))
					end
				end
			)
		end
	end
	for slot, id in clean.wear do
		if own.fresh[slot .. "/" .. id] then
			own.fresh[slot .. "/" .. id] = nil
			ctx:Dirty(player, "fresh")
		end
	end
	if changed then
		ctx:Dirty(player, "looks")
		ctx:Dirty(player, "on")
		tell(player)
		ctx.Bus:Publish("Changed", player, { code = code })
	end
	return { code = code, dropped = dropped }
end

local function wear(player, args)
	local own = ctx:Section(player)
	if not own.looks[args.outfit] then
		ctx:Fail("Nothing hangs there yet.")
	end
	if own.on ~= args.outfit then
		own.on = args.outfit
		ctx:Dirty(player, "on")
		tell(player)
		ctx.Bus:Publish("Changed", player, { code = Server:Code(player) })
	end
	return { on = args.outfit }
end

local function buy(player, args)
	if not Rows.ById[args.path] then
		ctx:Fail("Nobody knows this piece.")
	end
	return from.buy(player, args.path)
end

local function wish(player, args)
	local own = ctx:Section(player)
	local path = if args.path == "none" then false else args.path
	if path and (not Rows.ById[path] or Rules.owns(own, path)) then
		ctx:Fail("Nobody knows this piece.")
	end
	own.wish = path
	ctx:Dirty(player, "wish")
	return { wish = args.path }
end

-- She dances where she stands, and everybody sees it. Only what is hers; what an awakening costs is a breath of time.
local MOVES = { pose = true, dance = true, awakening = true, hand = true, friend = true }
local shone: { [any]: number } = {}
local dances: { [any]: string } = {} -- who dances what: whoever joins in needs not own it
local function joins(player: any, path: string): boolean
	for other, dance in dances do
		if other ~= player and dance == path then
			return true
		end
	end
	return false
end
local function move(player, args)
	local row = Rows.ById[args.path]
	if args.path ~= "none" then
		if
			not row
			or not MOVES[row.slot]
			or not (Rules.owns(ctx:Section(player), args.path) or joins(player, args.path))
		then
			ctx:Fail("Nobody knows this piece.")
		end
		if row.slot == "awakening" then
			if ctx:Now() - (shone[player] or 0) < Config.SHINE then
				ctx:Fail("Breathe first. Again in a moment!")
			end
			shone[player] = ctx:Now()
		end
	end
	dances[player] = if row and row.slot == "dance" then args.path else nil
	ctx.Net:FireAll("Moved", { user = player.UserId, path = args.path })
	return { path = args.path }
end

function Server.Init(context)
	ctx = context
	ctx:Global().looks = {}
	ctx.Net:Handle("Save", save)
	ctx.Net:Handle("Wear", wear)
	ctx.Net:Handle("Buy", buy)
	ctx.Net:Handle("Wish", wish)
	ctx.Net:Handle("Unpack", function(player)
		return from.unpack(player)
	end)
	ctx.Net:Handle("Move", move)
	ctx:Global().stage = false
	show = Show(ctx, function(player)
		return Server:Code(player)
	end)
	ctx.Net:Handle("Show", show.show)
	ctx.Net:Handle("Love", show.love)
	ctx.Net:Handle("Shine", show.shine)
	ctx:Every(1, show.Tick)
	ctx:Every(0.25, function()
		for player in late do
			tell(player)
		end
		for player, list in later do
			if ctx:Exact() - came[player] >= Config.AWAY.quiet then
				later[player] = nil
				for _, say in list do
					say()
				end
			end
		end
	end)
	ctx.Bus:Subscribe("Changed", show.Changed)
end

function Server.Start()
	-- Only now is every system there; none of those above is waited for.
	local wild = ctx:HasSystem("Bag")
	Rows.use(if wild then "wild" else "sky")
	from = (if wild then Wild else Parcels)(ctx, Server)
	if ctx:HasSystem("Ranch") then
		ctx:GetSystem("Ranch"):RegisterVisitorView("hero", function(player)
			return Server:Code(player)
		end)
	end
end

function Server.PlayerAdded(player)
	local own = ctx:Section(player)
	-- Every place is there, empty or not: a save from when there were fewer gets the new ones, and a hole closes.
	for i = 1, Config.LOOKS do
		if not own.looks[i] then
			own.looks[i] = false
		end
	end
	if own.wish and Rules.owns(own, own.wish) or own.wish and not Rows.ById[own.wish] then
		own.wish = false
	end
	-- (`since` is written by from.come at the first time: before it there is no "back".)
	came[player] = if own.since > 0 and ctx:Now() - own.since > Config.AWAY.after then ctx:Exact() else nil
	from.come(player, own)
	tell(player)
	-- A piece that is no longer in the game leaves the bag quietly; another one takes its place in the sky.
	for i = #own.bag, 1, -1 do
		if not Rows.ById[own.bag[i]] or Rules.owns(own, own.bag[i]) then
			table.remove(own.bag, i)
		end
	end
end

function Server.PlayerRemoving(player)
	shone[player], dances[player] = nil, nil
	told[player], late[player] = nil, nil
	came[player], later[player] = nil, nil
	show.Leave(player)
	from.leave(player)
	ctx:Global().looks["u" .. player.UserId] = nil
	ctx:DirtyGlobal("looks", "u" .. player.UserId)
end

return Server
