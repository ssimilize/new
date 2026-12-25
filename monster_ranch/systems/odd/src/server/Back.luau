--[[
	Back, server: way 17, somebody sits on her back. Everybody sees it but her: her own phone is only told that there is somebody. At water, or
	on foil, she sees herself, and it.

	Session   back = false | { tries, mirror = false | { x, z, line, stuff } }        mine: somebody sits there
	          backs = { [u<id>] = { line, stuff } }                                   whom I see on others
	Told      cling { user }                it holds on tighter and squeaks
	          fell { user, line, stuff, was, size }        it hangs in the air, falls and lands before her
	          pointed { user, by }          a monster has pointed at it; no name goes with it
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Foods = require(ReplicatedStorage.Content.Foods)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(ReplicatedStorage.Systems.Odd.Config)
local Rules = require(ReplicatedStorage.Systems.Odd.Rules)

local WAY = "onYourBack"
local BACK = Config.BACK

local Back = {}
Back.__index = Back

function Back.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, runs = {}, came = {}, mirrors = {} }, Back) :: any
	shelf.ctx.Net:Handle("Point", function(player, args)
		return self:_point(player, args.user)
	end)
	return self
end

local function uid(player: any): string
	return "u" .. player.UserId
end

function Back:_mine(player: any)
	local ctx, run = self.shelf.ctx, self.runs[player]
	local session = ctx:Session(player)
	if session then
		session.back = if run then { tries = run.tries, mirror = run.mirror } else false
		ctx:DirtySession(player, "back")
	end
end

function Back:_others(player: any)
	local ctx, run = self.shelf.ctx, self.runs[player]
	for _, other in ctx:Players() do
		if other ~= player then
			local session = ctx:Session(other)
			session.backs = session.backs or {}
			session.backs[uid(player)] = if run then { line = run.who.line, stuff = run.who.stuff } else nil
			ctx:DirtySession(other, "backs")
		end
	end
end

local function all(self, news: any)
	news.way = WAY
	for _, player in self.shelf.ctx:Players() do
		self.shelf.ctx.Net:Fire(player, "Told", news)
	end
end

-- ─── It climbs on ────────────────────────────────────────────────────────────────────

function Back:Begin(player: any): boolean
	local at = self.shelf.Mount:Where(player)
	if self.runs[player] or not at then
		return false
	end
	self.runs[player] = {
		who = self.shelf.Who(player, WAY, self.shelf.Land:At(at.x, at.z)),
		tries = 0,
		by = {},
		mirror = false,
	}
	self:_mine(player)
	self:_others(player)
	return true
end

function Back:Now(player: any): any
	return self.runs[player]
end

function Back:Look(_: number, player: any)
	local came = self.came[player]
	if
		not self.runs[player]
		and came
		and self.shelf.ctx:Exact() > came + BACK.first
		and self.shelf.Body(player)
	then
		self:Begin(player)
	end
end

-- The cap hangs over the nearest mirror.
function Back:Where(player: any, land: string?): any
	local at = self.shelf.Mount:Where(player)
	local mine = self.mirrors[player]
	if not mine and at then
		local x, z = Rules.water(at.x, at.z, function(px, pz)
			return self.shelf.Land:Floor(px, pz)
		end)
		mine = if x then { x = x, z = z } else nil
		self.mirrors[player] = mine
	end
	return if mine and (not land or self.shelf.Land:At(mine.x, mine.z) == land) then mine else nil
end

-- ─── A mirror, and those who see it ──────────────────────────────────────────────────

function Back:_glass(body: any): (number?, number?)
	local Land = self.shelf.Land
	if Land:At(body.x, body.z) == "foil" then
		local far = BACK.reach[body.size + 1] * 0.7
		return body.x - math.sin(body.r) * far, body.z - math.cos(body.r) * far -- she looks along -Z
	end
	return Rules.mirror(body.x, body.z, BACK.reach[body.size + 1], function(x, z)
		return Land:Floor(x, z)
	end, body.r)
end

function Back:Step(now: number)
	if now < (self.next or 0) then
		return
	end
	self.next = now + 0.5
	for player, run in self.runs do
		local body = self.shelf.Body(player)
		local x, z
		if body then
			x, z = self:_glass(body)
		end
		local old = run.mirror
		if not x and old then
			run.mirror = false
			self:_mine(player)
		elseif x and (not old or (old.x - x) ^ 2 + (old.z - z) ^ 2 > (body.tall * 0.6 + 5) ^ 2) then
			run.mirror = { x = x, z = z, line = run.who.line, stuff = run.who.stuff }
			self:_mine(player)
		end
	end
end

-- One thanks for one back and one real day (it turns with the game, 05:00 UTC), and it stands in the save of whoever is thanked: a run ends when the carrier leaves.
function Back:_thanks(player: any, user: number): boolean
	local ctx = self.shelf.ctx
	local save, day, key = ctx:Section(player), Calendar.day(ctx:Now()), "u" .. user
	local pointed = save.pointed
	if not pointed or pointed.day ~= day then
		pointed = { day = day, n = 0, by = {} }
	elseif pointed.by[key] or pointed.n >= BACK.thanks then
		return false
	end
	pointed.by[key] = true
	pointed.n += 1
	save.pointed = pointed
	ctx:Dirty(player, "pointed")
	return true
end

function Back:_point(player: any, user: number): any
	local shelf = self.shelf
	local ctx = shelf.ctx
	local other = ctx:PlayerByUserId(user)
	local run = other and self.runs[other]
	if not run or other == player then
		ctx:Fail("Nobody is there.")
	end
	local a, b, Hud = shelf.Mount:Where(player), shelf.Body(other), ctx:GetSystem("Hud")
	if not a or not b or Hud and Hud:Hidden(player, other) then
		ctx:Fail("Nobody is there.")
	end
	local lead = shelf.Mount:Lead(player)
	local tall = if lead then Big.SIZES[shelf.Big:Size(lead) + 1].studs else 0
	if (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 > (BACK.point + (tall + b.tall) / 2) ^ 2 then
		ctx:Fail("Too far away.")
	end
	if run.by[player.UserId] then
		return {}
	end
	if not run.paid and self:_thanks(player, user) then
		run.paid = true
		local Bag, land = ctx:GetSystem("Bag"), shelf.Land:At(a.x, a.z)
		for _, food in Foods.List do
			if Bag and food.world == land then
				Bag:Add(player, "treat", food.id, 1, "point")
				break
			end
		end
		shelf.Friends:Trust(player, run.who.line, 1)
	end
	run.by[player.UserId] = true
	all(self, { what = "pointed", user = user, by = player.UserId })
	return {}
end

-- ─── Away under it ───────────────────────────────────────────────────────────────────

function Back:Sized(player: any, size: number, was: number)
	local shelf, run = self.shelf, self.runs[player]
	if not run or size >= was or not shelf.Body(player) then
		return
	elseif was - size < BACK.drop then
		run.tries += 1
		self:_mine(player)
		all(self, { what = "cling", user = player.UserId })
		return
	end
	self.runs[player] = nil
	all(self, {
		what = "fell",
		user = player.UserId,
		line = run.who.line,
		stuff = run.who.stuff,
		was = was,
		size = size,
	})
	self:_mine(player)
	self:_others(player)
	shelf.Give(player, WAY, run.who, Config.EGG, BACK.falls)
	-- Whoever has pointed at it has helped: one of her own.
	for user in run.by do
		local friend = shelf.ctx:PlayerByUserId(user)
		local at = friend and shelf.Mount:Where(friend)
		if at and shelf.Wild:Ready(friend, WAY) then
			shelf.Give(friend, WAY, shelf.Who(friend, WAY, shelf.Land:At(at.x, at.z)), Config.EGG, BACK.falls)
		end
	end
end

function Back:Came(player: any)
	local ctx = self.shelf.ctx
	self.came[player] = ctx:Exact()
	local backs = {}
	for other, run in self.runs do
		backs[uid(other)] = { line = run.who.line, stuff = run.who.stuff }
	end
	ctx:Session(player).backs = backs
	ctx:DirtySession(player, "backs")
	self:_mine(player)
end

function Back:Gone(player: any)
	local had = self.runs[player]
	self.runs[player], self.came[player], self.mirrors[player] = nil, nil, nil
	if had then
		self:_others(player)
	end
end

return Back
