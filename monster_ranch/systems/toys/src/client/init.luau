--[[
	Toys, client: the basket, the thing in the hand, hats on heads. README.md says what each file does.

	Hears     profile.Toys, Seesaw through the HUD's mode, Decor.Placing, the event Gift
	Asks      Decor: Cast Treat Picture Hearts    Pets: Body
	Cues      Playing(on), Threw(id), Fetched(line), Ate(line, food, taste)
	API       Toys:Open(tab?)    Toys:Play(kind, id)    Toys:Buy(id) -> ok, why    Toys:Wear(line, hat or "none") -> ok, why
	          Toys:Trail(id or "none") -> ok, why    Toys:Stand(props) -> an own pet as a model (World/Stand.luau); Toys:First()
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Toys.Rules)
local Sky = require(replicated.Content.Sky)

local Hand = require(script.World.Hand)
local Hats = require(script.World.Hats)
local Stand = require(script.World.Stand)

local LOST = "Connection problem"

local Toys = { Name = "Toys", Screens = { "Basket" } } :: any

local ctx: any
local hand: any, hats: any

local function open()
	local plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	hats = Hats.new(ctx)
	hand = Hand.new(ctx, plot, {
		basket = function()
			Toys:Open()
		end,
	})
	Live.Effect(function()
		if ctx.UI.Hud.Now() ~= "ranch" then
			Live.Untrack(function()
				hand:Close()
			end)
		end
	end)
	ctx.Cue:Subscribe("Decor.Placing", function(on)
		if on then
			hand:Close()
		end
	end)
	ctx:OnStep(function(real: number)
		local dt = real * ctx.Stage.Time()
		hats:Step(dt)
		hand:Step(dt)
	end, { name = "World" })
	ctx.Net:On("Gift", function(news)
		if news.why == "shop" or news.why == "friend" or news.why == "season" then
			return -- they say it themselves
		end
		for _, id in news.ids do
			ctx.UI.Toast({
				Text = { "New in your basket: %s", ctx.UI.Say(Rules.row(id).name) },
				Icon = "gift",
				Kind = "good",
			})
		end
	end)
	ctx.Bin:Add(function()
		hand:Destroy()
		hats:Clear()
	end)
end

function Toys:Open(tab: string?)
	ctx.Router:Open("Basket", { tab = tab })
end

function Toys:Play(kind: string, id: string)
	if hand then
		hand:Open(kind, id)
	end
end

-- Every one of these may be asked twice, so a lost answer costs nothing.
local function ask(action: string, args: any): (boolean, any)
	local ok, data
	for try = 1, 3 do
		ok, data = ctx.Net:Request(action, args)
		if ok or string.sub(tostring(data), 1, #LOST) ~= LOST then
			break
		end
		task.wait(0.4 * try)
	end
	return ok, data
end

function Toys:Buy(id: string): (boolean, any)
	return ask("Buy", { id = id })
end

function Toys:Wear(line: string, hat: string): (boolean, any)
	return ask("Wear", { line = line, hat = hat })
end

function Toys:Trail(id: string): (boolean, any)
	return ask("Trail", { id = id })
end

-- For screens that let somebody try things on: the shop, the season.
function Toys:Stand(props: any): any
	return Stand(ctx, props)
end

-- The pet that stands there first, or false.
function Toys:First(): any
	return Stand.lines(ctx)[1] or false
end

function Toys:_parts(): any
	return { hand = hand, hats = hats }
end

function Toys.Init(context: any)
	ctx = context
end

function Toys.Start()
	ctx.Store:WhenReady(open)
end

return Toys
