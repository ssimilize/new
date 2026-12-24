--[[
	Decor, client: the things on the ranch, who plays with them, and how they get there. README.md says what each file does.

	Hears     profile.Decor, global.Ranch.plots, Seesaw.Called, the event Gift
	Asks      Pets: Body Borrow GiveBack    Wardrobe: Act Try Head    Flight: Busy      all of them may be missing
	Cues      Played(id, how), Placing(on)
	API       Decor:Arrange(id?)  Decor:Buy(id, have) -> ok, why    Decor:Open(world?)
	          Decor:Cast() -> Cast (World/Cast), pets to play with    Decor:Treat(line, food) -> ok, { taste, first }
	          Decor:Picture(id or recipe, props) -> a ViewportFrame   Decor:Hearts() -> count, a Live reading
]]

local replicated = game:GetService("ReplicatedStorage")
local DecorRows = require(replicated.Content.Decor)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Decor.Rules)
local Sky = require(replicated.Content.Sky)

local Build = require(script.World.Build)
local Picture = require(replicated.Systems.Decor.World.Picture)
local Play = require(script.World.Play)
local Troupe = require(script.World.Troupe)

local LOST = "Connection problem"
local IN, OUT = 105, 135 -- studs from the middle of a neighbour's plot: their things are built, and taken away again
local GUESTS = 30 -- pieces of a neighbour

local Decor = { Name = "Decor", Screens = { "Chest" } } :: any

local ctx: any
local troupe: any, play: any, build: any
local mine: string
local others: { [string]: any } = {}
local gifts: { string } = {} -- what came and nobody has been told of yet
local look = 0

-- ─── Neighbours ──────────────────────────────────────────────────────────────────────

local function visit(at: Vector3?)
	local plots = ctx.Store:Get("global.Ranch.plots") or {}
	for key, one in others do
		local far = if at then (one.plot.Position - at).Magnitude else 0
		if not plots[key] or not plots[key].decor or far > OUT then
			others[key] = nil
			one:Destroy()
		end
	end
	if not at then
		return
	end
	for key, row in plots do
		if key ~= mine and row.decor then
			local one = others[key]
			if not one then
				local plot = Sky.plot(tonumber(string.sub(key, 2)) or 1)
				if (plot.Position - at).Magnitude > IN then
					continue
				end
				one = Troupe.new(ctx, plot, { most = GUESTS })
				others[key] = one
			end
			if one.row ~= row.decor then
				one.row = row.decor
				one:Sync(row.decor)
			end
		end
	end
end

-- What came is told at home: not over the first minute, and not in a flight.
local function tell()
	local opening, Flight = ctx.Store:Get("profile.Opening"), ctx:Get("Flight")
	if
		#gifts == 0
		or ctx.UI.Hud.Now() ~= "ranch"
		or (opening and not opening.done)
		or (Flight and Flight:Busy())
	then
		return
	end
	ctx.UI.Toast({
		Text = if #gifts == 1
			then { "New in your chest: %s", ctx.UI.Say(DecorRows.ById[gifts[1]].name) }
			else { "%s new things in your chest!", #gifts },
		Icon = "gift",
		Kind = "good",
	})
	table.clear(gifts)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	local beat = ctx.Stage.Beat()
	build:Step(dt)
	local at = build:Focus() or troupe.me()
	troupe:Step(dt, beat, at)
	play:Step(dt)
	look -= real
	if look <= 0 then
		look = 0.5
		visit(at)
		tell()
	end
	for _, one in others do
		one:Step(dt, beat, at)
	end
end

local function open()
	local number = ctx.Store:Get("session.Ranch.plot") or 1
	mine = "p" .. number
	troupe = Troupe.new(ctx, Sky.plot(number), { own = true })
	troupe:Settle()
	play = Play.new(ctx, troupe)
	build = Build.new(ctx, troupe, {
		chest = function()
			Decor:Open()
		end,
		welcome = function(piece)
			play:Welcome(piece)
		end,
	})
	local function sync()
		troupe:Sync(ctx.Store:Get("profile.Decor.placed"))
	end
	sync()
	ctx.Store:Watch("profile.Decor.placed", sync)
	-- The seesaw needs her now, not in a second.
	Live.Effect(function()
		if ctx.UI.Hud.Now() ~= "ranch" then
			Live.Untrack(function()
				troupe:Clear()
			end)
		end
	end)
	ctx:OnStep(step, { name = "World" })
	ctx.Net:On("Gift", function(news)
		table.move(news.ids, 1, #news.ids, #gifts + 1, gifts)
	end)
	ctx.Bin:Add(function()
		build:Close()
		for key, one in others do
			others[key] = nil
			one:Destroy()
		end
		troupe:Destroy()
	end)
end

-- ─── For others ──────────────────────────────────────────────────────────────────────

-- Looks down on the grass, with this piece in the hand.
function Decor:Arrange(id: string?)
	if build then
		build:Open(id)
	end
end

function Decor:Open(world: string?)
	ctx.Router:Open("Chest", { world = world })
end

-- Waits for the answer. `have`: how many she had when she asked, so a lost answer never costs twice.
function Decor:Buy(id: string, have: number): (boolean, any)
	local ok, data
	for try = 1, 3 do
		ok, data = ctx.Net:Request("Buy", { id = id, have = have })
		if ok or string.sub(tostring(data), 1, #LOST) ~= LOST then
			break
		end
		task.wait(0.4 * try)
	end
	return ok, data
end

function Decor:Cast(): any
	return troupe and troupe.cast
end

function Decor:Treat(line: string, food: string): (boolean, any)
	return ctx.Net:Request("Treat", { line = line, food = food })
end

function Decor:Picture(id: string, props: any): any
	return Picture(ctx, id, props)
end

function Decor:Hearts(): number
	return Rules.hearts(ctx:Use("profile.Pets.pets")() or {}, ctx:Use("profile.Decor.spent")() or 0)
end

-- For scenes and specs.
function Decor:_parts(): any
	return { troupe = troupe, play = play, build = build, others = others }
end

function Decor.Init(context: any)
	ctx = context
end

function Decor.Start()
	ctx.Store:WhenReady(open)
end

return Decor
