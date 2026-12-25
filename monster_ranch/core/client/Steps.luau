--[[
	Steps: everything that runs every frame, on one RenderStepped connection. Systems use
	ctx:OnStep(fn, { hz?, name }).

		local job = steps:Add(function(dt) ... end, { name = "Seesaw.Arm", hz = 30 })
		job:Disconnect()
		steps:Costs()   { { name, hz, calls, averageMs, peakMs } }, dearest first
		steps:Reset()   counts from here
		steps:Long()    the long frames, in order: { at, frame, ours, name, ms, covered }: seconds since the start, ms from the
		                frame before, ms of all jobs together, the dearest job and its ms, and was the cover still closed

	hz runs the job at most that often, and seldom ones (10 and less) a frame or a few later when others of them were dear; dt is always the true time since its own last run. A job that
	fails is reported once, until it has worked again, and never stops the others.
	A job must not yield. One that does is named once; the others still get their turn in the same frame, and it runs
	beside them from then on.
]]

local Trace = require(game:GetService("ReplicatedStorage").Packages.Trace)

local RunService = game:GetService("RunService")

local Cover = require(script.Parent.Cover)

local SLOW, SHARE = 10, 0.002 -- jobs of at most so many a second take no more than this of one frame together: the rest a frame later
local LONG = { ours = 0.008, frame = 0.034, most = 200 } -- what is written down, and how much of it

local Steps = { Clock = os.clock } -- tests put a real clock here: their os.clock is the game's time
Steps.__index = Steps

function Steps.new()
	return setmetatable(
		{ _jobs = {}, _connection = nil, _turn = 0, _at = nil :: number?, _long = {}, _born = os.clock() },
		Steps
	)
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
			local first: number? = 1
			while first do
				self._turn += 1
				self._at = nil
				task.spawn(self._step, self, dt, first)
				local held = self._at -- the step has not come past this job: it yielded
				first = nil
				if held then
					local late = self._jobs[held]
					late.yields = true
					warn(string.format("[Steps] %s yields: put what waits into task.spawn", late.name))
					first = held + 1
				end
			end
		end)
	end
	return {
		Disconnect = function()
			job.active = false
		end,
	}
end

function Steps:_step(dt: number, first: number)
	local jobs = self._jobs
	local gone = false
	local turn = self._turn
	local ours, dearest, most, slow = 0, "", 0, 0
	if first == 1 then
		Cover.Frame(dt)
	end
	-- Jobs added by a job start in the next frame.
	for i = first, #jobs do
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
		-- Not all of them in one frame: those that began together would strike together for ever.
		local seldom = job.hz ~= nil and job.hz <= SLOW
		if seldom and slow > SHARE and job.due < job.period * 1.5 then
			continue
		end
		-- Keep the rest, so 30 a second stays 30 at 50 frames; after a long frame, start afresh.
		job.due = if job.due < 2 * job.period then math.max(0, job.due - job.period) else 0
		local elapsed = job.elapsed
		job.elapsed = 0
		if job.yields then
			task.spawn(job.fn, elapsed)
			continue
		end
		self._at = i
		debug.profilebegin(job.name)
		local clock = Steps.Clock
		local started = clock()
		local ok, err = xpcall(job.fn, Trace, elapsed)
		local cost = clock() - started
		debug.profileend()
		if self._turn ~= turn then
			return -- it yielded, and the frame has gone on without it
		end
		self._at = nil
		job.calls += 1
		job.total += cost
		ours += cost
		slow += if seldom then cost else 0
		if cost > most then
			dearest, most = job.name, cost
		end
		job.peak = math.max(job.peak, cost)
		if not ok and not job.failing then
			warn(string.format("[Steps] %s failed: %s", job.name, tostring(err)))
		end
		job.failing = not ok
	end
	if (ours > LONG.ours or dt > LONG.frame) and #self._long < LONG.most then
		table.insert(self._long, {
			at = os.clock() - self._born,
			frame = dt * 1000,
			ours = ours * 1000,
			name = dearest,
			ms = most * 1000,
			covered = Cover.Closed(),
		})
	end
	if gone then
		for i = #jobs, 1, -1 do
			if not jobs[i].active then
				table.remove(jobs, i)
			end
		end
	end
end

function Steps:Long(): { any }
	return self._long
end

function Steps:Reset()
	table.clear(self._long)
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
