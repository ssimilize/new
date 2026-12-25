--[[
	Tasks, client: what one sees of the shelf. Whatever is open and near is built, plays by itself, and offers its prompt.

	  Tasks:Now() -> nil | session.Tasks.now         Tasks:View(task) -> the thing that stands there, or nil
	  Tasks:Ask(task)      what a tap on its prompt does
	  Tasks:Dyed() -> { { id, land, x, z, coat } }    where a small weather hangs until the next sunrise (Dyed)
	  Tasks:Asleep(kind) -> boolean                  nobody has woken this kind for me yet (Sleep)

	A KIND is `new(shelf, place, state) -> view`, state = open[task]; its view has
	  Show(state)          the server has said something new        Step(dt)       every frame, stage time
	  Prompt() -> icon?    what a tap would do here now            Ask()          the tap; without it the shelf sends Begin
	  Oops(what)           a wrong body: it is funny               Feast(stars)   it is right, and I helped
	  Destroy()
	Its shelf: ctx Kit Life Stage; Now() Ground(x, z) Mount; Me = my user id; Size() my own; Begin(task) Act(task, what, n)
	The way out of whatever has her is the ribbon of the hud: it asks Leave by itself (Hud:Door)
	  Offer order: 30
	Cues: shared/Contract.luau
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Tasks.Config)
local Rules = require(ReplicatedStorage.Systems.Tasks.Rules)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local Boo = require(script.Boo)
local Dress = require(script.Dress)
local Dyed = require(script.Dyed)
local Flags = require(script.Flags)
local Hitch = require(script.Hitch)
local House = require(script.House)
local Sleep = require(script.Sleep)
local Slide = require(script.Slide)
local Tug = require(script.Tug)
local Wet = require(script.Wet)

local SEE, GONE = 420, 500 -- studs at which something is built, and taken away again
local NEAR, FAR = 150, 260 -- studs from the eye: nearer it moves in every frame, then in every third, then in every sixth
local BEHIND = 60 -- studs behind the eye: nobody sees it

local Tasks = {
	Name = "Tasks",
	Dependencies = { "Big", "Mount", "Land", "Hud", "Friends" },
	OptionalDependencies = { "Dew", "Caps", "Story", "Hills" },
}

local ctx: any
local shelf: any = {}
local kinds: { [string]: any } = {}
local places: { [string]: any } = {}
local views: { [string]: any } = {}
local naps: { [string]: any } = {} -- [task] = its sleep, as long as it sleeps for me
local lines: { [string]: any } = {} -- [task] = its line with three flags
local wet: { [string]: () -> () } = {} -- [task] = takes its dew away
local offers: { [string]: any } = {} -- [task] = { icon, stop }
local owed: { [string]: any } = {} -- [task] = { time, turn }: stage time a view has not been told yet
local ended: any = nil -- { kind, task, wait }: said a moment later, for the good news travels beside it
local won: string? = nil -- the task of the last "Solved"

function Tasks:Now(): any
	return ctx.Store:Get("session.Tasks.now") or nil
end

function Tasks:View(task: string): any
	return views[task]
end

function Tasks:Ask(task: string)
	local view = views[task]
	if naps[task] then
		naps[task]:Ask()
	elseif view and view.Ask then
		view:Ask()
	elseif view then
		shelf.Begin(task)
	end
end

function Tasks:Dyed(): { any }
	return Dyed.list()
end

function Tasks:Asleep(kind: string): boolean
	return Sleep.still(shelf, kind)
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
	local ok, why = ctx.Net:RequestOnce("Begin", { task = task })
	local now = Tasks:Now()
	-- children tap twice: whoever is in it already need not hear that it does not work
	if not ok and type(why) == "string" and why ~= "Busy" and not (now and now.task == task) then
		ctx.UI.Toast(why)
	end
end

-- Waits for the answer: a Step spawns it.
function shelf.Act(task: string, what: string, n: number?): boolean
	return (ctx.Net:Request("Act", { task = task, what = what, n = n }))
end

-- What is far or behind her back moves in fewer frames, with the time added up; what she plays in every one.
local function lazy(state: any, eye: CFrame): number
	local away = Vector3.new(state.x, eye.Y, state.z) - eye.Position
	local far = away.Magnitude
	if far > BEHIND and away:Dot(eye.LookVector) < -BEHIND / 2 or far > FAR then
		return 6
	end
	return if far > NEAR then 3 else 1
end

local function one(task: string, view: any, time: number)
	local nap = naps[task]
	if nap then
		local dream = nap:Step(time)
		if dream then
			time = dream
		else
			naps[task] = nil
		end
	end
	view:Step(time)
	if lines[task] then
		lines[task]:Step(time)
	end
end

-- One that fails stands still by itself; what lies beside it goes on.
local function play(dt: number)
	local broken: string? = nil
	local open = ctx.Store:Get("global.Tasks.open") or {}
	local eye, mine = workspace.CurrentCamera.CFrame, Tasks:Now()
	for task, view in views do
		local debt = owed[task]
		debt.time += dt
		debt.turn += 1
		if mine and mine.task == task or not open[task] or debt.turn >= lazy(open[task], eye) then
			local time = debt.time
			debt.time, debt.turn = 0, 0
			local ok, why = pcall(one, task, view, time)
			if not ok then
				broken = broken or `{task}: {why}`
			end
		end
	end
	if broken then
		error(broken, 0) -- the kernel says it once
	end
end

local function drop(task: string)
	if offers[task] then
		offers[task].stop()
		offers[task] = nil
	end
	if lines[task] then
		lines[task]:Destroy()
		lines[task] = nil
	end
	if naps[task] then
		naps[task]:Destroy()
		naps[task] = nil
	end
	if wet[task] then
		wet[task]()
		wet[task] = nil
	end
	views[task]:Destroy()
	views[task], owed[task] = nil, nil
end

-- It stands somewhere else today: what I still have of it goes, and is built anew when I come near.
local function follow(task: string, state: any)
	local place = places[task]
	if place and state.spot and place.spot ~= state.spot then
		if views[task] then
			drop(task)
		end
		Rules.move(place, state.spot)
	end
end

local function look()
	local at = shelf.Mount:Place().Position
	local open = ctx.Store:Get("global.Tasks.open") or {}
	for task, state in open do
		follow(task, state)
		local place, far = places[task], math.sqrt((state.x - at.X) ^ 2 + (state.z - at.Z) ^ 2)
		local view = views[task]
		if view and far > GONE then
			drop(task)
		elseif view and lines[task] and lines[task].pen ~= view.pen then
			lines[task]:Destroy()
			lines[task] = Flags.new(Dress.of(shelf, place.land), place, view)
		elseif not view and far < SEE and place and kinds[place.kind] then
			views[task] = kinds[place.kind].new(Dress.of(shelf, place.land), place, state)
			owed[task] = { time = 0, turn = 0 }
			wet[task] = Wet.hang(shelf, place, views[task], state) :: any
			lines[task] = Flags.new(Dress.of(shelf, place.land), place, views[task])
			if Sleep.still(shelf, place.kind) then
				naps[task] = Sleep.new(shelf, place, views[task], state)
			end
		end
	end
end

local function prompts()
	for task, view in views do
		local icon = view.Prompt and view:Prompt() or nil
		if naps[task] then
			icon = if not naps[task].off and naps[task]:May() then "moon" else nil
		end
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
		local module = script.Kinds:FindFirstChild(row.view or row.module)
		kinds[id] = module and require(module)
	end
	for _, place in Rules.places() do
		places[place.id] = place
	end

	ctx.Store:Watch("global.Tasks.open", function(open)
		for task, state in open or {} do
			follow(task, state)
		end
		local broken: string? = nil
		for task, view in views do
			if open and open[task] then
				local ok, why = pcall(view.Show, view, open[task])
				if not ok then
					broken = broken or `{task}: {why}`
				end
			end
		end
		if broken then
			error(broken, 0)
		end
	end)
	ctx.Store:Watch("profile.Caps", function()
		for task, nap in naps do
			if not Sleep.still(shelf, places[task].kind) then
				nap:Wake()
			end
		end
	end)
	local mine: any = false
	ctx.Store:Watch("session.Tasks.now", function(now)
		if now and not mine then
			ctx.Cue:Publish("Began", now.kind)
		elseif mine and not now then
			ended = { kind = mine.kind, task = mine.task, wait = 0.25 }
		end
		if now and not mine then
			won = nil
		end
		mine = now
	end)
	ctx.Net:On("Oops", function(news)
		-- nothing has happened for long: soon she stands outside again; or she has ridden off, and it goes on without her
		if news.what == "yawn" or news.what == "away" then
			local body = shelf.Mount:Body()
			if body then
				body:Do(if news.what == "yawn" then "yawn" else "shake", {})
			end
			ctx.Stage.Sound:Play(if news.what == "yawn" then "yawn" else "whoosh")
			return
		end
		if news.what == "asleep" then
			if naps[news.task] then
				naps[news.task]:Snore()
			end
		elseif views[news.task] and views[news.task].Oops then
			views[news.task]:Oops(news.what)
		end
	end)
	ctx.Net:On("Solved", function(news)
		won = news.task
		if views[news.task] and views[news.task].Feast then
			views[news.task]:Feast(news.stars)
		end
		if lines[news.task] and news.flags and news.flags.new > 0 then
			lines[news.task]:Won(news.flags.new)
		end
	end)

	Boo.Init(ctx, shelf)
	Hitch.Init(ctx, shelf)
	Tug.Init(ctx, shelf, places)
	House.Init(ctx, shelf)
	Slide.Init(ctx, shelf, places)
	Dyed.Init(ctx, shelf, places)
	local wait = 0
	ctx:OnStep(function(real: number)
		wait -= real
		if wait <= 0 then
			wait = 0.4
			look()
			prompts()
		end
		if ended then
			ended.wait -= real
			if ended.wait <= 0 then
				local state = ctx.Store:Get("global.Tasks.open." .. ended.task)
				local solved = won == ended.task or state ~= nil and state.till ~= false
				ctx.Cue:Publish("Ended", ended.kind, solved)
				ended = nil
			end
		end
		play(real * ctx.Stage.Time())
	end, { name = "Shelf" })
	ctx.Bin:Add(function()
		for task in views do
			drop(task)
		end
	end)
end

return Tasks
