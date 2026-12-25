--[[
	Toon, server: the toys of Toon Meadows. It says which of the four dents hum, who hangs on which balloon and who may be how fast; the
	flights themselves are movement on the own phone (Mount:Lend). Nothing runs while nobody is near.

	Save      day = the last day the chord of the dents paid (Calendar.day)      top = the same for the top of the beanstalk
	          under = the same for going under the dog while he is held up      film = the same for the film at the Crow Screen
	Global    dents = { [n] = unix until when it hums | 0 }      floats = { [u<id>] = { at = unix, held = balloons, up = in the air } }
	          lean = { at = unix, x, z }: who leans on the dog, seen from his middle (land's Dog.Leant)
	          empty = { [n] = unix when the next balloon hangs there }      lift, bloom: the top of the beanstalk (Sky)
	          film = { at, scenes }: runs on the bed sheet now (Reel, shared/Film)
	Cheats    a cannon from afar, a hill under one balloon, a dog who rolls for a kitten, a dent in a body she has not: place and size are the
	          server's. The speed that is lent is that of the toy, for as long as it lasts.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Shared = ReplicatedStorage.Systems.Toon
local Config = require(Shared.Config)
local Round = require(Shared.Round)
local Balloon = require(Shared.Balloon)
local Dents = require(Shared.Dents)
local Stalk = require(Shared.Stalk)
local Reel = require(script.Reel)
local Sky = require(script.Sky)

local Toon = {
	Name = "Toon",
	Dependencies = { "Bag", "Big", "Land", "Friends", "Mount" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, top = 0, under = 0, film = 0 }
		end,
	},
}

local LOOKS = 0.2 -- seconds
local AROUND = 60 -- studs from the middle of the four dents

local ctx, Bag, Big, Mount
local dents = Dents.new()
local reel: any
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
			reel:Add(player, "dents")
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
		local long = math.floor(ctx:Exact() - one.at)
		if one.up and long > 1 then -- not when she gave it back at once
			reel:Add(player, "floated")
			ctx.Bus:Publish("Floated", player, { seconds = long })
		end
	end
end

local function float(player: any, args: any): any
	if not args.on then
		land(player)
		return { ok = true }
	end
	local state, now, P = ctx:Global(), ctx:Exact(), Config.POST
	local one, large = state.floats[name(player)], size(player)
	if args.pop then
		if not one or not one.up then
			return { ok = false }
		end
		one.held -= 1
		if one.held < 1 then
			land(player)
		else
			ctx:DirtyGlobal("floats", name(player))
		end
		return { ok = true, held = math.max(one.held, 0) }
	end
	if one and one.up or Mount:Busy(player) or Mount:Behind(player) then
		return { ok = false }
	end
	local held = if one then one.held else 0
	if not Balloon.lifts(large, held) then
		for n, basket in P.baskets do
			if
				(state.empty[n] or 0) <= now
				and Mount:Near(player, P.x + basket[1], P.z + basket[2], P.reach + P.wide[large + 1])
			then
				state.empty[n] = now + P.regrows
				ctx:DirtyGlobal("empty")
				held += 1
				break
			end
		end
	end
	local up = Balloon.lifts(large, held)
	if held == (if one then one.held else 0) and not up then
		return { ok = false }
	end
	state.floats[name(player)] = { at = now, held = held, up = up }
	ctx:DirtyGlobal("floats", name(player))
	if up then
		Mount:Lend(player, { studs = P.lend }, P.seconds + 5)
	end
	return { ok = true, held = held, up = up }
end

-- ─── Cannon and gong ─────────────────────────────────────────────────────────────────

local loaded: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any
local back = -math.huge -- when the cannon is down again

local function cannon(player: any, args: any): any
	local C, now = Config.CANNON, ctx:Exact()
	if args.shot then
		if loaded[player] and now - loaded[player] < 10 then
			loaded[player] = nil
			if size(player) == 3 then
				back = now + C.loop.seconds
			end
			tell({ what = "shot", user = player.UserId, size = size(player) })
			reel:Add(player, "shot")
			ctx.Bus:Publish("Shot", player, { size = size(player) })
			return { ok = true }
		end
		return { ok = false }
	end
	local reach = C.reach + (if size(player) == 3 then C.wide else 0)
	if
		now < back
		or Mount:Busy(player)
		or Mount:Behind(player)
		or not Mount:Near(player, C.x, C.z, reach)
	then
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
	reel:Add(player, "gong")
	tell({ what = "gong", user = player.UserId, size = size(player) })
	return { ok = true }
end

-- ─── She leans on the dog ───────────────────────────────────────────────────────────

local function lean(player: any): any
	local L, now = Config.LEAN, ctx:Exact()
	local at, last = Mount:Where(player), Dog.Leant
	if not at or size(player) < L.least or Mount:Busy(player) or Mount:Behind(player) then
		return { ok = false }
	end
	if Dog.At.lift > 0 or (last and now - last.at < L.rests) then
		return { ok = false }
	end
	local x, z = at.x - Dog.X, at.z - Dog.Z
	local far = math.sqrt(x * x + z * z)
	if far < 1 or Dog.lying(at.x, at.z, true) then
		return { ok = false } -- on him, not beside him
	end
	-- is he there, where she pushes?
	local way = if far > Dog.RADIUS then -1 else 1
	if not Dog.lying(at.x + x / far * way * L.reach, at.z + z / far * way * L.reach, true) then
		return { ok = false }
	end
	local by = { at = now, x = x / far, z = z / far }
	Dog.Leant = by
	ctx:Global().lean = by
	ctx:DirtyGlobal("lean")
	reel:Add(player, "leant")
	ctx.Bus:Publish("Leant", player)
	return { ok = true }
end

-- Who goes under him while somebody holds him up?
local function under()
	if not Dog.At.leant then
		return
	end
	local today = Calendar.day(ctx:Now())
	for _, player in Mount:Within(Dog.X, Dog.Z, Dog.RADIUS + 60) do
		local save, at = ctx:Section(player), Mount:Where(player)
		if save and at and save.under ~= today then
			local _, belly = Dog.top(at.x, at.z)
			if belly and at.y < belly then
				save.under = today
				ctx:Dirty(player, "under")
				ctx.Bus:Publish(
					"Under",
					player,
					{ stars = Bag:Add(player, "star", "all", Config.LEAN.stars, "dog") }
				)
				reel:Add(player, "under")
				ctx.Net:Fire(player, "Fact", { what = "under", user = player.UserId })
			end
		end
	end
end

function Toon.Init(context)
	ctx = context
	Bag, Big, Mount = ctx:GetSystem("Bag"), ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	dents, rang, back = Dents.new(), -math.huge, -math.huge
	local state = ctx:Global()
	state.dents, state.floats, state.empty = { 0, 0, 0, 0 }, {}, { 0, 0, 0, 0 }
	Mount:Frames("dog", Round.where, Round.room) -- before he lies down he turns round with everybody on his back
	ctx.Net:Handle("Cannon", cannon)
	ctx.Net:Handle("Float", float)
	ctx.Net:Handle("Gong", gong)
	ctx.Net:Handle("Lean", lean)
	Dog.Leant = nil
	Ground.RegisterTop("stalk", Stalk.top, Config.STALK.x, Config.STALK.z, Config.STALK.wide)
	Mount:Frames(
		"lift",
		Stalk.deck(function()
			return state.lift
		end)
	)
	local sky = Sky.new(ctx, size)
	reel = Reel.new(ctx, size)
	ctx.Net:Handle("Top", function(player)
		local said = sky:Top(player, ctx:Exact())
		if said.ok then
			reel:Add(player, "climbed")
			tell({ what = "top", user = player.UserId, size = size(player) })
		end
		return said
	end)
	ctx:Every(LOOKS, function()
		look()
		under()
		sky:Look(ctx:Exact())
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		reel:Look(now)
		for _, player in ctx:Players() do
			local one = state.floats[name(player)]
			if one and now - one.at > (if one.up then Config.POST.seconds + 3 else Config.POST.keeps) then
				land(player)
			end
		end
	end)
end

function Toon.PlayerRemoving(player)
	land(player)
end

return Toon
