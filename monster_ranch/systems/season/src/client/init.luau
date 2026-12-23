--[[
	Season, client: the road, and a word when something waits on it.

	Hears     the events Reached and Opened; the HUD's mode: the word comes on the ranch, never over a landing
	Asks      Toys: Stand First Wear    Decor: Picture Arrange    Shop: Open Price Buy, when the shop is there
	API       Season:Open(id?)    Season:Take(season, stop, side) -> ok, why    Season:Walk(season) -> ok, why
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)

local LOST = "Connection problem"

local Season = { Name = "Season", Screens = { "Road" } } :: any

local ctx: any
local news = Live.Value(false) -- something was reached and not said yet

local function start()
	ctx.Net:On("Reached", function()
		news(true)
	end)
	ctx.Net:On("Opened", function()
		ctx.Stage.Sound:Play("legendary")
		ctx.Stage.Fx:Confetti()
		ctx.UI.Toast({ Text = "Both sides of the road are yours!", Icon = "calendar", Kind = "good" })
	end)
	Live.Effect(function()
		if news() and ctx.UI.Hud.Now() == "ranch" then
			Live.Untrack(function()
				news(false)
				ctx.Stage.Sound:Play("bell")
				ctx.UI.Toast({ Text = "Something waits on your road!", Icon = "calendar", Kind = "good" })
			end)
		end
	end)
end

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

function Season:Open(id: string?)
	ctx.Router:Open("Road", { id = id })
end

function Season:Take(season: string, stop: number, side: string): (boolean, any)
	return ask("Take", { season = season, stop = stop, side = side })
end

function Season:Walk(season: string): (boolean, any)
	return ask("Walk", { season = season })
end

function Season.Init(context: any)
	ctx = context
end

function Season.Start()
	ctx.Store:WhenReady(start)
end

return Season
