--[[
	Mount, client: my body moves here, in the same frame as my thumb; the server is told where I am (Walk) and believes it or
	puts me back (Put). The others are drawn from where their characters are.

	  Motion, Solids (shared)   how a body moves, what it bumps into      Rooms    the same for walls of real parts
	  Body                      monster and hero of one rider             Eye      the camera
	  Feel                      dust, wind, waves, the things that hop and bend
	  Trail                     the paint behind a painted one

	API
	  Mount:Place() -> CFrame              where my feet stand
	  Mount:Body(user?) -> critter | nil   the monster under a rider; without user mine
	  Mount:Seen(user) -> { at = feet, tall, speed, velocity } | nil      any rider as one sees him now
	  Mount:Size() -> 0..3                 mine now
	  Mount:Lead() -> body key | nil       what I ride (big asks for the ladder)
	  Mount:Busy() -> why | nil            why the server, or a system here, has me
	  Mount:Take(why) / Mount:Give(why)    holds input and camera here, before the server has answered
	  Mount:Eye()                          .yaw, .pitch, :Claim(input): this finger is mine, do not look around with it
	  Mount:Solids()                       the things around, for a finger or a throw: :Hit, :Near, :Floor
	  Mount:Fling(vy, vx?, vz?)            throws me (a trampoline, a seesaw, a whale)
	  Mount:Solid(id, recipe | nil, cframe?, scale?, root?)    a thing that is not of the lands is in the way too; nil takes it
	                                       away. root: its picture, so that the camera can see through it
	  Mount:Leash({ x, z, far } | nil)     she gets no further from there, on the ground and in the air, and swings along it
	  Mount:Lender(name, fn | nil)         fn(size) -> a move row of content/Stuffs | nil: asked when jump is pressed high in the
	                                       air; she has that move until she touches something. The server has to know: Mount:Lend
	  Mount:Floor(name, fn | nil)          fn(x, z) -> height | nil: ground for me alone, over land and water (a bay that a story has
	                                       laid dry). The server believes heights, so it need not know
	  Mount:World(world | nil)             another world under my feet (see Motion); nil = the lands again
	  Mount:Carry(carry | nil)             somebody here has taken me (Take) and moves the bodies himself:
	                                       { hero = cframe, pose, body = cframe | nil, studs, speed = she runs on with, at Give }
	  Mount:Stand(cframe | nil)            the same, but only the hero, on foot there; my monster is out of the world meanwhile
	Cues  Popped (size, was)   Landed (force)   Crossed (land)   Taken (why | false)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Rules = require(ReplicatedStorage.Content.Big)
local Lines = require(ReplicatedStorage.Content.Lines)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Config = require(ReplicatedStorage.Systems.Mount.Config)
local Motion = require(ReplicatedStorage.Systems.Mount.Motion)
local Solids = require(ReplicatedStorage.Systems.Mount.Solids)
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
local elsewhere: any = nil -- a dream's own floor and walls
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
function Mount:Size(): number
	return if me then me.size else 0
end
function Mount:Lead(): string?
	local row = mine()
	return row and row.key or nil
end
function Mount:Busy(): string?
	return busy or ctx.Store:Get("session.Mount.busy") or nil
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
function Mount:Solid(id: string, recipe: string?, cframe: CFrame?, scale: number?, root: Instance?): ()
	if recipe and cframe then
		local _, yaw = cframe:ToOrientation()
		solids:Set(id, recipe, cframe.X, cframe.Y, cframe.Z, yaw, scale or 1, { root = root })
	else
		solids:Drop(id)
	end
end
function Mount:Floor(name: string, fn: ((number, number) -> number?)?): ()
	floors[name] = fn :: any
end
function Mount:World(other: any): ()
	elsewhere = other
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
	if not why and me then
		ctx.Stage.Listen({ body = me.size })
	end
	ctx.Cue:Publish("Taken", why or false)
end

function Mount:Take(why: string): ()
	if busy ~= why then
		busy = why
		held()
	end
end
function Mount:Give(why: string): ()
	if busy == why then
		local last = carry
		busy, carry = nil, nil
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

local function built(landId: string)
	for index, row in rows(landId) do
		if not (row.key and ctx.Store:Get("global.Land.gone." .. row.key)) then
			put(idOf(landId, index, row), row, factor(row))
		end
	end
end
local function dropped(landId: string)
	for index, row in rows(landId) do
		solids:Drop(idOf(landId, index, row))
	end
end

local function thingSized(key: string, size: number?, before: number?)
	local Land = ctx:Get("Land")
	local row = Land:Thing(key)
	local thing = row and solids:Get(key)
	if not thing then
		return
	end
	local now, wasSize = size or row.natural, before or row.natural
	local to = Rules.SIZES[now + 1].studs / Rules.SIZES[row.natural + 1].studs
	growing[key] = { row = row, from = thing.scale / (row.scale or 1), to = to, t = 0 }
	if me and me.on and me.on.id == key then
		-- It leaves from under her, or lifts her: both are a throw.
		Motion.fling(me, Config.FLING * (if now < wasSize then wasSize - now else (now - wasSize) * 0.8))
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
		local ok = ctx.Net:Request("Climb", { user = user })
		if ok then
			ctx.Stage.Sound:Play("whoosh", { pitch = 1.3 })
		else
			feel:No(bodies[ctx.Player.UserId], me)
		end
	end)
end

local function carries(user: number): boolean
	local row, body = riders["u" .. user], bodies[user]
	return body ~= nil
		and row ~= nil
		and row.line ~= nil
		and not row.foot
		and not row.behind
		and body.size >= 2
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
						return friend(user), hit.Distance
					end
				end
			end
			return nil
		end,
		Find = function(): any
			return nil
		end,
	})
end

-- One prompt at the foot of whoever is large enough to carry somebody.
local offered: any = nil
local function offers()
	local Hud = ctx:Get("Hud")
	if not Hud or not me then
		return
	end
	local best, near = nil, 60
	local row = mine()
	if row and not row.behind and not Mount:Busy() then
		for user, body in bodies do
			if user ~= ctx.Player.UserId and carries(user) then
				local far = (body.at.Position - V3(me.x, me.y, me.z)).Magnitude - body.tall * 0.5
				if far < near then
					best, near = user, far
				end
			end
		end
	end
	if offered and offered.user ~= best then
		offered.away()
		offered = nil
	end
	if best and not offered then
		local user = best :: number
		offered = {
			user = user,
			away = Hud:Offer("mount.climb", {
				icon = "friends",
				x = 0,
				z = 0,
				at = function()
					return bodies[user] and bodies[user].at.Position
				end,
				up = 6,
				reach = Rules.SIZES[bodies[user].size + 1].studs * 0.5 + Config.CLIMB,
				fn = function()
					climb(user)
				end,
			}),
		}
	end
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
local function water(x: number, z: number): number
	local Land = ctx:Get("Land")
	return if Land.Water then Land:Water(x, z) else 0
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
		return px, pz, thing, far
	end
	world.roof = function(x: number, z: number, r: number, low: number, tall: number): (number, any)
		local y, thing = solids:Roof(x, z, r, low, tall)
		return min(y, Rooms.roof(x, z, low)), thing
	end
	world.trail = function(x: number, z: number, size: number): boolean
		return trail:On(ctx.Player.UserId, x, z, size)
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
	if not me or me.size == size then
		return
	end
	local from = me.size
	if Motion.resize(me, size) then
		feel:Flung(me)
	end
	if body then
		body:Size(size, from)
	end
	feel:Popped(me, from)
	if Mount:Busy() ~= "dream" then
		ctx.Stage.Listen({ body = size })
	end
	ctx.Cue:Publish("Popped", size, from)
end

local function placed(at: any)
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
		local size = me.size
		me = Motion.new(at.x, at.y, at.z, at.r or me.yaw, size)
		if at.vy then
			me.vy, me.air = at.vy, true
		end
		if eye then
			eye:Behind()
		end
	end
	world.inside = max(abs(at.x), abs(at.z)) > Config.EDGE or at.y < -60
	if at.why ~= "step" then
		world.put, world.landed = at, false
	end
	sent.x, sent.z, sent.r = at.x, at.z, me.yaw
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
	local on = me.on and me.on.tag and me.on.tag.key or nil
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
		or me.y - (elsewhere or world).ground(me.x, me.z) < 8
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

local function step(dt: number)
	local root, human = character()
	if not me then
		return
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

	local row, body = mine(), bodies[ctx.Player.UserId]
	local front = row and row.behind and bodies[row.behind]
	local away = taken()
	local go = if human and not away then thumb(human) else NOTHING
	NOTHING.press, NOTHING.hold = false, false
	if away and (alone or carry and carry.hero) then
		-- A flight, a toy, a fight: she is where they say.
		local hero = alone or carry.hero
		if not alone then -- and stays there when they let go; after a fight she stands where she stood
			local to = carry.body or hero
			me.x, me.y, me.z = to.X, to.Y, to.Z
			me.yaw = atan2(-to.LookVector.X, -to.LookVector.Z)
			me.vx, me.vy, me.vz, me.air, me.on = 0, 0, 0, false, nil
		end
		if body then
			body:Carried(dt, if alone then { hero = alone, pose = "stand" } else carry)
		end
		if root then -- the others see the hero there
			root.CFrame = hero * CFrame.new(0, human.HipHeight + root.Size.Y / 2, 0)
			root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		end
		return
	end
	if front then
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
		borrow(go)
		me.law = me.lent or me.law
		local slices = if rewinds(dt, me.law, go) then 0 else math.clamp(math.ceil(dt * 75), 1, 4)
		for _ = 1, slices do
			local did = Motion.step(me, go, dt / slices, elsewhere or world)
			if leash then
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
		-- through the floor of a room: back to where she came in
		if world.inside and not elsewhere and world.put and me.y < world.put.y - 200 then
			placed({ x = world.put.x, y = world.put.y, z = world.put.z, r = world.put.r, why = "fell" })
		end
		tell(dt)
	end

	local speed = Motion.speed(me)
	if body then
		local at = CFrame.new(me.x, me.y, me.z) * CFrame.Angles(0, me.yaw, 0)
		body:Step(dt, {
			at = at,
			speed = speed,
			turn = me.turn,
			vy = me.vy,
			air = me.air,
			slope = if me.climbs
				then 1.25
				elseif me.air or speed < 2 then 0
				else atan2(me.vy, max(speed, 10)) * 0.7,
			flat = me.flat,
			climbs = me.climbs,
		})
	end
	feel:Carry(body and body:Seat(), dt)
	if root then
		local up = human.HipHeight + root.Size.Y / 2
		root.CFrame = CFrame.new(me.x, me.y + up, me.z) * CFrame.Angles(0, me.yaw, 0)
		root.AssemblyLinearVelocity = V3(me.vx, if me.air then me.vy else 0, me.vz)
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

local function others_(dt: number)
	for _, player in Players:GetPlayers() do
		local user = player.UserId
		local body = bodies[user]
		if body and player ~= ctx.Player then
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local human = char and char:FindFirstChildOfClass("Humanoid")
			local move = others[user]
			if root and human then
				local up = human.HipHeight + root.Size.Y / 2
				local p, v = root.Position, root.AssemblyLinearVelocity
				local _, yaw = root.CFrame:ToOrientation()
				if not move or (V3(move.x, move.y, move.z) - p).Magnitude > 90 then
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
				local vy = (move.y - wasy) / max(dt, 1e-3)
				local before = move.yaw
				move.yaw = Motion.wrap(move.yaw + Motion.wrap(yaw - move.yaw) * k)
				move.turn += (Motion.wrap(move.yaw - before) / max(dt, 1e-3) - move.turn) * min(dt * 10, 1)
				local floor = ctx:Get("Land"):Height(move.x, move.z)
				local air = move.y > floor + body.tall * 0.25 and abs(vy) > 8
				if move.air and not air and move.vy < -30 then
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
				})
				paint(user, move.x, move.z, body.size, air)
			end
		end
	end
end

local function dress(user: number, row: any)
	local body = bodies[user]
	if not row then
		if body then
			body:Destroy()
			bodies[user], others[user] = nil, nil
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
	body:Wear(row)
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
	if me and own and own.key and me.size ~= ctx:Get("Big"):Size(own.key) then
		resized(ctx:Get("Big"):Size(own.key))
	end
end

-- ─── What the eye has to know ────────────────────────────────────────────────────────

-- Where her head is from her feet, front -z. She nods and looks around; the camera does not.
local function headOf(body: any): Vector3?
	local critter = body and body.critter
	if not critter then
		return nil
	end
	local now = critter:Local("head").Position / critter.height
	local before = headed[critter]
	now = if before then before:Lerp(now, 0.03) else now
	headed[critter] = now
	return V3(0, now.Y, now.Z) * critter.height
end

local FUR = 0.46 -- how far a body reaches around its feet, share of its height
local line: any = { tall = 2, bodies = {} } -- as shared/Sight wants it

-- The others that could stand before the eye. A rider who is about to be a hill counts as one before her fur arrives.
local function look(who: any): any
	line.tall = who.tall
	local own = bodies[ctx.Player.UserId]
	local row = mine()
	local front = row and row.behind and bodies[row.behind]
	local under = front or own
	local list = line.bodies
	table.clear(list)
	for _, critter in ctx.Critters.Near(who.at, 320) do
		if (not under or critter ~= under.critter) and (not own or critter ~= own.critter) then
			local tall = critter.height
			for _, body in bodies do
				if body.critter == critter then
					tall = max(tall, Rules.SIZES[body.size + 1].studs)
				end
			end
			if tall > who.tall * 0.5 then
				local at = critter.place.Position
				table.insert(list, {
					x = at.X,
					z = at.Z,
					r = tall * FUR,
					-- one looks through under the belly of somebody that large
					low = at.Y + (if tall > who.tall * 3 then tall * 0.28 else 0),
					high = at.Y + tall,
					large = tall > who.tall * 1.6,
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
				feel:PoppedOther(body, others[row.user], from)
			end
		end
	end)
	ctx.Net:On("Put", placed)
	-- Is there room? Only this side knows, and it says so before anything has changed.
	ctx:Get("Big"):Refuse("room", function(key: string, size: number): boolean
		if key ~= Mount:Lead() or not me or size <= me.size then
			return false
		end
		local x, z = Motion.room(me, size, elsewhere or world) -- a dream has walls of its own
		if x and z and not me.air then
			me.x, me.z = x, z
		end
		return x == nil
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
		line.through = function(thing: any): boolean
			return feel:Through(thing)
		end
		eye = Eye.new(ctx, height, function(who: any): any
			line.solids = if elsewhere or world.inside then all else solids
			return look(who)
		end, function(see: any)
			feel:See(see)
		end)
		ctx:OnStep(function(dt)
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
			return {
				at = V3(me.x, me.y, me.z),
				yaw = me.yaw,
				size = if row and row.foot then 0.8 else size,
				tall = tall,
				speed = Motion.speed(me) / Rules.SIZES[size + 1].speed,
				moving = Motion.speed(me) > 2,
				air = me.air,
				head = if size == 3 then headOf(front or body) else nil,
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
		ctx:OnStep(offers, { name = "Offers", hz = 4 })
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
			ctx:Get("Big"):Tap(math.clamp(Mount:Size() + change, 0, 3))
		end
	end
	ctx.Bin:Add(UserInputService.InputBegan:Connect(function(what, taken)
		if taken then
			return
		elseif KEYS[what.KeyCode] then
			ctx:Get("Big"):Tap(KEYS[what.KeyCode])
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
