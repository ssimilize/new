--[[
	Mount, client: my body moves here, in the same frame as my thumb; the server is told where I am (Walk) and believes it or
	puts me back (Put). The others are drawn from where their characters are.

	  Motion, Solids (shared)   how a body moves, what it bumps into      Rooms    the same for walls of real parts
	  Body                      monster and hero of one rider             Eye      the camera
	  Beside (shared)           the monster at the side of a hero on foot
	  Feel                      dust, wind, waves, the things that hop and bend
	  Trail                     the paint behind a painted one

	API
	  Mount:Place() -> CFrame              where my feet stand
	  Mount:Body(user?) -> critter | nil   the monster under a rider; without user mine
	  Mount:Seen(user) -> { at = feet, tall, speed, velocity } | nil      any rider as one sees him now
	  Mount:Veil(name, fn | nil)           fn(user, at) -> true: this rider and his monster are not in the picture now (a fight that
	                                       shows him itself). Mount:Hidden(user) -> boolean for whoever draws his hero
	  Mount:Size() -> 0..3                 mine now
	  Mount:Lead() -> body key | nil       what I ride (big asks for the ladder)
	  Mount:Stuff(user?) -> stuff | nil    whose law she goes by now: a bath before her own (of others only what one sees)
	  Mount:Busy() -> why | nil            why the server, or a system here, has me
	  Mount:Take(why, lost?) -> boolean    holds input and camera here, before the server has answered. false = no, and nothing has changed:
	                                       nobody takes her out of a fight, a holding or a hatching (FIRM) but one of those three. Whoever
	                                       had her hears it once, before Take answers: lost(why of the new one); he puts his glass, camera and
	                                       bodies away and need not give her back. The same word twice is once; the last `lost` counts
	  Mount:Give(why)                      she is free again; nothing happens when somebody else has her by now
	  Mount:Eye()                          .yaw, .pitch, :Claim(input): this finger is mine, do not look around with it
	  Mount:Solids()                       the things around, for a finger or a throw: :Hit, :Near, :Floor
	  Mount:Fling(vy, vx?, vz?)            throws me (a trampoline, a seesaw, a whale)
	  Mount:Solid(id, recipe | nil, cframe?, scale?, root?, frame?)    a thing that is not of the lands is in the way too; nil takes it
	                                       away. root: its picture, so that the camera can see through it. frame: cframe is in the
	                                       numbers of that moving ground
	  Mount:Leash({ x, z, far } | nil)     she gets no further from there, on the ground and in the air, and swings along it
	  Mount:Lender(name, fn | nil)         fn(size) -> a move row of content/Stuffs | nil: asked when jump is pressed high in the
	                                       air; she has that move until she touches something. The server has to know: Mount:Lend
	  Mount:Pace(name, fn | nil)           fn(size) -> share | nil of the speed her size has, 0.2 to 1.2 (a round in which whoever holds
	                                       the big one is slow); several count together. The server need not know
	  Mount:Floor(name, fn | nil)          fn(x, z) -> height | nil: ground for me alone, over land and water (a bay that a story has
	                                       laid dry). The server believes heights, so it need not know
	  Mount:Frames(name, fn(now) -> cframe | nil, room?)       ground that moves (shared/Frames): whoever stands on it goes with it, runs
	                                       and jumps there as on ground that lies still. room = { half, low, high }. nil: it is gone
	  Mount:Deck() -> name | nil, goes     on which one I am, and how fast it goes there (a Vector3 of the world). On a deck every speed counts
	                                       from the deck, only its axes are the world's: Seen(user).velocity is 0 for who stands there,
	                                       and Fling(vy, 10, 0) lands ten studs a second further on it. Who throws to a place that
	                                       stands still in the world takes `goes` off
	  Mount:World(world | nil, over?)      another world under my feet (see Motion); nil = the lands again. over = "dream": it lies over
	                                       the room she sleeps in, whose own world waits beneath. Its own water(x, z), or it is
	                                       dry; aim = studs: the eye and what it looks at stand so much higher, she is low in the picture
	  Mount:Carry(carry | nil)             somebody here has taken me (Take) and moves the bodies himself:
	                                       { hero = cframe, pose, body = cframe | nil, studs, speed = she runs on with, at Give }
	  Mount:Foot(on) -> boolean            down from my monster, on my own feet (true), or up again (false): it is called when it is not
	                                       near, and picks me up. false = not now (somebody has me, a friend carries me, a dream)
	  Mount:Afoot(user?) -> boolean        is she on her own feet? Mount:Place is the hero then, Body and Size stay the monster's
	  Mount:Aside(share | nil)             so far beside the middle of the picture the two stand, in halves of its height, negative = left;
	                                       softly, without turning. nil: in the middle again
	  Mount:Cuddle(on, user?) -> boolean   on foot: it comes until her hand is in its fur, and both turn to each other: its cheek for her
	                                       hand (true), or its nose straight to hers ("nose"). Ends when she
	                                       walks; false: not now
	  Mount:Carries(user) -> boolean       a friend's house or hill, near enough to climb up behind him: Mount:Climb(user)
	                                       He is asked first, once (Folk, kind "ride"), but for friends on Roblox; his yes is
	                                       Mount:Lift(user), which does nothing for one who has not asked
	  Mount:Down(user)                     whom I carry slides down beside me, and has to ask before she comes up again
	  Mount:Stand(cframe | nil)            the same, but only the hero, on foot there; my monster is out of the world meanwhile
	Cues  Popped (size, was)   Landed (force)   Crossed (land)   Taken (why | false)   Afoot (user, on)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Rules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Config = require(ReplicatedStorage.Systems.Mount.Config)
local Seats = require(ReplicatedStorage.Systems.Mount.Seats) :: any
local Ink = require(ReplicatedStorage.Systems.Mount.Ink)
local Sight = require(ReplicatedStorage.Systems.Mount.Sight)
local Frames = require(ReplicatedStorage.Systems.Mount.Frames)
local Motion = require(ReplicatedStorage.Systems.Mount.Motion)
local Solids = require(ReplicatedStorage.Systems.Mount.Solids)
local Beside = require(ReplicatedStorage.Systems.Mount.Beside)
local Body = require(script.Body)
local Eye = require(script.Eye)
local Feel = require(script.Feel)
local Rooms = require(script.Rooms)
local Trail = require(script.Trail)

local Mount = { Name = "Mount", Dependencies = { "Big", "Land", "Friends" } }

local V3, abs, max, min, exp, atan2 = Vector3.new, math.abs, math.max, math.min, math.exp, math.atan2

local ctx: any
local solids: any
local me: any -- Motion state
local eye: any
local feel: any
local bodies: { [number]: any } = {} -- [user] = Body
local others: { [number]: any } = {} -- [user] = how he moves, as seen from here
local riders: { [string]: any } = {}
local busy: string? = nil -- somebody here has me
local world: any = {}
local elsewhere: any = nil -- the floor and walls of another world, which count instead of the lands
local beneath: any, above: any = nil, nil -- of a room or a cave, and of the dream one has in it
local function DRY(): number
	return -1e6
end
local frames: any = Frames.new() -- ground that moves
local decks: { [string]: any } = {} -- [name] = { solids, world }
local deck: string? = nil -- the one I am on
local clock = 0 -- the moment of it for which my place in the world was worked out
local floors: { [string]: (number, number) -> number? } = {} -- ground for me alone (Mount:Floor)
local carry: any = nil -- the bodies, moved by somebody else
local alone: CFrame? = nil -- the hero on foot, without her
local pressed, was = false, false -- the jump button
local sent = { t = 0, x = 0, z = 0, r = 0, at = 0 }
local land: string? = nil
local trail: any
local past: { any } = {} -- where I was, for film: { t, x, y, z, yaw }
local back: any = nil -- on the way back: { index, t }
local rested = 0
local leash: any = nil
local lenders: { [string]: (number) -> any } = {}
local paces: { [string]: (number) -> number? } = {}
local frame = 1 / 60 -- seconds of the last one
local headed: { [any]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any -- [critter] = where its head is, for a height of 1

local function mine(): any
	return riders["u" .. ctx.Player.UserId]
end

function Mount:Place(): CFrame
	return if me then CFrame.new(me.x, me.y, me.z) * CFrame.Angles(0, me.yaw, 0) else CFrame.identity
end
function Mount:Body(user: number?): any
	local body = bodies[user or ctx.Player.UserId]
	return body and body.critter
end
local seen = { at = Vector3.zero, tall = 0, speed = 0, velocity = Vector3.zero }
function Mount:Seen(user: number): any
	local body = bodies[user]
	if not body then
		return nil
	end
	local move = if user == ctx.Player.UserId then me else others[user]
	local row = riders["u" .. user]
	if row and row.behind then
		move = nil -- she sits still up there; the one in front carries her
	end
	seen.at, seen.tall = body.at.Position, body.tall
	seen.velocity = if move then V3(move.vx, 0, move.vz) else Vector3.zero
	seen.speed = seen.velocity.Magnitude
	return seen
end
-- The one of my two bodies that has a size: me, or the monster at my side.
local function large(): any
	local body = me and me.foot and bodies[ctx.Player.UserId]
	return body and body.pal or me
end
function Mount:Size(): number
	return if me then large().size else 0
end
function Mount:Afoot(user: number?): boolean
	if not user or user == ctx.Player.UserId then
		return me ~= nil and me.foot == true
	end
	local row = riders["u" .. user]
	return row ~= nil and row.foot == true
end
function Mount:Lead(): string?
	local row = mine()
	return row and row.key or nil
end
function Mount:Busy(): string?
	return busy or ctx.Store:Get("session.Mount.busy") or nil
end
local veils: { [string]: (number, Vector3) -> boolean } = {}
function Mount:Veil(name: string, fn: ((number, Vector3) -> boolean)?): ()
	veils[name] = fn :: any
end
local hidden: { [number]: boolean } = {}
function Mount:Hidden(user: number): boolean
	return hidden[user] or false
end
function Mount:Eye(): any
	return eye
end
function Mount:Solids(): any
	return solids
end
function Mount:Fling(vy: number, vx: number?, vz: number?): ()
	if me then
		Motion.fling(me, vy, vx, vz)
	end
end
function Mount:Leash(to: any): ()
	leash = to
end
function Mount:Lender(name: string, fn: any): ()
	lenders[name] = fn
end
function Mount:Pace(name: string, fn: ((number) -> number?)?): ()
	paces[name] = fn :: any
end
function Mount:Solid(
	id: string,
	recipe: string?,
	cframe: CFrame?,
	scale: number?,
	root: Instance?,
	frame: string?
): ()
	local list = if frame then decks[frame] and decks[frame].solids else solids
	if not list then
		return
	elseif recipe and cframe then
		local _, yaw = cframe:ToOrientation()
		list:Set(id, recipe, cframe.X, cframe.Y, cframe.Z, yaw, scale or 1, { root = root })
	else
		list:Drop(id)
	end
end
function Mount:Frames(name: string, where: any, room: any?): ()
	frames:Set(name, where, room)
	if not where then
		decks[name] = nil
	elseif not decks[name] then
		local own = Solids.new()
		local half = if room then room.half else 60
		local back = room and room.ground
		decks[name] = {
			solids = own,
			world = {
				inside = true, -- no water up there
				ground = function(x: number, z: number): number
					if abs(x) > half or abs(z) > half then
						return -1e4
					end
					return if back then back(x, z) or -1e4 else 0
				end,
				floor = function(...)
					return own:Floor(...)
				end,
				push = function(...)
					return own:Push(...)
				end,
				roof = function(...)
					return own:Roof(...)
				end,
			},
		}
	end
end
local drift: () -> (number, number, number)
function Mount:Deck(): (string?, Vector3)
	if not deck then
		return nil, Vector3.zero
	end
	return deck, V3(drift())
end
function Mount:Floor(name: string, fn: ((number, number) -> number?)?): ()
	floors[name] = fn :: any
end
function Mount:World(other: any, over: any?): ()
	if other and not other.water and not other.inside then
		other.water = DRY -- the sea of the land is not in a dream, however deep its floor lies
	end
	if over ~= nil then
		above = other
	else
		beneath = other
	end
	elsewhere = above or beneath
end
function Mount:Carry(now: any): ()
	carry = now
end
function Mount:Stand(where: CFrame?): ()
	alone = where
	local body = bodies[ctx.Player.UserId]
	if body then
		body:Away(where ~= nil)
	end
end

-- In a dream she rides herself: it is only reserved, so that nobody else begins something with her.
local function taken(): string?
	local why = Mount:Busy()
	return if why == "dream" then nil else why
end

local function held()
	local why = Mount:Busy()
	if eye then
		eye:Take(taken() ~= nil)
	end
	if feel and taken() then
		feel:Calm() -- the wind of her gallop is not the wind of a fight
	end
	if not why and me then
		ctx.Stage.Listen({ body = me.size })
	end
	ctx.Cue:Publish("Taken", why or false)
end

local FIRM = { ring = true, hold = true, nests = true }
local loses: ((string) -> ())? = nil -- what to tell whoever has her here when somebody else takes her

function Mount:Take(why: string, lost: ((string) -> ())?): boolean
	local by = Mount:Busy()
	if by and by ~= why and FIRM[by] and not FIRM[why] then
		return false
	end
	if busy == why then
		loses = lost or loses
		return true
	end
	local tell = if busy then loses else nil
	-- He hears it when she is taken already: his Give does nothing any more, and nobody can slip in between.
	busy, loses = why, lost
	if tell then
		carry = nil
		if alone then
			Mount:Stand(nil)
		end
		task.spawn(tell, why)
	end
	held()
	return true
end
function Mount:Give(why: string): ()
	if busy == why then
		local last = carry
		busy, carry, loses = nil, nil, nil
		if alone then
			Mount:Stand(nil)
		end
		if me and last and last.speed then -- down, and she runs on
			me.vx, me.vz = -math.sin(me.yaw) * last.speed, -math.cos(me.yaw) * last.speed
		end
		held()
	end
end

-- ─── What stands around ──────────────────────────────────────────────────────────────

local growing: { [string]: any } = {} -- things on the way to another size: { row, from, to, t }
local lift: any = nil -- { row, t, vy }: it grows under her and takes her up, faster than any throw

local function factor(row: any): number
	local key, natural = row.key, row.natural
	if row.on then
		key, natural = row.on.key, row.on.natural
	end
	if not key then
		return 1
	end
	return Rules.SIZES[ctx:Get("Big"):Size(key, natural) + 1].studs / Rules.SIZES[natural + 1].studs
end

local LIES = math.rad(20) -- what stands more askew than this has no upright shape: whoever put it there brings its top (Land:RegisterTop)

local function put(id: string, row: any, k: number)
	if abs(row.pitch or 0) > LIES or abs(row.roll or 0) > LIES then
		return
	end
	local Land = ctx:Get("Land")
	local place = if Land.Place
		then Land:Place(row, k)
		else CFrame.new(row.x, Land:Height(row.x, row.z), row.z) * CFrame.Angles(0, row.r, 0)
	local shape = Solids.Shape(row.recipe)
	if shape then
		local scale = (row.scale or 1) * k
		local _, yaw = place:ToOrientation()
		local before = solids:Get(id)
		local thing =
			solids:Set(id, row.recipe, place.X, place.Y + shape.foot * scale, place.Z, yaw, scale, row)
		if thing and growing[id] then
			thing.young = os.clock() + 0.5 -- the land still stretches its new picture (Stream, SWING)
		end
		if before and thing then -- the same thing in another size: whoever holds it goes on holding it
			thing.touch = before.touch
			feel:Same(id, thing)
			if me and me.on == before then
				me.on = thing
			end
		end
	end
end

local function rows(id: string): { any }
	local Land = ctx:Get("Land")
	return if Land.Rows then Land:Rows(id) else Land:All(id)
end

local function idOf(landId: string, index: number, row: any): string
	return row.key or (landId .. index)
end

local ids: { [any]: string } = {} -- [row] = its name in the solids, of the lands that are built

-- Does it stand there just now? A part goes with the thing it belongs to.
local function stands(row: any): boolean
	local head = row.on or row
	if head.key and ctx.Store:Get("global.Land.gone." .. head.key) then
		return false
	end
	return not (head.site and (ctx.Store:Get("global.Home.sites") or {})[head.site])
end

-- A land comes near with four hundred walls: those around her at once, the others a few in each frame, the nearest last in the list.
local AROUND, QUICK, MOST = 130, 500, 40 -- studs; rows a second; in one frame at most
local coming: { any } = {}
local function built(landId: string)
	local later = {}
	for index, row in rows(landId) do
		ids[row] = idOf(landId, index, row)
		local far = if me then (row.x - me.x) ^ 2 + (row.z - me.z) ^ 2 else 0
		if far > AROUND * AROUND then
			table.insert(later, { row = row, far = far })
		elseif stands(row) then
			put(ids[row], row, factor(row))
		end
	end
	table.sort(later, function(a, b)
		return a.far > b.far
	end)
	table.move(later, 1, #later, #coming + 1, coming)
end

local function rises(dt: number)
	for _ = 1, if coming[1] then min(math.ceil(dt * QUICK), MOST, #coming) else 0 do
		local row = (table.remove(coming) :: any).row
		if ids[row] and stands(row) and not solids:Get(ids[row]) then
			put(ids[row], row, factor(row))
		end
	end
end
local function dropped(landId: string)
	for index, row in rows(landId) do
		ids[row] = nil
		solids:Drop(idOf(landId, index, row))
	end
end

-- It went or came back, with everything that stands on it: no wall stays where nothing is.
local function again(row: any)
	for _, one in { row, table.unpack(row.parts or {}) } do
		local id = ids[one]
		if id and stands(one) then
			put(id, one, factor(one))
		elseif id then
			growing[id] = nil
			solids:Drop(id)
		end
	end
end

local function goes()
	local was: { [string]: any } = {}
	ctx.Store:Watch("global.Land.gone", function(now)
		local before = was
		was = table.clone(now or {})
		local Land = ctx:Get("Land")
		for _, list in { before, was } do
			for key in list do
				if (before[key] == nil) ~= (was[key] == nil) then
					local row = Land:Thing(key)
					if row then
						again(row)
					end
				end
			end
		end
	end)
	local lived: { [string]: boolean } = {}
	ctx.Store:Watch("global.Home.sites", function(now)
		local changed = false
		for site, home in now or {} do
			local lives = if home then true else false
			changed = changed or lives ~= (lived[site] or false)
			lived[site] = lives
		end
		if changed then
			for row in ids do
				if row.site and not row.on then
					again(row)
				end
			end
		end
	end)
end

local function thingSized(key: string, size: number?, before: number?)
	local Land = ctx:Get("Land")
	local row = Land:Thing(key)
	if not row or not ids[row] then
		return
	end
	local now, wasSize = size or row.natural, before or row.natural
	local to = Rules.SIZES[now + 1].studs / Rules.SIZES[row.natural + 1].studs
	for _, part in { row, table.unpack(row.parts or {}) } do -- the cap grows with its mushroom
		local id = ids[part]
		local solid = id and solids:Get(id)
		if solid then
			growing[id] = { row = part, from = solid.scale / (part.scale or 1), to = to, t = 0 }
		end
	end
	local on = me and me.on and me.on.tag
	if me and not on and now > wasSize and not me.air then
		-- so small that she walks over it, and she stands on it all the same: the first thing everybody tries
		local top, under = solids:Floor(me.x, me.z, 1e5, 0)
		on = top and abs(top - me.y) < me.tall * 0.6 and under.tag
	end
	if on and (on.on or on) == row then
		-- It leaves from under her, or lifts her: both are a throw.
		local vy = Config.FLING * (if now < wasSize then wasSize - now else (now - wasSize) * 0.8)
		Motion.fling(me, vy)
		lift = if now > wasSize then { row = row, t = Config.CHANGE + 0.1, vy = me.vy } else nil
		feel:Flung(me)
	end
end

-- What a finger can take hold of, as big wants it.
local function touchable(thing: any): any
	local row = thing.tag
	local head = row and (row.on or row)
	if not head or not head.key or head.natural == false or head.natural == nil then
		return nil
	end
	local id = thing.id
	local found = thing.touch
		or {
			nod = function(how, much)
				local now = solids:Get(id)
				if now then
					feel:Nod(now, how, much)
				end
			end,
		}
	thing.touch = found
	found.key, found.natural = head.key, head.natural
	local Land = ctx:Get("Land")
	found.rim = Land.Rim == nil or Land:Rim(row.recipe) -- twelve kinds in each land ask to be touched, the rest is scenery
	-- a tap is the act of its kind (land: Golden, and the toys that stand about); true: it answers itself, false: it only nods
	found.tap = function(): boolean
		return Land.Touch ~= nil and Land:Touch(head.key)
	end
	found.at, found.tall = V3(thing.x, thing.y + thing.tall * 0.5, thing.z), thing.tall
	found.root = function()
		return ctx:Get("Land"):Root(head.key)
	end
	return found
end

-- ─── Friends: a light into their hand, and up behind them ────────────────────────────

local hands: { [number]: any } = {} -- [user] = what a finger finds there

local function climb(user: number)
	task.spawn(function()
		local ok, answer = ctx.Net:Request("Climb", { user = user })
		if ok and answer and answer.asked then
			ctx.UI.Toast({ Text = "You sent it. Wait for an answer.", Icon = "arrowUp" })
		elseif ok then
			ctx.Stage.Sound:Play("whoosh", { pitch = 1.3 })
		else
			feel:No(bodies[ctx.Player.UserId], me)
		end
	end)
end

local function carries(user: number): boolean
	local row, body = riders["u" .. user], bodies[user]
	local Hud = ctx:Get("Hud")
	if Hud and Hud.Hidden and Hud:Hidden(ctx.Player, { UserId = user }) then
		return false -- one of the two wants nothing to do with the other
	end
	return body ~= nil
		and row ~= nil
		and row.line ~= nil
		and not row.foot
		and not row.behind
		and body.size >= 2
end

-- Two noses touch: both lean over, hearts, and out of the kiss a light flies to whoever got one.
local function nosed(what: any)
	local a, b = bodies[what.a], what.b and bodies[what.b]
	if not a or not a.critter then
		return
	end
	local from = a.at.Position
	local to = if b then b.at.Position else V3(what.x, from.Y, what.z)
	local way = (to - from) * V3(1, 0, 1)
	local tall, other = a.critter.height, if b and b.critter then b.critter.height else a.critter.height
	local share = tall / (tall + other)
	local at = from + way * share + V3(0, min(tall, other) * 0.62, 0)
	a:Nose(at)
	if b then
		b:Nose(at)
	end
	feel:Kiss(at, min(tall, other))
	ctx.Cue:Publish("Nosed", what.a, what.b or what.rider, at)
	local Lights, count = ctx:Get("Big"):Lights(), 0
	for index, user in { what.a, what.b } do
		if user and what.lights[index] then
			Lights:Fly({
				from = at,
				to = user,
				count = 1,
				tall = min(tall, other),
				each = function()
					if user == ctx.Player.UserId then
						count += 1
						ctx.Stage.Sound:Play("light", { count = count })
					end
				end,
			})
		end
	end
end

local function friend(user: number): any
	local body = bodies[user]
	if not body or not body.critter or user == ctx.Player.UserId then
		return nil
	end
	local found = hands[user]
	if not found then
		found = { friend = user, key = "u" .. user, natural = 0 }
		found.tap = function()
			if carries(user) then
				climb(user)
			end
		end
		hands[user] = found
	end
	found.at, found.tall = body.at.Position + V3(0, body.tall * 0.5, 0), body.tall
	found.root = body.critter.model
	return found
end

-- My own monster while I stand beside it: a finger on it and I am on again, a slide makes it large or small as ever.
local own: any = nil
local function beside(): any
	local key, body = Mount:Lead(), bodies[ctx.Player.UserId]
	if not me or not me.foot or not key or not body or not body.critter or not body.pal then
		return nil
	end
	if not own or own.key ~= key then
		own = { key = key, natural = 0, rim = false }
		own.tap = function()
			Mount:Foot(false)
		end
	end
	local critter = body.critter
	own.at, own.tall = critter.place.Position + V3(0, critter.height * 0.5, 0), critter.height
	own.root = critter.model
	return own
end

local function register()
	ctx:Get("Big"):RegisterThings("land", {
		Near = function(x: number, z: number, reach: number): { any }
			local list = {}
			solids:Near(x, z, reach, function(thing)
				local found = touchable(thing)
				if found then
					table.insert(list, found)
				end
			end)
			return list
		end,
		Under = function(from: Vector3, way: Vector3): (any, number?)
			local thing, far = solids:Hit(from.X, from.Y, from.Z, way.X, way.Y, way.Z, 700)
			local found = thing and touchable(thing)
			-- grass and flowers have a key now and then; behind the ground nothing is touched
			if found then
				local x, z = from.X + way.X * far, from.Z + way.Z * far
				if from.Y + way.Y * far < ctx:Get("Land"):Height(x, z) - 2 then
					return nil
				end
				return found, far
			end
			return nil
		end,
		Find = function(key: string): any
			local thing = solids:Get(key)
			return thing and touchable(thing)
		end,
	})
	ctx:Get("Big"):Company("mount", function(key: string): boolean
		local thing = ctx:Get("Big"):Find(key)
		for user, body in bodies do
			if thing and user ~= ctx.Player.UserId then
				local reach = Config.REACH + (body.tall + (thing.tall or 0)) / 2
				if (body.at.Position - thing.at).Magnitude < reach then
					return true
				end
			end
		end
		return false
	end)
	ctx:Get("Big"):RegisterThings("friends", {
		Near = function(): { any }
			return {}
		end,
		Under = function(from: Vector3, way: Vector3): (any, number?)
			local hit = workspace:Raycast(from, way * 700)
			local critter = hit and ctx.Critters.FromPart(hit.Instance)
			if critter then
				for user, body in bodies do
					if body.critter == critter then
						return if user == ctx.Player.UserId then beside() else friend(user), hit.Distance
					end
				end
			end
			return nil
		end,
		Find = function(key: string): any
			return if key == Mount:Lead() then beside() else nil
		end,
	})
end

-- For the one prompt over a player (folk): is there a back to climb on, and near enough? The tap on the body itself stays here (friend).
function Mount:Carries(user: number): boolean
	local row, body = mine(), bodies[user]
	if user == ctx.Player.UserId or not me or not row or row.behind or Mount:Busy() or not carries(user) then
		return false
	end
	local reach = Rules.SIZES[body.size + 1].studs * 0.5 + Config.CLIMB
	return (body.at.Position - V3(me.x, me.y, me.z)).Magnitude < reach
end

function Mount:Climb(user: number)
	climb(user)
end

function Mount:Lift(user: number)
	task.spawn(function()
		if ctx.Net:Request("Lift", { user = user }) then
			ctx.Stage.Sound:Play("whoosh", { pitch = 1.3 })
		end
	end)
end

function Mount:Down(user: number)
	task.spawn(function()
		ctx.Net:Request("Down", { user = user })
	end)
end

-- ─── The world as Motion wants it ────────────────────────────────────────────────────

-- The land, or what somebody has laid over it for me.
local function ground(x: number, z: number, feet: number?): number
	local y = ctx:Get("Land"):Height(x, z, feet)
	for _, fn in floors do
		y = max(y, fn(x, z) or y)
	end
	return y
end
local DRY_EYE = 1.4 -- studs over the water, at least
local function water(x: number, z: number): number
	local Land = ctx:Get("Land")
	return if Land.Water then Land:Water(x, z) else 0
end

-- The round feet of the large wild ones about me, asked ten times a second: Motion asks for every step of everybody I move.
local LARGE = 60 -- studs round me
local bulks: { any }, looked = {}, -1
local function aside(x: number, z: number, r: number, low: number, tall: number): (number, number)
	local now = os.clock()
	if abs(now - looked) > 0.1 then
		looked = now
		local Wild, n = ctx:Get("Wild"), 0
		if me and not world.inside and Wild and Wild.Bulks then
			for i, one in Wild:Bulks(me.x, me.z, LARGE) do
				local own = bulks[i] or {}
				bulks[i], n = own, i
				own.x, own.z, own.r = one.x, one.z, one.r
				own.top = ground(one.x, one.z) + one.r * 2.2 -- whoever flies or leaps is over its back there
			end
		end
		for i = #bulks, n + 1, -1 do
			bulks[i] = nil
		end
	end
	return Solids.Aside(bulks, x, z, r, tall, low)
end

local function makeWorld()
	world.water = water
	world.ground = function(x: number, z: number, feet: number?): number
		if world.inside then -- in a room there is only its floor; until it has arrived she waits where she was put
			return if world.landed or not world.put then -1e4 else world.put.y
		end
		return ground(x, z, feet)
	end
	world.floor = function(x: number, z: number, top: number, tall: number): (number?, any)
		local y, thing = solids:Floor(x, z, top, tall)
		local room = Rooms.floor(x, z, top)
		if room and (not y or room > y) then
			world.landed = true
			return room, nil
		end
		return y, thing
	end
	world.push = function(x: number, z: number, r: number, low: number, high: number, tall: number)
		local nx, nz, thing, far = solids:Push(x, z, r, low, high, tall)
		local px, pz, wall = Rooms.push(nx, nz, r, low, high)
		if wall > far then
			return px, pz, { id = "wall", recipe = "wall" }, wall
		end
		px, pz = aside(px, pz, r, low, tall)
		return px, pz, thing, far
	end
	world.roof = function(x: number, z: number, r: number, low: number, tall: number): (number, any)
		local y, thing = solids:Roof(x, z, r, low, tall)
		return min(y, Rooms.roof(x, z, low)), thing
	end
	world.trail = function(x: number, z: number, size: number): boolean
		return trail:On(ctx.Player.UserId, x, z, size)
	end
	-- Four looks a second are enough for a front that walks over the land; Motion asks in every frame.
	local coat, asked = "clear", -1
	world.weather = function(x: number, z: number): string
		local now = os.clock()
		if abs(now - asked) > 0.25 then
			local Land = ctx:Get("Land")
			coat, asked = if Land.WeatherAt then Land:WeatherAt(x, z) else "clear", now
		end
		return coat
	end
	local Powers = ctx:Get("Powers")
	if Powers and Powers.Air then
		world.air = function(x: number, z: number)
			return Powers:Air(x, z)
		end
	end
end

-- ─── My body ─────────────────────────────────────────────────────────────────────────

local function character(): (any, any)
	local char = ctx.Player.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

local tamed: any = nil

-- The character of Roblox is only a messenger now: it carries my place to the others and the thumb to me. Its own laws are
-- switched off, or it would fall, stand up, swim.
local function tame(root: any, human: any)
	if tamed == human then
		return
	end
	tamed = human
	human.EvaluateStateMachine = false
	human.AutoRotate = false
	for _, part in human.Parent:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		end
	end
	root.Anchored = false
end

local function resized(size: number)
	local body = bodies[ctx.Player.UserId]
	local who = me and large()
	if not me or who.size == size or me.foot and who == me then
		return
	end
	local from = who.size
	if Motion.resize(who, size) then
		feel:Flung(who)
	end
	if body then
		body:Size(size, from)
	end
	feel:Popped(who, from)
	if Mount:Busy() ~= "dream" and not me.foot then
		ctx.Stage.Listen({ body = size })
	end
	ctx.Cue:Publish("Popped", size, from)
end

local agree: () -> () -- on foot or not, as the server says (below)

local function placed(at: any)
	local own = mine()
	if at.why == "off" and own and own.behind then
		-- This is here at once, that nobody carries me any more comes with the next flush: until then the seat took me back, and let go of
		-- me in the middle of his monster.
		own = table.clone(own)
		own.behind = false
		riders["u" .. ctx.Player.UserId] = own
	end
	deck = nil -- a place in the world; on a deck she gets on again by herself
	if not me then
		me = Motion.new(at.x, at.y, at.z, at.r or 0, 0)
		local key = Mount:Lead()
		if key then
			me.size = ctx:Get("Big"):Size(key)
			me.tall = Motion.heightOf(me.size)
		end
		ctx.Stage.Listen({ body = me.size })
	elseif at.why == "step" then
		-- The server does not believe the last steps: back, and no word about it.
		me.x, me.y, me.z = at.x, at.y, at.z
	else
		local size, foot = me.size, me.foot
		me = Motion.new(at.x, at.y, at.z, at.r or me.yaw, size)
		if foot then
			local body = bodies[ctx.Player.UserId]
			me.foot, me.tall = true, Config.FOOT.studs
			if body and body.pal then
				Beside.put(body.pal, me, elsewhere or world)
			end
		end
		if at.vy then
			me.vy, me.air = at.vy, true
		end
		if eye then
			eye:Behind()
		end
		back = nil
		table.clear(past) -- film does not run back over a journey
	end
	world.inside = max(abs(at.x), abs(at.z)) > Config.EDGE or at.y < -60
	if at.why == "hollow" and not world.inside then
		beneath = nil -- out of the cave: its walls must not push her one frame longer (hills says so a moment later)
		elsewhere = above
	end
	if at.why ~= "step" then
		world.put, world.landed = at, false
	end
	sent.x, sent.z, sent.r = at.x, at.z, me.yaw
	agree()
end

-- ─── On her own feet ─────────────────────────────────────────────────────────────────

local asked: any = nil -- { on, t }: what the server has not said yet
local turned = -9 -- when it was asked for last

-- She hops out of the saddle, and what goes on without her is the monster; or she is on it again and it is me.
local function feet(on: boolean)
	local body = bodies[ctx.Player.UserId]
	if not me or (me.foot == true) == on then
		return
	end
	if on then
		if body and body.critter then
			local seat, size = body:Seat().Position, me.size
			local hop = Config.FOOT.off[size + 1]
			local s, c = math.sin(me.yaw), math.cos(me.yaw)
			local keeps = min(1, 26 / max(Motion.speed(me), 1)) -- of her speed: not off a gallop at sixty
			body.pal = Beside.new(me)
			me = Motion.afoot(
				me,
				seat.X,
				max(seat.Y, me.y),
				seat.Z,
				me.vx * keeps + c * hop[2] - s * hop[3],
				hop[1],
				me.vz * keeps - s * hop[2] - c * hop[3]
			)
			feel:Hops(me, size)
		else
			me = Motion.afoot(me, me.x, me.y, me.z, me.vx, me.vy, me.vz)
			me.air = false
		end
	else
		local pal = body and body.pal
		if pal then
			body:Leap(Mount:Place())
			feel:Mounts(V3(pal.x, pal.y, pal.z), pal.size, pal.called == "sweep")
			body.pal, pal.called = nil, nil
			body:Away(false)
			pal.vx, pal.vz = pal.vx * 0.5 + me.vx * 0.5, pal.vz * 0.5 + me.vz * 0.5
			me = pal
		else
			local key = Mount:Lead()
			me.foot = nil
			me.size = if key then ctx:Get("Big"):Size(key) else 0
			me.tall = Motion.heightOf(me.size)
		end
	end
	me.want = 0
	if Mount:Busy() ~= "dream" then
		ctx.Stage.Listen({ body = me.size })
	end
	ctx.Cue:Publish("Afoot", ctx.Player.UserId, on)
end

-- What the server says about it, unless it does not know yet what I have just done.
function agree()
	local own = mine()
	local says = own ~= nil and own.foot == true
	if not me or not own then
		return
	elseif asked and asked.on ~= says and os.clock() - asked.t < 2 then
		return
	end
	asked = nil
	feet(says)
end

local function turn(on: boolean)
	turned = os.clock()
	asked = { on = on, t = turned }
	feet(on)
	task.spawn(function()
		if not ctx.Net:Request("Foot", { on = on }) then
			asked = nil
			agree()
		end
	end)
end

local runs = 0 -- seconds she has been running straight ahead on her own feet
local runX, runZ = 0, 0 -- where to
local caught = -9 -- when it has picked her up by itself
local walks = false -- she has said no to that

function Mount:Foot(on: boolean): boolean
	local row, body = mine(), bodies[ctx.Player.UserId]
	walks = on and (walks or os.clock() - caught < Config.PAL.no)
	if not me or not row or not row.key or row.behind or Mount:Busy() or elsewhere or alone then
		return false
	end
	local pal = body and body.pal
	if on == (me.foot == true) then
		if pal then
			pal.called = nil
		end
		return true
	elseif os.clock() - turned < 0.6 then
		return false -- the server hears it twice a second at most
	elseif on or not pal then
		turn(on)
	elseif pal.gone then
		feel:No(body, me) -- it waits outside: a house does not fit into a room
		return false
	else
		pal.called = true -- from now on it comes, and picks her up where it meets her
		pal.since = os.clock()
	end
	return true
end

-- She strokes it (hero, Fond): it comes until her hand is in its fur, both turn to each other, and it stays as long as she does.
-- user: somebody else, whom one sees doing it.
function Mount:Cuddle(on: boolean | string, user: number?): boolean
	local who = user or ctx.Player.UserId
	local body = bodies[who]
	local pal = body and body.pal
	if not pal or not on then
		if pal then
			pal.cuddle = nil
		end
		return not on
	end
	if pal.gone or pal.called or who == ctx.Player.UserId and (Mount:Busy() or elsewhere or me.air) then
		return false
	end
	pal.cuddle, pal.nose = pal.cuddle or math.huge, on == "nose"
	return true
end
function Mount:Aside(share: number?): ()
	if eye then
		eye.aside = share and math.clamp(share, -1.6, 1.6)
	end
end

-- How far her middle is from its fur, as the hero measures it.
local function fur(user: number, body: any): number
	local Hero = ctx:Get("Hero")
	local walker = Hero and Hero.Of and Hero:Of(user)
	local gap = walker and body.critter and walker.Hero:Ready() and walker.Hero:Side(body.critter)
	return gap or 0 -- nobody can say: it stays where it is
end

-- Does one walk here? Among houses and at a ranch: there nobody is swept off her feet.
local function strolls(): boolean
	for _, site in Lands.SITES do
		if (site.x - me.x) ^ 2 + (site.z - me.z) ^ 2 < Config.PAL.ranch ^ 2 then
			return true
		end
	end
	local houses = false
	solids:Near(me.x, me.z, Config.PAL.houses, function(thing)
		local row = thing.tag and (thing.tag.on or thing.tag)
		houses = houses or row ~= nil and row.key ~= nil and row.natural == 2
	end)
	return houses
end

-- She runs and runs: it comes from behind and picks her up at a gallop. Lets she go of the stick before, it only runs along.
local function sweeps(pal: any, go: any, dt: number)
	local full = go.x * go.x + go.z * go.z > 0.8 and not me.air
	if not full or go.x * runX + go.z * runZ < 0.75 then
		if pal.called == "sweep" then
			pal.called = nil
		end
		runs, runX, runZ = 0, go.x, go.z
		return
	end
	runs += dt
	local k = 1 - exp(-dt * 3)
	runX, runZ = runX + (go.x - runX) * k, runZ + (go.z - runZ) * k -- a curve is not another way
	if
		runs > Config.PAL.runs
		and not pal.called
		and not walks
		and not deck
		and os.clock() - turned > Config.PAL.fresh
		and not strolls()
	then
		pal.called, pal.since = "sweep", os.clock()
	end
end

-- Nobody has measured it: a round body as wide as most.
local PLAIN = { rows = { { x = 0, z = 0, r = 0.42, low = 0, high = 1 } }, r = 0.42, low = 0, high = 1 }

-- The one that waits is as wide as it really is, at every size it gets meanwhile.
local function shape(pal: any, body: any)
	local critter = body.critter
	local hull = if critter then Sight.hull(critter.line, critter.form) or PLAIN else nil
	if pal.hull ~= hull or pal.shaped ~= pal.tall then
		Beside.shape(pal, hull)
	end
end

-- The monster at my side, in the numbers of the ground I am on. true: it was called, and here it is.
local function follows(body: any, pal: any, dt: number, under: any): boolean
	shape(pal, body)
	local gone = world.inside and not elsewhere and pal.size >= 2
	if gone ~= (pal.gone == true) then
		pal.gone = gone
		body:Away(gone)
		if not gone then
			Beside.put(pal, me, under)
		end
	end
	if gone then
		return false
	end
	if pal.cuddle then
		pal.cuddle = fur(ctx.Player.UserId, body)
		local want = atan2(me.x - pal.x, me.z - pal.z)
		me.yaw = Motion.wrap(me.yaw + math.clamp(Motion.wrap(want - me.yaw), -6 * dt, 6 * dt))
	end
	local jumps, before = pal.jumps, V3(pal.x, pal.y, pal.z)
	for _, what in Beside.step(pal, me, dt, under) do
		if what[1] == "land" and pal.size > 0 then
			feel:Landing(body, pal, min(what[2], 1))
		end
	end
	if pal.jumps > jumps then
		feel:Puff(before, pal.tall)
		feel:Puff(V3(pal.x, pal.y, pal.z), pal.tall)
	end
	if not pal.cuddle or pal.cuddle < 0.4 then
		me.x, me.z = Beside.past(pal, me, dt)
	end
	return pal.called and (Beside.near(pal, me) or os.clock() - pal.since > 6)
end

local function tell(dt: number)
	sent.t += dt
	sent.at += dt
	if sent.t < Config.SEND then
		return
	end
	local still = abs(me.x - sent.x) + abs(me.z - sent.z) < 0.4 and abs(Motion.wrap(me.yaw - sent.r)) < 0.2
	if still and sent.at < 1.5 or taken() or (mine() and mine().behind) then
		return
	end
	sent.t, sent.at, sent.x, sent.z, sent.r = 0, 0, me.x, me.z, me.yaw
	local tag = me.on and me.on.tag
	local on = tag and (tag.on or tag).key or nil
	local place = { x = me.x, y = math.clamp(me.y, -500, 4000), z = me.z, r = me.yaw, on = on }
	task.spawn(function()
		ctx.Net:Request("Walk", place)
	end)
end

-- ─── The laws that are not about moving ──────────────────────────────────────────────

-- What she is made of now: a bath before her own.
local function stuffOf(user: number): string?
	if user == ctx.Player.UserId then
		local dip = ctx.Store:Get("session.Mount.dip")
		if dip then
			return dip.stuff
		end
	end
	local row = riders["u" .. user]
	return row and not row.foot and row.stuff or nil
end
function Mount:Stuff(user: number?): string?
	return stuffOf(user or ctx.Player.UserId)
end

-- Film: a second jump in the air, and it runs backwards to where she was five seconds ago.
local function rewinds(dt: number, law: any, go: any): boolean
	local now = os.clock()
	if back then
		back.t += dt
		local share = min(back.t / 0.6, 1)
		local at = past[max(1, math.floor(back.from + (back.to - back.from) * share + 0.5))]
		if at then
			me.x, me.y, me.z, me.yaw = at.x, at.y, at.z, at.yaw
		end
		if share >= 1 or not at then
			back = nil
			table.clear(past)
			me.vx, me.vy, me.vz, me.air = 0, 0, 0, true
			sent.t = 1
			feel:Rewound(me, false)
		end
		return true
	end
	if not law or law.act ~= "rewind" then
		if #past > 0 then
			table.clear(past)
		end
		return false
	end
	local last = past[#past]
	if not last or now - last.t > 0.05 then
		table.insert(past, { t = now, x = me.x, y = me.y, z = me.z, yaw = me.yaw })
	end
	while past[1] and now - past[1].t > law.seconds do
		table.remove(past, 1)
	end
	if go.press and me.air and me.aloft >= 1 and now > rested and #past > 10 then
		rested = now + law.rest
		back = { from = #past, to = 1, t = 0 }
		go.press = false
		feel:Rewound(me, true)
		return true
	end
	return false
end

local NOTHING = { x = 0, z = 0, hold = false, press = false }
local input = { x = 0, z = 0, hold = false, press = false }

local function thumb(human: any): any
	local way = human.MoveDirection
	local jump = human.Jump == true
	input.x, input.z = way.X, way.Z
	input.press = jump and not was or pressed
	input.hold = jump
	was, pressed = jump, false
	return input
end

local function paint(user: number, x: number, z: number, size: number, air: boolean)
	local stuff = stuffOf(user)
	if stuff and not air and not world.inside and Stuffs.ById[stuff].move.act == "slide" then
		local row = riders["u" .. user]
		trail:Walk(user, x, z, size, Lines.ById[row.line].glow)
	end
end

-- A leaf to sail on, a kite: what is in her pocket and helps once, when jump is pressed high in the air.
local function borrow(go: any)
	if me.lent and not me.air then
		me.lent = nil
	end
	local act = me.law and me.law.act
	if
		not go.press
		or me.lent
		or not me.air
		or me.aloft < 0.15
		or act == "glide"
		or act == "rewind"
		or me.y - me.level < 8
	then
		return
	end
	for _, fn in lenders do
		local move = fn(me.size)
		if move then
			me.lent = move
			return
		end
	end
end

-- ─── Ground that moves ───────────────────────────────────────────────────────────────

-- Me out of the world into the numbers of a deck ("In"), or back ("Out"). Speeds only turn: aboard they are speeds on the deck.
local function shift(me: any, way: string, name: string, now: number): boolean
	local x, y, z, yaw = frames[way](frames, name, now, me.x, me.y, me.z, me.yaw)
	if not x then
		return false
	end
	local up, into = y - me.y, way == "In"
	me.x, me.y, me.z, me.yaw = x, y, z, yaw
	me.level += up
	me.peak += up
	me.vx, me.vz = frames:Turn(name, now, me.vx, me.vz, into)
	me.wallX, me.wallZ = frames:Turn(name, now, me.wallX, me.wallZ, into)
	return true
end

-- How fast the deck goes where I am, in the world.
function drift(): (number, number, number)
	if not deck then
		return 0, 0, 0
	end
	local x, _, z = frames:In(deck, clock, me.x, me.y, me.z)
	if not x then
		return 0, 0, 0
	end
	return frames:Way(deck, clock, x, z)
end

-- Getting on takes the speed of the deck off her, getting down gives it to her.
local function boards(now: number)
	local away = elsewhere or world.inside
	local on = if away then nil else frames:Find(now, me.x, me.y, me.z)
	if deck then
		-- My place is the one of the last frame. A basket that rises 73 studs a second is far over it by now, and I am still on it.
		if on == deck or not away and frames:Find(clock, me.x, me.y, me.z) == deck then
			return
		end
		local vx, vy, vz = drift()
		me.vx, me.vy, me.vz = me.vx + vx, me.vy + vy, me.vz + vz
		me.on, deck = nil, nil
	end
	if on then
		local x, y, z = frames:In(on, now, me.x, me.y, me.z)
		local own = decks[on].world
		local floor = max(own.ground(x, z), own.floor(x, z, y + me.tall, me.tall) or -1e4)
		if y <= floor + me.tall * 0.25 then -- she comes down on it; who only flies past over it stays in the world
			deck, clock = on, now
			local vx, vy, vz = drift()
			me.vx, me.vy, me.vz = me.vx - vx, me.vy - vy, me.vz - vz
		end
	end
end

local function step(dt: number)
	frame = dt
	local root, human = character()
	if not me then
		return
	end
	if asked and os.clock() - asked.t > 2 then
		agree()
	end
	if root and human then
		tame(root, human)
	end
	-- things that grow take their walls with them
	for key, one in growing do
		one.t += dt
		local u = min(one.t / Config.CHANGE, 1)
		put(key, one.row, one.from + (one.to - one.from) * (1 - (1 - u) ^ 3))
		if u >= 1 then
			growing[key] = nil
		end
	end
	if lift then
		lift.t -= dt
		local top, on = solids:Floor(me.x, me.z, 1e5, me.tall)
		local tag = on and on.tag
		if tag and (tag.on or tag) == lift.row and top > me.y then
			me.y, me.vy, me.air = top, max(me.vy, lift.vy), true
		end
		if lift.t <= 0 then
			lift = nil
		end
	end

	local row, body = mine(), bodies[ctx.Player.UserId]
	local front = row and row.behind and bodies[row.behind]
	local away = taken()
	local go = if human and not away then thumb(human) else NOTHING
	NOTHING.press, NOTHING.hold = false, false
	if away and (alone or carry and carry.hero) then
		-- A flight, a toy, a fight: she is where they say.
		deck = nil
		local hero = alone or carry.hero
		if not alone then -- and stays there when they let go; after a fight she stands where she stood
			local to = carry.body or hero
			me.x, me.y, me.z = to.X, to.Y, to.Z
			me.yaw = atan2(-to.LookVector.X, -to.LookVector.Z)
			me.vx, me.vy, me.vz, me.air, me.on = 0, 0, 0, false, nil
			local pal = me.foot and body and body.pal
			if pal then -- it was the one in front; when they let go she stands beside it
				pal.x, pal.y, pal.z, pal.yaw = me.x, me.y, me.z, me.yaw
				pal.vx, pal.vy, pal.vz, pal.air, pal.called = 0, 0, 0, false, nil
			end
		end
		me.eyeY, me.seenY, me.lag = nil, nil, 0
		if body then
			body:Carried(dt, if alone then { hero = alone, pose = "stand" } else carry)
		end
		if root and human then -- the others see the hero there
			root.CFrame = hero * CFrame.new(0, human.HipHeight + root.Size.Y / 2, 0)
			root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		end
		return
	end
	if front then
		deck = nil
		local seat = front.at
		me.x, me.y, me.z, me.yaw =
			seat.X, seat.Y, seat.Z, others[row.behind] and others[row.behind].yaw or me.yaw
		me.vx, me.vy, me.vz, me.air = 0, 0, 0, false
		if go.press then
			task.spawn(function()
				ctx.Net:Request("Off")
			end)
		end
	else -- also while somebody has me and says nothing: I brake and come down
		local stuff = stuffOf(ctx.Player.UserId)
		me.law = if stuff then Stuffs.ById[stuff].move else nil
		if me.foot then -- high up she opens what is on her back, and needs no key for it
			local sails = me.air and (me.glides or me.y - me.level > Config.FOOT.sails)
			me.law = if sails then Config.FOOT.glide else nil
			go.hold = go.hold or sails
		else
			borrow(go)
			me.law = me.lent or me.law
		end
		local pace = 1
		for _, fn in paces do
			pace *= fn(me.size) or 1
		end
		me.pace = math.clamp(pace, 0.2, 1.2)
		local slices = if dt <= 0 or rewinds(dt, me.law, go) then 0 else math.clamp(math.ceil(dt * 75), 1, 4)
		local under = elsewhere or world
		local now = ctx:Now()
		boards(now)
		local on = if deck and slices > 0 and shift(me, "In", deck, clock) then deck else nil
		local pal = me.foot and body and body.pal
		if on then
			under = decks[on].world
			if pal then
				shift(pal, "In", on, clock)
			end
			go.x, go.z = frames:Turn(on, now, go.x, go.z, true)
		end
		for _ = 1, slices do
			local did = Motion.step(me, go, dt / slices, under)
			if leash and not on then
				Motion.leash(me, leash)
			end
			go.press = false
			for _, what in did do
				feel:Did(me, what)
				if what[1] == "land" or what[1] == "bounce" then
					local force = if what[1] == "land" then what[2] else what[3]
					if force > 0.12 then
						ctx.Cue:Publish("Landed", min(force, 1))
					end
				end
			end
		end
		if pal and pal.cuddle and (go.x * go.x + go.z * go.z > 0.01 or me.air) then
			pal.cuddle = nil -- she walks off
		end
		if pal and not elsewhere and not world.inside then
			sweeps(pal, go, dt)
		end
		local meets = pal and dt > 0 and follows(body, pal, dt, under)
		if on then
			shift(me, "Out", on, now)
			if pal then
				shift(pal, "Out", on, now)
			end
			clock = now
		end
		if meets then
			caught = if pal.called == "sweep" then os.clock() else caught
			turn(false)
		end
		-- through the floor of a room: back to where she came in
		if world.inside and not elsewhere and world.put and me.y < world.put.y - 200 then
			placed({ x = world.put.x, y = world.put.y, z = world.put.z, r = world.put.r, why = "fell" })
		end
		tell(dt)
	end

	local speed = Motion.speed(me)
	if body then
		me.eyeY = if front or deck then nil else Motion.seen(me, dt)
		if not me.eyeY then
			me.seenY, me.lag = nil, 0
		end
		local at = CFrame.new(me.x, me.eyeY or me.y, me.z) * CFrame.Angles(0, me.yaw, 0)
		body:Step(dt, {
			at = at,
			speed = speed,
			turn = me.turn,
			vy = me.vy,
			air = me.air,
			slope = if me.climbs
				then 1.25
				elseif me.air or speed < 2 then 0
				else atan2(me.vy, max(speed, 10)) * Config.NOSE[me.size + 1],
			flat = me.flat,
			climbs = me.climbs,
			legs = if me.foot then { air = me.air, vy = me.vy, glides = me.glides, swim = me.swim } else nil,
		})
	end
	feel:Carry(body and body:Seat(), dt)
	if root and human then
		local up = human.HipHeight + root.Size.Y / 2
		root.CFrame = CFrame.new(me.x, me.y + up, me.z) * CFrame.Angles(0, me.yaw, 0)
		local wx, wy, wz = drift()
		root.AssemblyLinearVelocity = V3(me.vx + wx, (if me.air then me.vy else 0) + wy, me.vz + wz)
		root.AssemblyAngularVelocity = Vector3.zero
	end
	feel:Step(dt, me, speed)
	paint(ctx.Player.UserId, me.x, me.z, me.size, me.air)
	trail:Step()

	local now = ctx:Get("Land"):At(me.x, me.z)
	if now ~= land and not world.inside then
		if land then
			ctx.Cue:Publish("Crossed", now)
		end
		land = now
	end
end

-- ─── The others ──────────────────────────────────────────────────────────────────────

local AWAY = CFrame.new(0, -9000, 0)
local ALONE = 14 -- studs around her in which nobody else is seen while she is filmed: the real bodies of all newcomers stand in one place

-- Not in this picture, though he is there: whoever tends the picture says so.
local function veiled(user: number, at: Vector3): boolean
	if busy == "film" and me then
		-- without the height: a film may keep her body under the land
		local x, z = if alone then alone.X else me.x, if alone then alone.Z else me.z
		if (x - at.X) ^ 2 + (z - at.Z) ^ 2 < ALONE * ALONE then
			return true
		end
	end
	for _, fn in veils do
		if fn(user, at) then
			return true
		end
	end
	return false
end

local dress: (number, any) -> ()

-- Beyond this one sees no single step: whoever is there moves every third frame, with the time of all three. A hill is seen from further.
local function distant(body: any): boolean
	local far = 160 + 6 * body.tall
	local at = body.at.Position
	return me ~= nil and (at.X - me.x) ^ 2 + (at.Z - me.z) ^ 2 > far * far
end

local function others_(frameTime: number)
	for _, player in Players:GetPlayers() do
		local user = player.UserId
		local body = bodies[user]
		local dt = frameTime
		if body and player ~= ctx.Player then
			dt += body.owed or 0
			body.owed = if dt < 0.045 and distant(body) then dt else 0
		end
		if body and player ~= ctx.Player and body.owed == 0 then
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local human = char and char:FindFirstChildOfClass("Humanoid")
			local move, fresh = others[user], false
			if root and human then
				local up = human.HipHeight + root.Size.Y / 2
				local p, v = root.Position, root.AssemblyLinearVelocity
				local _, yaw = root.CFrame:ToOrientation()
				-- On a deck: he is where he was on it a moment ago, or he would slide back while it walks.
				local here = ctx:Now()
				local name = frames:Find(here - Config.LATE, p.X, p.Y - up, p.Z)
				if name then
					local ix, iy, iz, turn = frames:In(name, here - Config.LATE, p.X, p.Y, p.Z, yaw)
					local x, y, z, now = frames:Out(name, here, ix, iy, iz, turn)
					p, yaw = V3(x, y, z), now
				end
				if not move or (V3(move.x, move.y, move.z) - p).Magnitude > 90 then
					fresh = not move
					move = {
						x = p.X,
						y = p.Y - up,
						z = p.Z,
						yaw = yaw,
						vx = 0,
						vz = 0,
						vy = 0,
						turn = 0,
						air = false,
					}
					others[user] = move
				end
				if fresh and riders["u" .. user] then
					dress(user, riders["u" .. user]) -- who is on foot has a monster beside her as soon as one knows where
				end
				-- They come in steps of the network: go on with their speed and slip towards what is said.
				local k = 1 - exp(-dt * 12)
				move.x += v.X * dt
				move.z += v.Z * dt
				move.x += (p.X - move.x) * k
				move.z += (p.Z - move.z) * k
				local wasy = move.y
				move.y += v.Y * dt
				move.y += (p.Y - up - move.y) * k
				move.vx, move.vz = v.X, v.Z
				if name then -- his legs know nothing of it
					local ix, _, iz = frames:In(name, here, p.X, p.Y, p.Z)
					local wx, _, wz = frames:Way(name, here, ix, iz)
					move.vx, move.vz = v.X - wx, v.Z - wz
				end
				local vy = (move.y - wasy) / max(dt, 1e-3)
				local before = move.yaw
				move.yaw = Motion.wrap(move.yaw + Motion.wrap(yaw - move.yaw) * k)
				move.turn += (Motion.wrap(move.yaw - before) / max(dt, 1e-3) - move.turn) * min(dt * 10, 1)
				local pal, afoot = body.pal, riders["u" .. user] and riders["u" .. user].foot == true
				if pal then
					pal.late = (pal.late or 0) + dt
					-- far away nobody counts its steps
					local far = me and (move.x - me.x) ^ 2 + (move.z - me.z) ^ 2 > 140 * 140
					if pal.cuddle then
						pal.cuddle = if v.X * v.X + v.Z * v.Z > 9 then nil else fur(user, body)
					end
					if not far or pal.late > 0.08 then
						shape(pal, body)
						Beside.step(pal, move, min(pal.late, 0.1), world)
						pal.late = 0
					end
				end
				local floor = ctx:Get("Land"):Height(move.x, move.z)
				local air = move.y > floor + body.tall * 0.25 and abs(vy) > 8
				if move.air and not air and move.vy < -30 and not afoot then
					local force = min(-move.vy / Config.FEEL[body.size + 1].fall, 1)
					feel:Landing(body, move, force)
					local own = mine()
					if me and not taken() and not (own and own.behind) then
						local far = math.sqrt((me.x - move.x) ^ 2 + (me.z - move.z) ^ 2)
						if Motion.shaken(me, body.size, far, force) then
							feel:Flung(me)
						end
					end
				end
				move.air, move.vy = air, vy
				body:Step(dt, {
					at = CFrame.new(move.x, move.y, move.z) * CFrame.Angles(0, move.yaw, 0),
					speed = math.sqrt(v.X * v.X + v.Z * v.Z),
					turn = move.turn,
					vy = vy,
					air = air,
					legs = if afoot
						then { air = air, vy = vy, glides = air and vy < -3 and vy > -24, swim = 0 }
						else nil,
				})
				hidden[user] = veiled(user, V3(move.x, move.y, move.z)) or nil
				if hidden[user] then
					if body.critter then
						body.critter:Place(AWAY) -- and his hero with it, who sits on her
					end
				else
					paint(user, move.x, move.z, body.size, air)
				end
			end
		end
	end
end

function dress(user: number, row: any)
	local body = bodies[user]
	if not row then
		if body then
			body:Destroy()
			bodies[user], others[user], hidden[user] = nil, nil, nil
		end
		return
	end
	if not body then
		body = Body.new(ctx, user, user == ctx.Player.UserId)
		bodies[user] = body
	end
	if row.key then
		local size = ctx:Get("Big"):Size(row.key)
		if body.size ~= size and not body.critter then
			body.size = size
		end
	end
	local was = body.critter
	body:Wear(row)
	if body.critter ~= was and row.key then
		body:Dizzy(ctx:Get("Big"):Dizzy(row.key) or false)
	end
	local move = others[user]
	if user ~= ctx.Player.UserId and (body.pal ~= nil) ~= (row.foot == true and row.line ~= nil) then
		if body.pal then
			body.pal = nil
			body:Leap(body.at)
			feel:Mounts(body.at.Position, body.size, false)
		elseif move then
			body.pal = Beside.new(Motion.new(move.x, move.y, move.z, move.yaw, body.size))
		end
		if move then
			ctx.Cue:Publish("Afoot", user, row.foot == true)
		end
	elseif body.pal and body.pal.size ~= body.size then
		Motion.resize(body.pal, body.size)
	end
end

local function watch(now: any)
	local before = riders
	riders = table.clone(now or {})
	for _, row in riders do
		if row.user then
			dress(row.user, row)
		end
	end
	for name, row in before do
		if riders[name] == nil then
			dress(row.user, nil)
		end
	end
	if alone then
		Mount:Stand(alone) -- another monster under me meanwhile: that one is away as well
	end
	local own = mine()
	agree()
	if me and own and own.key and large().size ~= ctx:Get("Big"):Size(own.key) then
		resized(ctx:Get("Big"):Size(own.key))
	end
end

-- ─── What the eye has to know ────────────────────────────────────────────────────────

-- Where her head is from her feet, front -z, a little late: she nods and looks around, the picture stays calm.
local function headOf(body: any): Vector3?
	local critter = body and body.critter
	if not critter then
		return nil
	end
	-- with her tilt: on a bank the head of a hill swings further than her legs are long
	local now = CFrame.Angles(body.pitch, 0, body.roll) * body:Head() / critter.height
	local before = headed[critter]
	if before then
		local soft = 1 - math.exp(-frame / Config.NOD[body.size + 1])
		local side = 1 - math.exp(-frame / Config.SWAY)
		now = V3(
			before.X + (now.X - before.X) * side,
			before.Y + (now.Y - before.Y) * soft,
			before.Z + (now.Z - before.Z) * soft
		)
	end
	headed[critter] = now
	return now * critter.height
end

local line: any = { tall = 2, bodies = {}, small = {}, till = 0 } -- as shared/Sight wants it; who is near is asked five times a second

-- The others that could stand before the eye. A rider who is about to be a hill counts as one before her fur arrives.
local function look(who: any): any
	line.tall = who.tall
	local own = bodies[ctx.Player.UserId]
	local row = mine()
	local front = row and row.behind and bodies[row.behind]
	local under = front or own
	local list = line.bodies
	if os.clock() < line.till and line.who == under and line.foot == me.foot then
		for _, some in { list, line.small } do
			for _, one in some do
				local at, right = one.critter.place.Position, one.critter.place.RightVector
				one.x, one.y, one.z, one.rx, one.rz = at.X, at.Y, at.Z, right.X, right.Z
			end
		end
		return line
	end
	line.till, line.who, line.foot = os.clock() + 0.2, under, me.foot -- on foot my own is one of the others
	table.clear(list)
	table.clear(line.small)
	for _, critter in ctx.Critters.Near(who.at, 320) do
		if me.foot or (not under or critter ~= under.critter) and (not own or critter ~= own.critter) then
			local tall = critter.height
			for _, body in bodies do
				if body.critter == critter then
					tall = max(tall, Rules.SIZES[body.size + 1].studs)
				end
			end
			-- Of the others the eye makes no room for the smaller ones. But behind the hero on her head it is eighteen studs from him: a wild one of
			-- ten that floated through there was two thirds of the picture (first long play). Those are glass while they are in between.
			local large = tall > who.tall * 0.5
			local at, right = critter.place.Position, critter.place.RightVector
			if large or tall > who.tall * 0.1 and (at - who.at).Magnitude < who.tall * 2.5 then
				table.insert(if large then list else line.small, {
					critter = critter,
					x = at.X,
					y = at.Y,
					z = at.Z,
					rx = right.X,
					rz = right.Z,
					tall = tall,
					large = tall > who.tall * 1.6,
					hull = Sight.hull(critter.line, critter.form) or PLAIN,
				})
			end
		end
	end
	return line
end

function Mount.Init(context)
	ctx = context
	solids = Solids.new()
	feel = Feel.new(ctx, solids)
	register()
	ctx.Cue:Subscribe("Land.Built", built)
	ctx.Cue:Subscribe("Land.Dropped", dropped)
	goes()
	ctx.Cue:Subscribe("Big.Sized", function(key: string, size: number?, before: number?)
		if string.sub(key, 1, 2) == "t_" then
			thingSized(key, size, before)
			return
		end
		if key == Mount:Lead() then
			resized(size or 0)
			return
		end
		for _, row in riders do
			if row.key == key and bodies[row.user] then
				local body = bodies[row.user]
				local from = body.size
				body:Size(size or 0, from)
				if body.pal then
					Motion.resize(body.pal, size or 0)
				end
				feel:PoppedOther(body, body.pal or others[row.user], from)
			end
		end
	end)
	ctx.Cue:Subscribe("Big.Dizzy", function(key: string, left: number | false)
		for _, row in riders do
			if row.key == key and bodies[row.user] then
				bodies[row.user]:Dizzy(left)
			end
		end
	end)
	ctx.Net:On("Put", placed)
	ctx.Net:On("Noses", nosed)
	-- Is there room? Only this side knows, and it says so before anything has changed.
	ctx:Get("Big"):Refuse("room", function(key: string, size: number): boolean
		local who = me and large()
		if key ~= Mount:Lead() or not me or size <= who.size or me.foot and who == me then
			return false
		end
		local x, z = Motion.room(who, size, elsewhere or world) -- a dream has walls of its own
		if x and z and not who.air then
			who.x, who.z = x, z
		end
		return x == nil
	end)
	-- Whatever asks for a size calls the monster: she is on it again, and it is as large as she wished.
	ctx:Get("Big"):OnTap("foot", function(): boolean
		if me and me.foot then
			Mount:Foot(false)
		end
		return false
	end)
	ctx.Cue:Subscribe("Big.Refused", function(key: string)
		if key == Mount:Lead() then
			feel:No(bodies[ctx.Player.UserId], me)
		end
	end)
end

function Mount.Start()
	ctx.Store:WhenReady(function()
		makeWorld()
		ctx.Store:Watch("global.Mount.riders", watch)
		ctx.Store:Watch("session.Mount.busy", held)
		local at = ctx.Store:Get("session.Mount.put")
		if at then
			placed(at)
		end
		local Land = ctx:Get("Land")
		trail = Trail.new(ctx, function(x, z)
			return Land:Height(x, z)
		end, Stuffs.ById.paint.move.trail)
		local function height(x: number, z: number): number
			if elsewhere and me then
				local floor = elsewhere.floor and elsewhere.floor(x, z, me.y + me.tall, me.tall)
				return max(elsewhere.ground and elsewhere.ground(x, z) or -1e4, floor or -1e4)
			end
			return if world.inside then -1e4 else max(ground(x, z, me and me.y), water(x, z))
		end
		local all = Solids.new() -- in a dream the things of the lands are not there
		line.height = height
		line.low = function(x: number, z: number): number
			return max(height(x, z), if elsewhere or world.inside then -1e4 else Ink(x, z) or -1e4)
		end
		line.through = function(thing: any): boolean
			return feel:Through(thing)
		end
		eye = Eye.new(ctx, height, function(who: any): any
			line.solids = if elsewhere or world.inside then all else solids
			return look(who)
		end, function(see: any)
			feel:See(see)
		end)
		local Camera = ctx.Stage.Camera
		if Camera.Solids then -- for the guard of every camera: what is a wall here
			Camera:Solids(function(from: Vector3, way: Vector3, far: number, fat: number, fn: any)
				(if elsewhere or world.inside then all else solids):Cast(from, way, far, fat, fn)
			end)
		end
		Camera:Below(function(): any
			return if elsewhere or world.inside then height else nil
		end)
		Camera:Ink(function(x: number, z: number, more: number?): number?
			if elsewhere or world.inside then
				return nil
			end
			local low, high = Ink(x, z, more), water(x, z)
			local who = me and large()
			-- As long as she herself looks out of the water, nobody looks at her from below it.
			if who and who.y + who.tall * 0.5 > high and ctx:Get("Land"):Height(x, z) < high then
				return max(low or -1e4, high + DRY_EYE)
			end
			return low
		end)
		ctx:OnStep(function(dt)
			rises(dt)
			step(min(dt, 0.1))
			others_(min(dt, 0.1))
		end, { name = "Ride" })
		eye:Follow(function()
			if not me then
				return nil
			end
			local row, body = mine(), bodies[ctx.Player.UserId]
			local front = row and row.behind and bodies[row.behind]
			local size = if front then front.size else me.size
			local tall = if front then front.tall elseif body then body.tall else me.tall
			local seen = front or body or {}
			seen.eyed = os.clock()
			return {
				at = V3(me.x, me.eyeY or me.y, me.z),
				yaw = me.yaw,
				size = if me.foot then 0.8 else size,
				tall = tall,
				speed = Motion.speed(me)
					/ (if me.foot then Config.FOOT.speed else Rules.SIZES[size + 1].speed),
				moving = Motion.speed(me) > 2,
				air = me.air,
				head = if size >= 2 and not me.foot then headOf(seen) else nil,
				seats = Seats[seen.line],
				hull = if seen.critter then Sight.hull(seen.critter.line, seen.critter.form) else nil,
				critter = seen.critter,
				rides = seen.critter ~= nil and not me.foot,
				aim = if elsewhere then elsewhere.aim else nil,
			}
		end)
		if taken() then
			eye:Take(true)
		end
		local function ignore()
			local list = {}
			for _, player in Players:GetPlayers() do
				if player.Character then
					table.insert(list, player.Character)
				end
			end
			Rooms.ignore(list)
		end
		ignore()
		ctx:OnStep(ignore, { name = "Ignore", hz = 1 })
	end)
	-- 1 to 4 and the wheel; the cross on a pad
	local KEYS = {
		[Enum.KeyCode.One] = 0,
		[Enum.KeyCode.Two] = 1,
		[Enum.KeyCode.Three] = 2,
		[Enum.KeyCode.Four] = 3,
	}
	local last = 0
	local function by(change: number)
		if os.clock() - last > 0.16 then
			last = os.clock()
			ctx:Get("Big"):Step(change)
		end
	end
	ctx.Bin:Add(UserInputService.InputBegan:Connect(function(what, taken)
		if taken then
			return
		elseif KEYS[what.KeyCode] then
			ctx:Get("Big"):Tap(KEYS[what.KeyCode])
		elseif what.KeyCode == Enum.KeyCode.C or what.KeyCode == Enum.KeyCode.ButtonL3 then
			Mount:Foot(not Mount:Afoot())
		elseif what.KeyCode == Enum.KeyCode.DPadUp then
			by(1)
		elseif what.KeyCode == Enum.KeyCode.DPadDown then
			by(-1)
		end
	end))
	ctx.Bin:Add(UserInputService.InputChanged:Connect(function(what, taken)
		if not taken and what.UserInputType == Enum.UserInputType.MouseWheel then
			by(if what.Position.Z > 0 then 1 else -1)
		end
	end))
end

return Mount
