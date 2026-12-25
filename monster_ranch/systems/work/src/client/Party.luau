--[[
	Party: what one sees and hears of server/Party.luau. The candles are lit, the cake hops on every beat, everybody at home runs up and
	dances around it, the one who baked it dances on the cherry, and so does what one rides as long as it stands still. An Extra of a yard.

		local party = Party.new(ctx, yard)       reads global.Work.party.u<id> and, at home, profile.Work.cake
		party:Step(dt)                           party.On        party:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(replicated.Systems.Work.Config)

local Party = {}
Party.__index = Party

local CAKE = "made_party"
local LOOK = 0.25
local RING = { 13, 5 } -- studs: the first one, and the rows behind it
local ROUND = 14 -- seconds they dance before they look again who has come
local BARS = 8 -- so long the big band plays by itself
local CANDLES = { "confetti", "sparkle", "confetti", "hearts" }

function Party.new(ctx: any, yard: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		On = false,
		look = 0,
		clock = 0,
		round = 0,
		beat = 0,
		band = 0,
		bodies = {}, -- [user] = seconds it has stood still
	}, Party)
end

function Party:_cake(): (string?, any)
	for slot, spot in self.yard.want do
		if spot.recipe == CAKE then
			return slot, spot
		end
	end
	return nil, nil
end

function Party:_me(): Vector3?
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	return root and root.Position
end

function Party:_quiet()
	if self.offer then
		self.offer()
		self.offer = nil
	end
end

-- The candles wait to be lit: a flame over them, for whoever lives here.
function Party:_ask(slot: string?, middle: Vector3?)
	local at, Hud = self:_me(), self.ctx:Get("Hud")
	local ready = slot ~= nil
		and self.yard.own
		and not self.On
		and not self.busy
		and self.ctx.Store:Get("profile.Work.cake") == "fresh"
		and self.yard:Drawn(slot) >= 2
	local near = ready
		and Hud
		and at
		and middle
		and ((middle - at) * Vector3.new(1, 0, 1)).Magnitude < Config.PARTY.near - 2
	if not near then
		self:_quiet()
	elseif not self.offer then
		self.offer = Hud:Offer("work.party", {
			icon = "flame",
			x = middle.X,
			y = middle.Y + 12,
			z = middle.Z,
			reach = Config.PARTY.near,
			order = 2,
			fn = function()
				task.spawn(function()
					self:Light()
				end)
			end,
		})
	end
end

function Party:Light(): (boolean, any)
	if self.busy then
		return false, nil
	end
	self.busy = true
	self:_quiet()
	local ok, news = self.ctx.Net:Request("Party", {})
	self.busy = false
	if not ok then
		self.ctx.UI.Toast({ Text = tostring(news), Icon = "flame", Kind = "bad" })
	end
	return ok, news
end

function Party:_begin(slot: string?, middle: Vector3)
	local Stage = self.ctx.Stage
	self.On, self.round, self.band, self.beat = true, 0, 0, Stage.Beat() // 1
	local piece = slot and self.yard.pieces[slot]
	if piece then
		piece:Kick("all", "fat", 0.35)
		piece:Kick("all", "up", 1.5)
	end
	Stage.Fx:Burst("confetti", middle + Vector3.new(0, 24, 0), { size = 3 })
	Stage.Sound:Play("cheer", { at = middle })
	Stage.Buzz("medium")
end

function Party:_over(middle: Vector3?)
	local Stage = self.ctx.Stage
	self.On = false
	table.clear(self.bodies)
	if self.loud then
		self.loud = false
		Stage.Band:Resume()
	end
	if middle then
		Stage.Fx:Burst("crumbs", middle + Vector3.new(0, 6, 0), { size = 3 })
		Stage.Fx:Burst("hearts", middle + Vector3.new(0, 10, 0), { size = 2 })
		Stage.Sound:Play("proud", { at = middle })
	end
end

-- Everybody who is free runs up and finds a place around it. Whoever is on top of it already stays there.
function Party:_gather(piece: any, middle: Vector3)
	local yard, count = self.yard, 0
	yard.gather(piece, Config.PARTY.hear, ROUND, function(guest)
		local body = guest.Body
		if not body then
			return
		end
		body:Stop()
		body:Mood("happy")
		if body.place.Position.Y > middle.Y + 5 then
			body:Do("dance", { seconds = ROUND })
			return
		end
		count += 1
		local row = (count - 1) // 8
		local a = (count + row * 0.5) * math.pi / 4
		local to = middle + Vector3.new(math.sin(a), 0, math.cos(a)) * (RING[1] + RING[2] * row)
		local Land = self.ctx:Get("Land")
		to = Vector3.new(to.X, if Land then Land:Height(to.X, to.Z) else middle.Y, to.Z)
		if (body.place.Position - to).Magnitude < 3 then
			body:Do("dance", { seconds = ROUND })
			return
		end
		body:WalkTo(to, { speed = "run", face = middle }):Then(function(cut)
			if not cut and self.On then
				body:Do("dance", { seconds = ROUND })
			end
		end)
	end)
end

-- What somebody rides dances along while it stands still.
function Party:_riders(middle: Vector3)
	local Mount = self.ctx:Get("Mount")
	if not Mount or not Mount.Seen then
		return
	end
	for _, player in Players:GetPlayers() do
		local user = player.UserId
		local seen, body = Mount:Seen(user), Mount:Body(user)
		local here = seen
			and body
			and seen.speed < 1
			and ((seen.at - middle) * Vector3.new(1, 0, 1)).Magnitude < Config.PARTY.near
		local still = if here then (self.bodies[user] or 0) + LOOK else nil
		if still and still >= 1 then
			body:Do("dance", { seconds = 4 })
			still = -2.5
		end
		self.bodies[user] = still
	end
end

function Party:_beats(slot: string?, middle: Vector3, loud: boolean)
	local Stage = self.ctx.Stage
	local beat = Stage.Beat() // 1
	if beat == self.beat then
		return
	end
	self.beat = beat
	local piece = slot and self.yard.pieces[slot]
	if piece then
		piece:Kick("all", "fat", if beat % 4 == 0 then 0.12 else -0.06)
		piece:Kick("all", "roll", if beat % 2 == 0 then 3 else -3)
	end
	if loud and beat % 8 == 0 then
		local what = CANDLES[(beat // 8) % #CANDLES + 1]
		Stage.Fx:Burst(what, middle + Vector3.new(0, 26, 0), { size = 2 })
		Stage.Fx:Burst("crumbs", middle + Vector3.new(0, 5, 0), { size = 1.4 })
	end
	if loud and beat >= self.band then
		Stage.Band:Drop({ now = not self.loud })
		self.band, self.loud = beat + BARS * 4 - 2, true
		Stage.Band:Energy(1)
	end
end

function Party:Step(dt: number)
	self.clock += dt
	local user = self.yard.user
	local on = user and self.ctx.Store:Get("global.Work.party.u" .. user)
	self.look -= dt
	local due = self.look <= 0
	if not due and not self.On then
		return
	end
	local slot, spot = self:_cake()
	local middle = spot and self.yard:Frame(spot).Position
	if due then
		self.look = LOOK
		self:_ask(slot, middle)
	end
	if on and middle and not self.On then
		self:_begin(slot, middle)
	elseif self.On and (not on or not middle) then
		self:_over(middle)
	end
	if not self.On or not middle then
		return
	end
	local at = self:_me()
	local far = if at then ((at - middle) * Vector3.new(1, 0, 1)).Magnitude else math.huge
	-- not into a fight or a show that has her: the band would send its guest away
	local Mount = self.ctx:Get("Mount")
	local free = not (Mount and Mount.Busy and Mount:Busy())
	self:_beats(slot, middle, free and far < Config.PARTY.hear)
	if self.loud and far > Config.PARTY.hear * 1.3 then
		self.loud, self.band = false, 0
		self.ctx.Stage.Band:Resume()
	end
	if due then
		self:_riders(middle)
		local piece = slot and self.yard.pieces[slot]
		if piece and self.clock >= self.round then
			self.round = self.clock + ROUND + 0.5
			self:_gather(piece, middle)
		end
	end
end

function Party:Destroy()
	self:_quiet()
	if self.On then
		self:_over(nil)
	end
end

return Party
