--[[
	HeroStudio, server: which pieces a player has, the eight outfits, what is worn.
	Save      { looks = { code or false }, on, owned = { [path] = true }, first, wish = path or false, bag = { path },
	            throws, got, day, left, loved, given }      throws .. left are the pace of the parcels: shared/Rules
	Global    stage: the show on the plaza, Show.luau
	Actions   Save, Wear, Buy, Wish, Unpack, Move, Show, Love, Shine      Events   Got, Moved      Topics   Changed, Got
	A look comes in as a short code and is read, cleaned and written again here: colours and pieces that do not exist or are not
	owned never get into a save. Hearts are counted and spent by Decor. Others see the look through Ranch (`hero` in a plot).
]]

local replicated = game:GetService("ReplicatedStorage")
local shared = replicated.Systems.HeroStudio
local Config = require(shared.Config)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Show = require(script.Show)

local Server = {
	Name = "HeroStudio",
	Dependencies = { "Decor", "Worlds" },
	OptionalDependencies = { "Ranch", "Flight" },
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
			}
		end,
	},
}

local ctx, Decor, Worlds, show

function Server:Has(player, path: string): boolean
	return Rules.owns(ctx:Section(player), path)
end

-- What she wears as a short code. Never nil for somebody who is here.
function Server:Code(player): string?
	local save = ctx:Section(player)
	return save and Look.code(Rules.look(save))
end

-- A piece from anywhere: a parcel, a season, a milestone. False when she has it already or it does not exist.
function Server:Give(player, path: string, why: string?): boolean
	local save = ctx:Section(player)
	if not save or not Rows.ById[path] or Rules.owns(save, path) then
		return false
	end
	save.owned[path] = true
	ctx:Dirty(player, "owned", path)
	if save.wish == path then
		save.wish = false
		ctx:Dirty(player, "wish")
	end
	local paths = { path }
	-- The last piece of a set brings what only the whole one has.
	local set = Rows.ById[path].set
	for _, more in if set then Rules.whole(save, set) else {} do
		save.owned[more] = true
		ctx:Dirty(player, "owned", more)
		table.insert(paths, more)
	end
	ctx.Net:Fire(player, "Got", { paths = paths, why = why or "gift" })
	for _, one in paths do
		ctx.Bus:Publish("Got", player, { path = one, why = if one == path then why or "gift" else "set" })
	end
	return true
end

local function save(player, args)
	local look = Look.read(args.code)
	if not look then
		ctx:Fail("This is no code of a hero.")
	end
	local own = ctx:Section(player)
	local clean, dropped = Look.clean(look, Rules.can(own))
	local code = Look.code(clean)
	local changed = own.looks[args.outfit] ~= code or own.on ~= args.outfit
	own.looks[args.outfit], own.on = code, args.outfit
	own.first = true
	if changed then
		ctx:Dirty(player, "looks")
		ctx:Dirty(player, "on")
		ctx:Dirty(player, "first")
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
		ctx.Bus:Publish("Changed", player, { code = Server:Code(player) })
	end
	return { on = args.outfit }
end

local function buy(player, args)
	if not Rows.ById[args.path] then
		ctx:Fail("Nobody knows this piece.")
	end
	if not Server:Has(player, args.path) then
		local price = Rules.price(args.path)
		if not price then
			ctx:Fail("This one cannot be bought. It waits in the sky.")
		end
		if not Decor:SpendHearts(player, price, "hero") then
			ctx:Fail("Wishes and pats bring more hearts.")
		end
		Server:Give(player, args.path, "hearts")
	end
	return { hearts = Decor:Hearts(player) }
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

-- A flight came home. Its parcel was known on both sides before it began; here it is counted.
local function landed(player, result)
	local own = ctx:Section(player)
	if not own or not Config.THROWS[result.by] then
		return
	end
	local path = Rules.fly(own, ctx:Day(), Worlds:Highest(player))
	for _, key in { "throws", "got", "day", "left" } do
		ctx:Dirty(player, key)
	end
	if path then
		ctx:Dirty(player, "bag")
	end
end

-- Opens the oldest parcel -> { path }
local function unpack_(player)
	local own = ctx:Section(player)
	local path = own.bag[1]
	if not path then
		ctx:Fail("There is no parcel. Look up in the sky!")
	end
	table.remove(own.bag, 1)
	ctx:Dirty(player, "bag")
	Server:Give(player, path, "parcel")
	return { path = path }
end

function Server.Init(context)
	ctx = context
	Decor, Worlds = ctx:GetSystem("Decor"), ctx:GetSystem("Worlds")
	ctx.Net:Handle("Save", save)
	ctx.Net:Handle("Wear", wear)
	ctx.Net:Handle("Buy", buy)
	ctx.Net:Handle("Wish", wish)
	ctx.Net:Handle("Unpack", unpack_)
	ctx.Net:Handle("Move", move)
	ctx.Bus:Subscribe("Flight.Landed", landed)
	ctx:Global().stage = false
	show = Show(ctx, function(player)
		return Server:Code(player)
	end)
	ctx.Net:Handle("Show", show.show)
	ctx.Net:Handle("Love", show.love)
	ctx.Net:Handle("Shine", show.shine)
	ctx:Every(1, show.Tick)
	ctx.Bus:Subscribe("Changed", show.Changed)
end

function Server.Start()
	if ctx:HasSystem("Ranch") then
		ctx:GetSystem("Ranch"):RegisterVisitorView("hero", function(player)
			return Server:Code(player)
		end)
	end
end

function Server.PlayerAdded(player)
	local own = ctx:Section(player)
	if own.wish and Rules.owns(own, own.wish) or own.wish and not Rows.ById[own.wish] then
		own.wish = false
	end
	-- A piece that is no longer in the game leaves the bag quietly; another one takes its place in the sky.
	for i = #own.bag, 1, -1 do
		if not Rows.ById[own.bag[i]] or Rules.owns(own, own.bag[i]) then
			table.remove(own.bag, i)
		end
	end
end

function Server.PlayerRemoving(player)
	shone[player], dances[player] = nil, nil
	show.Leave(player)
end

return Server
