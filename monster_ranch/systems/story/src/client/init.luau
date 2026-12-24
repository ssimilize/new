--[[
	Story, client: the first minute as one plays it, the gold trail, the hand that shows the first tap, and what Baron Most did
	to a land as this player sees it. Get it with ctx:Get("Story"). Cues: shared/Contract.luau.

	  Minute   the ride on Big Mama and the thief      Trail   the lost gold, a path to the bridge
	  Hop      the bale, the ring and the puddle on that path
	  Skip     for those who know the film
	  Washing  the mill and the biggest underpants of the world, put right by hand
	  Bloom    the hearts of a land: ten beds of flowers on the dog
	  Print    the footprint in the lake
	  Treads   the others: Pond (Jelly), Pool (Plush), Tub (Foil), Puddle (Clay). Giant = whoever they belong to
	  Spark    the light on her shoulder: it flies ahead a little when nothing happens (where to: shared/Pull)
	  Lambs    the same for Fluff: twelve sheep as small as snowflakes
	  Lion     the same for Painted: a lion who is still a pencil drawing      Gust = the whole land feels it
	  Seam     the same for Plush: a cat, her ball and a hole that has to be sewn    Bits = ropes, things by name
	  Bay      the same for Jelly: a whale without a sea, a bath duck as tall as a hill, and a bathtub
	  Eye      the last film of the first evening: event Film { id = "eye" }

	API
	  Story:Step() -> string                    the first step that has not happened, or "done"
	  Story:Did(step) -> boolean
	  Story:Hearts(land) -> 0..10               Story:Sewn(land, piece) -> boolean      (content/Hearts)
	  Story:Needed(land) -> 6..10               so many hearts until its Hill may be called
	  Story:Land(land) -> { step, done }        how far the story of a land is for me
	  Story:Hour() -> 0..24 | nil               the first evening's own time of day, on this screen; nil = the clock of the world
	  Story:Opening() -> boolean                the film waits under the cover of the start
	  Story:Film() -> phase, seconds | nil      the first minute is running, and since when it is in this phase
	  Story:Reel() -> Minute | nil              the film itself, for specs that look at its pictures
	  Story:Mill() -> mill                      the mill and the washing of Toon (Minute/Mill): their size is mine alone
	Cues   Minute (phase | false)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Hearts = require(ReplicatedStorage.Content.Hearts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Pull = require(ReplicatedStorage.Systems.Story.Pull)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Mill = require(script.Minute.Mill)
local Bay = require(script.Bay)
local Bloom = require(script.Bloom)
local Eye = require(script.Eye)
local Lambs = require(script.Lambs)
local Lion = require(script.Lion)
local Minute = require(script.Minute)
local Thing = require(script.Minute.Thing)
local Pea = require(script.Pea)
local Plate = require(script.Plate)
local Pond = require(script.Pond)
local Pool = require(script.Pool)
local Puddle = require(script.Puddle)
local Print = require(script.Print)
local Seam = require(script.Seam)
local Skip = require(script.Skip)
local Spark = require(script.Spark)
local Hop = require(script.Hop)
local Trail = require(script.Trail)
local Treads = require(script.Treads)
local Tub = require(script.Tub)
local Washing = require(script.Washing)

local Story = {
	Name = "Story",
	Dependencies = { "Land" },
	OptionalDependencies = { "Big", "Mount", "Hud", "Hero", "Ring", "Home", "Powers", "Hills", "Tasks" },
}

local ctx: any
local folder: any
local blooms: { [string]: any } = {}
local minute: any, skip: any, trail: any, hop: any, mill: any, washing: any, footprint: any, spark: any, lambs: any, lion: any, seam: any, bay: any
local photo = false -- one was taken since she came
local treads: { [string]: any } = {} -- [land] = the footprint one has to do something at
local eye: any = nil -- the hill under the ranch is looking
local idle = 0 -- seconds since the last step of the story
local now = "" -- the step it counts for
local handing = 0 -- seconds since the film was over for the player, until the real ones stand there

local function save(path: string): any
	return ctx.Store:Get("profile.Story" .. path)
end

function Story:Did(step: string): boolean
	return save(".seen." .. step) == true
end

function Story:Step(): string
	return Rules.next(save(".seen") or {})
end

function Story:Hearts(land: string): number
	return Hearts.count(save(".sewn." .. land) or 0)
end

function Story:Needed(land: string): number
	return Rules.needed(save(".enough") or {}, land)
end

function Story:Sewn(land: string, piece: string): boolean
	for _, row in Hearts.Silver do
		if row.id == piece then
			return Hearts.has(save(".silver." .. land) or 0, piece)
		end
	end
	return Hearts.has(save(".sewn." .. land) or 0, piece)
end

function Story:Land(land: string): any
	return save(".lands." .. land) or { step = 0, done = {} }
end

-- The first evening begins in the morning light, whatever hour the world has, and its first night falls when she walks home. After that
-- its clock runs on until the world's has the same hour, so nothing jumps; whoever comes back another day has the world's at once.
local own: number? = nil -- when it began
local met = false
function Story:Hour(): number?
	own = own or ctx.Store:Get("profile.Story.began")
	if met or type(own) ~= "number" then
		return nil
	end
	local time = ctx:Now()
	local minutes = (time - own) / 60
	local hour = Rules.hour(minutes)
	if Story:Did("eye") and minutes > Rules.NIGHT then
		local world = time % Lands.DAY / Lands.DAY * 24
		met = math.abs((world - hour + 12) % 24 - 12) < 0.15
	end
	return hour
end

-- The film waits under the cover of the start until its first picture is complete; then it opens the cover itself.
function Story:Opening(): boolean
	return minute ~= nil and not minute.open
end

function Story:Film(): (string?, number?)
	if minute and not minute.told then
		return minute.Phase, minute.time
	end
	return nil
end

function Story:Reel(): any
	return minute
end

function Story:Mill(): any
	return mill
end

-- ─── The first minute ────────────────────────────────────────────────────────────────

-- The server is told until it has heard it; the player does not wait for that.
local function seen(step: string)
	task.spawn(function()
		for _ = 1, 5 do
			if Story:Did(step) or ctx.Net:Request("Seen", { step = step }) then
				return
			end
			task.wait(2)
		end
	end)
end

local function begin()
	minute = Minute.new(ctx, folder, mill, function()
		handing = 0.001
		seen("mama")
		if skip then
			skip:Destroy()
			skip = nil
		end
	end)
	minute.Dropped = function(n: number, ground: Vector3)
		trail:Lay(n, ground)
	end
	minute.Lost = function(name: string)
		hop:Lay(name)
	end
	skip = Skip.new(ctx, function()
		minute:Skip()
	end)
end

-- The film's rider and kitten stay until the real ones are there; after three seconds they go all the same.
local function hand(dt: number)
	handing += dt
	local Mount = ctx:Get("Mount")
	local there = Story:Did("mama")
		and (not Mount or not ctx.Store:Get("session.Mount.busy") and Mount:Body() ~= nil)
	if there and handing > 0.3 or handing > 3 then
		minute:Handover()
		handing = 0
	end
end

-- The hill under her ranch: only when she is there and has her hands free; else the server says it again in a minute.
local function look()
	local Home, Mount = ctx:Get("Home"), ctx:Get("Mount")
	local yard = Home and Home:Yard()
	local place = yard and yard.extras and yard.extras.place
	local piece = place and place.pieces and place.pieces.eye
	if eye or minute or not piece or Mount and Mount:Busy() or Home:Placing() then
		return
	end
	eye = Eye.new(ctx, {
		At = piece.At,
		Look = function(seconds: number)
			place:Look(seconds)
		end,
	}, function()
		spark:Glow()
	end, function()
		seen("eye")
	end)
end

-- ─── What pulls ──────────────────────────────────────────────────────────────────────

local function feet(): (Vector3?, number)
	local Mount = ctx:Get("Mount")
	if Mount and Mount:Body() then
		return Mount:Place().Position, Mount:Seen(ctx.Player.UserId).tall
	end
	local character = ctx.Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root and root.Position - Vector3.new(0, 3, 0), 5
end

-- What a finger of light shows (Hud:Finger): one thing at a time, and it hides itself while anything moves. "drag" = how to
-- steer, "size" = a silhouette, "light" = the light that whirls nearest.
local shows, takeBack = nil :: string?, nil :: (() -> ())?
local function point(kind: string?, size: number?)
	local what = if kind then kind .. (size or "") else nil
	if what == shows then
		return
	end
	shows = what
	if takeBack then
		takeBack()
		takeBack = nil
	end
	local Hud = ctx:Get("Hud")
	if not kind or not Hud then
		return
	elseif kind == "drag" then
		takeBack = Hud:Finger("drag")
	elseif kind == "size" then
		takeBack = Hud:Finger("tap", size)
	else
		takeBack = Hud:Finger("tap", function()
			local _, at = nil, nil
			if minute then
				_, at = minute:Hint()
			end
			local seen = at and Workspace.CurrentCamera:WorldToScreenPoint(at)
			return if seen and seen.Z > 0 then Vector2.new(seen.X, seen.Y) else nil
		end)
	end
end

local stood, led = 0, 0 -- seconds she has stood still; since the light last flew ahead

-- The state shared/Pull asks for, as this player's own machine knows it.
local function where(at: Vector3): any
	local Store = ctx.Store
	local Hills = ctx:Get("Hills")
	local old = Hills and Hills:Where()
	local id, home = Store:Get("session.Home.site"), nil
	for _, site in Lands.SITES do
		if site.id == id then
			home = site
		end
	end
	return Pull.where({
		seen = save(".seen") or {},
		hearts = Story:Hearts("toon"),
		step = Story:Land("toon").step,
		print = save(".prints.toon") == true,
		at = { x = at.X, z = at.Z },
		open = Store:Get("global.Tasks.open"),
		paid = Store:Get("profile.Tasks.done"),
		day = math.floor(ctx:Now() / Lands.DAY),
		site = home,
		hill = old and { x = old.X, z = old.Z },
	})
end

-- She stands about, or nothing has come of anything for a while: the light on her shoulder gets up and looks ahead.
local function lead(dt: number, free: boolean, row: any, at: Vector3?)
	local Mount = ctx:Get("Mount")
	local calm = free and at ~= nil and not ctx.Store:Get("session.Tasks.now") and not ctx.Router:Current()
	if not calm then
		stood, led = 0, math.min(led, Config.LEAD.again / 2)
		return
	end
	local still = Mount and Mount.Seen and (Mount:Seen(ctx.Player.UserId) or {}).speed or 0
	stood = if still < 3 then stood + dt else 0
	led += dt
	if
		led < Config.LEAD.again
		or stood < Config.LEAD.stands and idle < math.max(row and row.help or 60, 8)
	then
		return
	end
	local next = where(at :: Vector3)
	if next and (next.x - (at :: Vector3).X) ^ 2 + (next.z - (at :: Vector3).Z) ^ 2 > 30 ^ 2 then
		if spark:Lead(next.x, next.z) then
			led = 0
			ctx.Cue:Publish("Lead", next)
		end
	else
		led = Config.LEAD.again - 4 -- she stands before it, or there is nothing: ask again soon
	end
end

local function pull(dt: number)
	local step = Story:Step()
	if step ~= now then
		now, idle = step, 0
	end
	local Ring = ctx:Get("Ring")
	local Mount = ctx:Get("Mount")
	local free = not minute and not (Mount and Mount:Busy()) and not (Ring and Ring:Fight())
	if free then
		idle += dt
	end
	local row = Config.ById[step]
	if minute and not minute.told then
		local kind = minute:Hint()
		point(kind, if kind == "size" then 0 else nil)
	elseif step == "horse" and free and idle > row.help then
		point("size", 1)
	else
		point(nil)
	end

	-- The gold lies there until the one on the bridge has come along.
	if Story:Did("mama") and not Story:Did("friend") then
		if trail:Left() == 0 and trail.got == 0 and not minute then
			trail:All()
			hop:All()
		end
	elseif Story:Did("friend") and not hop.gone then
		trail:Destroy()
		hop:Destroy()
	end
	local at, tall = feet()
	if at and not Story:Film() then
		trail:Step(dt, at, tall)
		if not hop.gone then
			hop:Step(dt, if Mount then Mount:Seen(ctx.Player.UserId) else nil)
		end
	end
	lead(dt, free and not eye, row, at)
	spark:Step(dt, at, tall)
end

local function step(dt: number)
	if not mill then
		return
	end
	if minute then
		minute:Step(dt)
		local phase = if minute.told then false else minute.Phase
		if phase ~= minute.said then
			minute.said = phase
			ctx.Cue:Publish("Minute", phase)
		end
		if skip then
			skip:Step(dt)
		end
		if handing > 0 then
			hand(dt)
		end
		if minute:Over() then
			minute:Destroy()
			minute = nil
		end
	end
	if eye and eye:Step(dt) then
		eye:Destroy()
		eye = nil
	end
	local at, tall = feet()
	-- From another land nobody sees whether it turns.
	local camera = Workspace.CurrentCamera
	local lens = if camera then camera.CFrame.Position else Vector3.zero
	if math.max(math.abs(lens.X), math.abs(lens.Z)) < 1400 then
		washing:Step(dt, minute ~= nil, at, tall)
		mill:Step(dt)
		footprint:Step(dt, at)
	end
	for land, bloom in blooms do
		local middle = Lands.ById[land]
		if math.max(math.abs(lens.X - middle.x), math.abs(lens.Z - middle.z)) < 1400 then
			bloom:Step(dt, at)
		end
	end
	local Clock = ctx:Get("Land")
	if lambs then
		lambs:Step(dt, at, tall, if Clock.Hour then Clock:Hour() else 12)
	end
	for _, tale in { lion or false, seam or false, bay or false } do
		if tale then
			tale:Step(dt, at)
		end
	end
	local Mount = ctx:Get("Mount")
	for _, one in treads do
		one:Step(dt, at, if Mount then Mount:Size() else 0)
	end
	pull(dt)
end

local function shelf(name: string): any
	local own = Instance.new("Folder")
	own.Name = name
	own.Parent = folder
	return own
end

function Story.Init(context)
	ctx = context
end

function Story.Start()
	folder = ctx.Bin:Add(Instance.new("Folder"))
	folder.Name = "Story"
	folder.Parent = Workspace
	Thing.Light = function(size: number): any
		local Big = ctx:Get("Big")
		return Big and Big.Glow and Big:Glow(size)
	end
	trail, hop = Trail.new(ctx, folder), Hop.new(ctx, folder)
	spark = Spark.new(ctx, shelf("Spark"))
	ctx:OnStep(step, { name = "Story" })
	local Big = ctx:Get("Big")
	if Big then
		Big:OnTap("story", function(size)
			return minute ~= nil and minute:Tap(size)
		end)
	end
	ctx.Net:On("Film", function(what)
		if what.id == "eye" and mill then
			look()
		end
	end)
	-- The first photo is a memory of the whole team; the server knows whether it was the first.
	ctx.Cue:Subscribe("Hud.Photo", function()
		if Story:Did("mama") and not photo then
			photo = ctx.Net:Request("Photo") == true
		end
	end)
	ctx.Net:On("Paint", function(what)
		if lion then
			lion:Paint(what)
		end
	end)
	ctx.Net:On("Thread", function(what)
		if seam then
			seam:Thread(what)
		end
	end)
	ctx.Net:On("Sea", function(what)
		if bay then
			bay:Sea(what)
		end
	end)
	ctx.Net:On("Tread", function(what)
		if treads[what.land] then
			treads[what.land]:Down(what.down)
		end
	end)
	ctx.Store:WhenReady(function()
		mill = Mill.new(ctx, folder)
		washing = Washing.new(ctx, shelf("Washing"), mill, Story)
		for land in Config.BEDS do
			if Lands.open(land) then
				blooms[land] = Bloom.new(ctx, shelf("Hearts_" .. land), land, function()
					return Rules.full(save(".sewn." .. land))
				end, function(n: number)
					return Hearts.has(save(".silver." .. land) or 0, Hearts.Silver[n].id)
				end)
			end
		end
		footprint = Print.new(ctx, shelf("Print"), Story, function()
			return Story:Hearts("toon")
		end, spark)
		-- A land that is still folded up has no story yet.
		local function tale(land: string, name: string, Tale: any): any
			return if Lands.open(land) then Tale.new(ctx, shelf(name), Story, spark) else nil
		end
		lambs, lion = tale("fluff", "Lambs", Lambs), tale("painted", "Lion", Lion)
		seam, bay = tale("plush", "Seam", Seam), tale("jelly", "Bay", Bay)
		for land, Show in
			{ jelly = Pond, plush = Pool, foil = Tub, clay = Puddle, painted = Plate, fluff = Pea }
		do
			if Lands.open(land) then
				treads[land] = Treads.new(ctx, shelf("Print_" .. land), land, function()
					return Story:Hearts(land)
				end, Show, spark)
			end
		end
		if not Story:Did("mama") then
			begin()
		end
	end)
	ctx.Bin:Add(function()
		if minute then
			minute:Destroy()
		end
		if skip then
			skip:Destroy()
		end
		if eye then
			eye:Destroy()
		end
		point(nil)
		trail:Destroy()
		if not hop.gone then
			hop:Destroy()
		end
		if mill then
			washing:Destroy()
			for _, bloom in blooms do
				bloom:Destroy()
			end
			footprint:Destroy()
			for _, tale in { lambs or false, lion or false, seam or false, bay or false } do
				if tale then
					tale:Destroy()
				end
			end
			for _, one in treads do
				one:Destroy()
			end
			spark:Destroy()
			mill:Destroy()
		end
	end)
end

return Story
