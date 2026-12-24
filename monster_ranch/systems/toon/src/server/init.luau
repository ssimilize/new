--[[
	Toon, server: the toys of Toon Meadows. It says which of the four dents hum, who hangs on which balloon and who may be how fast; the
	flights themselves are movement on the own phone (Mount:Lend). Nothing runs while nobody is near.

	Save      day = the last day the chord of the dents paid (Calendar.day)      top = the same for the top of the beanstalk
	Global    dents = { [n] = unix until when it hums | 0 }      floats = { [u<id>] = { n = basket, at = unix } }
	          empty = { [n] = unix when the next balloon hangs there }      lift, bloom: the top of the beanstalk (Sky)
	Cheats    a cannon from afar, a balloon as a hill, a dent in a body she has not: place and size are the server's. The speed that is lent is
	          that of the toy, for as long as it lasts.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Shared = ReplicatedStorage.Systems.Toon
local Config = require(Shared.Config)
local Round = require(Shared.Round)
local Dents = require(Shared.Dents)
local Stalk = require(Shared.Stalk)
local Sky = require(script.Sky)

local Toon = {
	Name = "Toon",
	Dependencies = { "Bag", "Big", "Land", "Mount" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, top = 0 }
		end,
	},
}

local LOOKS = 0.2 -- seconds
local AROUND = 60 -- studs from the middle of the four dents

local ctx, Bag, Big, Mount
local dents = Dents.new()
local rang = -math.huge

local function name(player: any): string
	return "u" .. player.UserId
end

local function size(player: any): number
	local lead = Mount:Lead(player)
	return if lead then Big:Size(lead) else 0
end

local function tell(fact: any)
	for _, player in Mount:Within(0, 0, Config.NEAR) do
		ctx.Net:Fire(player, "Fact", fact)
	end
end

local function chord(who: { any })
	local users = {}
	for _, player in who do
		table.insert(users, player.UserId)
	end
	tell({ what = "chord", users = users })
	local today = Calendar.day(ctx:Now())
	for _, player in who do
		local save = ctx:Section(player)
		if save then
			local stars = 0
			if save.day ~= today then
				save.day = today
				ctx:Dirty(player, "day")
				stars = Bag:Add(player, "star", "all", Config.CHORD, "dents")
			end
			ctx.Bus:Publish("Dents", player, { stars = stars })
		end
	end
end

local function look()
	local middle = Config.DENTS[3]
	local bodies = {}
	for _, player in Mount:Within(middle.x, middle.z, AROUND) do
		local at = Mount:Where(player)
		if at and Mount:Lead(player) and not Mount:Behind(player) then
			table.insert(bodies, { who = player, x = at.x, z = at.z, size = size(player) })
		end
	end
	local changed, all = Dents.step(dents, ctx:Exact(), bodies)
	if changed then
		ctx:Global().dents = table.clone(dents.till)
		ctx:DirtyGlobal("dents")
	end
	if all then
		chord(all)
	end
end

-- ─── The balloon post ───────────────────────────────────────────────────────────────

local function land(player: any)
	local floats = ctx:Global().floats
	local one = floats[name(player)]
	if one then
		floats[name(player)] = nil
		ctx:DirtyGlobal("floats", name(player))
		ctx.Bus:Publish("Floated", player, { seconds = math.floor(ctx:Exact() - one.at) })
	end
end

local function float(player: any, args: any): any
	if not args.on then
		land(player)
		return { ok = true }
	end
	local state, now, P = ctx:Global(), ctx:Exact(), Config.POST
	if state.floats[name(player)] or Mount:Busy(player) or Mount:Behind(player) or size(player) > P.most then
		return { ok = false }
	end
	for n, basket in P.baskets do
		if (state.empty[n] or 0) <= now and Mount:Near(player, P.x + basket[1], P.z + basket[2], P.reach) then
			state.empty[n] = now + P.regrows
			state.floats[name(player)] = { n = n, at = now }
			ctx:DirtyGlobal("empty")
			ctx:DirtyGlobal("floats", name(player))
			Mount:Lend(player, { studs = P.lend }, P.seconds + 5)
			return { ok = true }
		end
	end
	return { ok = false }
end

-- ─── Cannon and gong ─────────────────────────────────────────────────────────────────

local loaded: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any

local function cannon(player: any, args: any): any
	local C, now = Config.CANNON, ctx:Exact()
	if args.shot then
		if loaded[player] and now - loaded[player] < 10 then
			loaded[player] = nil
			tell({ what = "shot", user = player.UserId, size = size(player) })
			ctx.Bus:Publish("Shot", player, { size = size(player) })
			return { ok = true }
		end
		return { ok = false }
	end
	if Mount:Busy(player) or Mount:Behind(player) or not Mount:Near(player, C.x, C.z, C.reach) then
		return { ok = false }
	end
	loaded[player] = now
	Mount:Lend(player, { studs = C.lend }, 10)
	tell({ what = "load", user = player.UserId, size = size(player) })
	return { ok = true }
end

local function gong(player: any): any
	local G, now = Config.GONG, ctx:Exact()
	if now - rang < G.rests or not Mount:Near(player, G.x, G.z, G.reach) then
		return { ok = false }
	end
	rang = now
	tell({ what = "gong", user = player.UserId, size = size(player) })
	return { ok = true }
end

function Toon.Init(context)
	ctx = context
	Bag, Big, Mount = ctx:GetSystem("Bag"), ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	dents, rang = Dents.new(), -math.huge
	local state = ctx:Global()
	state.dents, state.floats, state.empty = { 0, 0, 0, 0 }, {}, { 0, 0, 0, 0 }
	Mount:Frames("dog", Round.where, Round.room) -- before he lies down he turns round with everybody on his back
	ctx.Net:Handle("Cannon", cannon)
	ctx.Net:Handle("Float", float)
	ctx.Net:Handle("Gong", gong)
	Ground.RegisterTop("stalk", Stalk.top)
	Mount:Frames(
		"lift",
		Stalk.deck(function()
			return state.lift
		end)
	)
	local sky = Sky.new(ctx, size)
	ctx.Net:Handle("Top", function(player)
		local said = sky:Top(player, ctx:Exact())
		if said.ok then
			tell({ what = "top", user = player.UserId, size = size(player) })
		end
		return said
	end)
	ctx:Every(LOOKS, function()
		look()
		sky:Look(ctx:Exact())
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			local one = state.floats[name(player)]
			if one and (now - one.at > Config.POST.seconds + 3 or size(player) == 3) then
				land(player)
			end
		end
	end)
end

function Toon.PlayerRemoving(player)
	land(player)
end

return Toon
