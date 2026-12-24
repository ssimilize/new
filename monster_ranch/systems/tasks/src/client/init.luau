--[[
	Tasks, client: what one sees of the shelf. Whatever is open and near is built, plays by itself, and offers its prompt.

	  Tasks:Now() -> nil | session.Tasks.now         Tasks:View(task) -> the thing that stands there, or nil
	  Tasks:Ask(task)      what a tap on its prompt does

	A KIND is `new(shelf, place, state) -> view`, state = open[task]; its view has
	  Show(state)          the server has said something new        Step(dt)       every frame, stage time
	  Prompt() -> icon?    what a tap would do here now            Ask()          the tap; without it the shelf sends Begin
	  Oops(what)           a wrong body: it is funny               Feast(stars)   it is right, and I helped
	  Destroy()
	Its shelf: ctx Kit Life Stage; Now() Ground(x, z) Mount; Me = my user id; Size() my own; Begin(task) Act(task, what, n) Leave()
	  Offer order: 30
	Cues: shared/Contract.luau
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Tasks.Config)
local Rules = require(ReplicatedStorage.Systems.Tasks.Rules)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local Boo = require(script.Boo)
local Dress = require(script.Dress)
local Tug = require(script.Tug)
local Wet = require(script.Wet)

local SEE, GONE = 420, 500 -- studs at which something is built, and taken away again

local Tasks = {
	Name = "Tasks",
	Dependencies = { "Big", "Mount", "Land", "Hud", "Friends" },
	OptionalDependencies = { "Dew" },
}

local ctx: any
local shelf: any = {}
local kinds: { [string]: any } = {}
local places: { [string]: any } = {}
local views: { [string]: any } = {}
local wet: { [string]: () -> () } = {} -- [task] = takes its dew away
local offers: { [string]: any } = {} -- [task] = { icon, stop }

function Tasks:Now(): any
	return ctx.Store:Get("session.Tasks.now") or nil
end

function Tasks:View(task: string): any
	return views[task]
end

function Tasks:Ask(task: string)
	local view = views[task]
	if view and view.Ask then
		view:Ask()
	elseif view then
		shelf.Begin(task)
	end
end

function shelf.Now(): number
	return ctx:Now()
end

function shelf.Ground(x: number, z: number): number
	return Ground.Height(x, z)
end

function shelf.Size(): number
	return shelf.Mount:Size()
end

function shelf.Begin(task: string)
	ctx.Net:Request("Begin", { task = task })
end

function shelf.Act(task: string, what: string, n: number?)
	ctx.Net:Request("Act", { task = task, what = what, n = n })
end

function shelf.Leave()
	ctx.Net:Request("Leave")
end

local function drop(task: string)
	if offers[task] then
		offers[task].stop()
		offers[task] = nil
	end
	if wet[task] then
		wet[task]()
		wet[task] = nil
	end
	views[task]:Destroy()
	views[task] = nil
end

local function look()
	local at = shelf.Mount:Place().Position
	local open = ctx.Store:Get("global.Tasks.open") or {}
	for task, state in open do
		local place, far = places[task], math.sqrt((state.x - at.X) ^ 2 + (state.z - at.Z) ^ 2)
		local view = views[task]
		if view and far > GONE then
			drop(task)
		elseif not view and far < SEE and place and kinds[place.kind] then
			views[task] = kinds[place.kind].new(Dress.of(shelf, place.land), place, state)
			wet[task] = Wet.hang(shelf, place, views[task], state) :: any
		end
	end
end

local function prompts()
	for task, view in views do
		local icon = view.Prompt and view:Prompt() or nil
		local offer = offers[task]
		if offer and offer.icon ~= icon then
			offer.stop()
			offers[task] = nil
		end
		if icon and not offers[task] then
			local place = places[task]
			offers[task] = {
				icon = icon,
				stop = ctx:Get("Hud"):Offer("task_" .. task, {
					icon = icon,
					x = place.x,
					z = place.z,
					reach = Config.NEAR + (place.wide or 0) / 2,
					order = 30,
					fn = function()
						Tasks:Ask(task)
					end,
				}),
			}
		end
	end
end

function Tasks.Init(context)
	ctx = context
	shelf.ctx, shelf.Kit, shelf.Life, shelf.Stage = ctx, ctx.World.Kit, ctx.World.Life, ctx.Stage
	shelf.Mount, shelf.Me = ctx:Get("Mount"), ctx.Player.UserId
	for id, row in Config.KINDS do
		local module = script.Kinds:FindFirstChild(row.module)
		kinds[id] = module and require(module)
	end
	for _, place in Rules.places() do
		places[place.id] = place
	end

	ctx.Store:Watch("global.Tasks.open", function(open)
		for task, view in views do
			if open and open[task] then
				view:Show(open[task])
			end
		end
	end)
	local mine: any = false
	ctx.Store:Watch("session.Tasks.now", function(now)
		if now and not mine then
			ctx.Cue:Publish("Began", now.kind)
		elseif mine and not now then
			local state = ctx.Store:Get("global.Tasks.open." .. mine.task)
			ctx.Cue:Publish("Ended", mine.kind, state ~= nil and state.till ~= false)
		end
		mine = now
	end)
	ctx.Net:On("Oops", function(news)
		if views[news.task] and views[news.task].Oops then
			views[news.task]:Oops(news.what)
		end
	end)
	ctx.Net:On("Solved", function(news)
		if views[news.task] and views[news.task].Feast then
			views[news.task]:Feast(news.stars)
		end
	end)

	Boo.Init(ctx, shelf)
	Tug.Init(ctx, shelf, places)
	local wait = 0
	ctx:OnStep(function(real: number)
		wait -= real
		if wait <= 0 then
			wait = 0.4
			look()
			prompts()
		end
		local dt = real * ctx.Stage.Time()
		for _, view in views do
			view:Step(dt)
		end
	end, { name = "Shelf" })
	ctx.Bin:Add(function()
		for task in views do
			drop(task)
		end
	end)
end

return Tasks
