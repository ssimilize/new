--[[
	Pals, server: friends on Roblox who are on the same server find each other (previews/reports/together.md 1 and 3).
	Nothing is moved but oneself, and only friends on Roblox hear of each other here, never two of whom one hides from the other.
	Whom nobody may ask (the settings, Folk) nobody calls and nobody comes to.

		local pals = Pals.new(ctx, Hud)       pals:Added(player)   pals:Removing(player)   pals:Look()   pals:Tell()
		pals:Call(player, why?) -> { users }      "come!", with the limits of the button (Hud:Come)

	Session   pals = { [u<id>] = { x, y, z, why = false | "fight" | "film" | "dream" | "night" | "gate" | "cave" } }
	          where she is; in a dream where she fell asleep. "film" "dream" "night" "gate": nobody can go there now. To a fight one comes outside
	          of it, from a cave to its door
	Actions   Go { user }: beside her      Call {}: "come!" to all who are further away      Yes { user }: she has called me, I come
	Event     Pal { user, kind = "come" | "yes" | "here" | "came", x?, z?, why? }       came: she has just begun to play; x, z = her ranch

	The laziest cheats: going where a ride does not lead (Go stands on open land only, never on a ranch whose gate is shut, never in a night), calling
	without end (Config.CLOCK for every card; Config.CALL: three without an answer and she has peace).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Hud.Pals)

type Any = any

local Pals = {}
Pals.__index = Pals

local NOT_NOW = "Not just now."
local WHY: { [string]: string } = { ring = "fight", film = "film", dream = "dream" } -- Mount:Busy; everything else is over in a moment
local WAYS = { 90, -90, 45, -45, 135, -135, 0, 180 } -- to her right, to her left, then all around
local SHUT = { film = true, dream = true, night = true, gate = true }

local function uidOf(player: Any): string
	return "u" .. player.UserId
end

local function pairOf(a: Any, b: Any): string
	return math.min(a.UserId, b.UserId) .. "_" .. math.max(a.UserId, b.UserId)
end

function Pals.new(ctx: Any, hud: Any): Any
	return setmetatable({
		_ctx = ctx,
		_hud = hud,
		_friends = {}, -- ["a_b"] = friends on Roblox, asked once
		_last = {}, -- [player] = { x, y, z }: the last place on a land
		_calls = {}, -- [player called] = { [user who called] = { t, unheard } }
		_said = {}, -- ["kind a b"] = when
		_clock = {}, -- [user who sends] = when her next card may go
		_begun = {}, -- [player] = the others have heard that she is here
	}, Pals) :: Any
end

function Pals:_get(name: string): Any
	return self._ctx:GetSystem(name)
end

-- "Who may invite me: nobody" means nobody: not for coming either.
function Pals:_closed(her: Any): boolean
	local Folk = self:_get("Folk")
	return Folk ~= nil and Folk:Asking(her) == "none"
end

-- One clock for all the cards she sends.
function Pals:_rested(her: Any): boolean
	return self._ctx:Exact() >= (self._clock[her.UserId] or 0)
end

function Pals:_spend(her: Any)
	self._clock[her.UserId] = self._ctx:Exact() + Config.CLOCK
end

-- Two who are friends on Roblox and do not hide from each other. The first time it asks Roblox, which takes a moment: until then no.
function Pals:Are(a: Any, b: Any): boolean
	if a == b or self._hud:Hidden(a, b) then
		return false
	end
	local pair = pairOf(a, b)
	if self._friends[pair] == nil then
		self._friends[pair] = false
		task.spawn(function()
			self._friends[pair] = self._ctx.Services.Players.IsFriendsWith(a, b.UserId) == true
		end)
	end
	return self._friends[pair]
end

-- ─── Where she is ────────────────────────────────────────────────────────────────────

local function firm(at: Any): boolean
	return math.max(math.abs(at.x), math.abs(at.z)) < 1950 and Lands.open(Lands.at(at.x, at.z))
end

-- Does somebody's night take whoever stands here?
function Pals:_night(x: number, z: number): boolean
	local Night = self:_get("Night")
	for _, one in if Night then self._ctx:Players() else {} do
		local row = Night:Of(one)
		if row and (row.x - x) ^ 2 + (row.z - z) ^ 2 < Config.NIGHT ^ 2 then
			return true
		end
	end
	return false
end

function Pals:_place(her: Any): (Any, string | false)
	local Mount, Night = self:_get("Mount"), self:_get("Night")
	local at = Mount and Mount.Where and Mount:Where(her)
	local why: string | false = at and WHY[Mount:Busy(her) or ""] or false
	if at and why ~= "dream" and firm(at) then
		self._last[her] = { x = at.x, y = at.y, z = at.z }
	elseif why ~= "film" then
		why = "dream" -- a place that is on no map
	end
	if not why and Night and Night:Of(her) then
		why = "night"
	elseif not why and at and at.y < Config.DEEP then
		why = "cave"
	end
	return self._last[her], why
end

-- Whose ranch is there, and is its gate shut for me?
function Pals:_shut(me: Any, at: Any): (Any, boolean)
	local Home = self:_get("Home")
	local owner = Home and Home.Owner and Home:Owner(at.x, at.z, at.y)
	return owner, owner ~= nil and owner ~= me and not Home:Open(me, owner)
end

-- Everybody hears where her friends are, when they have moved.
function Pals:Look()
	local ctx = self._ctx
	if not self:_get("Mount") then
		return
	end
	local all, places = ctx:Players(), {}
	for _, her in all do
		local at, why = self:_place(her)
		places[her] = at and { at = at, why = why } or nil
	end
	for _, me in all do
		local session = ctx:Session(me)
		session.pals = session.pals or {}
		local there = {}
		for _, her in all do
			local one = places[her]
			if one and self:Are(me, her) then
				local uid, why = uidOf(her), one.why
				if not why then
					local _, shut = self:_shut(me, one.at)
					why = if shut then "gate" else false
				end
				there[uid] = true
				local was, at = session.pals[uid], one.at
				if
					not was
					or was.why ~= why
					or math.abs(was.x - at.x) + math.abs(was.y - at.y) + math.abs(was.z - at.z)
						> Config.MOVED
				then
					session.pals[uid] = {
						x = math.round(at.x),
						y = math.round(at.y),
						z = math.round(at.z),
						why = why,
					}
					ctx:DirtySession(me, "pals", uid)
				end
			end
		end
		for uid in table.clone(session.pals) do
			if not there[uid] then
				session.pals[uid] = nil
				ctx:DirtySession(me, "pals", uid)
			end
		end
	end
end

-- ─── To her ──────────────────────────────────────────────────────────────────────────

local function half(Mount: Any, Sizes: Any, player: Any): number
	local key = Mount:Lead(player)
	return Big.SIZES[(if key and Sizes then Sizes:Size(key) else 0) + 1].studs / 2
end

-- Before the door of the cave she is in.
local function door(at: Any): (number?, number?)
	local Systems = ReplicatedStorage.Systems
	local hills = Systems:FindFirstChild("Hills")
	if not hills then
		return nil, nil
	end
	local best, far = nil, 140
	for _, row in require(hills.Config).ByKey do
		local away = math.max(math.abs(row.x - at.x), math.abs(row.z - at.z))
		if row.door and away < far then
			best, far = row, away
		end
	end
	if not best then
		return nil, nil
	end
	return require(hills.Hollow).outside(best)
end

-- Free, dry, open ground so far beside her; the nearest that there is.
function Pals:_spot(me: Any, at: Any, room: number, apart: number): (number?, number?, number?)
	local Land, Sizes = self:_get("Land"), self:_get("Big")
	local ground = Land:Height(at.x, at.z)
	local swims = ground < Land:Water(at.x, at.z) - 1
	for ring = 0, 2 do
		for _, turn in WAYS do
			local way = (at.r or 0) + math.rad(turn)
			local far = apart * (1 + ring * 0.6)
			local x, z = at.x + math.sin(way) * far, at.z + math.cos(way) * far
			local spot = { x = x, z = z }
			local y = Land:Height(x, z)
			local fine = firm(spot)
				and math.abs(y - ground) < 8 + ring * 8
				and (swims or y > Land:Water(x, z) - 1)
				and not self:_night(x, z)
			if fine then
				local owner = self:_shut(me, spot)
				fine = owner == nil -- things stand there: one comes in at the gate (_ranch)
			end
			for _, thing in if fine then Land:Things(x, z, 40) else {} do
				local size = if Sizes then Sizes:Size(thing.key) else thing.natural
				local wide = thing.wide * Big.SIZES[size + 1].studs / Big.SIZES[thing.natural + 1].studs
				if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < (wide * 0.42 + room) ^ 2 then
					fine = false
					break
				end
			end
			if fine then
				return x, math.max(y, Land:Water(x, z)), z
			end
		end
	end
	return nil, nil, nil
end

function Pals:_go(me: Any, args: Any): Any
	local ctx = self._ctx
	local her = ctx:PlayerByUserId(args.user)
	local Mount, Land = self:_get("Mount"), self:_get("Land")
	if not her or not Mount or not Land or not self:Are(me, her) then
		ctx:Fail("Nobody is there.")
	end
	local at, why = self:_place(her)
	local mine, Night = Mount:Where(me), self:_get("Night")
	local owner, shut = nil, false
	if at then
		owner, shut = self:_shut(me, at)
	end
	if self:_closed(her) then
		ctx:Fail(NOT_NOW)
	end
	if shut and not SHUT[why] then
		ctx:Fail("The gate is shut just now.")
	elseif
		not at
		or SHUT[why]
		or Mount:Busy(me)
		or Night and Night:Of(me)
		or not mine
		or mine.y < Config.DEEP -- out of a cave one walks
	then
		ctx:Fail(NOT_NOW)
	end
	local here = Mount:Where(her)
	local spot = { x = at.x, y = at.y, z = at.z, r = here.r }
	local room = half(Mount, self:_get("Big"), me)
	local x, y, z
	if why == "cave" then
		local dx, dz = door(at)
		if dx and dz then
			x, y, z = dx, Land:Height(dx, dz), dz
		end
	elseif owner then
		-- In at the gate, wherever the ranch is just now: that place is always free.
		local frame, walks = self:_get("Home"):Frame(owner)
		local gate = require(ReplicatedStorage.Systems.Home.Config).GATE
		local p = (frame * CFrame.new(0, 0, gate.z - 10)).Position
		local ground = Land:Height(p.X, p.Z)
		x, y, z = p.X, if walks then math.max(p.Y, ground) + 1 else ground, p.Z
	else
		local apart = if why == "fight"
			then Config.FIGHT + room
			else half(Mount, self:_get("Big"), her) + room + Config.BESIDE
		x, y, z = self:_spot(me, spot, room, apart)
	end
	if not x or not y or not z or self:_night(x, z) then
		ctx:Fail(NOT_NOW)
	end
	Mount:Put(me, x, y, z, "pal", math.atan2(x - at.x, z - at.z)) -- a body looks along -z: at her
	self:_heard(me, her)
	if self:_rested(me) then
		self:_spend(me)
		self:_card(me, her, "here")
	end
	return { x = x, z = z }
end

-- ─── Come ────────────────────────────────────────────────────────────────────────────

-- One word from her to him.
function Pals:_card(from: Any, to: Any, kind: string, more: Any?)
	local news = { user = from.UserId, kind = kind }
	for name, value in more or {} do
		news[name] = value
	end
	self._ctx.Net:Fire(to, "Pal", news)
end

-- What the game says for her, not twice within so many seconds.
function Pals:_say(from: Any, to: Any, kind: string, again: number, more: Any?)
	local key, now = kind .. from.UserId .. "_" .. to.UserId, self._ctx:Exact()
	if now >= (self._said[key] or 0) then
		self._said[key] = now + again
		self:_card(from, to, kind, more)
	end
end

-- She has answered: the calls count from the beginning again.
function Pals:_heard(me: Any, caller: Any): boolean
	local calls = self._calls[me]
	local call = calls and calls[caller.UserId]
	if not call then
		return false
	end
	calls[caller.UserId] = nil
	return self._ctx:Exact() - call.t < Config.CALL.lives
end

-- why: what she calls for, when a system does it for her (Hud:Come); it travels along in the event.
function Pals:Call(me: Any, why: string?): Any
	local ctx, Mount = self._ctx, self:_get("Mount")
	local now, users = ctx:Exact(), {}
	local mine = Mount and Mount:Where(me)
	for _, her in if self:_rested(me) then ctx:Players() else {} do
		if ctx:IsReady(her) and self:Are(me, her) and not self:_closed(her) then
			local at = Mount and Mount.Where and Mount:Where(her)
			local near = at and mine and (at.x - mine.x) ^ 2 + (at.z - mine.z) ^ 2 < Config.FAR ^ 2
			self._calls[her] = self._calls[her] or {}
			local call = self._calls[her][me.UserId] or { t = 0, unheard = 0 }
			local rest = if call.unheard >= Config.CALL.unheard then Config.CALL.quiet else 0
			if not near and now - call.t >= rest then
				self:_card(me, her, "come", { why = why })
				call.unheard = if call.unheard >= Config.CALL.unheard then 1 else call.unheard + 1
				call.t = now
				self._calls[her][me.UserId] = call
				table.insert(users, her.UserId)
			end
		end
	end
	if #users > 0 then
		self:_spend(me)
	end
	return { users = users }
end

function Pals:_yes(me: Any, args: Any): Any
	local ctx = self._ctx
	local caller = ctx:PlayerByUserId(args.user)
	if not caller or not self:Are(me, caller) then
		ctx:Fail("Nobody is there.")
	end
	-- one yes for each call she got: that is limit enough, and it must not be swallowed because she has just called somebody
	local fine = self:_heard(me, caller)
	if fine then
		self:_card(me, caller, "yes")
	end
	return { told = fine }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Pals:Start()
	local ctx = self._ctx
	ctx.Net:Handle("Go", function(player, args)
		return self:_go(player, args)
	end)
	ctx.Net:Handle("Call", function(player)
		return self:Call(player)
	end)
	ctx.Net:Handle("Yes", function(player, args)
		return self:_yes(player, args)
	end)
	ctx:Every(Config.EVERY, function()
		self:Tell()
		self:Look()
	end)
end

-- Who has just begun is seen by her friends over her ranch, and sees them over theirs.
function Pals:Tell()
	local ctx, Home = self._ctx, self:_get("Home")
	for _, her in ctx:Players() do
		if not self._begun[her] and ctx:IsReady(her) then
			self._begun[her] = true
			for _, other in ctx:Players() do
				if other ~= her and self._begun[other] and self:Are(her, other) then
					for me, you in { [her] = other, [other] = her } do
						-- where it stands now: a giant carries ranches into other lands
						local site = Home and Home:Frame(you)
						self:_say(you, me, "came", Config.CAME, site and { x = site.X, z = site.Z } or nil)
					end
				end
			end
		end
	end
end

function Pals:Removing(player: Any)
	self._last[player], self._calls[player], self._begun[player] = nil, nil, nil
	self._clock[player.UserId] = nil
	for pair in table.clone(self._friends) do -- they may become friends until she comes again
		if string.find("_" .. pair .. "_", "_" .. player.UserId .. "_", 1, true) then
			self._friends[pair] = nil
		end
	end
end

return Pals
