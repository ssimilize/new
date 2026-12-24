--[[
	HeroStudio, client: the look of the own hero, the studio where one changes it, and the looks of others.

	In the open world Gulp stands at home (Visit), and the screens are sewn of the kit (Cloth).

	Reads     profile.HeroStudio       Actions   Save, Wear, Buy, Wish, Unpack, Move      Events   Got, Moved
	Cues      Changed { userId, look }, Moved { userId, path }, Open { boolean }
	API       HeroStudio:Look(userId?) -> look for Hero.New      the same table for the same look
	          HeroStudio:Open(page?)                             opens the studio
	          HeroStudio:Tailor(land)                            a fitting with the tailor of this land (whoever draws him)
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

local Cloth = require(script.Cloth)
local Hud = require(script.Hud)
local Icons = require(script.Icons)
local Moves = require(script.Moves)
local Room = require(script.Room)
local Show = require(script.Show)
local Sky = require(script.Sky)
local Shop = require(script.Shop)
local Visit = require(script.Visit)
local Wished = require(script.Wished)
local Won = require(script.Won)

-- What it says now, without listening to it.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

local HeroStudio = {
	Name = "HeroStudio",
	Screens = { "Studio", "First", "Unpack", "Tailor" },
	Portrait = script.Portrait,
} :: any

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
	local code = (ctx.Store:Get("global.HeroStudio.looks") or {})["u" .. userId]
	return Look.dress(code and Look.read(code) or Look.born(userId))
end

function HeroStudio:Open(page: string?)
	ctx.Router:Open("Studio", { page = page })
end

function HeroStudio:Tailor(land: string)
	ctx.Router:Open("Tailor", { land = land })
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
			Cloth(ctx).Toast({ Text = answer, Icon = "heart", Kind = "info" })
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
	HeroStudio.Moves = Moves.new(ctx)
	HeroStudio.Won = Won.new(ctx, HeroStudio)
	ctx.Net:On("Moved", function(news)
		ctx.Cue:Publish("Moved", news.user, news.path)
	end)
	-- What others give (a milestone, a season, a finished set) says so itself. The studio and the parcel show their own.
	ctx.Net:On("Got", function(news)
		local fresh = table.clone(peek(HeroStudio.Fresh))
		for _, path in news.paths do
			fresh[path] = true
		end
		HeroStudio.Fresh(fresh)
		if news.why == "hearts" or news.why == "parcel" and #news.paths == 1 then
			return
		elseif HeroStudio.Wild then
			if news.why ~= "tailor" and news.why ~= "shop" then -- those she sees on herself already
				HeroStudio.Won:Add(news.paths)
			end
			return
		end
		local row = Rows.ById[news.paths[#news.paths]]
		if row then
			Cloth(ctx).Toast({ Text = { "New for your hero: %s", row.name }, Icon = "hanger", Kind = "good" })
			ctx.Stage.Sound:Play("unlock")
		end
	end)
	local before: string?, seeded = nil, false
	ctx.Store:Watch("profile.HeroStudio", function()
		local save = ctx.Store:Get("profile.HeroStudio")
		if save and not seeded then
			seeded = true -- what she won another day and never wore still sparkles
			local fresh = table.clone(peek(HeroStudio.Fresh))
			for path in save.fresh or {} do
				fresh[path] = true
			end
			HeroStudio.Fresh(fresh)
		end
		local look = HeroStudio:Look()
		if before ~= look.code then
			before = look.code
			ctx.Cue:Publish("Changed", ctx.Player.UserId, look)
		end
	end)
	local worn: { [string]: string } = {}
	ctx.Store:Watch("global.HeroStudio.looks", function()
		local now = ctx.Store:Get("global.HeroStudio.looks") or {}
		for key, code in now do
			local user = tonumber(string.sub(key, 2))
			if worn[key] ~= code and user and user ~= ctx.Player.UserId then
				ctx.Cue:Publish("Changed", user, HeroStudio:_other(user))
			end
		end
		worn = table.clone(now)
	end)
end

function HeroStudio.Start()
	-- Which of the two games this is, says the bag: only the open world has one.
	local wild = ctx:Get("Bag") ~= nil
	HeroStudio.Wild = wild
	Rows.use(if wild then "wild" else "sky")
	HeroStudio.Moves:Start(wild)
	if wild then
		ctx.Bin:Add(Visit(ctx, HeroStudio))
		ctx.Bin:Add(Shop(ctx, HeroStudio))
		ctx.Bin:Add(Wished(ctx))
	else
		ctx.Bin:Add(Hud(ctx))
		Sky.start(ctx)
		ctx.Bin:Add(Show.start(ctx))
	end
end

return HeroStudio
