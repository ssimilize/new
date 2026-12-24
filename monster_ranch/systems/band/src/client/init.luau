--[[
	Band, client: the stage on the plaza, one thumb that conducts, and ranches that play what was recorded.

	Hears     global.Band, profile.Band, global.Ranch.plots
	Asks      Pets (Lines, Kg), Flight (Busy), Together (Carry): all of them may be missing

	Sound is made on this phone alone: everybody hears the stage in time with their own beat, so nothing has to be sent but
	who sits where, the song and how wild it is.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Live = require(ReplicatedStorage.Packages.Live)
local Sky = require(ReplicatedStorage.Content.Sky)
local shared = ReplicatedStorage.Systems.Band
local Config = require(shared.Config)
local Spots = require(shared.Spots)

local Hud = require(script.Hud)
local Lead = require(script.Lead)
local Notes = require(script.Notes)
local Player = require(script.Player)
local Show = require(script.Show)

local LOOK = 0.25 -- seconds between two looks at who is to be heard
local QUIET = 3 -- after a big moment the song keeps the word that long

local Band = { Name = "Band", Screens = { "Stage" } } :: any

Band.Tab = Live.Value("stage")
Band.Chosen = Live.Value(nil :: string?) -- the place somebody is looked for
Band.Last = Live.Value(nil :: any) -- { line, part }: who came last
Band.Near = Live.Value(false)
Band.New = Live.Value(false) -- a recording with my pets waits to be kept
Band.Home = Live.Value(false) -- the switch: my ranch plays

local ctx: any
local world: any, show: any, notes: any, lead: any
local player: any, source: string?, tape: any = nil, nil, nil
local lookIn, quiet = 0, 0
local danced = -1

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

local function eye(): Vector3
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	return if root then root.Position else Workspace.CurrentCamera.CFrame.Position
end

local function busy(): boolean
	local Flight = ctx:Get("Flight")
	return ctx.UI.Hud.Current() ~= "ranch"
		or Flight ~= nil and Live.Untrack(function()
			return Flight:Busy()
		end) == true
end

-- What is to be heard here: the stage, a ranch with a recording, or nothing but the song of the world.
local function listen(): (string?, any)
	if quiet > 0 or busy() then
		return nil, nil
	end
	local at = eye()
	if
		(at - Spots.STAGE.Position).Magnitude < Config.HEAR and next(ctx.Store:Get("global.Band.seats") or {})
	then
		return "stage", nil
	end
	for index = 1, Sky.PLOTS do
		if (at - Sky.plot(index).Position).Magnitude < Config.HOME then
			local mine = index == ctx.Store:Get("session.Ranch.plot")
			local found
			if mine then
				found = ctx.Store:Get("profile.Band.on") and ctx.Store:Get("profile.Band.tape")
			else
				local plot = (ctx.Store:Get("global.Ranch.plots") or {})["p" .. index]
				found = plot and plot.band
			end
			if found then
				return "p" .. index .. found.song .. found.way, found
			end
		end
	end
	return nil, nil
end

local function look()
	local now, found = listen()
	if player and player.Gone then
		player, source, quiet = nil, nil, QUIET
		return
	end
	if now == source then
		return
	end
	source, tape = now, found
	if not now then
		player = nil
		ctx.Stage.Band:Guest(nil)
		return
	end
	local what = found
		or { song = ctx.Store:Get("global.Band.song"), seats = ctx.Store:Get("global.Band.seats") }
	player = Player.new(ctx.Stage.Band:Another(), what)
	ctx.Stage.Band:Guest(player)
end

-- At home everybody dances; whoever played on the recording lets notes hop.
local function homeDance(due: { any })
	local beat = math.floor(ctx.Stage.Beat())
	local middle = eye()
	if beat % 4 == 0 and beat ~= danced then
		danced = beat
		for _, critter in ctx.Critters.List() do
			local far = (critter.place.Position - middle).Magnitude
			if far < 80 and not critter:Doing() then
				critter:Do("dance", { seconds = 2 })
			end
		end
	end
	for _, note in due do
		local seat = tape.seats[note.part]
		local now = os.clock()
		if seat and now > (tape.sang and tape.sang[note.part] or 0) then
			tape.sang = tape.sang or {}
			tape.sang[note.part] = now + 0.45
			for _, critter in ctx.Critters.List() do
				if critter.line == seat.line and (critter.place.Position - middle).Magnitude < 80 then
					notes:Pop(critter.place.Position + Vector3.new(0, critter.height * 1.05 + 0.6, 0))
					break
				end
			end
		end
	end
end

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	quiet = math.max(0, quiet - real)
	lookIn -= real
	if lookIn <= 0 then
		lookIn = LOOK
		look()
		local near = (eye() - Spots.STAGE.Position).Magnitude < 70
		if peek(Band.Near) ~= near then
			Band.Near(near)
		end
		if near then
			ctx.World.Kit:Expect("toon/band_stick")
		end
		if near or source then
			notes:Soon()
		end
		if peek(lead.On) and busy() then
			lead:End()
		end
	end
	lead:Step(real)
	local stick = ctx.Store:Get("global.Band.stick")
	local mine = peek(lead.On)
	local energy = if mine then lead.energy else ctx.Store:Get("global.Band.energy") or Config.CALM
	show:Stick(mine or stick ~= nil and stick ~= false, energy)
	if player and not player.Gone then
		if source == "stage" then
			player.E = energy
		end
		local due = player:Due(ctx.Stage.Beat() * 4)
		if source == "stage" then
			for _, note in due do
				show:Note(note.part, note.gain)
			end
		else
			homeDance(due)
		end
	end
	show:Step(dt)
	notes:Step(dt)
end

local function open()
	local folder = Instance.new("Folder")
	folder.Name = "Band"
	folder.Parent = Workspace
	world = { ctx = ctx, folder = folder }
	function world.changed()
		lookIn = 0
	end
	notes = Notes.new(ctx, folder)
	show = Show.new(world, notes)
	lead = Lead.new(world, show)
	Hud(ctx, Band, lead, Band.Near)

	ctx.Store:Watch("global.Band.seats", function(seats)
		show:Seats(seats or {})
		if player and source == "stage" then
			player:Seats(seats or {})
		end
	end)
	show:Seats(ctx.Store:Get("global.Band.seats") or {})
	ctx.Store:Watch("global.Band.song", function(song)
		if player and source == "stage" and song then
			player:Song(song)
		end
	end)
	ctx.Store:Watch("global.Band.stick", function(stick)
		-- It went to somebody else, or was forgotten too long.
		if peek(lead.On) and (not stick or stick.user ~= ctx.Player.UserId) then
			lead:End(true)
		end
	end)
	ctx.Net:On("Hit", function(hit)
		show:Hit(hit.hit)
		if source == "stage" and hit.hit > 1 then
			ctx.Stage.Band:Hit(if hit.hit == 3 then "crash" else "tom", { gain = 0.35 })
		end
	end)
	ctx.Net:On("Taped", function(news)
		if news.mine then
			ctx.Stage.Sound:Play("record", { volume = 0.7 })
			show:Bloom()
			ctx.UI.Toast({ Text = "Your ranch plays it now!", Icon = "note", Kind = "good" })
		else
			Band.New(true)
			ctx.UI.Toast({
				Text = { "%s recorded a song with your pet!", news.name },
				Icon = "note",
				Kind = "good",
			})
		end
	end)

	for _, part in Config.PARTS do
		ctx.Bin:Add(ctx.UI.Touch({
			At = function()
				return (Spots.seat(part) * CFrame.new(0, 2.4, -1.6)).Position
			end,
			Size = 5,
			Far = 85,
			Name = "Band_" .. part,
			On = function()
				return not lead.On()
			end,
			Do = function()
				Band.Chosen(part)
				Band.Tab("stage")
				Band:Open()
			end,
		}))
	end
	ctx:OnStep(step, { name = "Band" })
	ctx.Bin:Add(function()
		lead:End()
		if player then
			ctx.Stage.Band:Guest(nil)
		end
		show:Destroy()
		notes:Destroy()
		folder:Destroy()
	end)
end

function Band:Open()
	if not ctx.Router:IsOpen("Stage") then
		ctx.Router:Open("Stage")
	end
end

-- To the stage, in a bubble when there is one.
function Band:Go()
	if ctx.Router:IsOpen("Stage") then
		ctx.Router:Close("Stage")
	end
	local at = Spots.STAGE * CFrame.new(0, 0, 34)
	local Together = ctx:Get("Together")
	if Together and Together.Carry then
		Together:Carry(at)
	elseif ctx.Player.Character then
		ctx.Player.Character:PivotTo(at * CFrame.new(0, 3, 0))
	end
end

function Band:Conduct()
	lead:Begin()
end

-- For scenes and specs.
function Band:_parts(): any
	return { show = show, lead = lead, notes = notes, source = source, player = player }
end

function Band.Init(context: any)
	ctx = context
end

function Band.Start()
	ctx.Store:WhenReady(open)
end

return Band
