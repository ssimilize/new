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
	  Spark    the light on her shoulder: it flies ahead a little when nothing happens
	  Path     the beginning in words: one line, what comes now (shared/First)
	  Guide    where to (shared/Pull, shared/Lead), and what it does when she has followed: it stands there, shows, and thanks her
	  Lambs    the same for Fluff: twelve sheep as small as snowflakes
	  Lion     the same for Painted: a lion who is still a pencil drawing      Gust = the whole land feels it
	  Seam     the same for Plush: a cat, her ball and a hole that has to be sewn    Bits = ropes, things by name
	  Bay      the same for Jelly: a whale without a sea, a bath duck as tall as a hill, and a bathtub
	  Whale    what stays of it: she is a tunnel with twelve ribs     Swing = a rope that stays (Toon, Plush)
	  Pour     all her light into the first new friend, and Mama onto its head
	  Eye      the last film of the first evening: event Film { id = "eye" }

	API
	  Story:Step() -> string                    the first step that has not happened, or "done"
	  Story:Did(step) -> boolean
	  Story:Hearts(land) -> 0..10               Story:Sewn(land, piece) -> boolean      (content/Hearts)
	  Story:Needed(land) -> 6..10               so many hearts until its Hill may be called
	  Story:Cord(land) -> 0..1                  how far the ten threads have grown to where its cord hangs (Hills): 0 until the tenth
	                                            bed blooms, three seconds later 1
	  Story:Land(land) -> { step, done }        how far the story of a land is for me
	  Story:Hour() -> 0..24 | nil               the first evening's own time of day, on this screen; nil = the clock of the world
	  Story:Opening() -> boolean                the film waits under the cover of the start
	  Story:Film() -> phase, seconds | nil      the first minute is running, and since when it is in this phase
	  Story:Lead(x, z, y?) -> boolean           the light on her shoulder flies ahead to there, once; false = it is busy
	  Story:Skip()                              puts the film away, as a finger on "I know this" does; test scenes begin after it
	  Story:Reel() -> Minute | nil              the film itself, for specs that look at its pictures
	  Story:Path() -> Path                      the line that says what comes now, for specs
	  Story:Guide() -> Guide                    whoever leads the light on her shoulder, for specs
	  Story:Mill() -> mill                      the mill and the washing of Toon (Minute/Mill): their size is mine alone
	Cues   Minute (phase | false)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Hearts = require(ReplicatedStorage.Content.Hearts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local First = require(ReplicatedStorage.Systems.Story.First)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Mill = require(script.Minute.Mill)
local Bay = require(script.Bay)
local Bloom = require(script.Bloom)
local Eye = require(script.Eye)
local Guide = require(script.Guide)
local Lambs = require(script.Lambs)
local Lion = require(script.Lion)
local Minute = require(script.Minute)
local Thing = require(script.Minute.Thing)
local Path = require(script.Path)
local Pea = require(script.Pea)
local Plate = require(script.Plate)
local Pond = require(script.Pond)
local Pool = require(script.Pool)
local Pour = require(script.Pour)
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
	OptionalDependencies = {
		"Big",
		"Mount",
		"Hud",
		"Hero",
		"Ring",
		"Home",
		"Powers",
		"Hills",
		"Tasks",
		"Clouds",
	},
}

local ctx: any
local folder: any
local blooms: { [string]: any } = {}
local minute: any, skip: any, trail: any, hop: any, mill: any, washing: any, footprint: any, spark: any, guide: any, path: any, lambs: any, lion: any, seam: any, bay: any
local built = false -- all that stands in the lands is there
local photo = false -- one was taken since she came
local treads: { [string]: any } = {} -- [land] = the footprint one has to do something at
local stands: { [string]: { any } } = {} -- [land] = its hearts, its story and its footprint: stepped together
local eye: any = nil -- the hill under the ranch is looking
local idle = 0 -- seconds since the last step of the story
local now = "" -- the step it counts for
local handing = 0 -- seconds since the film was over for the player, until the real ones stand there
local WAITS = 15 -- so many at most
local FAILS = 0.75 -- seconds of nothing but failing steps after which the film is given up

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

function Story:Cord(land: string): number
	local bloom = blooms[land]
	return if bloom then bloom.cord else 0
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
-- Minutes she has played, as long as it is her first evening; after it as many as anybody asks for.
function Story:Minutes(): number
	own = own or ctx.Store:Get("profile.Story.began")
	return if type(own) == "number" then (ctx:Now() - own) / 60 else math.huge
end

function Story:Hour(): number?
	local minutes, time = Story:Minutes(), ctx:Now()
	if met or minutes == math.huge then
		return nil
	end
	local hour = Rules.hour(minutes)
	if Story:Did("eye") and minutes > Rules.NIGHT then
		local world = time % Lands.DAY / Lands.DAY * 24
		met = math.abs((world - hour + 12) % 24 - 12) < 0.15
	end
	return hour
end

-- The film waits under the cover of the start until its first picture is complete; then it opens the cover itself. As long as nobody
-- has looked whether she has had it already, it may begin: true as well.
local looked = false
function Story:Opening(): boolean
	return not looked or minute ~= nil and not minute.open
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

function Story:Guide(): any
	return guide
end

function Story:Path(): any
	return path
end

function Story:Mill(): any
	return mill
end

-- ─── The first minute ────────────────────────────────────────────────────────────────

-- The server is told until it has heard it.
local function seen(step: string)
	task.spawn(function()
		local pause = 2
		while folder.Parent and not Story:Did(step) and not ctx.Net:Request("Seen", { step = step }) do
			task.wait(pause)
			pause = math.min(pause * 1.5, 15)
		end
	end)
end

-- Something in the film is broken. It is put away as far as that goes, and she gets her hands back: a lost picture is a pity, lost
-- hands are the end of the game.
local broken = 0 -- seconds in which each of its steps has failed
local function broke(why: any)
	warn("[Story] the first minute broke: " .. tostring(why))
	broken = 0
	if minute then
		minute:Break()
		minute = nil
	else
		local Mount, Hud = ctx:Get("Mount"), ctx:Get("Hud")
		if Mount then
			Mount:Give("film")
		end
		if Hud then
			Hud:Quiet("film", false)
		end
	end
	if skip then
		skip:Destroy()
		skip = nil
	end
	handing = 0
	seen("mama")
end

function Story:Lead(x: number, z: number, y: number?): boolean
	return guide ~= nil and guide:Lead(x, z, y)
end

function Story:Skip()
	if minute and not minute.told then
		local fine, why = pcall(minute.Skip, minute)
		if not fine then
			broke(why)
		end
	end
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
		Story:Skip()
	end)
	-- Who walks about where she sneezes and one steers for oneself gets a body now, while the eye is far away in the north.
	local Wild = ctx:Get("Wild")
	if Wild and Wild.Soon then
		Wild:Soon(Config.BARON.x, Config.BARON.z, 120)
	end
end

-- The film's rider and kitten, and with them its last picture, stay until the server has let her go and the real ones are there: before
-- that nothing would answer her thumb.
local function hand(dt: number)
	handing += dt
	local Mount = ctx:Get("Mount")
	local there = Story:Did("mama")
		and (not Mount or not ctx.Store:Get("session.Mount.busy") and Mount:Body() ~= nil)
	if there and handing > 0.3 or handing > WAITS then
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
		wide = piece.WIDE,
		Look = function(seconds: number, face: string?)
			place:Look(seconds, face)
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
local function point(kind: string?, size: any?, name: string?)
	local what = if kind then kind .. (name or size or "") else nil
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
	elseif kind == "size" or kind == "spot" then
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

-- Friends has to know how a small one sits on a large one's head; before that there is nothing to see.
local pour: any = nil
local function sentence(dt: number, free: boolean, at: Vector3?)
	local Friends = ctx:Get("Friends")
	if
		pour == nil
		and ctx.Store:Get("session.Story.pour") == true -- the one on the bridge has just come along
		and not Story:Did("hole")
		and not save(".poured")
		and Friends
		and Friends.Perch
	then
		pour = Pour.new(ctx, function() end)
	end
	if pour and pour:Step(dt, free, at) then
		pour:Destroy()
		pour = false -- once
	end
end

-- How far that is, from the moment the friend has come along: nothing else is said or shown meanwhile.
local function pouring(): string | false
	if pour then
		return pour.phase
	end
	local waits = pour == nil and ctx.Store:Get("session.Story.pour") == true
	return if waits and not Story:Did("hole") and not save(".poured") then "calm" else false
end

local function newcomer(): string
	local Friends = ctx:Get("Friends")
	local id = Friends and Friends:Team()[2]
	local one = id and Friends:Get(id)
	local line = one and Lines.ById[one.line]
	return if line then line.name else ""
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
	local grow = nil :: number?
	if minute and not minute.told then
		local kind = minute:Hint()
		point(kind, if kind == "size" then 0 else nil)
	else
		point(guide:Finger())
		if step == "horse" and free and idle > row.help then
			grow = 1 -- a finger on her second body: the hud says when, and for how long
		end
	end
	local Hud = ctx:Get("Hud")
	if Hud and Hud.Grow then
		Hud:Grow(grow)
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
	sentence(dt, free and not eye, at)
	guide:Step(dt, free and not eye and not pour, row, at, tall, idle)
	spark:Step(dt, at, tall)
end

local function film(dt: number)
	local fine, why = pcall(minute.Step, minute, dt)
	if fine then
		broken = 0
		return
	end
	broken += math.max(dt, 1 / 60)
	if broken > FAILS then
		broke(why)
	end
end

-- How often something is worth a step: in every frame where one sees it, ten times a second from afar or with one's back to it, four
-- times from another land. calm = small things that only sway: beyond so many studs twenty times. -> the seconds it is owed | nil: not now
local owed: { [any]: number } = {}
local function due(what: any, dt: number, x: number, z: number, reach: number, calm: number?): number?
	local camera = Workspace.CurrentCamera
	local lens = if camera then camera.CFrame else CFrame.identity
	local way = Vector3.new(x, lens.Y, z) - lens.Position
	local far = way.Magnitude - reach
	local pause = if far > 1400
		then 0.25
		elseif far > 500 or way:Dot(lens.LookVector) < -reach then 0.1
		elseif calm and way.Magnitude > calm then 0.045
		else 0
	local all = (owed[what] or 0) + dt
	owed[what] = if all < pause then all else 0
	return if all < pause then nil else all
end

local function step(dt: number)
	if not mill then
		return
	end
	if minute and minute.open and skip then -- first, so that it is a way out also when the film stands still
		skip:Step(dt)
	end
	if minute then
		film(dt)
	end
	if minute then
		local phase = if minute.told then false else minute.Phase
		if phase ~= minute.said then
			minute.said = phase
			ctx.Cue:Publish("Minute", phase)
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
	if not built then
		return
	end
	local at, tall = feet()
	local MILL, LINE = Config.MILL, Config.WASHING
	local owes = if minute then dt else due(washing, dt, LINE.x, LINE.z, 330, 200)
	if owes then
		washing:Step(owes, minute ~= nil, at, tall)
	end
	owes = if minute then dt else due(mill, dt, (MILL.x + LINE.x) / 2, (MILL.z + LINE.z) / 2, 330)
	if owes then
		mill:Step(owes)
	end
	owes = due(footprint, dt, Print.HEEL.X, Print.HEEL.Z, 200)
	if owes then
		footprint:Step(owes, at)
	end
	local Clock, Mount = ctx:Get("Land"), ctx:Get("Mount")
	local size = if Mount then Mount:Size() else 0
	for land, tales in stands do
		local middle = Lands.ById[land]
		owes = due(land, dt, middle.x, middle.z, 700)
		if owes then
			for _, one in tales do
				if one == lambs then
					one:Step(owes, at, tall, if Clock.Hour then Clock:Hour() else 12)
				else
					one:Step(owes, at, size)
				end
			end
		end
	end
	pull(dt)
end

local function stand(land: string, one: any): any
	stands[land] = stands[land] or {}
	table.insert(stands[land], one)
	return one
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
	guide = Guide.new(ctx, Story, spark, { Feet = feet, Blooms = blooms, Save = save, Pour = pouring })
	path = Path.new(ctx, { Save = save, Pour = pouring, Who = newcomer })
	ctx:OnStep(step, { name = "Story" })
	ctx:OnStep(function() -- what is where asks half the save: once a second, in a frame that has time for it
		if built then
			guide:Mark(minute ~= nil or First.on(save(".seen") or {}))
			guide:Second(not minute or minute.told == true, eye ~= nil)
		end
	end, { name = "Goal", hz = 1 })
	ctx:OnStep(function(dt)
		if built then
			path:Step(dt, not minute)
		end
	end, { name = "Path", hz = 4 })
	local Big = ctx:Get("Big")
	if Big then
		Big:OnTap("story", function(size)
			return minute ~= nil and minute:Tap(size)
		end)
	end
	ctx.Net:On("Film", function(what)
		if what.id == "eye" and built then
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
		if not Story:Did("mama") then -- before all others: none of them may keep her from it
			local fine, why = pcall(begin)
			if not fine then
				broke(why)
			end
		end
		looked = true
		washing = Washing.new(ctx, shelf("Washing"), mill, Story)
		for land in Config.BEDS do
			if Lands.open(land) then
				blooms[land] = stand(
					land,
					Bloom.new(ctx, shelf("Hearts_" .. land), land, function()
						return Rules.full(save(".sewn." .. land))
					end, function(n: number)
						return Hearts.has(save(".silver." .. land) or 0, Hearts.Silver[n].id)
					end)
				)
			end
		end
		footprint = Print.new(ctx, shelf("Print"), Story, function()
			return Story:Hearts("toon")
		end, spark)
		-- A land that is still folded up has no story yet.
		local function tale(land: string, name: string, Tale: any): any
			return if Lands.open(land) then stand(land, Tale.new(ctx, shelf(name), Story, spark)) else nil
		end
		lambs, lion = tale("fluff", "Lambs", Lambs), tale("painted", "Lion", Lion)
		seam, bay = tale("plush", "Seam", Seam), tale("jelly", "Bay", Bay)
		for land, Show in
			{ jelly = Pond, plush = Pool, foil = Tub, clay = Puddle, painted = Plate, fluff = Pea }
		do
			if Lands.open(land) then
				treads[land] = stand(
					land,
					Treads.new(ctx, shelf("Print_" .. land), land, function()
						return Story:Hearts(land)
					end, Show, spark)
				)
			end
		end
		built = true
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
		if guide then
			guide:Destroy()
		end
		if path then
			path:Destroy()
		end
		trail:Destroy()
		if not hop.gone then
			hop:Destroy()
		end
		if built then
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
			if pour then
				pour:Destroy()
			end
			pour = nil
			mill:Destroy()
		end
	end)
end

return Story
