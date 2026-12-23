--!strict
--[[
	Spring: a damped spring, solved exactly, so it is stable at any frame time.

		local spring = Spring.new(0, 4, 0.6)   start, swings a second, damping (1 = no overshoot)
		spring.Goal = 1
		local x = spring:Step(dt)
		spring:Kick(8)                          adds speed: a bounce without a new goal
		spring:Set(1)                           there at once, at rest
		spring:Asleep()                         close enough to the goal and slow enough to stop drawing

	Works for numbers, Vector2 and Vector3 (anything with + - and * by a number).
	Spring.solve(x, v, goal, speed, damping, dt) -> x, v   is the same without an object.
]]

export type Spring<T> = {
	Position: T,
	Velocity: T,
	Goal: T,
	Speed: number,
	Damping: number,
	Step: (Spring<T>, number) -> T,
	Kick: (Spring<T>, T) -> (),
	Set: (Spring<T>, T) -> (),
	Asleep: (Spring<T>, number?) -> boolean,
}

local Spring = {}
Spring.__index = Spring

function Spring.solve(x: any, v: any, goal: any, speed: number, damping: number, dt: number): (any, any)
	if dt <= 0 then
		return x, v
	end
	local w = 2 * math.pi * speed
	local offset = x - goal
	local decay = math.exp(-damping * w * dt)
	if math.abs(damping - 1) < 1e-4 then
		local j = v + offset * w
		return goal + (offset + j * dt) * decay, (v - j * (w * dt)) * decay
	elseif damping < 1 then
		local wd = w * math.sqrt(1 - damping * damping)
		local cos, sin = math.cos(wd * dt), math.sin(wd * dt)
		local j = (v + offset * (damping * w)) * (1 / wd)
		return goal + (offset * cos + j * sin) * decay,
			(v * cos - (offset * (w * w) + v * (damping * w)) * (sin / wd)) * decay
	end
	local root = w * math.sqrt(damping * damping - 1)
	local r1, r2 = -damping * w + root, -damping * w - root
	local c2 = (v - offset * r1) * (1 / (r2 - r1))
	local c1 = offset - c2
	local e1, e2 = math.exp(r1 * dt), math.exp(r2 * dt)
	return goal + c1 * e1 + c2 * e2, c1 * (r1 * e1) + c2 * (r2 * e2)
end

function Spring.new<T>(start: T, speed: number?, damping: number?): Spring<T>
	return (
		setmetatable({
			Position = start,
			Velocity = (start :: any) * 0,
			Goal = start,
			Speed = speed or 4,
			Damping = damping or 1,
		}, Spring) :: any
	) :: Spring<T>
end

function Spring.Step(self: any, dt: number): any
	self.Position, self.Velocity =
		Spring.solve(self.Position, self.Velocity, self.Goal, self.Speed, self.Damping, dt)
	return self.Position
end

function Spring.Kick(self: any, velocity: any)
	self.Velocity += velocity
end

function Spring.Set(self: any, position: any)
	self.Position, self.Goal, self.Velocity = position, position, position * 0
end

local function size(value: any): number
	return if type(value) == "number" then math.abs(value) else value.Magnitude
end

function Spring.Asleep(self: any, near: number?): boolean
	local limit = near or 0.001
	return size(self.Position - self.Goal) < limit and size(self.Velocity) < limit * 10
end

return Spring
