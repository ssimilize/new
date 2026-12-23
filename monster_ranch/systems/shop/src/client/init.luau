--[[
	Shop, client: the shelf, the platform's window, presents.

	Hears     the events Bought, Sent, Present, Waits; MarketplaceService when its window closes
	Asks      Toys: Stand First      Decor: Picture
	API       Shop:Open(id?)    Shop:Buy(id, to) -> ok, why    Shop:Send(receipt, to) -> ok, why
	          Shop:Price(id) -> number or nil, when it can be bought
	The window of the platform asks, not this game: a thing is there when the server says so, never because a window closed.
]]

local replicated = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Shop.Rules)

local LOST = "Connection problem"
local PATIENCE = 25 -- seconds until a paid thing that has not come is called "on its way"

local Shop = { Name = "Shop", Screens = { "Shelf" } } :: any

local ctx: any
Shop.Buying = Live.Value(false) -- the id the platform's window is open for, or that is on its way

local function title(id: string): any
	local row = Rules.row(id)
	return if row.season then ctx.UI.Say(row.name) else ctx.UI.Say("%s box", ctx.UI.Say(row.name))
end
Shop.Title = title

local function party(sound: string)
	ctx.Stage.Sound:Play(sound)
	ctx.Stage.Fx:Confetti()
	ctx.Stage.Buzz("medium")
end

local function start()
	ctx.Net:On("Bought", function(news)
		Shop.Buying(false)
		party("legendary")
		ctx.UI.Toast({ Text = { "%s is yours!", title(news.id) }, Icon = "gift", Kind = "good" })
	end)
	ctx.Net:On("Present", function(news)
		party("legendary")
		ctx.UI.Toast({ Text = { "%s gave you: %s", news.from, title(news.id) }, Icon = "gift", Kind = "good" })
	end)
	ctx.Net:On("Sent", function(news)
		Shop.Buying(false)
		party("cheer")
		ctx.UI.Toast({ Text = { "%s has your present!", news.name }, Icon = "heart", Kind = "good" })
	end)
	ctx.Net:On("Waits", function()
		Shop.Buying(false)
		ctx.UI.Toast({ Text = "A present waits here for a friend.", Icon = "gift", Kind = "good" })
	end)
	local shut = MarketplaceService.PromptProductPurchaseFinished:Connect(function(user, product, paid)
		local row = Rules.product(product)
		if user ~= ctx.Player.UserId or not row or Shop.Buying() ~= row.id then
			return
		end
		if not paid then
			Shop.Buying(false)
			return
		end
		task.delay(PATIENCE, function()
			if Shop.Buying() == row.id then
				Shop.Buying(false)
				ctx.UI.Toast({ Text = "It is on its way. Nothing gets lost.", Icon = "clock" })
			end
		end)
	end)
	ctx.Bin:Add(function()
		shut:Disconnect()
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

function Shop:Open(id: string?)
	ctx.Router:Open("Shelf", { id = id })
end

function Shop:Price(id: string): number?
	local row = Rules.row(id)
	return if row and row.product > 0 then row.robux else nil
end

-- to = 0: for oneself. Opens the platform's window; what was bought comes with an event.
function Shop:Buy(id: string, to: number): (boolean, any)
	if Shop.Buying() then
		return false, "One moment."
	end
	Shop.Buying(id)
	local ok, data = ask("Plan", { id = id, to = to })
	if ok then
		ok, data =
			pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, ctx.Player, data.product)
		if not ok then
			data = "The shop window did not open. Try again."
		end
	end
	if not ok then
		Shop.Buying(false)
	end
	return ok, data
end

function Shop:Send(receipt: string, to: number): (boolean, any)
	return ask("Send", { receipt = receipt, to = to })
end

function Shop.Init(context: any)
	ctx = context
end

function Shop.Start()
	ctx.Store:WhenReady(start)
end

return Shop
