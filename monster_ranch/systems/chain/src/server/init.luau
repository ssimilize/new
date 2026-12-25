--[[
	Chain, server: keeps the first touch and tells everybody near; what falls when, each phone works out itself (shared/Chain).

	Save      best = { slot, kinds = { recipe } } | false      the chain with the most different things: its flags hang over the gate
	          played = { [recipe] = true }                     has been part of a chain and has paid its 15 stars
	Global    best = { ["u" .. user id] = { slot, kinds } }      of everybody who is here: MOST flags at most
	Hears     Home.Changed
	API
	  Chain:Tickle(player, site, slot) -> { at }      as the action; fails in words

	The laziest cheats: tickling from afar (Mount says where she is); stars for ever (each kind of thing pays its owner once, and
	only in a row of two or more). Gain: about 2,000 stars in a life, for things one has.
]]

local replicated = game:GetService("ReplicatedStorage")
local Row = require(replicated.Systems.Chain.Chain)

local REST = 5 -- seconds from one touch to the next at a home, at least; and never before all stand again
local AFTER = 2.9 -- they lie for two seconds, then get up four times as fast as they fell
local NEAR = 90 -- studs from the middle of the ranch
local SEEN = 620
local STARS = 15
local MOST = 24 -- flags

local Chain = {
	Name = "Chain",
	Dependencies = { "Home", "Mount", "Bag" },
	Profile = {
		Version = 1,
		Default = function()
			return { best = false, played = {} }
		end,
	},
}

local ctx, Home, Mount, Bag
local revs: { [number]: number } = {} -- [user id] = how often her pieces have changed
local free: { [string]: number } = {} -- [site] = when the next one may begin

local function show(user: number, best: any)
	local id = "u" .. user
	ctx:Global().best[id] = if best
		then { slot = best.slot, kinds = table.move(best.kinds, 1, MOST, 1, {}) }
		else nil
	ctx:DirtyGlobal("best", id)
end

-- Whose ranch that is, and where it is just now: on the back of the giant it may stand in another land than its place.
local function ranch(site: string): (any, CFrame?)
	for _, player in ctx:Players() do
		local place = Home:Site(player)
		if place and place.id == site then
			return player, (Home:Frame(player))
		end
	end
	return nil, nil
end

function Chain:Tickle(player: any, site: string, slot: string): any
	local owner, place = ranch(site)
	local pieces = owner and Home:Pieces(owner)
	if not pieces or not pieces[slot] or not place or not Mount:Near(player, place.X, place.Z, NEAR) then
		ctx:Fail("It is too far away.")
	end
	local now = ctx:Exact()
	if now < (free[site] or 0) then
		ctx:Fail("It is still getting up.")
	end
	local links = Row.run(pieces, slot)
	local sum = Row.sum(pieces, links)
	free[site] = now + math.max(REST, sum.seconds * 1.25 + AFTER)
	local told = {
		site = site,
		slot = slot,
		user = owner.UserId,
		by = player.UserId,
		rev = revs[owner.UserId] or 0,
		at = now,
	}
	for _, other in ctx:Players() do
		local at = Mount:Where(other)
		if other == player or at and (at.x - place.X) ^ 2 + (at.z - place.Z) ^ 2 < SEEN * SEEN then
			ctx.Net:Fire(other, "Chain", told)
		end
	end
	if #links > 1 then
		local save, stars = ctx:Section(owner), 0
		for _, id in sum.kinds do
			if not save.played[id] then
				save.played[id] = true
				ctx:Dirty(owner, "played", id)
				stars += STARS
			end
		end
		if stars > 0 then
			Bag:Add(owner, "star", "all", stars, "chain")
		end
		if not save.best or #sum.kinds > #save.best.kinds or not pieces[save.best.slot] then
			save.best = { slot = slot, kinds = sum.kinds }
			ctx:Dirty(owner, "best")
			show(owner.UserId, save.best)
		end
		ctx.Bus:Publish("Ran", player, {
			owner = owner.UserId,
			by = player.UserId,
			kinds = sum.kinds,
			links = sum.links,
			hill = sum.hill,
			laugh = sum.laugh > 0, -- yes or no: the first time of it asks for true (content/Firsts), the seconds are for the phones
			seconds = sum.seconds,
		})
	end
	return { at = now }
end

function Chain.Init(context)
	ctx = context
	Home, Mount, Bag = ctx:GetSystem("Home"), ctx:GetSystem("Mount"), ctx:GetSystem("Bag")
	ctx:Global().best = {}
	ctx.Bus:Subscribe("Home.Changed", function(_, news)
		revs[news.owner] = news.rev
	end)
	ctx.Net:Handle("Tickle", function(player, args)
		return Chain:Tickle(player, args.site, args.slot)
	end)
end

function Chain.PlayerAdded(player)
	local best = ctx:Section(player).best
	if best then
		show(player.UserId, best)
	end
end

function Chain.PlayerRemoving(player)
	show(player.UserId, nil)
	revs[player.UserId] = nil
end

return Chain
