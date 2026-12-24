--[[
	HeroStudio, client: the look of the own hero, the studio where one changes it, and the looks of others.

	Reads     profile.HeroStudio       Actions   Save, Wear, Buy, Wish, Unpack, Move      Events   Got, Moved
	Cues      Changed { userId, look }, Moved { userId, path }, Open { boolean }
	API       HeroStudio:Look(userId?) -> look for Hero.New      the same table for the same look
	          HeroStudio:Open(page?)                             opens the studio
	          HeroStudio:First(done?)                            "Who are you?", forty seconds; done() when it is closed
	          HeroStudio:Ready() -> boolean                      is all there that First and the studio show? Asking makes it
	          HeroStudio:New() -> boolean                        has never chosen: First is still to come
	          HeroStudio:Photo()                                 a postcard with her pets (Postcards)
	          HeroStudio.Moves                                   her dances on the ranch: Moves
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Hud = require(script.Hud)
local Icons = require(script.Icons)
local Moves = require(script.Moves)
local Room = require(script.Room)
local Show = require(script.Show)
local Sky = require(script.Sky)

-- What it says now, without listening to it.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

local HeroStudio =
	{ Name = "HeroStudio", Screens = { "Studio", "First", "Unpack" }, Portrait = script.Portrait } :: any

local ctx: any

-- Is everything there that the first visit and the studio show? Asking makes it.
HeroStudio.Fresh = Live.Value({}) -- { [path] = true }: came to her since she was last in the studio, not tried on yet
HeroStudio.Shown = {} -- { [path] = true }: rare ones that have had their moment
function HeroStudio:Tried(path: string)
	local fresh = peek(self.Fresh)
	if fresh[path] then
		fresh = table.clone(fresh)
		fresh[path] = nil
		self.Fresh(fresh)
	end
end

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

-- The page of the postcards: her pets come running and stand around her.
function HeroStudio:Photo()
	local postcards = ctx:Get("Postcards")
	if postcards then
		postcards:OpenMore()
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
	HeroStudio.Moves = Moves.new(ctx)
	ctx.Net:On("Moved", function(news)
		ctx.Cue:Publish("Moved", news.user, news.path)
	end)
	Sky.start(ctx)
	-- What others give (a milestone, a season, a finished set) says so itself. The studio and the parcel show their own.
	ctx.Net:On("Got", function(news)
		local fresh = table.clone(peek(HeroStudio.Fresh))
		for _, path in news.paths do
			fresh[path] = true
		end
		HeroStudio.Fresh(fresh)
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
