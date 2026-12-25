--[[
	Motion: what moves in the interface. One step job runs everything that is awake; at rest it costs nothing.

		Motion.run(function(dt) ... return true end) -> stop     every frame while it returns true; ends with the scope
		Motion.follow(target, { speed, damping, from }) -> Live   a spring behind a number (or a Live one)
		Motion.spring(start, speed, damping, apply) -> spring     spring:To(goal)  :Kick(speed)  :Set(value)  :Stop()
		Motion.tween(seconds, fn, done?) -> stop                  fn(u) with u from 0 to 1
		Motion.after(seconds, fn) -> stop
		Motion.watch(read, update)                                update now, and again in the next frame after what
		                                                          read() reads has changed; outside the effect, so what
		                                                          update makes is not destroyed by the next change

	Reduced motion: springs are where they belong at once. A craft with `fps` (Clay: 12) shows a new pose only so
	many times a second, but what the player touches still answers in the same frame.
]]

local Packages = game:GetService("ReplicatedStorage").Packages

local Live = require(Packages.Live)
local Spring = require(Packages.Spring)
local Trace = require(Packages.Trace)

local Env = require(script.Parent.Env)

local Motion = { Fps = nil :: number? }

local running: { [any]: (number) -> any } = {}
local soon: { [any]: () -> () } = {}
local held = 0

function Motion.step(dt: number)
	if next(soon) ~= nil then
		local list = soon
		soon = {}
		for _, fn in list do
			local ok, err = xpcall(fn, Trace)
			if not ok then
				warn("[UI] an update failed: " .. tostring(err))
			end
		end
	end
	if next(running) == nil then
		held = 0
		return
	end
	held += dt
	local fps = Motion.Fps
	if fps and held + 1e-4 < 1 / fps then
		return
	end
	local elapsed = math.min(held, 0.1)
	held = 0
	for key, fn in table.clone(running) do
		if running[key] == fn then
			local ok, more = xpcall(fn, Trace, elapsed)
			if not ok then
				warn("[UI] a movement failed: " .. tostring(more))
			end
			if (not ok or not more) and running[key] == fn then
				running[key] = nil
			end
		end
	end
end

function Motion.count(): number
	local count = 0
	for _ in running do
		count += 1
	end
	return count
end

local function begin(key: any, fn: (number) -> any)
	running[key] = fn
end

local function stopper(key: any): () -> ()
	local function stop()
		running[key] = nil
	end
	if Live.IsOwned() then
		Live.Cleanup(stop)
	end
	return stop
end

function Motion.run(fn: (number) -> any): () -> ()
	local key = {}
	begin(key, fn)
	return stopper(key)
end

function Motion.spring(start: any, speed: number, damping: number, apply: (any) -> ())
	local body = Spring.new(start, speed, damping)
	local self = { Body = body }
	local function frame(dt: number)
		body:Step(dt)
		if body:Asleep(self.Near or 0.002) then
			body:Set(body.Goal)
			apply(body.Position)
			return false
		end
		apply(body.Position)
		return true
	end
	function self.To(_, goal: any)
		if Env.calm() then
			self:Set(goal)
			return
		end
		body.Goal = goal
		begin(self, frame)
	end
	function self.Kick(_, velocity: any)
		if not Env.calm() then
			body:Kick(velocity)
			begin(self, frame)
		end
	end
	function self.Set(_, value: any)
		body:Set(value)
		running[self] = nil
		apply(value)
	end
	-- Jumps to a place on the way and goes on from there: the first frame of a press.
	function self.Jump(_, value: any)
		body.Position = value
		apply(value)
	end
	function self.Stop(_)
		running[self] = nil
	end
	apply(start)
	stopper(self)
	return self
end

function Motion.follow(target: any, options: any?): any
	local o = options or {}
	local function read(): any
		return if type(target) == "number" then target else target()
	end
	local first = Live.Untrack(read)
	local start = if o.from ~= nil then o.from else first
	local value = Live.Value(start)
	-- `start`, not value(): made inside a function child, reading it here would build the whole child again with every step.
	local spring = Motion.spring(start, o.speed or 3, o.damping or 0.7, function(now)
		value(now)
	end)
	spring.Near = o.near
	Live.Effect(function()
		local goal = read()
		Live.Untrack(function()
			spring:To(goal)
			return nil
		end)
	end)
	return value
end

function Motion.tween(seconds: number, fn: (number) -> (), done: (() -> ())?): () -> ()
	local u = 0
	fn(0)
	return Motion.run(function(dt)
		u = math.min(1, u + dt / math.max(seconds, 1e-3))
		fn(u)
		if u >= 1 then
			if done then
				done()
			end
			return false
		end
		return true
	end)
end

function Motion.after(seconds: number, fn: () -> ()): () -> ()
	local left = seconds
	return Motion.run(function(dt)
		left -= dt
		if left <= 0 then
			fn()
			return false
		end
		return true
	end)
end

function Motion.watch(read: () -> any, update: () -> ())
	local started = false
	Live.Effect(function()
		read()
		if started then
			soon[update] = update
		end
	end)
	started = true
	Live.Cleanup(function()
		soon[update] = nil
	end)
	update()
end

return Motion
