--[[
	Dreams, client: into the sleeper, through its rooms, and out in the morning. What a floor is comes from its seed (shared/Make), what has
	happened in it from the server (global.Dreams.open); this puts it before one's feet and tells riding what one stands on.

	  Dreams:Now() -> row | nil              the dream I am in, as the server says it
	  Dreams:Fall(ids, week?)                these friends fall asleep, the first brings the place; says why not with a toast.
	                                         week = true, on my own ranch: into the dream of the week
	  Dreams:Enter(id)                       into a friend's dream
	  Dreams:Call(monster)                   a sleeper lends its power
	  Dreams:Wake()
	  Dreams:At() -> x, y, z, size           me, in studs of the slot
	Cues   Opened { floor, place }: a floor is there         Closed: I am awake
	Riding is asked for `World(ground | nil)` and `Fling(up)`; without them (or without riding) one sees the dream and stands in it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Shared = ReplicatedStorage.Systems.Dreams
local Body = require(Shared.Body)
local Config = require(Shared.Config)
local Ground = require(Shared.Ground)
local Judge = require(Shared.Judge)
local Make = require(Shared.Make)
local Past = require(Shared.Past)
local Places = require(Shared.Places)
local Plan = require(Shared.Plan)
local Wishes = require(Shared.Wishes)
local Bed = require(script.Bed)
local Calls = require(script.Calls)
local World = script.World
local Floor = require(World.Floor)
local Lids = require(World.Lids)
local Memory = require(World.Memory)
local Moving = require(World.Live)
local Sleeper = require(World.Sleeper)
local Trouble = require(World.Trouble)
local Wish = require(World.Wish)

local Dreams = { Name = "Dreams", Dependencies = { "Big", "Mount", "Friends", "Hud" } }

local ASK = 1.2 -- seconds between two knocks at a door
local AIM = { 2.5, 12, 14, 10 } -- by her size: studs the eye looks over her, so that the sleeper is the picture and not the floor

local ctx: any
local lids: any
local bed: any
local now: any = nil -- { row, key, made, floor, ground, live, body, sleeper, x, z, asked, heard }
local rows = Live.Value({}) -- the sleepers, for the buttons
local remove: { () -> () }? = nil -- what stands on the glass while I dream

local function mine(open: any): any
	for _, row in open or {} do
		if table.find(row.users, ctx.Player.UserId) then
			return row
		end
	end
	return nil
end

function Dreams:Now(): any
	return now and now.row or nil
end

function Dreams:At(): (number, number, number, number)
	local Mount = ctx:Get("Mount")
	local place = if Mount then Mount:Place() else CFrame.identity
	local at = place.Position
	if not now then
		return at.X, at.Y, at.Z, 0
	end
	return at.X - now.x, at.Y, at.Z - now.z, if Mount then Mount:Size() else 0
end

-- ─── A floor comes and goes ─────────────────────────────────────────────────────────

local function close()
	if not now then
		return
	end
	local Mount = ctx:Get("Mount")
	if Mount and Mount.World and not now.left then
		Mount:World(nil, "dream")
	end
	-- Light and music of the land come back by themselves as soon as the eye is over it (land/Sky); the ears are given back here.
	ctx.Stage.Listen({ body = if Mount then Mount:Size() else 0 })
	now.floor:Destroy()
	now.sleeper:Destroy()
	now.trouble:Destroy()
	if now.memory then
		now.memory:Destroy()
	end
	now = nil
end

local function open(row: any)
	close()
	local x, z = Config.slot(row.slot)
	local made = Make.floor(row, row.floor, row.door or nil)
	local place = Places.ById[row.place]
	local ground = Ground.new(made, place)
	local past = Past.of(row, made)
	local floor = Floor.new(ctx, {
		place = row.place,
		made = made,
		x = x,
		z = z,
		slot = row.slot,
		wish = Wishes.ById[row.wish],
		last = row.floor == Make.last(row.first, row.week),
		past = past,
	})
	now = {
		row = row,
		key = row.id .. ":" .. row.floor,
		made = made,
		floor = floor,
		ground = ground,
		live = Moving.new(ctx, floor, ground, made),
		body = Body.new(made, ground),
		sleeper = Sleeper.new(ctx, row.sleepers[1], made, x, z),
		x = x,
		z = z,
		asked = 0,
	}
	-- Riding thinks in studs of the world, the ground in those of the slot.
	local world = {
		ground = function(px: number, pz: number)
			return ground.ground(px - x, pz - z)
		end,
		floor = function(px: number, pz: number, top: number, tall: number)
			return ground.floor(px - x, pz - z, top, tall)
		end,
		push = function(px: number, pz: number, r: number, low: number, high: number, tall: number)
			local ax, az, thing, far = ground.push(px - x, pz - z, r, low, high, tall)
			return ax + x, az + z, thing, far
		end,
		roof = function(px: number, pz: number, r: number, low: number, tall: number)
			return ground.roof(px - x, pz - z, r, low, tall)
		end,
		air = ground.air,
		wind = function(px: number, py: number, pz: number, size: number)
			return ground.wind(px - x, py, pz - z, size)
		end,
	}
	now.world = world
	local Mount = ctx:Get("Mount")
	if Mount and Mount.World then
		Mount:World(world, "dream") -- over the floor of a house or a cave she may lie in, which stays hers for the way back
	end
	now.trouble = Trouble.new(ctx, made, floor)
	now.wish = Wish.new(ctx, floor, row.found)
	now.memory = if past then Memory.new(ctx, floor, row, past) else nil
	ctx.Stage.World(place.world, 0.2)
	ctx.Stage.Listen({ body = if Mount then Mount:Size() else 0, dream = row.place })
	-- The bare tile is there when the eyes open; all else comes when she looks.
	local sx, sz = made.start.x, made.start.z
	floor:Step(0, { x = x + sx, z = z + sz, size = 0 })
	ctx.Cue:Publish("Opened", { floor = row.floor, place = row.place })
end

local function buttons(row: any)
	local list = {}
	local at = 1 -- the room they are at: the first one that is not done
	while row.done[at] and row.done[at + 1] ~= nil do
		at += 1
	end
	local here = now and now.key == row.id .. ":" .. row.floor and now.made.rooms[at]
	for _, sleeper in row.sleepers do
		if sleeper.user ~= ctx.Player.UserId and table.find(row.users, sleeper.user) then
			continue -- hers to call as long as she dreams
		end
		table.insert(list, {
			id = sleeper.id,
			line = sleeper.line,
			power = Lines.ById[sleeper.line].trick,
			calls = sleeper.calls,
			busy = row.power ~= false,
			helps = not here or Judge.helps(Lines.ById[sleeper.line].trick, here),
		})
	end
	rows(list)
end

local function sync(all: any)
	local row = mine(all)
	if not row then
		if now then
			lids:Shut(function()
				close()
				ctx.Cue:Publish("Closed")
			end)
			lids:Heavy(0)
		end
		if remove then
			for _, one in remove do
				one()
			end
			remove = nil
			ctx:Get("Hud"):Quiet("dream", false)
		end
		return
	end
	buttons(row)
	if not remove then
		local Hud = ctx:Get("Hud")
		if Hud then
			remove = {}
			Hud:Quiet("dream", true)
			Calls.put(Hud, "dream", remove, function()
				return Calls.build(ctx, rows, function(id)
					Dreams:Call(id)
				end)
			end)
			Calls.put(Hud, "wake", remove, function()
				return Calls.wake(Hud, function()
					Dreams:Wake()
				end)
			end)
		end
	end
	local key = row.id .. ":" .. row.floor
	if now and now.key == key then
		now.row = row
	elseif not now or now.coming ~= key then
		if now then
			now.coming = key
		end
		lids:Shut(function()
			local fresh = mine(ctx.Store:Get("global.Dreams.open"))
			if fresh then
				open(fresh)
				buttons(fresh)
			end
		end)
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

-- Before a door that is my size it opens by itself: knocking is walking on.
local function knock(x: number, z: number, size: number)
	local row = now.row
	if now.asked > ctx:Now() then
		return
	end
	for _, done in row.done do
		if not done then
			return
		end
	end
	local right, ahead = Make.inside(now.made.doors, x, z)
	if ahead < 66 or ahead > 96 then
		return
	end
	local door = Plan.DOORS[size + 1]
	if math.abs(right - door.at) < math.max(door.wide / 2, 6) + 3 then
		now.asked = ctx:Now() + ASK
		task.spawn(function()
			ctx.Net:Request("Reach", { dream = row.id, floor = row.floor + 1, door = size })
		end)
	end
end

-- Whoever was put down on this floor, by whomever: riding walks over it (shared/Ground:Friends).
local function friends()
	local Big, list, sign = ctx:Get("Big"), {}, ""
	for key, one in ctx.Store:Get("global.Friends.out") or {} do
		local x, z = one.x - now.x, one.z - now.z
		if math.abs(x) < Config.APART / 2 and math.abs(z) < Config.APART / 2 then
			local size = Big:Size(key)
			table.insert(list, { x = x, z = z, size = size })
			sign ..= string.format("%s %.1f %.1f %d;", key, x, z, size)
		end
	end
	if sign ~= now.friends then
		now.friends = sign
		now.ground:Friends(list)
	end
end

-- What the others who dream here tear and lean down is gone for me too.
local function others(dt: number, row: any)
	local Big, Mount = ctx:Get("Big"), ctx:Get("Mount")
	for _, user in row.users do
		local rider = ctx.Store:Get("global.Mount.riders.u" .. user)
		local seen = user ~= ctx.Player.UserId and rider and Mount:Seen(user)
		if seen then
			local them = { x = seen.at.X - now.x, z = seen.at.Z - now.z, size = Big:Size(rider.key) }
			now.live:Tears(them)
			now.body:Other(dt, user, them, row.power and row.power.id or nil)
		end
	end
end

local function step(dt: number)
	if not now then
		return
	end
	local row = now.row
	local seconds = math.max(ctx:Now() - row.began, 0)
	local x, y, z, size = Dreams:At()
	local tall = Config.BODY.high[size + 1]
	local Mount = ctx:Get("Mount")
	-- She lies in her bed again while the eyelids still close over the dream. For the dream she had fallen out of it, and it threw her
	-- a hundred studs into the air above her own house.
	if math.max(math.abs(x), math.abs(z)) > Config.APART / 2 then
		if not now.left and Mount and Mount.World then
			Mount:World(nil, "dream")
		end
		now.left = true
		return
	elseif now.left then -- the word that she is here came after the dream itself
		now.left = false
		if Mount and Mount.World then
			Mount:World(now.world, "dream")
		end
	end
	local pet = Mount and Mount:Body()
	local me = {
		x = x,
		y = y,
		z = z,
		size = size,
		tall = tall,
		at = Vector3.new(x + now.x, y, z + now.z),
		off = Vector3.new(now.x, 0, now.z),
		room = now.body.Room,
		still = now.body.Still,
		line = pet and pet.line,
		form = pet and pet.form,
	}
	now.floor:Step(dt, { x = x + now.x, z = z + now.z, size = size })
	now.live:Step(dt, seconds, row, me)
	now.live:Tears(me)
	friends()
	others(dt, row)
	local up = now.body:Step(dt, seconds, me, row.power and row.power.id or nil)
	if up and Mount and Mount.Fling then
		Mount:Fling(up)
		ctx.Stage.Sound:Play(if now.body.Tossed then "whoosh" else "jump", {})
	end
	now.trouble:Step(dt, seconds, me, now.body.Out)
	now.trouble:Lent(row.power or nil, ctx:Now(), me)
	now.wish:Step(dt, seconds, row, me)
	if now.memory then
		now.memory:Step(dt, me)
	end
	if now.sleeper:Step(dt, seconds, me.room) then
		now.live:Snore(1)
		ctx.Stage.Sound:Voice(row.sleepers[1].line, "snore", { body = 3 })
		ctx.Stage.Camera:Shake(0.08)
	end
	-- It has slept long enough: the eyelids of the world get light and heavy by turns.
	local late = math.clamp((ctx:Now() - row.ends + 10) / 10, 0, 1)
	lids:Heavy(late * (0.5 + 0.5 * math.sin(seconds * 1.6)))
	knock(x, z, size)
	now.world.aim = AIM[size + 1]
end

-- ─── What one can do ────────────────────────────────────────────────────────────────

local function ask(action: string, payload: any)
	task.spawn(function()
		local ok, why = ctx.Net:Request(action, payload)
		if not ok and type(why) == "string" then
			ctx.UI.Toast({ Text = why })
		end
	end)
end

function Dreams:Fall(ids: { string }, week: boolean?)
	ask("Begin", { ids = ids, week = week or nil })
end

function Dreams:Enter(id: string)
	ask("Enter", { dream = id })
end

function Dreams:Call(monster: string)
	if now then
		ask("Call", { dream = now.row.id, id = monster })
	end
end

function Dreams:Wake()
	ask("Wake", {})
end

function Dreams.Init(context)
	ctx = context
	ctx.Net:On("Act", function(act)
		if not now then
			return
		end
		now.live:Act(act)
		local at
		if act.user == ctx.Player.UserId then
			local x, y, z = Dreams:At()
			at = Vector3.new(x + now.x, y, z + now.z)
		end
		now.trouble:Act(act, at)
		if act.what == "wish" then
			local one = now.floor:Of("end")[1]
			if one then
				now.wish:True(one.home.Position)
			end
		elseif act.what == "remembered" and now.memory then
			now.memory:Known()
		elseif act.what == "note" then
			ctx.Stage.Sound:Note(act.size * 4, {})
		end
	end)
	ctx.Net:On("Morning", function(got)
		Calls.morning(ctx, got)
	end)
end

function Dreams.Start()
	lids = Lids.new(ctx)
	bed = Bed.new(ctx, {
		fall = function(ids, week)
			Dreams:Fall(ids, week)
		end,
		enter = function(id)
			Dreams:Enter(id)
		end,
	})
	ctx.Store:Watch("global.Dreams.open", function(all)
		sync(all)
		bed:Sync(all)
	end)
	ctx:OnStep(function(dt)
		bed:Step(dt, now ~= nil or mine(ctx.Store:Get("global.Dreams.open")) ~= nil)
	end, { name = "Bed", hz = 10 })
	-- Another size hears another music; in a dream riding leaves that to me.
	ctx.Cue:Subscribe("Mount.Popped", function(size)
		if now then
			ctx.Stage.Listen({ body = size, dream = now.row.place })
		end
	end)
	ctx:OnStep(step, { name = "Step" })
	ctx.Bin:Add(close)
end

return Dreams
