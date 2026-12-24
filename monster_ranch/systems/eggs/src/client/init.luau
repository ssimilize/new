--[[
	Eggs, client: the egg in every state, the hatch, the nests on the ladder, the clouds with weather, the book and the board with
	the forecast. The signatures others use: design/CLIENTS.md section 6. How it looks: README.md.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Weather = require(ReplicatedStorage.Systems.Eggs.Weather)
local Config = require(ReplicatedStorage.Systems.Eggs.Config)
local Home = require(ReplicatedStorage.Systems.Eggs.Home)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)

local Album = require(script.Album)
local Nests = require(script.Nests)
local Sight = require(script.Sight)
local Board = require(script.World.Board)
local Cell = require(script.World.Cell)
local Egg = require(script.World.Egg)
local Hatch = require(script.World.Hatch)
local Lights = require(script.World.Lights)

type Any = any

local Eggs = {
	Name = "Eggs",
	Screens = { "Book" },
	Album = Album,
}

local LOST = "Connection problem"
local EMPTY = function() end
local FORECAST = (Ranch :: Any).FORECAST or Vector3.new(33, 0, 19) -- it looks at the pad and the cradle

local ctx: Any
local hatch: Any -- nil until the ranch is known
local board: Any -- the forecast, once there is weather for this player
local lights: Any -- over the ranches of the others, when somebody rare hatches there
local over: Any -- the weather of now
local home: Any -- the folder of what stands there
local alive: { [Any]: boolean } = {} -- every egg there is
local cells: { [Any]: boolean } = {}

local function track(egg: Any): Any
	alive[egg] = true
	egg.Gone = function()
		alive[egg] = nil
	end
	return egg
end

-- One of the four sizes by hand: for the book, the show and pictures.
function Eggs:Make(nest: number, size: number): Any
	nest = math.clamp(nest, 1, #Worlds.List)
	local world = Worlds.List[nest].id
	local egg = track(Egg.new(ctx, world, math.clamp(size, 1, 4)))
	Egg.expect(ctx, world)
	local coat = Weather.sky(ctx:Now())[nest]
	if coat then
		ctx.World.Kit:Expect("toon/cloud_" .. coat) -- the way down may lead through this weather
	end
	-- As it is now: this egg was drawn before anybody moves in or leaves a print.
	local pets, prints
	Live.Untrack(function()
		pets, prints = table.clone(Sight.pets(ctx)), table.clone(Sight.prints(ctx))
	end)
	return {
		Studs = egg.Studs,
		Scale = egg.Scale,
		Egg = egg,
		Place = function(_, cframe: CFrame)
			egg:Place(cframe)
		end,
		Odds = function(_, glow: number?)
			egg:Odds(Rules.chances(nest, size, glow or 0, pets, prints))
		end,
		Charge = function(_, coat: string)
			egg:Charge(coat)
		end,
		Crack = function(_, level: number)
			egg:Crack(level)
		end,
		Destroy = function()
			egg:Destroy()
		end,
	}
end

-- place = how high the flight came (Laws.place): the higher, the bigger the egg.
function Eggs:New(nest: number, place: number): Any
	return self:Make(nest, Rules.size(math.max(1, place)))
end

-- One rung of the ladder at the top. Size = the place reached; Best may be a function.
function Eggs:Card(options: Any): Any
	return Nests.card(ctx, options)
end

-- The weather beside the way down.
function Eggs:Cell(coat: string, radius: number): Any
	local cell = Cell.new(ctx, coat, radius)
	ctx.World.Kit:Expect("toon/egg_" .. coat)
	cells[cell] = true
	cell.Gone = function()
		cells[cell] = nil
	end
	return cell
end

-- Takes the egg over: into the cradle, three taps, and somebody is there. Returns tell(shell): what the server drew.
function Eggs:Land(landing: Any): (Any) -> ()
	if not hatch then
		if landing.egg then
			landing.egg:Destroy()
		end
		return EMPTY
	end
	local given = landing.egg
	local egg = given and given.Egg
	if not egg then
		egg = self:Make(1, 1).Egg
		egg:Place(landing.at)
		if given then
			given:Destroy()
		end
	end
	return hatch:Land(egg, landing.at, landing.bullseye == true)
end

-- One tap on the egg that lies in the cradle, by somebody who helps. False when none waits for a tap.
function Eggs:Knock(): boolean
	return hatch ~= nil and hatch:Knock()
end

-- Where that egg is right now, for whoever points at it; nil exactly when a knock would do nothing.
function Eggs:Waiting(): Vector3?
	return if hatch then hatch:Waiting() else nil
end

-- Tells the server that the shell was opened. It may get lost: then the shell is still in the save, and the player sees
-- the show once more after the next join, which hurts nobody.
local function opened()
	task.spawn(function()
		for try = 1, 3 do
			local ok, data = ctx.Net:Request("Open")
			if ok or string.sub(tostring(data), 1, #LOST) ~= LOST then
				return
			end
			task.wait(0.5 * try)
		end
	end)
end

local function arrive(plot: CFrame)
	home = Instance.new("Folder")
	home.Name = "EggsHome"
	home.Parent = workspace
	for _, name in Home.CRADLE do
		ctx.World.Kit:Put(name, plot * CFrame.new(Ranch.CRADLE), { parent = home })
	end
	hatch = Hatch.new(ctx, plot, {
		opened = opened,
		landed = Album.add,
		egg = function(shell)
			return Eggs:Make(shell.nest, shell.size).Egg
		end,
	})
	local function saved(shell: any)
		hatch:Saved(if type(shell) == "table" then shell else nil)
	end
	-- The forecast comes with the first weather.
	local spot = plot * CFrame.new(FORECAST) * CFrame.Angles(0, math.pi, 0)
	local first = true
	local function weather(place: any)
		if not board and (place or 1) >= Config.WEATHER_FROM then
			board = Board.new(ctx, spot)
			if not first then
				ctx.Stage.Fx:Burst("poof", spot.Position + Vector3.yAxis * 3, { size = 2 })
				ctx.Stage.Sound:Play("pop")
			end
		end
		first = false
	end
	weather(ctx.Store:Get("profile.Worlds.open"))
	ctx.Store:Watch("profile.Worlds.open", weather)
	lights = Lights.new(ctx, ctx.Store:Get("session.Ranch.plot") or 1)
	saved(ctx.Store:Get("profile.Eggs.shell"))
	ctx.Store:Watch("profile.Eggs.shell", saved)
	for _, path in { "profile.Eggs.prints", "profile.Pets.pets" } do
		ctx.Store:Watch(path, function()
			hatch:Prints()
		end)
	end
end

function Eggs.Init(context)
	ctx = context
end

-- The round button on the left. A sticker that lands makes it hop, one that waits for its page puts a number on it.
local function button()
	local UI = ctx.UI
	ctx.Bin:Add(UI.Hud:Add({
		id = "eggs_book",
		slot = "left",
		order = 2,
		build = function()
			return UI.Round({
				Icon = "book",
				Name = "Book",
				Text = "Book",
				Named = true,
				New = function()
					return Album.Hops() > 0
				end,
				-- At the bottom: the name of the button above lies over the top.
				Children = UI.Badge({
					Value = function()
						return Album.waiting()
					end,
					Position = UDim2.new(1, -3, 0.62, 0),
				}),
				Do = function()
					ctx.Router:Open("Book")
				end,
			})
		end,
	}))
end

function Eggs.Start()
	button()
	ctx:OnStep(function(dt)
		local step = dt * ctx.Stage.Time()
		if hatch then
			hatch:Step(step)
		end
		for egg in alive do
			egg:Step(step)
		end
		if board then
			board:Step(step)
		end
		if lights then
			lights:Step(step)
		end
		for cell in cells do
			cell:Step(step)
		end
	end, { name = "Eggs" })
	-- The weather is a matter of the clock; whoever shows it wants to know when it turns.
	ctx:OnStep(function()
		local sky = Weather.sky(ctx:Now())
		if sky ~= over then
			over = sky
			ctx.Cue:Publish("WeatherChanged", table.clone(sky))
		end
	end, { name = "Weather", hz = 1 })
	-- The nests of the ladder at the top; the eggs of the other worlds are on the way there.
	ctx.Cue:Subscribe("Flight.Began", function()
		ctx.World.Kit:Expect({ "toon/egg_basket", "toon/egg" }, 90)
	end)
	ctx.Store:WhenReady(function()
		arrive(Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1))
	end)
end

function Eggs.Preview(...): Any
	return require(script.Preview)(Eggs, ...)
end

-- For pictures and specs.
function Eggs.Show(): Any
	return hatch
end

function Eggs.Forecast(): Any
	return board
end

function Eggs.Lights(): Any
	return lights
end

return Eggs
