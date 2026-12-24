--[[
	Tug, client: one of those who go along sees something it has never done with me. It turns its head there, hops, calls, and a bubble says
	what it has in mind. At most once in five minutes, never while I am busy, and it is glad when I ride there.

		Tug.Init(ctx, shelf, places)        places = [task] = row of PLACES
		Tug.Soon(seconds)                   the next one so much later (a spec does not wait for a minute)
		Tug.Now() -> nil | { friend, task }     while the bubble stands
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Tasks.Config)
local Rule = require(ReplicatedStorage.Systems.Tasks.Tug)

local STAYS = 7 -- seconds of a bubble
local GLAD = 30 -- seconds in which riding there still makes it happy

local Tug = {}

local ctx: any
local shelf: any
local all: any
local rest = Rule.FIRST
local now: any = nil

function Tug.Now(): any
	return now
end

function Tug.Soon(seconds: number)
	rest = seconds
end

local function hide()
	if now and now.bubble then
		now.bubble()
		now.bubble = nil
		if now.body.model.Parent then
			now.body:LookAt(nil)
		end
	end
end

local function team(): { any }
	local Friends, list = ctx:Get("Friends"), {}
	local lead = shelf.Mount:Lead()
	for _, id in Friends:Team() do
		local monster, key = Friends:Get(id), Friends:Key(id)
		if monster then
			local one = { id = id, memories = monster.memories, line = monster.line, key = key }
			table.insert(list, if key == lead then 1 else #list + 1, one)
		end
	end
	return list
end

local function open(at: Vector3): { any }
	local list = {}
	for task, state in ctx.Store:Get("global.Tasks.open") or {} do
		local place = all[task]
		if place and not state.till then
			table.insert(list, {
				id = task,
				memory = Config.KINDS[place.kind].memory,
				far = math.sqrt((state.x - at.X) ^ 2 + (state.z - at.Z) ^ 2),
				x = state.x,
				z = state.z,
			})
		end
	end
	return list
end

local function start(friend: any, place: any)
	local body = if friend.key == shelf.Mount:Lead()
		then shelf.Mount:Body()
		else ctx:Get("Friends"):Body(friend.key)
	if not body then
		return
	end
	rest = Rule.REST
	local icon = Config.KINDS[all[place.id].kind].icon
	local head = Vector3.new(place.x, shelf.Ground(place.x, place.z) + 6, place.z)
	local UI = ctx.UI
	body:LookAt(head)
	body:Do("hop", {})
	shelf.Stage.Sound:Voice(friend.line, "asks", { at = body.model.PrimaryPart.Position })
	now = { friend = friend.id, task = place.id, body = body, x = place.x, z = place.z, age = 0 }
	now.bubble = UI.Mount(body.model.PrimaryPart, function()
		return UI.Bubble({
			At = body.model.PrimaryPart,
			Up = 2,
			Far = 400,
			Size = Vector2.new(60, 56),
			Children = UI.Icon(icon, { Size = 38 }),
		})
	end)
end

local function look(dt: number)
	local mount = shelf.Mount
	local at = mount:Place().Position
	rest -= dt
	if now then
		now.age += dt
		local far = math.sqrt((now.x - at.X) ^ 2 + (now.z - at.Z) ^ 2)
		if far < Rule.NEAR then
			if now.body.model.Parent then
				now.body:Do("hop", {})
				shelf.Stage.Fx:Burst("hearts", now.body.model.PrimaryPart.Position, { size = 0.8 })
			end
			hide()
			now = nil
		elseif now.age > STAYS and now.bubble then
			hide()
		elseif now.age > GLAD then
			now = nil
		end
	elseif rest <= 0 and mount:Lead() and not mount:Busy() and not ctx.Store:Get("session.Tasks.now") then
		local friend, place = Rule.pick(team(), open(at))
		if friend and place then
			start(friend, place)
		else
			rest = 5
		end
	end
end

function Tug.Init(context: any, itsShelf: any, places: any)
	ctx, shelf, all = context, itsShelf, places
	rest, now = Rule.FIRST, nil
	local wait = 0
	ctx:OnStep(function(dt: number)
		wait += dt
		if wait >= 0.5 then
			look(wait)
			wait = 0
		end
	end, { name = "Tug" })
	ctx.Bin:Add(function()
		hide()
		now = nil
	end)
end

return Tug
