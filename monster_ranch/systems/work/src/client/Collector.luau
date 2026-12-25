--[[
	Collector, client: what one does and sees with what comes out of the collector (server/Collector.luau).

	  button    at the washing line: a star over her, tapped, a thread runs from her toward the thing, with a mark where it is
	  stardust  at the washing line: tapped, for a minute she jumps three times as high
	  net       at the great one in her yard, or out in the land standing still: tapped, everything on her tables comes in
	  moon      in a yard with a great moon everybody jumps three times as high

		local collector = Collector.new(ctx, ranches, line = fn() -> my Line | nil)
		collector:Look(at)      four times a second      collector:Step(dt)      every frame      collector:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Collector)
local Near = require(script.Parent.Near)

local Collector = {}
Collector.__index = Collector

local STILL = 2 -- seconds she stands before the net is offered far from home

function Collector.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	return setmetatable(
		{ ctx = ctx, ranches = ranches, line = line, jump = {}, moon = false, still = 0, clock = 0 },
		Collector
	)
end

function Collector:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

-- ─── The thread ──────────────────────────────────────────────────────────────────────

function Collector:_cut()
	local thread = self.thread
	self.thread = nil
	if thread then
		thread.part:Destroy()
		if thread.off then
			thread.off()
		end
	end
end

function Collector:_follow(x: number, z: number)
	local Hud = self.ctx:Get("Hud")
	self:_cut()
	local part = Instance.new("Part")
	part.Name = "WorkThread"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Material = Enum.Material.Neon
	part.Color = Color3.fromRGB(255, 90, 95)
	part.Size = Vector3.new(0.15, 0.15, 1)
	part.Parent = workspace
	self.thread = {
		part = part,
		x = x,
		z = z,
		till = self.clock + Config.COLLECTOR.thread.seconds,
		off = Hud and Hud.Mark and Hud:Mark("work_button", { icon = "star", x = x, z = z, when = "today" }),
	}
end

-- From her toward the thing, a few steps of it: the whole way would hang in the sky.
function Collector:_thread(me: CFrame)
	local thread = self.thread
	local way = (Vector3.new(thread.x, 0, thread.z) - me.Position) * Vector3.new(1, 0, 1)
	if self.clock >= thread.till or way.Magnitude < Config.COLLECTOR.thread.here then
		self:_cut()
		return
	end
	local long = math.min(way.Magnitude, 30)
	local from = me.Position + Vector3.new(0, 2, 0)
	local to = from + way.Unit * long
	thread.part.Size = Vector3.new(0.15, 0.15, long)
	thread.part.CFrame = CFrame.lookAt((from + to) / 2, to)
end

-- ─── Jumps ───────────────────────────────────────────────────────────────────────────

-- Is this the yard of a ranch with a great moon over it?
function Collector:_under(at: Vector3): boolean
	for _, one in Near.yards(self, "made_moon", 3) do
		local plot = one.yard.plot
		if plot and Near.flat(plot.Position, at) < HomeConfig.FENCE then
			return true
		end
	end
	return false
end

function Collector:_jumps(me: CFrame?, dt: number)
	local Mount = self.ctx:Get("Mount")
	if not me or not Mount or Mount:Busy() or not (self.moon or self.ctx.Store:Get("session.Work.stars")) then
		self.jump = {}
		return
	end
	local p = me.Position
	local up = Rules.takeoff(self.jump, p.X, p.Y, p.Z, dt, Config.COLLECTOR.moon.times)
	if up then
		Mount:Fling(up)
		self.ctx.Stage.Fx:Burst("stars", p, { size = 1.4 })
	end
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

function Collector:_find(me: CFrame): (string?, (() -> Vector3)?)
	local Store, at = self.ctx.Store, me.Position
	local have = Store:Get("profile.Work.line") or {}
	local fresh = Store:Get("profile.Work.net") == "fresh"
	local there = fresh and Near.mine(self, "made_net", 2, at, Config.COLLECTOR.net.beyond)
	if there then
		return "net", function()
			return there + Vector3.new(0, 11, 0)
		end
	end
	local line = self.line()
	if line and Near.flat(line:Middle(), at) < Config.LINE.near then
		if (have.button or 0) > 0 and not self.thread then
			return "button", Near.above(self, me)
		elseif (have.stardust or 0) > 0 and not Store:Get("session.Work.stars") then
			return "stardust", Near.above(self, me)
		end
	end
	if fresh and self.still >= STILL and Near.out(self, at) then
		return "net", Near.above(self, me)
	end
	return nil, nil
end

local ICON = { button = "star", stardust = "star", net = "bag" }

function Collector:_offers(me: CFrame?)
	local Mount = self.ctx:Get("Mount")
	local what, over = nil, nil
	if me and Mount and not self.busy and not Mount:Busy() then
		what, over = self:_find(me)
	end
	Near.offer(self, "work.collector", what, what and {
		icon = ICON[what],
		at = over,
		reach = HomeConfig.ROUND[4] + Config.COLLECTOR.net.beyond,
		order = 1.5,
		fn = function()
			Near.use(self, what :: string, nil, function(news)
				if news.x then
					self:_follow(news.x, news.z)
				end
			end, ICON[what])
		end,
	})
end

function Collector:Look(at: Vector3?)
	local me = self:_me()
	local moved = me and self.was and (me.Position - self.was).Magnitude > 1.5
	self.was = me and me.Position
	self.still = if moved or not me then 0 else self.still + 0.25
	self.moon = me ~= nil and self:_under(me.Position)
	self:_offers(at and me)
end

function Collector:Step(dt: number)
	self.clock += dt
	local me = self:_me()
	self:_jumps(me, dt)
	if self.thread and me then
		self:_thread(me)
	end
end

function Collector:Destroy()
	Near.offer(self, "work.collector", nil, nil)
	self:_cut()
end

return Collector
