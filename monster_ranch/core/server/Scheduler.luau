--[[
	Scheduler: timed callbacks driven by the kernel's clock.
	In Roblox, Step() runs every Heartbeat. In tests, TestKernel advances a manual clock
	and calls Step(), which makes every timer deterministic. Meter (Traffic) hears how long each job took while it runs.
]]

-- Fifteen systems have a job of one second, and all began together: without this they would strike in one heartbeat for ever.
local Trace = require(game:GetService("ReplicatedStorage").Packages.Trace)

local SELDOM, SHARE = 0.5, 0.003 -- jobs of so many seconds and more take together so much of a heartbeat, the rest wait for the next

local Scheduler = {}
Scheduler.__index = Scheduler

function Scheduler.new(clock)
	return setmetatable({ _clock = clock, _jobs = {}, _nextId = 0 }, Scheduler)
end

local function add(self, due: number, interval: number?, fn, name: string?)
	self._nextId += 1
	local job =
		{ id = self._nextId, due = due, interval = interval, fn = fn, name = name or "job", active = true }
	table.insert(self._jobs, job)
	return {
		Cancel = function()
			job.active = false
		end,
	}
end

-- Runs `fn(dt)` every `interval` seconds (first run after one interval).
function Scheduler:Every(interval: number, fn: (number) -> (), name: string?)
	assert(interval > 0, "interval must be positive")
	return add(self, self._clock.Precise() + interval, interval, fn, name)
end

function Scheduler:After(delay: number, fn: () -> (), name: string?)
	return add(self, self._clock.Precise() + math.max(0, delay), nil, fn, name)
end

function Scheduler:Step()
	local now = self._clock.Precise()
	local jobs = self._jobs
	local i, spent = 1, 0
	while i <= #jobs do
		local job = jobs[i]
		-- Spread is set where the game really runs: a spec counts on every beat.
		local waits = self.Spread
			and spent > SHARE
			and job.interval
			and job.interval >= SELDOM
			and now < job.due + job.interval * 0.3
		if not job.active then
			table.remove(jobs, i)
		elseif now >= job.due and not waits then
			local dt = if job.interval then job.interval else 0
			local meter = self.Meter
			local began = if meter then meter:Now() else nil
			local ok, err = xpcall(job.fn, Trace, dt)
			if began then
				local cost = (meter:Now() or began) - began
				meter:Worked(job.name, cost)
				spent += if job.interval and job.interval >= SELDOM then cost else 0
			end
			if not ok then
				warn(string.format("[Scheduler] %s failed: %s", job.name, tostring(err)))
			end
			if job.interval and job.active then
				-- Catch up without running a burst of missed ticks.
				job.due = math.max(job.due + job.interval, now)
				i += 1
			else
				job.active = false
				table.remove(jobs, i)
			end
		else
			i += 1
		end
	end
end

return Scheduler
