--[[
	Party: several phones at once on one server. Each is a function that plays as if it were alone; when it waits, the
	clock of the server runs on for everybody.

		local Party = require("./Party")(t)
		Party.run(h, { function(mine) mine:Advance(2) mine:Call(player, "Together.Join", {}) end, ... })
		Party.great(mine, player, { thumb = Pilot.GOOD, sides = true })   join, tap, fly, land -> Result, Go
]]
return function(t)
	local Pilot = require("../../flight/tests/Pilot")(t)
	local Course = t.Shared("Flight", "Course")

	local Party = { Pilot = Pilot }
	local STEP = 0.25

	function Party.run(h, jobs)
		local rows = {}
		for index, job in jobs do
			local mine = setmetatable({
				Advance = function(_, seconds)
					coroutine.yield(seconds)
				end,
			}, {
				__index = function(_, name)
					local value = h[name]
					return if type(value) == "function"
						then function(_, ...)
							return value(h, ...)
						end
						else value
				end,
			})
			rows[index] = {
				wake = 0,
				thread = coroutine.create(function()
					return job(mine)
				end),
			}
		end
		local now, results, open = 0, {}, #rows
		while open > 0 do
			assert(now < 900, "the party never ends")
			for index, row in rows do
				while not row.done and row.wake <= now + 1e-6 do
					local ok, value = coroutine.resume(row.thread)
					if not ok then
						error(debug.traceback(row.thread, tostring(value)), 2)
					elseif coroutine.status(row.thread) == "dead" then
						row.done, results[index] = true, value or false
						open -= 1
					else
						row.wake = math.max(row.wake, now) + value
					end
				end
			end
			if open > 0 then
				h:Advance(STEP)
				now += STEP
			end
		end
		return results
	end

	-- Perfect taps for a launch the server has begun.
	function Party.taps(mine, player, launch, beat)
		mine:Advance(launch.last + 0.2)
		return mine:Call(player, "Seesaw.Taps", {
			id = launch.id,
			taps = table.create(#launch.jumpers, beat or 0),
		}).flight
	end

	-- One normal jump with whatever stands on the ramp, down to the Result.
	function Party.jump(mine, player, options)
		local launch = mine:Call(player, "Seesaw.Jump", { id = mine:Client(player).session.Flight.next.id })
		local plan = Party.taps(mine, player, launch)
		return Pilot.play(mine, player, plan, options), launch, plan
	end

	-- Everything of the Great Launch. The pad must be open.
	function Party.great(mine, player, options)
		options = options or {}
		local answer = mine:Call(player, "Together.Join", {})
		local seen = #mine:Events(player, "Together.Go")
		while #mine:Events(player, "Together.Go") == seen do
			mine:Advance(0.25)
			if mine.kernel.Clock.Unix() > answer.at + 2 then
				return nil
			end
		end
		local go = mine:LastEvent(player, "Together.Go").payload
		local plan = Party.taps(mine, player, go.launch)
		if options.sides then
			-- A phone tells the rings it passed; one that lies says so of every one there is.
			local rings = {}
			for _, item in Course.climb(plan).items do
				if item.kind == "ring" and #rings < 12 then
					table.insert(rings, math.floor(item.t * 100 + 0.5))
				end
			end
			mine:Call(player, "Together.Side", { t = 100, x = 10, y = -5, rings = rings })
		end
		return Pilot.play(mine, player, plan, options), go, plan
	end

	return Party
end
