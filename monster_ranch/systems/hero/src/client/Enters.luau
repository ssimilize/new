--[[
	Enters: when she comes with the entrance she has put on (HERO.md 7.2). Whenever she joins, comes home or out of a dream, and
	the first time each day of the game that she gets on her monster; in between it is the short hop. It waits until she can be seen and
	her monster stands still, and it is no reason to wait for anybody: whoever goes on ends it.

		local enters = Enters.new(ctx, system)
		enters:Wants(why)            "join" "home" "dream": at the next moment that fits
		enters:Ups(on)               she gets on (Mount.Afoot): the first time today it is no leap (Walker.Enters)
		enters:Meets(a, b) -> boolean      two on foot stand before each other: each sees that of the other, once. Only on this screen
		enters:Step(dt)

	My own I say to the server (Enter), everybody else hears it (Entered). On each screen it is played by Walker:Arrive, on her feet or in
	the saddle.
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DAY = require(ReplicatedStorage.Content.Lands).DAY or 1440

local Enters = {}
Enters.__index = Enters

local PATIENT = 90 -- seconds it waits for a moment that fits
local SETTLES = 0.6 -- seconds such a moment lasts before
local AGAIN = 40 -- seconds between two
local HOME, AWAY = 70, 260 -- studs from the middle of her ranch: there she is home, from there on she was away
local LONG = 3.9 -- seconds: the longest of them

function Enters.new(ctx: any, system: any): any
	local self = setmetatable({
		ctx = ctx,
		system = system,
		why = "join",
		left = PATIENT,
		calm = 0,
		last = -AGAIN,
		day = nil,
		away = false,
		seen = {} :: { [any]: boolean },
	}, Enters) :: any
	ctx.Net:On("Entered", function(news: any)
		local walker = news.user ~= ctx.Player.UserId and system:Of(news.user)
		if walker then
			walker:Arrive()
		end
	end)
	ctx.Cue:Subscribe("Dreams.Closed", function()
		self:Wants("dream")
	end)
	ctx.Cue:Subscribe("Mount.Afoot", function(userId: number, on: boolean)
		if userId == ctx.Player.UserId then
			self:Ups(not on)
		end
	end)
	return self
end

function Enters:Wants(why: string)
	self.why, self.left, self.calm = why, PATIENT, 0
end

function Enters:_today(): number
	return self.ctx:Now() // DAY
end

function Enters:_said()
	self.why, self.last, self.day = nil, os.clock(), self:_today()
	local ctx = self.ctx
	task.spawn(function()
		ctx.Net:Request("Enter", {})
	end)
end

function Enters:Ups(on: boolean)
	local walker = self.system:Of()
	if not walker then
		return
	end
	walker.Enters = nil
	if on and self.day ~= self:_today() then
		walker.Enters = function()
			self:_said()
		end
	end
end

-- Is this a moment in which somebody looks at her?
function Enters:_fits(walker: any): boolean
	local ctx = self.ctx
	local Mount, Story = ctx:Get("Mount"), ctx:Get("Story")
	return ReplicatedFirst:GetAttribute("Covered") ~= true
		and not (Mount and Mount.Busy and Mount:Busy())
		and not (Story and Story.Film and (Story:Opening() or Story:Film()))
		and ctx.Router:Current() == nil
		and not walker:Shows()
		and not walker.Hero:Deeds()
		and not walker:Hopping()
		and walker:Rests()
end

function Enters:Step(dt: number)
	local system = self.system
	local walker = system:Of()
	local Home = self.ctx:Get("Home")
	local ranch = Home and Home.Where and Home:Where()
	if ranch and walker and walker.Hero:Ready() then
		local far = (walker.Hero:Feet().Position - ranch).Magnitude
		if far > AWAY then
			self.away = true
		elseif far < HOME and self.away then
			self.away = false
			self:Wants("home")
		end
	end
	if not self.why then
		return
	end
	self.left -= dt
	if self.left <= 0 or os.clock() - self.last < AGAIN then
		self.why = nil
	elseif walker and self:_fits(walker) then
		self.calm += dt
		if self.calm >= SETTLES then
			if walker:Arrive() then
				self:_said()
			else
				self.why = nil -- she wears none
			end
		end
	else
		self.calm = 0
	end
end

function Enters:Meets(a: any, b: any): boolean
	if not a.Legs or not b.Legs then
		return false
	end
	local first, second = a, b
	if a._character.Name > b._character.Name then -- on both screens the same one first
		first, second = b, a
	end
	local key = if a._own then b._character else a._character
	if self.seen[key] then
		return false
	end
	self.seen[key] = true
	local one = first:Arrive()
	if not one then
		return second:Arrive()
	end
	task.delay(LONG, function()
		if not second.Hero._gone and second:Rests() and not second:Shows() then
			second:Arrive()
		end
	end)
	return true
end

return Enters
