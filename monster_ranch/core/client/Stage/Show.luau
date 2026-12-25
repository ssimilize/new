--[[
	Show: a timed show. Steps run in order on the time of the stage; skipping runs what is left at once, in order,
	so nothing a show does can get lost.

		local show = Show.run(stage, { { 0, fn }, { 0.4, fn }, hide = true })
		show:Skip()     show.Done()     show:Then(fn)     show:Stop()   ends it without the rest

	A step is called with true when it is skipped: set the end state, leave out the effects.
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)
local Trace = require(game:GetService("ReplicatedStorage").Packages.Trace)

local Show = {}

-- steps: Steps; speed: Live number; hud(on): hides or brings back what is on the screen
function Show.run(steps: any, speed: () -> number, hud: (boolean) -> (), show: any): any
	local list = table.clone(show)
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	local handle: any = { Done = Live.Value(false) }
	local time, nextStep, job, done = 0, 1, nil, false
	local after: { () -> () } = {}

	local function call(fn: any, ...: any)
		local ok, err = xpcall(fn, Trace, ...)
		if not ok then
			warn("[Stage] a show step failed: " .. tostring(err))
		end
	end
	local function finish()
		if done then
			return
		end
		done = true
		if job then
			job:Disconnect()
		end
		if show.hide then
			hud(true)
		end
		handle.Done(true)
		for _, fn in after do
			call(fn)
		end
	end
	local function advance(skipping: boolean)
		while nextStep <= #list and (skipping or list[nextStep][1] <= time + 1e-6) do
			nextStep += 1
			call(list[nextStep - 1][2], skipping)
		end
		if nextStep > #list then
			finish()
		end
	end

	function handle.Skip()
		advance(true)
	end
	function handle.Stop()
		nextStep = #list + 1
		finish()
	end
	handle.Destroy = handle.Stop
	function handle.Then(_, fn: () -> ())
		if done then
			call(fn)
		else
			table.insert(after, fn)
		end
	end

	if show.hide then
		hud(false)
	end
	job = steps:Add(function(dt)
		time += dt * speed()
		if not done then
			advance(false)
		end
	end, { name = "Stage.Show" })
	advance(false)
	return handle
end

return Show
