--[[
	Plush, server: who has which cord in the mouth, and what comes of it. Where she is comes from Mount, how strong she is from Big; the rules are
	in shared (Pull, Kick, Wash, Tug, Seek). Nothing runs while nobody is in the land. The footprint and the sewing of the hole are story's.

	Save      seek = { small, week }: when hide and seek paid last (Hunt)      pocket, through: what the lining has paid (Lining)
	Global    cords = { [id] = { out, by = { [u<id>] = true } } }      only those that are held or not at home
	          wash = false | { shuts, who = { [u<id>] = size } }      tug = { rope, t, heaves, by = { [u<id>] = walks } }
	          turns, night, lit = unix until when: the mobile turns, the stars are out, there is light under the bed
	          knot = { seed, loose }: the one in the lining
	          seek = false | the round of hide and seek (Hunt)
	          giggle = unix when it ran through the quilt last      sock = unix until when it hangs off
	          mother = false | { began, who = { user id } }: she carries somebody off (Mother)
	Session   nest = false | { n, wish }: in her nest (Mother)
	          lining = boolean: under the quilt (Lining)
	          cord = false | id | "tug" | "wash" | "kick" | "lift" | "hug" | "nest"      duck = false | id: this one goes along today

	API       Plush:Out(cord) -> 0..1        Plush:Follows(player) -> duck | false
	          Plush:Under(player) -> boolean     into the lining by another way than the zip: the loop on the patch (story)
	Cheats    a cord from afar, two at once, a body she has not: size and place are the server's. Holding all the time in the washer is one try.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Giggle = require(Shared.Giggle)
local Kick = require(Shared.Kick)
local Pull = require(Shared.Pull)
local Slope = require(Shared.Slope)
local Tug = require(Shared.Tug)
local Wash = require(Shared.Wash)
local Hunt = require(script.Hunt)
local Lining = require(script.Lining)
local Mother = require(script.Mother)
local Pals = require(script.Pals)
local Sledges = require(script.Sledges)

local Plush = {
	Name = "Plush",
	Dependencies = { "Bag", "Big", "Land", "Mount", "Friends" },
	OptionalDependencies = { "Wild" },
	Profile = {
		Version = 1,
		Default = function()
			return { seek = { small = 0, week = 0 }, pocket = { day = 0, got = {} }, through = 0 }
		end,
	},
}

local STEP = 0.1
local MOVES = 3 -- studs a second: slower than this is standing
local ANCHOR = 16 -- a friend set down so near the hook pulls as well
local SNAPS = 150 -- studs a second her client may be as fast as when a cord snaps with her (Config.FLING)
local GIGGLE = 240 -- the longest one waits for it
local TURNS, NIGHT, LIT, SOCK = 20, 60, 120, 600

local ctx, Big, Land, Mount, Friends
local cords: { [string]: any } = {} -- [id] = state of Pull, only while it lives
local folk: { [any]: any } = {} -- [player] = { x, y, z, rubbed, moves }
local kicks: { [any]: any } = {} -- [player] = { size, lands }
local wash: any = nil
local hunt: any = nil
local lining: any = nil
local pals: any = nil
local mother: any = nil
local sledges: any = nil
local tug = Tug.new()
local shelf: any = nil -- what the parts of this system share
local walks: { [any]: boolean } = {} -- [player] = who has the thick rope
local shown = { rope = 0, heaves = false }

local function user(player: any): string
	return "u" .. player.UserId
end

local function size(player: any): number
	local lead = Mount:Lead(player)
	return if lead then Big:Size(lead) else 0
end

local function tell(fact: any)
	for player in folk do
		ctx.Net:Fire(player, "Fact", fact)
	end
end

local function has(player: any, cord: any)
	local session = ctx:Session(player)
	if session and session.cord ~= cord then
		session.cord = cord
		ctx:DirtySession(player, "cord")
	end
end

local function global(field: string, value: any)
	ctx:Global()[field] = value
	ctx:DirtyGlobal(field)
end

-- What of a cord everybody sees; two decimals are enough, so that a cord that rests costs nothing.
local function show(id: string)
	local state, all = cords[id], ctx:Global().cords
	if not state then
		if all[id] then
			all[id] = nil
			ctx:DirtyGlobal("cords", id)
		end
		return
	end
	local out, by, same = math.floor(state.out * 100 + 0.5) / 100, {}, all[id] ~= nil
	for who in state.holders do
		by[user(who)] = true
	end
	if same then
		for name in by do
			same = same and all[id].by[name]
		end
		for name in all[id].by do
			same = same and by[name]
		end
	end
	if not same or all[id].out ~= out then
		all[id] = { out = out, by = by }
		ctx:DirtyGlobal("cords", id)
	end
end

local function let(player: any)
	local session = ctx:Session(player)
	local cord = session and session.cord
	if not cord then
		return
	end
	walks[player] = nil
	local state = cords[cord]
	if state then
		Pull.let(state, player)
	end
	has(player, false)
end

-- What she pulls with: her own body, and friends of hers who stand at the hook.
local function force(player: any, row: any): number
	local sum = Config.FORCE[size(player) + 1]
	if row.most then
		return sum
	end
	for _, one in Friends:Out(player) do
		local x, z = Config.at(row.x, row.z)
		if math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2) < ANCHOR + Config.WIDE[one.size + 1] then
			sum += Config.FORCE[one.size + 1]
		end
	end
	return sum
end

local function near(player: any, x: number, z: number, reach: number, up: number?): boolean
	local at = Mount:Where(player)
	if not at then
		return false
	end
	local wx, wz = Config.at(x, z)
	return (at.x - wx) ^ 2 + (at.z - wz) ^ 2 <= reach * reach
		and (not up or math.abs(at.y - Land:Floor(wx, wz) - up) < 24)
end

-- One can be under the quilt and right below a cord of the meadow.
local function level(player: any, row: any): boolean
	local at = Mount:Where(player)
	local wx, wz = Config.at(row.x, row.z)
	if not row.deep and not row.up then
		return at ~= nil and at.y > Config.LINING.y + 100
	end
	return at ~= nil and math.abs(at.y - Config.height(row, Land:Floor(wx, wz))) < 24
end

local function grab(player: any, args: any): any
	local row = Config.ById[args.cord]
	if not (row or args.cord == "tug") then
		ctx:Fail("There is no such cord.")
	elseif Mount:Busy(player) or not Mount:Lead(player) or Mount:Behind(player) then
		ctx:Fail("Not just now.")
	end
	let(player)
	local mine = size(player)
	if not row then
		if not near(player, Config.TUG.x, Config.TUG.z, Config.TUG.reach + Config.WIDE[mine + 1]) then
			ctx:Fail("The rope is over there.")
		end
		walks[player] = false
		has(player, "tug")
		return { slips = false }
	end
	local state = cords[row.id] or Pull.new(row)
	local x, z = Pull.hook(state)
	if
		not near(player, x, z, Config.REACH[mine + 1] + Config.WIDE[mine + 1] + 6) or not level(player, row)
	then
		ctx:Fail("The cord is over there.")
	end
	local at = Mount:Where(player)
	if
		not Pull.grab(
			state,
			player,
			force(player, row),
			at.x - Config.LAND.x,
			at.z - Config.LAND.z,
			Config.WIDE[mine + 1]
		)
	then
		tell({ what = "slip", cord = row.id, user = player.UserId })
		return { slips = true }
	end
	cords[row.id] = state
	has(player, row.id)
	show(row.id)
	return { slips = false }
end

-- ─── What a cord does ────────────────────────────────────────────────────────────────

local Does = {}

function Does.mobile()
	global("turns", ctx:Exact() + TURNS)
end
function Does.night()
	global("night", ctx:Exact() + NIGHT)
end
function Does.light()
	global("lit", ctx:Exact() + LIT)
end
function Does.sock()
	global("sock", ctx:Exact() + SOCK)
end
function Does.tickle()
	global("giggle", ctx:Exact())
end
function Does.wash()
	if not wash then
		wash = Wash.new(ctx:Exact())
		global("wash", { shuts = wash.shuts, who = {} })
	end
end
function Does.pocket(_, row: any, who: { any })
	lining:Pocket(row.n, who)
end
function Does.knot(_, row: any)
	lining:Knot(row.n)
end
function Does.seek()
	if not hunt:Wake("small") then
		global("giggle", ctx:Exact())
	end
end
function Does.duck(_, row: any, who: { any })
	for _, player in who do
		local session = ctx:Session(player)
		session.duck = if session.duck == row.id then false else row.id
		ctx:DirtySession(player, "duck")
		let(player)
	end
end

local function pulls()
	for id, state in cords do
		local row = state.row
		for holder in state.holders do
			local at, mine = Mount:Where(holder), size(holder)
			local x, z, far = Pull.leash(state, Config.WIDE[mine + 1])
			if
				not at
				or Mount:Busy(holder)
				or (at.x - Config.LAND.x - x) ^ 2 + (at.z - Config.LAND.z - z) ^ 2 > (far + 14) ^ 2
			then
				let(holder)
			else
				Pull.put(
					state,
					holder,
					force(holder, row),
					at.x - Config.LAND.x,
					at.z - Config.LAND.z,
					Config.WIDE[mine + 1]
				)
			end
		end
		local who = {}
		for holder in state.holders do
			table.insert(who, holder)
		end
		for _, news in Pull.step(state, STEP) do
			if news.what == "full" then
				tell({ what = "full", cord = id })
				if Does[row.does] then
					Does[row.does](state, row, who)
				end
				for _, player in who do
					ctx.Bus:Publish("Pulled", player, { cord = id })
				end
			elseif news.what == "home" then
				tell({ what = "home", cord = id })
			else
				let(news.who)
				tell({ what = "slip", cord = id, user = news.who.UserId })
			end
		end
		if state.out == 0 and next(state.holders) == nil then
			cords[id] = nil
		end
		show(id)
	end
end

-- ─── The toe ─────────────────────────────────────────────────────────────────────────

local function toe(player: any, me: any)
	local TOE = Config.TOE
	local mine = size(player)
	local up = me.y - Land:Floor(Config.at(TOE.x, TOE.z))
	local under = Kick.under(me.x - Config.LAND.x, up, me.z - Config.LAND.z)
	if Mount:Busy(player) or Mount:Behind(player) or ctx:Session(player).cord or not Mount:Lead(player) then
		me.rubbed = 0
		return
	end
	-- A thumb that swings a step too far has not begun anew: it only goes back a little, as for whoever stands still.
	local there = under or up <= TOE.tall and near(player, TOE.x, TOE.z, TOE.reach + Config.WIDE[mine + 1])
	local what
	me.rubbed, what = Kick.rub(me.rubbed, if under then STEP * TOE.under.times else STEP, there and me.moves)
	if what == "curl" then
		tell({ what = "curl", user = player.UserId, under = under or nil })
	elseif what == "kick" and Mount:Take(player, "kick") then
		global("giggle", ctx:Exact())
		local at, kick = Mount:Where(player), Kick.of(mine)
		has(player, "kick")
		kicks[player] = { size = mine, lands = ctx:Exact() + kick.seconds }
		tell({ what = "kick", user = player.UserId, size = mine, at = { x = at.x, y = at.y, z = at.z } })
	end
end

local function land(player: any, x: number, z: number, why: string)
	local wx, wz = Config.at(x, z)
	Mount:Put(player, wx, Land:Height(wx, wz), wz, why)
	Mount:Give(player, why)
	has(player, false)
end

local function flying()
	for player, one in kicks do
		if ctx:Exact() >= one.lands then
			kicks[player] = nil
			local kick, me = Kick.of(one.size), folk[player]
			if kick.hug then
				Mount:Give(player, "kick")
				has(player, false)
			else
				land(player, kick.x, kick.z, "kick")
			end
			if me then
				me.rubbed = 0
			end
			ctx.Bus:Publish("Kicked", player, { size = one.size })
		end
	end
end

-- ─── The washing machine ─────────────────────────────────────────────────────────────

local function washing()
	if not wash then
		return
	end
	local phase = Wash.phase(wash, ctx:Exact())
	local WASH = Config.WASH
	if phase == "open" then
		for player in folk do
			local mine = size(player)
			if
				not wash.who[player]
				and not Mount:Busy(player)
				and Mount:Lead(player)
				and not ctx:Session(player).cord
				and near(player, WASH.mouth.x, WASH.mouth.z, WASH.mouth.reach)
				and Mount:Take(player, "wash")
			then
				if Wash.enter(wash, player, mine, ctx:Exact()) then
					local x, z = Config.at(WASH.at.x, WASH.at.z)
					Mount:Put(player, x, 0, z, "wash") -- so low it is wet: that is the bath
					has(player, "wash")
					ctx:Global().wash.who[user(player)] = mine
					ctx:DirtyGlobal("wash", "who", user(player))
				else
					Mount:Give(player, "wash")
				end
			end
		end
	elseif phase == "over" and ctx:Exact() > wash.shuts + #WASH.rounds * WASH.round + WASH.grace then
		for player, one in wash.who do
			tell({ what = "out", user = player.UserId, held = one.held, size = one.size })
			land(player, WASH.out.x, WASH.out.z, "wash")
			ctx.Bus:Publish("Washed", player, { held = one.held })
		end
		wash = nil
		global("wash", false)
	end
end

-- ─── The sheep ───────────────────────────────────────────────────────────────────────

local function sheep()
	local pull, dig = 0, 0
	for player, walking in walks do
		local mine = size(player)
		if
			Mount:Busy(player)
			or not near(
				player,
				Config.TUG.x,
				Config.TUG.z,
				Config.TUG.reach + Config.TUG.way + Config.WIDE[mine + 1] + 12
			)
		then
			let(player)
		else
			local strong = Config.FORCE[mine + 1]
			for _, one in Friends:Out(player) do
				local x, z = Config.at(Config.TUG.x, Config.TUG.z)
				if (one.x - x) ^ 2 + (one.z - z) ^ 2 < (Config.TUG.reach + Config.WIDE[one.size + 1]) ^ 2 then
					strong += Config.FORCE[one.size + 1]
				end
			end
			if walking then
				pull += strong
			else
				dig += strong
			end
		end
	end
	local over = Tug.step(tug, STEP, pull, dig)
	if over then
		tell({ what = over })
		for player in table.clone(walks) do
			let(player)
			ctx.Bus:Publish("Tug", player, { won = over == "won" })
		end
	end
	local rope, heaves = math.floor(tug.rope * 100 + 0.5) / 100, next(walks) ~= nil and (Tug.heaves(tug))
	if rope ~= shown.rope or heaves ~= shown.heaves then
		shown = { rope = rope, heaves = heaves }
		global("tug", shown)
	end
end

local function step()
	for _, player in ctx:Players() do
		local at = Mount:Where(player)
		local here = at and at.land == "plush"
		local me = folk[player]
		if not here then
			if me then
				let(player)
				lining:Left(player)
				folk[player] = nil
			end
			continue
		elseif not me then
			me = { x = at.x, y = at.y, z = at.z, rubbed = 0, moves = false, far = 0, t = 0 }
			folk[player] = me
		end
		-- Steps come five times a second: speed over the last half second.
		me.far += math.sqrt((at.x - me.x) ^ 2 + (at.y - me.y) ^ 2 + (at.z - me.z) ^ 2) -- who climbs moves as well
		me.x, me.y, me.z = at.x, at.y, at.z
		me.t += STEP
		if me.t >= 0.5 then
			me.moves, me.far, me.t = me.far / me.t > MOVES, 0, 0
		end
		-- The wave has just gone through under her: her client flies faster now than she can run.
		local now = ctx:Exact()
		if
			Giggle.throws(
				ctx:Global().giggle,
				now - STEP * 2,
				now,
				at.x - Config.LAND.x,
				at.z - Config.LAND.z,
				size(player)
			)
		then
			Mount:Lend(player, { studs = 80 }, 1.5)
		end
		toe(player, me)
	end
	flying()
	pulls()
	washing()
	if next(folk) then
		sheep()
		if ctx:Exact() - ctx:Global().giggle > GIGGLE then
			global("giggle", ctx:Exact())
		end
	end
	hunt:Step(STEP, folk)
	sledges:Step(STEP, folk)
	lining:Step(folk)
	pals:Step(STEP, folk)
	mother:Step(STEP, folk)
end

function Plush:Out(cord: string): number
	return if cords[cord] then cords[cord].out else 0
end

function Plush:Follows(player: any): string | false
	local session = ctx:Session(player)
	return session and session.duck or false
end

-- Another way in than the zip (a loop on the star, lane barons). Down there is room for a kitten and a horse.
function Plush:Under(player: any): boolean
	local session = ctx:Session(player)
	if
		not session
		or session.lining
		or session.cord
		or size(player) > 1
		or not Mount:Lead(player)
		or Mount:Busy(player)
		or Mount:Behind(player)
	then
		return false
	end
	lining:_in(player)
	return true
end

Plush._Wonders = require(ReplicatedStorage.Content.Wonders) -- a picture calls the wonder with it (preview/over); play never does

function Plush.Init(context)
	ctx = context
	local Bag = ctx:GetSystem("Bag")
	Big, Land = ctx:GetSystem("Big"), ctx:GetSystem("Land")
	Mount, Friends = ctx:GetSystem("Mount"), ctx:GetSystem("Friends")
	table.clear(cords)
	table.clear(folk)
	table.clear(kicks)
	table.clear(walks)
	wash, tug, shown = nil, Tug.new(), { rope = 0, heaves = false }
	local state = ctx:Global()
	state.cords, state.wash, state.tug = {}, false, shown
	state.turns, state.night, state.lit, state.sock = 0, 0, 0, 0
	state.giggle = ctx:Exact() - Config.GIGGLE.seconds -- she does not laugh while the server is still being born

	shelf = {
		ctx = ctx,
		Bag = Bag,
		Mount = Mount,
		Land = Land,
		Friends = Friends,
		size = size,
		tell = tell,
		has = has,
		wave = function()
			global("giggle", ctx:Exact())
		end,
		anybody = function()
			return next(folk) ~= nil
		end,
		out = function(cord)
			return Plush:Out(cord)
		end,
	}
	hunt, lining, pals = Hunt.new(shelf), Lining.new(shelf), Pals.new(shelf)
	mother, sledges = Mother.new(shelf), Sledges.new(shelf)
	Plush._lining, Plush._mother = lining, mother -- for the pictures

	Land:RegisterTop("giggle", function(x, z)
		local began = ctx:Global().giggle
		if ctx:Exact() - began > Config.GIGGLE.seconds then
			return nil
		end
		local up = Giggle.lift(began, ctx:Exact(), x - Config.LAND.x, z - Config.LAND.z)
		return if up > 0.05 then Land:Floor(x, z) + up else nil
	end, Config.LAND.x + 25, Config.LAND.z, 760)

	Land:RegisterTop("slope", function(x, z)
		local up = Slope.up(ctx:Global().seek, ctx:Exact())
		return Slope.over(up, x, z, Land)
	end, Config.LAND.x + 176, Config.LAND.z, 640)

	ctx.Net:Handle("Grab", grab)
	ctx.Net:Handle("Let", function(player)
		if walks[player] ~= nil or cords[ctx:Session(player).cord] then
			let(player)
		end
		return {}
	end)
	ctx.Net:Handle("Lean", function(player, args)
		if walks[player] ~= nil then
			walks[player] = args.walk
		end
		return {}
	end)
	ctx.Net:Handle("Tend", function(player)
		if not mother:Tend(player) then
			ctx:Fail("Not just now.")
		end
		return {}
	end)
	ctx.Net:Handle("Hold", function(player, args)
		-- The word of a phone is late; more than that it cannot win by it.
		local now = ctx:Exact()
		local hops, hit = sledges:Tap(player, math.clamp(args.at or now, now - Config.WASH.grace, now))
		if hops then
			return { held = hops, good = hit }
		elseif not wash or not wash.who[player] then
			ctx:Fail("Not just now.")
		end
		local good = Wash.hold(wash, player, math.clamp(args.at or now, now - Config.WASH.grace, now))
		return { held = wash.who[player].held, good = good }
	end)
	-- Whoever turns small on a taut cord is taken along by it: the client flies, here the cord is out of her mouth.
	ctx.Bus:Subscribe("Big.Sized", function(player, sized)
		local session = player and ctx:Session(player)
		local state = session and cords[session.cord]
		if state and sized.size < sized.was and Mount:Lead(player) == sized.key then
			local after = Config.FORCE[sized.size + 1]
			if Pull.fling(state.row, state.out, Config.FORCE[sized.was + 1], after, sized.size) then
				let(player)
				Mount:Lend(player, { studs = SNAPS }, 3)
			end
		end
	end)
	ctx:Every(STEP, step)
end

function Plush.Start()
	-- Wild begins after this system: in Init there is no Wild yet.
	shelf.Wild = ctx:GetSystem("Wild")
	if shelf.Wild then
		mother:Meet()
	end
end

function Plush.PlayerAdded(player)
	local session = ctx:Session(player)
	session.cord, session.duck, session.lining, session.nest = false, false, false, false
end

function Plush.PlayerRemoving(player)
	let(player)
	hunt:Gone(player)
	lining:Gone(player)
	pals:Gone(player)
	mother:Gone(player)
	sledges:Gone(player)
	folk[player], kicks[player], walks[player] = nil, nil, nil
	if wash and wash.who[player] then
		wash.who[player] = nil
		wash.count -= 1
		ctx:Global().wash.who[user(player)] = nil
		ctx:DirtyGlobal("wash", "who", user(player))
	end
end

return Plush
