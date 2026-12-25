--[[
	Mount, server: you and your lead monster are one body in four sizes. Where everybody is, and who may move him.
	Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau. What one feels is on the client: the body
	moves there at once; here it is only believed or not.

	Session   busy = false | why, dip = false | { stuff, till }, put = { n, x, y, z, r?, why }      the last place the server chose
	Global    riders = { [u<id>] = { user, key, line, stuff, coat, hat, foot, behind = false | user } }
	Hears     Friends.Team, Friends.Joined, Big.Sized, Hud.Hid (whoever sits behind the other slides down)

	API
	  Mount:Where(player) -> { x, y, z, r, land, on } | nil      who sits behind a friend is where he is
	  Mount:Near(player, x, z, reach) -> boolean                 reach plus half her body
	  Mount:Within(x, z, reach) -> { player }
	  Mount:Lead(player) -> body key of what she rides | nil
	  Mount:Stuff(player) -> stuff id: the bath before her own
	  Mount:Dip(player, stuff) -> boolean                       she stands in a bath of it: hers until Stuffs.BATH seconds after the last
	                                           call (twice a second is enough); false: behind a friend, or no such stuff
	  Mount:Noticed(player) -> share                             of the distance at which others notice her: 1, for fluff a quarter
	  Mount:Put(player, x, y, z, why, r?)      there at once, on both sides
	  Mount:Fresh(player) -> boolean           she has just come, nobody has put her anywhere and she has not moved yet: whoever
	                                           knows a better place than Config.START (her gate) may Put her there
	  Mount:Take(player, why) -> boolean       false when somebody else has her. The same `why` twice is once. Who sits behind a friend
	                                           is down from him first; "dream": whoever sits behind her is down, too
	  Mount:Give(player, why)                  gives her back; nothing happens when somebody else has her. A player who leaves
	                                           is given back by himself
	  Mount:Busy(player) -> why | nil          "dream": reserved, but she rides herself
	  Mount:Behind(player) -> friend | nil
	  Mount:Foot(player, on) -> boolean        down from her monster, or on again; false: not now. Mount:Afoot(player) -> boolean.
	                                           Where and Near mean the hero then; the monster is at her side in the size it had
	  Mount:RegisterNoses(name, fn(x, z, reach) -> { { id, x, z, r?, tall } })       riders of the land who are near and stand there:
	                                           monsters that look at each other touch noses (Noses.luau), a light for each for 90 s
	  Mount:Frames(name, fn(now) -> cframe | nil, room?)       ground that moves (shared/Frames): whoever is on it is carried
	  Mount:Friendly(a, b) -> boolean          friends on Roblox; false until it has answered (asked for when the second one comes)
	  Mount:Lend(player, move, seconds)        her client may be as fast as move.studs (a number, or one for each size) for so
	                                           long: a cord that snaps, a leaf to sail on (client Mount:Lender, Mount:Fling)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Config = require(ReplicatedStorage.Systems.Mount.Config)
local Frames = require(ReplicatedStorage.Systems.Mount.Frames)
local Noses = require(script.Noses)

local Mount = {
	Name = "Mount",
	Dependencies = { "Big", "Land", "Friends" },
	OptionalDependencies = { "Hud", "Clouds", "Folk" },
}

local ctx, Big, Land, Friends
-- [player] = { x, y, z, r, land, on, t = when, room = studs she may still go, fast = { speed, till } }
local at: { [any]: any } = {}
local frames: any = Frames.new() -- ground that moves
local noses: any
local pals: { [string]: boolean } = {} -- ["<smaller id>_<larger id>"] = friends on Roblox
local shrunk: { [any]: any } = {} -- [player] = { key, size = before, t }: what her lead was a moment ago

local function rider(player: any): any -- nobody: asked for before he is here, or after he has left
	return player and ctx:Global().riders["u" .. player.UserId]
end

function Mount:Lead(player: any): string?
	local row = rider(player)
	return row and row.key or nil
end

function Mount:Busy(player: any): string?
	local session = ctx:Session(player)
	return session and session.busy or nil
end

function Mount:Stuff(player: any): string
	local session, row = ctx:Session(player), rider(player)
	return session and session.dip and session.dip.stuff or row and row.stuff or "ink"
end

function Mount:Dip(player: any, stuff: string): boolean
	local session = ctx:Session(player)
	if not session or Mount:Behind(player) or not Stuffs.ById[stuff] then
		return false -- a bath of nothing one can be made of only makes wet
	end
	local first = not session.dip or session.dip.stuff ~= stuff
	session.dip = { stuff = stuff, till = ctx:Exact() + Stuffs.BATH }
	ctx:DirtySession(player, "dip")
	if first then
		ctx.Bus:Publish("Dipped", player, { stuff = stuff })
	end
	return true
end

function Mount:Noticed(player: any): number
	local rule = Stuffs.ById[Mount:Stuff(player)].move
	return if rule.act == "unseen" then rule.reach else 1
end

function Mount:Behind(player: any): any
	local row = rider(player)
	return row and row.behind and ctx:PlayerByUserId(row.behind) or nil
end

function Mount:Where(player: any): any
	return at[Mount:Behind(player) or player]
end

local function sizeOf(player: any): number
	local key = Mount:Lead(player)
	return if key then Big:Size(key) else 0
end

-- Half of who stands there.
local function half(player: any): number
	local row = rider(player)
	return (if row and row.foot then Config.FOOT.studs else Rules.SIZES[sizeOf(player) + 1].studs) / 2
end

function Mount:Near(player: any, x: number, z: number, reach: number): boolean
	local front = Mount:Behind(player) or player
	local here = at[front]
	if not here then
		return false
	end
	local dx, dz = here.x - x, here.z - z
	local far = reach + half(front)
	return dx * dx + dz * dz <= far * far
end

function Mount:Within(x: number, z: number, reach: number): { any }
	local list = {}
	for _, player in ctx:Players() do
		local here = Mount:Where(player)
		if here and (here.x - x) ^ 2 + (here.z - z) ^ 2 <= reach * reach then
			table.insert(list, player)
		end
	end
	return list
end

-- Roblox may take its time: nobody waits for it here.
function Mount:Friendly(a: any, b: any): boolean
	local one, two = math.min(a.UserId, b.UserId), math.max(a.UserId, b.UserId)
	local pair = one .. "_" .. two
	if pals[pair] == nil and one ~= two then
		pals[pair] = false
		ctx.Services.Spawn(function()
			pals[pair] = ctx.Services.Players.IsFriendsWith(a, b.UserId) == true
		end)
	end
	return pals[pair] or false
end

local function dirty(player: any)
	ctx:DirtyGlobal("riders", "u" .. player.UserId)
end

-- ─── Who has her ─────────────────────────────────────────────────────────────────────

-- Down from behind a friend, to his side.
local function off(player: any)
	local row, front = rider(player), Mount:Behind(player)
	if row and row.behind then
		row.behind = false
		dirty(player)
		local here = front and at[front]
		if here then
			local side = Rules.SIZES[sizeOf(front) + 1].studs * 0.4 + 4
			local x, z = here.x + math.cos(here.r) * side, here.z - math.sin(here.r) * side
			Mount:Put(player, x, here.y, z, "off", here.r)
		end
	end
end

function Mount:Take(player: any, why: string): boolean
	local session = ctx:Session(player)
	if not session or (session.busy and session.busy ~= why) then
		return false
	end
	if session.busy ~= why then
		off(player) -- or the friend would carry her out of her own fight
		if why == "dream" then
			Mount:Foot(player, false) -- one dreams on somebody's back
			for _, other in ctx:Players() do
				if Mount:Behind(other) == player then
					off(other) -- they have not fallen asleep
				end
			end
		end
		session.busy = why
		ctx:DirtySession(player, "busy")
	end
	return true
end

function Mount:Give(player: any, why: string): ()
	local session = ctx:Session(player)
	if session and session.busy == why then
		session.busy = false
		ctx:DirtySession(player, "busy")
		local here = at[player]
		if here then
			here.t, here.room = ctx:Exact(), Config.SLACK * 2
		end
		ctx.Bus:Publish("Freed", player, { why = why })
	end
end

-- ─── Where she is ────────────────────────────────────────────────────────────────────

local function stand(player: any, x: number, y: number, z: number, r: number, on: string?)
	local here = at[player]
	if not here then
		here = { t = ctx:Exact(), room = Config.SLACK * 2 }
		at[player] = here
	end
	here.x, here.y, here.z, here.r, here.on = x, y, z, r, on
	if Mount:Busy(player) == "dream" or math.max(math.abs(x), math.abs(z)) > Config.EDGE then
		return -- no land there: she comes back to the one she fell asleep in
	end
	local land = Land:At(x, z)
	if land ~= here.land then
		local from = here.land
		here.land = land
		if from then
			ctx.Bus:Publish("Crossed", player, { land = land, from = from })
		end
	end
end

function Mount:Put(player: any, x: number, y: number, z: number, why: string, r: number?): ()
	local session = ctx:Session(player)
	if not session then
		return
	end
	local row = rider(player)
	if row and row.behind then
		row.behind = false
		dirty(player)
	end
	local was = at[player]
	stand(player, x, y, z, r or was and was.r or 0)
	at[player].t, at[player].room = ctx:Exact(), Config.SLACK * 2
	at[player].past = nil -- film does not run back over a journey
	-- In the state as well: a client that is still starting must not miss it.
	session.put = { n = (session.put and session.put.n or 0) + 1, x = x, y = y, z = z, r = r, why = why }
	ctx:DirtySession(player, "put")
	ctx.Net:Fire(player, "Put", session.put)
end

function Mount:Fresh(player: any): boolean
	local here, session = at[player], ctx:Session(player)
	local put = session and session.put
	return here and put and put.why == "start" and (here.x - put.x) ^ 2 + (here.z - put.z) ^ 2 < 36 or false
end

-- The fastest her body has been in the last seconds: a horse that becomes a kitten is still fast.
local function fastest(player: any, here: any): number
	local now = ctx:Exact()
	local rule = Stuffs.ById[Mount:Stuff(player)].move
	local speed = Rules.SIZES[sizeOf(player) + 1].speed
	if rule.act == "slide" or rule.act == "squeeze" then
		speed *= rule.speed
	elseif rule.act == "glide" then
		speed = math.max(speed, rule.studs[sizeOf(player) + 1])
	end
	local row = rider(player)
	if not row or row.foot then
		speed = math.max(Config.FOOT.speed, Config.FOOT.glide.studs[1])
	end
	if here.lent and now < here.lent.till then
		local studs = here.lent.studs
		speed = math.max(speed, if type(studs) == "table" then studs[sizeOf(player) + 1] else studs)
	end
	if not here.fast or speed >= here.fast[1] or now > here.fast[2] then
		here.fast = { speed, now + 4 }
	end
	return here.fast[1]
end

-- Ground that moves; the client has the same (its header). fn(now) with the clock of the server.
function Mount:RegisterNoses(name: string, fn: (number, number, number) -> any)
	return noses:Register(name, fn)
end

function Mount:Frames(name: string, where: any, room: any?)
	frames:Set(name, where, room)
end

function Mount:Lend(player: any, move: any, seconds: number)
	local here = at[player]
	if here and move.studs then
		here.lent = { studs = move.studs, till = ctx:Exact() + seconds }
	end
end

-- Film goes back to where it was: only to a place where the server has seen her in the last seconds, and not all the time.
local function rewound(player: any, here: any, args: any, now: number): boolean
	local rule = Stuffs.ById[Mount:Stuff(player)].move
	if rule.act ~= "rewind" or here.back and now - here.back < rule.rest - 1 then
		return false
	end
	for _, was in here.past or {} do
		if
			now - was.t < rule.seconds + 1.5
			and (was.x - args.x) ^ 2 + (was.z - args.z) ^ 2 < Config.SLACK ^ 2
		then
			here.back, here.past = now, nil
			return true
		end
	end
	return false
end

-- The law of the weather was good for something: she stands on frozen water, or is higher than anybody jumps by himself.
local function weathered(player: any, args: any)
	local Clouds = ctx:GetSystem("Clouds")
	if not Clouds or not Land.Water then
		return
	end
	local size, ground = sizeOf(player), Land:Height(args.x, args.z)
	local water = Land:Water(args.x, args.z)
	local over = args.y - math.max(ground, water)
	local jump = Config.FEEL[size + 1].jump
	if size < 3 and water - ground > 1 and math.abs(over) < 0.3 then
		if Land:WeatherAt(args.x, args.z) == "frost" then
			Clouds:Use(player, "frost")
		end
	elseif over > 1.3 * jump * jump / (2 * Config.GRAVITY) and Land:WeatherAt(args.x, args.z) == "aurora" then
		Clouds:Use(player, "aurora")
	end
end

-- The height is her word, too: she knows what she stands on. It is believed as fast as somebody gets up there, and nobody is put back
-- for it: only what the server thinks stays below.
local function high(here: any, args: any, now: number): number
	local rule = Config.RISE
	here.rise = math.min(here.rise or rule.once, rule.once) + rule.second * (now - here.t)
	local ground = Land:Floor(args.x, args.z)
	local y = math.min(args.y, here.y + here.rise, math.max(ground + rule.most, rule.most, here.y))
	if here.y >= ground - rule.under then -- else somebody has put her down there: a burrow, a bell
		y = math.max(y, ground - rule.under)
	end
	here.rise -= math.max(y - here.y, 0)
	return y
end

local function walk(player: any, args: any): any
	local here, busy = at[player], Mount:Busy(player)
	if not here or (busy and busy ~= "dream") or Mount:Behind(player) then
		return {}
	end
	local now = ctx:Exact()
	-- A dream throws her about by itself (trampolines, wind).
	local most = fastest(player, here) * (if busy then Config.HASTE * 2 else Config.HASTE)
	local deck = frames:Find(now, args.x, args.y, args.z) or frames:Find(here.t, here.x, here.y, here.z)
	if deck then -- it carries her as well
		local x, _, z = frames:In(deck, now, args.x, args.y, args.z)
		local wx, _, wz = frames:Way(deck, now, x, z)
		most += math.sqrt(wx * wx + wz * wz)
	end
	-- What she may go fills up with time and holds a second and a half: a slow line is believed, a fast one is not.
	here.room = math.min(here.room + most * (now - here.t), most * 1.5 + Config.SLACK)
	local y = if busy then args.y else high(here, args, now)
	here.t = now
	local far = math.sqrt((args.x - here.x) ^ 2 + (args.z - here.z) ^ 2)
	if far > here.room and rewound(player, here, args, now) then
		far = 0
	end
	if far > here.room then
		Mount:Put(player, here.x, here.y, here.z, "step", here.r)
		here.room = 0 -- after Put, which gives some to whoever arrives: or every no would be worth sixty studs
		return {}
	end
	here.room -= far
	if Stuffs.ById[Mount:Stuff(player)].move.act == "rewind" then
		here.past = here.past or {}
		table.insert(here.past, { t = now, x = args.x, z = args.z })
		if #here.past > 40 then
			table.remove(here.past, 1)
		end
	end
	local on = nil
	if args.on then -- what she stands on may not be changed by others, so it must be under her: who stands beside it is on the ground
		local look = Big:Look(args.on, player)
		local row = look and Land:Thing(args.on)
		local size = look and Big:Size(args.on, player)
		-- half of its width: of a thing in a land it is known, everything else is about as wide as high
		local wide = if row
			then row.wide * Rules.SIZES[size + 1].studs / Rules.SIZES[row.natural + 1].studs / 2
			elseif look then Rules.SIZES[size + 1].studs * 0.6
			else 0
		local up = look and y - Land:Floor(args.x, args.z) > Rules.SIZES[size + 1].studs * 0.2
		-- the corners of a square are further out than half its width
		if up and look.x and (look.x - args.x) ^ 2 + (look.z - args.z) ^ 2 < (wide * 1.45 + 1) ^ 2 then
			on = args.on
		end
	end
	stand(player, args.x, y, args.z, args.r, on)
	weathered(player, here)
	return {}
end

-- ─── What she rides ──────────────────────────────────────────────────────────────────

local function refresh(player: any)
	local riders, name = ctx:Global().riders, "u" .. player.UserId
	local id = Friends:Lead(player)
	local monster = id and Friends:Get(player, id)
	local was = riders[name]
	local now = nil
	if monster then
		now = {
			user = player.UserId,
			key = Friends:Key(player, id),
			line = monster.line,
			stuff = monster.stuff,
			coat = monster.coat or false,
			hat = monster.hat or false,
			foot = was and was.key and was.foot or false, -- her first one: up at once
			behind = was and was.behind or false,
		}
	else
		now = { user = player.UserId, foot = true, behind = was and was.behind or false }
	end
	riders[name] = now
	ctx:DirtyGlobal("riders", name)
	-- Another one goes in front: she takes over the size, and the lights of the first with it.
	if was and was.key and was.key ~= now.key then
		local last = shrunk[player]
		local size = Big:Size(was.key)
		if size > 0 then
			Big:SetSize(player, was.key, 0)
		elseif last and last.key == was.key and ctx:Exact() - last.t < 0.1 then
			size = last.size -- friends has set her down in this very moment
		end
		if now.key then
			for smaller = size, 1, -1 do
				if Big:SetSize(player, now.key, smaller) then
					break
				end
			end
		end
	end
end

local function near(a: any, b: any, reach: number): boolean
	return Mount:Near(a, at[b].x, at[b].z, reach + half(b))
end

local function hidden(player: any, other: any): boolean
	local Hud = ctx:GetSystem("Hud")
	return Hud ~= nil and Hud:Hidden(player, other)
end

-- Who may come up is asked once, and as long as this server lives it is known: [carrier's id][rider's id].
-- Friends on Roblox are not asked: they only jump up. false: she was put down, so she has to ask, friend or not.
local lets: { [number]: { [number]: boolean } } = {}
local ASK = 20 -- seconds a question hangs there
local asked: { [any]: any } = {} -- [who wants up] = { user = carrier, till }: nobody is lifted who has not asked for it

local function climb(player: any, friend: any?, ask: boolean?): (string?, boolean?)
	local row, his = rider(player), friend and rider(friend)
	if not friend or friend == player or not row or not his or not at[friend] or not at[player] then
		return "Not just now."
	elseif Mount:Busy(player) or Mount:Busy(friend) or his.behind or his.foot or hidden(player, friend) then
		return "Not just now."
	elseif sizeOf(friend) < 2 then
		return "Your friend is too small for that."
	elseif not near(player, friend, Config.CLIMB) then
		return "Go a little closer."
	end
	local count = 0
	for _, other in ctx:Global().riders do
		if other.behind == friend.UserId then
			count += 1
		end
		if other.behind == player.UserId then
			return "Not just now." -- a tower of towers would never end
		end
	end
	if count >= Config.SEATS[sizeOf(friend) + 1] then
		return "There is no room left up there."
	end
	local Folk = ctx:GetSystem("Folk") -- it asks one question at a time, whoever wants something
	if Folk and Folk:Asking(friend) == "none" then
		return "Not just now." -- nobody means nobody, friends on Roblox too
	end
	local let = (lets[friend.UserId] or {})[player.UserId]
	if ask and Folk and not let and (let == false or not Mount:Friendly(player, friend)) then
		local may, why = Folk:MayAsk(player, friend)
		if not may then
			return why or "Not just now."
		end
		Folk:Ask(player, friend, "ride", ASK)
		asked[player] = { user = friend.UserId, till = ctx:Exact() + ASK }
		return nil, true
	end
	asked[player] = nil
	if row.key and Big:Size(row.key) > 0 then
		Big:SetSize(player, row.key, 0) -- a kitten in her arms; the lights are free again
	end
	row.behind = friend.UserId
	row.foot = row.key == nil -- with her monster in her arms
	dirty(player)
	return nil
end

function Mount:Afoot(player: any): boolean
	local row = rider(player)
	return row ~= nil and row.foot == true
end

function Mount:Foot(player: any, on: boolean): boolean
	local row = rider(player)
	if not row or not row.key or Mount:Busy(player) or row.behind then
		return false
	end
	if row.foot ~= on then
		if on then -- on foot nobody sits behind her
			for _, other in ctx:Players() do
				if Mount:Behind(other) == player then
					off(other)
				end
			end
		end
		row.foot = on
		dirty(player)
		ctx.Bus:Publish("Footed", player, { on = on })
	end
	return true
end

function Mount.Init(context)
	ctx = context
	Big, Land, Friends = ctx:GetSystem("Big"), ctx:GetSystem("Land"), ctx:GetSystem("Friends")
	ctx:Global().riders = {}
	noses = Noses.new(ctx, function(player)
		local row, here = rider(player), at[player]
		if not row or not row.key or row.foot or row.behind or not here or Mount:Busy(player) then
			return nil
		elseif ctx:Exact() - here.t < Config.NOSES.calm then
			return nil -- on her way: her place comes five times a second
		end
		return { x = here.x, y = here.y, z = here.z, r = here.r, tall = Rules.SIZES[sizeOf(player) + 1].studs }
	end)
	Big:RegisterSteady("fight", function(player)
		return Mount:Busy(player) == "ring"
	end)
	ctx.Net:Handle("Walk", walk)
	ctx.Net:Handle("Foot", function(player, args)
		if not Mount:Foot(player, args.on) then
			ctx:Fail("Not just now.")
		end
		return {}
	end)
	ctx.Net:Handle("Climb", function(player, args)
		local why, asked = climb(player, ctx:PlayerByUserId(args.user), true)
		if why then
			ctx:Fail(why)
		end
		return { asked = asked }
	end)
	ctx.Net:Handle("Lift", function(player, args)
		local friend, Folk = ctx:PlayerByUserId(args.user), ctx:GetSystem("Folk")
		local wish = friend and asked[friend]
		if not wish or wish.user ~= player.UserId or wish.till < ctx:Exact() then
			ctx:Fail("Not just now.") -- she has not asked him: nobody is carried off
		end
		asked[friend] = nil
		lets[player.UserId] = lets[player.UserId] or {}
		lets[player.UserId][friend.UserId] = true
		if Folk then
			Folk:Said(friend, player, true)
		end
		-- he may have walked off meanwhile: the next time he only jumps up
		return { up = climb(friend, player) == nil }
	end)
	ctx.Net:Handle("Off", function(player)
		asked[player] = nil
		off(player)
		return {}
	end)
	ctx.Net:Handle("Down", function(player, args)
		local friend = ctx:PlayerByUserId(args.user)
		if friend and Mount:Behind(friend) == player then
			lets[player.UserId] = lets[player.UserId] or {}
			lets[player.UserId][friend.UserId] = false
			off(friend)
		end
		return {}
	end)
	ctx.Bus:Subscribe("Hud.Hid", function(one, detail)
		local hid = if detail and detail.who then detail else one -- { by, who, on }: ids, the other one may be gone
		local a, b = ctx:PlayerByUserId(hid.by), ctx:PlayerByUserId(hid.who)
		if hid.on and a and b then
			for _, pair in { { a, b }, { b, a } } do
				if Mount:Behind(pair[1]) == pair[2] then
					off(pair[1])
				end
				lets[pair[2].UserId] = lets[pair[2].UserId] or {}
				lets[pair[2].UserId][pair[1].UserId] = false
			end
		end
	end)
	for _, topic in { "Friends.Team", "Friends.Joined" } do
		ctx.Bus:Subscribe(topic, refresh)
	end
	-- A friend stands there as well: she may begin to fill it, and he gives the rest.
	Big:RegisterHelp("mount", function(player, _, look)
		if not look.x then
			return false
		end
		for other in at do
			if
				other ~= player
				and (Mount:Friendly(player, other) or (lets[player.UserId] or {})[other.UserId] or (
					lets[other.UserId] or {}
				)[player.UserId])
				and Mount:Near(
					other,
					look.x,
					look.z,
					(look.reach or Config.REACH) + Rules.SIZES[look.natural + 1].studs / 2
				)
				and not Mount:Busy(other)
				and not hidden(player, other)
			then
				return true
			end
		end
		return false
	end)
	-- Too far away, or somebody else stands on it. Only for what a player wishes; systems know what they do.
	Big:RegisterBlock("mount", function(player, key, wish)
		if not wish or key == Mount:Lead(player) then
			return false
		end
		local friend = tonumber(string.match(key, "^u(%-?%d+)$"))
		if friend then -- lights into somebody's hand: only of one who is there
			local other = ctx:PlayerByUserId(friend)
			local here, there = at[player], other and at[other]
			return not (
				here
				and there
				and not hidden(player, other)
				and (
					Mount:Near(player, there.x, there.z, Config.REACH)
					or Mount:Near(other, here.x, here.z, Config.REACH)
				)
			)
		end
		local look = Big:Look(key, player)
		-- from its edge: what has become a hill has pushed her far from its middle, and her lights are still in it
		local wide = Rules.SIZES[Big:Size(key, player) + 1].studs / 2
		if
			look
			and look.x
			and not Mount:Near(player, look.x, look.z, (look.reach or Config.REACH) + wide)
		then
			return true
		elseif look and (look.mine or look.owner == player.UserId) then
			return false -- everybody has a size of it for himself; and what is mine nobody can sit on
		end
		for other, here in at do
			if other ~= player and here.on == key then
				return true
			end
		end
		return false
	end)
	ctx.Bus:Subscribe("Big.Sized", function(_, sized)
		local user = tonumber(string.match(sized.key, "^m_(%d+)_"))
		local owner = user and ctx:PlayerByUserId(user)
		if not owner or Mount:Lead(owner) ~= sized.key then
			return
		end
		if at[owner] then
			fastest(owner, at[owner])
		end
		if sized.size < sized.was then
			shrunk[owner] = { key = sized.key, size = sized.was, t = ctx:Exact() }
		end
		if sized.size > 0 then
			off(owner) -- she grew on her friend's back: up she goes and is on her own feet
		end
		if sized.size < 2 then
			for _, other in ctx:Players() do
				if Mount:Behind(other) == owner then
					off(other)
				end
			end
		end
	end)
	ctx:Every(0.5, function()
		noses:Look()
		for player, here in at do
			local session = ctx:Session(player)
			if session then
				if session.dip and session.dip.till <= ctx:Exact() then
					session.dip = false
					ctx:DirtySession(player, "dip")
				end
				-- A bath needs no button: whoever is in it is wet.
				if here.y < Config.BATH and not Mount:Behind(player) then
					for _, bath in Land:Spots(here.land, "bath") or {} do
						local stuff = bath.stuff or bath.id
						local inside = (bath.x - here.x) ^ 2 + (bath.z - here.z) ^ 2 < (bath.r or 14) ^ 2
						if inside then
							Mount:Dip(player, stuff)
						end
					end
				end
			end
		end
	end)
end

function Mount.PlayerAdded(player)
	local session = ctx:Session(player)
	session.busy, session.dip = false, false
	refresh(player)
	for _, other in ctx:Players() do
		Mount:Friendly(player, other)
	end
	if not at[player] then
		local x, z = Config.START[1], Config.START[2]
		Mount:Put(player, x, Land:Height(x, z), z, "start", 0)
	end
end

function Mount.PlayerRemoving(player)
	for _, other in ctx:Players() do
		if other ~= player and Mount:Behind(other) == player then
			off(other)
		end
	end
	at[player], shrunk[player], asked[player], lets[player.UserId] = nil, nil, nil, nil
	noses:Gone(player)
	for pair in table.clone(pals) do
		if table.find(string.split(pair, "_"), tostring(player.UserId)) then
			pals[pair] = nil -- they may have become friends when she comes back
		end
	end
	ctx:Global().riders["u" .. player.UserId] = nil
	dirty(player)
end

return Mount
