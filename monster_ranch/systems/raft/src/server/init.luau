--[[
	Raft, server: Uncle Bob swims, and everybody who is on him is his helmsman. His way is counted from rows on both sides (shared/Course); a new
	row is written when somebody's weight, the leaf or the whale pulls him another way, always LEAD seconds ahead.

	Save      day = game day, had = { [what] = how often it has paid on that day }, spent = until when she has had her small pay
	Opens     when content/Opening says so. Until then he is not there at all: no legs, no islets, no ground, no leaf
	Global    legs = { row, row, row }: the last three, the oldest first
	          lines = { [u<id>] = { at, bites, size, n } }: tails in the water; n counts what has bitten
	          shelf = { { id, user, n } }: what lies round his navel until the game day is over
	          whale = { at, till, user } | false
	          isles = { day, { p, at | false } x 5 }: how far each of today's is, and since when it is done
	Cheats    fishing from the shore or without waiting, islets from afar, a tail larger than one is: place, size and time are the server's

	API
	  Raft:Where(now?) -> CFrame | nil           him in the world; nil: he has not come yet
	  Raft:Aboard() -> { player }                who is on him
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Shared = ReplicatedStorage.Systems.Raft
local Config = require(Shared.Config)
local Course = require(Shared.Course)
local Swim = require(Shared.Swim)
local Shore = require(script.Shore)
local Tail = require(script.Tail)

local Raft = {
	Name = "Raft",
	Dependencies = { "Big", "Bag", "Jelly", "Land", "Mount" },
	OptionalDependencies = { "Caps" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, had = {}, spent = 0 }
		end,
	},
}

local LOOKS = 0.5 -- seconds
local STIR = 0.08 -- so much another weight writes a new row
local SETTLED = 60 -- seconds on him until she has lived there

local ctx, Bag, Big, Mount
local swim: any
local out = false -- is he there
local aboard: { any } = {}
local since: { [any]: number } = {} -- [player] = when she has got on
local hops: { any } = {} -- { t, weight }
local laughed = -math.huge
local shelf: any = {} -- what Tail and Shore share

function Raft:Where(now: number?): CFrame?
	return if out then swim:Where(now or ctx:Exact()) else nil
end

function Raft:Aboard(): { any }
	return aboard
end

function shelf.Size(player: any): number
	local lead = Mount:Lead(player)
	return if lead then Big:Size(lead) else 0
end

-- In his own numbers, or nil when she is not on him.
function shelf.On(player: any): (number?, number?)
	local here = Mount:Where(player)
	if not out or not here or Mount:Behind(player) or Mount:Busy(player) then
		return nil, nil
	end
	local now = ctx:Exact()
	local _, _, _, on =
		swim:Weighs(now, { { x = here.x, y = here.y, z = here.z, size = shelf.Size(player) } })
	if #on == 0 then
		return nil, nil
	end
	return swim:In(now, here.x, here.z)
end

-- Everybody who is on him, those on a friend's back as well.
function shelf.Guests(): { any }
	local list = {}
	for _, player in ctx:Players() do
		if shelf.On(Mount:Behind(player) or player) then
			table.insert(list, player)
		end
	end
	return list
end

function shelf.Tell(fact: any)
	for _, player in Mount:Within(Config.X, Config.Z, Config.FORGETS) do
		ctx.Net:Fire(player, "Fact", fact)
	end
end

-- In full once a day of the land, or as often as Config.GIVES says; then a tenth.
function shelf.Pay(player: any, what: string, kind: string): number
	local save, day = ctx:Section(player), ctx:Now() // Lands.DAY
	if not save then
		return 0
	end
	if save.day ~= day then
		save.day, save.had = day, {}
	end
	local had = save.had[what] or 0
	if had >= (Config.GIVES[what] or 1) then
		-- It fills up with the time, MOST a minute and never more than that: many small catches are not worth more than few.
		local now, each = ctx:Now(), 60 / Config.MOST
		local from = math.max(save.spent, now - 60)
		local n =
			math.min(math.floor(Config.STARS[kind] * Config.THEN), math.floor((now - from) / each + 1e-6))
		if n < 1 then
			return 0
		end
		save.spent = from + n * each
		ctx:Dirty(player, "spent")
		return Bag:Add(player, "star", "all", n, "raft")
	end
	save.had[what] = had + 1
	ctx:Dirty(player, "day")
	ctx:Dirty(player, "had")
	return Bag:Add(player, "star", "all", Config.STARS[kind], "raft")
end

-- ─── His way ─────────────────────────────────────────────────────────────────────────

local function steer(side: number, sail: number)
	local legs, now = ctx:Global().legs, ctx:Exact()
	local last = legs[#legs]
	if last.t > now then -- the last word has not begun yet
		return
	elseif math.abs(side - last.side) < STIR and sail == last.sail and now - last.t < Config.AGAIN then
		return
	end
	local row = table.clone(swim:State(now + Config.LEAD))
	row.side, row.sail = math.round(side * 50) / 50, sail
	legs = if #legs > 1 then { legs[#legs - 1], last, row } else { last, row }
	ctx:Global().legs = legs
	swim:Set(legs)
	ctx:DirtyGlobal("legs")
end

-- For previews and specs only: he is there although his row in content/Opening says not yet. A scene has no way to the server's copy of it.
function Raft:Come()
	if out then
		return
	end
	out = true
	local legs = { Course.start(0.3, 1, ctx:Exact()) }
	ctx:Global().legs = legs
	swim:Set(legs)
	ctx:DirtyGlobal("legs")
	Shore.Open()
end

local function comes()
	if Opening.open("raft", ctx:Now()) then
		Raft:Come()
	end
end

local function look()
	comes()
	if not out then
		return
	end
	local now = ctx:Exact()
	local at = swim:Where(now)
	local bodies = {}
	for _, player in Mount:Within(at.X, at.Z, 90) do
		local here = Mount:Where(player)
		if here and not Mount:Behind(player) then
			table.insert(
				bodies,
				{ x = here.x, y = here.y, z = here.z, size = shelf.Size(player), player = player }
			)
		end
	end
	local side, _, _, on = swim:Weighs(now, bodies)
	aboard = {}
	local here: { [any]: number } = {}
	for _, n in on do
		local player = bodies[n].player
		table.insert(aboard, player)
		here[player] = since[player] or now
		if now - here[player] >= SETTLED and here[player] > 0 then
			here[player] = math.huge -- said once
			ctx.Bus:Publish("Aboard", player)
		end
	end
	since = here
	local whale = ctx:Global().whale
	steer(
		side,
		if whale and whale.till > now + Config.LEAD
			then Config.HAUL
			else Config.SAIL[Big:Size(Config.LEAF) + 1]
	)
	Tail.Look(now)
	Shore.Look(now)
end

-- ─── He laughs ───────────────────────────────────────────────────────────────────────

local function hop(player: any): any
	local x = shelf.On(player)
	local now = ctx:Exact()
	if not x or now - laughed < Config.RESTS or Swim.dry(now) > 0.5 and shelf.Size(player) == 0 then
		return {}
	end
	local size = shelf.Size(player)
	table.insert(hops, { t = now, n = if size == 0 then 1 elseif size == 1 then 2 else 4 })
	local sum = 0
	for n = #hops, 1, -1 do
		if now - hops[n].t > Config.TICKLE then
			table.remove(hops, n)
		else
			sum += hops[n].n
		end
	end
	if sum >= Config.HOPS then
		laughed = now
		table.clear(hops)
		shelf.Tell({ what = "laugh", at = now + 0.3 })
		for _, one in shelf.Guests() do
			Mount:Lend(one, { studs = 60 }, 3)
			shelf.Pay(one, "laugh", "laugh")
			ctx.Bus:Publish("Laughed", one, { size = shelf.Size(one) })
		end
	end
	return {}
end

function Raft.Init(context)
	ctx = context
	Bag, Big, Mount = ctx:GetSystem("Bag"), ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	aboard, hops, since, laughed = {}, {}, {}, -math.huge
	swim = Swim.new()
	out = false
	ctx:Global().legs = {}
	shelf.ctx, shelf.Mount, shelf.swim = ctx, Mount, swim
	Tail.Init(shelf)
	Shore.Init(shelf)
	comes()
	Mount:Frames("raft", function(now)
		return Raft:Where(now)
	end, { half = 74, low = -16, high = 200 })
	Big:RegisterKind("b", {
		Look = function(key: string): any
			if not out or key ~= Config.LEAF then
				return nil
			end
			local at = swim:Where(ctx:Exact()):PointToWorldSpace(Config.STEM)
			return { natural = 0, cap = 3, owner = false, may = true, x = at.X, z = at.Z, reach = 34 }
		end,
	})
	ctx.Net:Handle("Hop", hop)
	ctx:Every(LOOKS, look)
end

function Raft.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps and Firsts.ById.raft then -- his cap flies over his own hat, wherever he swims
		Caps:Register("raft", function(_player, land)
			local at = if land == nil or land == "jelly" then Raft:Where() else nil
			return if at then { x = at.X, z = at.Z } else nil
		end)
	end
end

function Raft.PlayerRemoving(player)
	Tail.Forget(player)
	since[player] = nil
end

return Raft
