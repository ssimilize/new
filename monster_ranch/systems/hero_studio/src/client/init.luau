--[[
	HeroStudio, client: the look of the own hero, the studio where one changes it, and the looks of others.

	Reads     profile.HeroStudio       Actions   Save, Wear, Buy, Wish, Unpack      Event   Got
	Cues      Changed { userId, look }, Open { boolean }
	API       HeroStudio:Look(userId?) -> look for Hero.New      the same table for the same look
	          HeroStudio:Open(page?)                             opens the studio
	          HeroStudio:First(done?)                            "Who are you?", forty seconds; done() when it is closed
	          HeroStudio:Ready() -> boolean                      is all there that First and the studio show? Asking makes it
	          HeroStudio:New() -> boolean                        has never chosen: First is still to come
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Hud = require(script.Hud)
local Icons = require(script.Icons)
local Room = require(script.Room)
local Show = require(script.Show)
local Sky = require(script.Sky)

local HeroStudio =
	{ Name = "HeroStudio", Screens = { "Studio", "First", "Unpack" }, Portrait = script.Portrait } :: any

local ctx: any

-- Is everything there that the first visit and the studio show? Asking makes it.
local asked = false
function HeroStudio:Ready(): boolean
	if not asked and HeroStudio:New() then
		asked = true
		require(script.Screens.First).Ahead()
	end
	return Room.ready(ctx)
end

function HeroStudio:Look(userId: number?): any
	if userId and userId ~= ctx.Player.UserId then
		return self:_other(userId)
	end
	return Look.dress(Rules.look(ctx.Store:Get("profile.HeroStudio")))
end

function HeroStudio:_other(userId: number): any
	for _, plot in ctx.Store:Get("global.Ranch.plots") or {} do
		if plot.user == userId then
			local look = plot.hero and Look.read(plot.hero)
			return Look.dress(if look then look else Look.first(userId % 3 + 1))
		end
	end
	return Look.dress(Look.first(userId % 3 + 1))
end

function HeroStudio:Open(page: string?)
	ctx.Router:Open("Studio", { page = page })
end

-- The studio closes: what she wears and owns goes to the server, what was only borrowed stays with Gulp.
function HeroStudio:Leave()
	if self.State then
		self.State:Keep()
	end
end

function HeroStudio:New(): boolean
	local save = ctx.Store:Get("profile.HeroStudio")
	return save ~= nil and not save.first
end

local after: (() -> ())? = nil
function HeroStudio:First(done: (() -> ())?)
	after = done
	ctx.Router:Open("First")
end

function HeroStudio:Chose(look: any)
	local done = after
	after = nil
	task.spawn(function()
		ctx.Net:Request("Save", { outfit = 1, code = Look.code(look) })
	end)
	if done then
		task.spawn(done)
	end
end

local function ask(action: string, path: string, sound: string)
	task.spawn(function()
		local fine, answer = ctx.Net:Request(action, { path = path })
		if fine then
			ctx.Stage.Sound:Play(sound)
		elseif type(answer) == "string" then
			ctx.UI.Toast({ Text = answer, Icon = "heart", Kind = "info" })
		end
	end)
end

function HeroStudio:Buy(path: string)
	ask("Buy", path, "star")
end

function HeroStudio:Wish(path: string)
	ask("Wish", path, "star")
end

function HeroStudio.Init(context)
	ctx = context
	HeroStudio.Context = context -- for the preview scenes
	for name, picture in Icons do
		if not ctx.UI.Icons[name] then
			ctx.UI.Icons[name] = picture
		end
	end
	ctx:OnStep(function(dt)
		if HeroStudio.Step then
			HeroStudio.Step(dt)
		end
	end, { name = "Studio" })
	ctx.Bin:Add(Hud(ctx))
	-- Gulp is made while nobody waits for it: a little after she is at home.
	task.delay(8, function()
		if ctx.UI.Hud.Now() == "ranch" then
			Room.ready(ctx)
		end
	end)
	Sky.start(ctx)
	-- What others give (a milestone, a season, a finished set) says so itself. The studio and the parcel show their own.
	ctx.Net:On("Got", function(news)
		if news.why == "hearts" or news.why == "parcel" and #news.paths == 1 then
			return
		end
		local row = Rows.ById[news.paths[#news.paths]]
		if row then
			ctx.UI.Toast({ Text = { "New for your hero: %s", row.name }, Icon = "hanger", Kind = "good" })
			ctx.Stage.Sound:Play("unlock")
		end
	end)
	ctx.Bin:Add(Show.start(ctx))
	local before: string? = nil
	ctx.Store:Watch("profile.HeroStudio", function()
		local look = HeroStudio:Look()
		if before ~= look.code then
			before = look.code
			ctx.Cue:Publish("Changed", ctx.Player.UserId, look)
		end
	end)
end

return HeroStudio
