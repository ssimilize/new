--[[
	Steps: everything that runs every frame, on one RenderStepped connection. Systems use
	ctx:OnStep(fn, { hz?, name }).

		local job = steps:Add(function(dt) ... end, { name = "Seesaw.Arm", hz = 30 })
		job:Disconnect()
		steps:Costs()   { { name, hz, calls, averageMs, peakMs } }, dearest first
		steps:Reset()   counts from here

	hz runs the job at most that often; dt is always the true time since its own last run. A job that
	fails is reported once, until it has worked again, and never stops the others. It must not yield.
]]

local RunService = game:GetService("RunService")

local Steps = { Clock = os.clock } -- tests put a real clock here: their os.clock is the game's time
Steps.__index = Steps

function Steps.new()
	return setmetatable({ _jobs = {}, _connection = nil }, Steps)
end

function Steps:Add(fn: (number) -> (), options: { name: string, hz: number? })
	assert(type(fn) == "function", "OnStep expects a function")
	assert(type(options) == "table" and type(options.name) == "string", 'OnStep needs { name = "..." }')
	local hz = options.hz
	assert(hz == nil or hz > 0, "hz must be above 0")
	local job = {
		name = options.name,
		fn = fn,
		hz = hz,
		period = if hz then 1 / hz else 0,
		due = 0, -- time towards the next run
		elapsed = 0, -- time since the last run
		active = true,
		failing = false,
		calls = 0,
		total = 0,
		peak = 0,
	}
	table.insert(self._jobs, job)
	if not self._connection then
		self._connection = RunService.RenderStepped:Connect(function(dt)
			self:_step(dt)
		end)
	end
	return {
		Disconnect = function()
			job.active = false
		end,
	}
end

function Steps:_step(dt: number)
	local jobs = self._jobs
	local gone = false
	-- Jobs added by a job start in the next frame.
	for i = 1, #jobs do
		local job = jobs[i]
		if not job.active then
			gone = true
			continue
		end
		job.elapsed += dt
		job.due += dt
		if job.due + 1e-6 < job.period then
			continue
		end
		-- Keep the rest, so 30 a second stays 30 at 50 frames; after a long frame, start afresh.
		job.due = if job.due < 2 * job.period then math.max(0, job.due - job.period) else 0
		local elapsed = job.elapsed
		job.elapsed = 0
		debug.profilebegin(job.name)
		local clock = Steps.Clock
		local started = clock()
		local ok, err = xpcall(job.fn, debug.traceback, elapsed)
		local cost = clock() - started
		debug.profileend()
		job.calls += 1
		job.total += cost
		job.peak = math.max(job.peak, cost)
		if not ok and not job.failing then
			warn(string.format("[Steps] %s failed: %s", job.name, tostring(err)))
		end
		job.failing = not ok
	end
	if gone then
		for i = #jobs, 1, -1 do
			if not jobs[i].active then
				table.remove(jobs, i)
			end
		end
	end
end

function Steps:Reset()
	for _, job in self._jobs do
		job.calls, job.total, job.peak = 0, 0, 0
	end
end

-- What each job costs, for the performance page. Averages run since the job was added or since Reset.
function Steps:Costs(): { { name: string, hz: number?, calls: number, averageMs: number, peakMs: number } }
	local list = {}
	for _, job in self._jobs do
		if job.active then
			table.insert(list, {
				name = job.name,
				hz = job.hz,
				calls = job.calls,
				averageMs = if job.calls > 0 then job.total / job.calls * 1000 else 0,
				peakMs = job.peak * 1000,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.averageMs > b.averageMs
	end)
	return list
end

return Steps
