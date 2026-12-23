--[[
	Eggs, client: the egg in every state, the hatch, the nests on the ladder, the clouds with weather, the book and the board with
	the forecast. The signatures others use: design/CLIENTS.md section 6. How it looks: README.md.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Weather = require(ReplicatedStorage.Systems.Eggs.Weather)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)

local Album = require(script.Album)
local Nests = require(script.Nests)
local Cell = require(script.World.Cell)
local Egg = require(script.World.Egg)
local Hatch = require(script.World.Hatch)

type Any = any

local Eggs = {
	Name = "Eggs",
	Screens = { "Book" },
	Album = Album,
}

local LOST = "Connection problem"
local EMPTY = function() end

local ctx: Any
local hatch: Any -- nil until the ranch is known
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
	local egg = track(Egg.new(ctx, Worlds.List[math.clamp(nest, 1, #Worlds.List)].id, math.clamp(size, 1, 4)))
	return {
		Studs = egg.Studs,
		Scale = egg.Scale,
		Egg = egg,
		Place = function(_, cframe: CFrame)
			egg:Place(cframe)
		end,
		Odds = function(_, glow: number?)
			egg:Odds(Rules.odds(size, glow or 0))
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
	ctx.World.Kit:Put("toon/cradle", plot * CFrame.new(Ranch.CRADLE), { parent = home })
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
	saved(ctx.Store:Get("profile.Eggs.shell"))
	ctx.Store:Watch("profile.Eggs.shell", saved)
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
				Badge = function()
					return Album.waiting()
				end,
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

return Eggs
