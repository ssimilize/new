-- A player with a phone for the client specs: a whole flight on the real client and the real server.
return function(t)
	local Sky = t.Content("Sky")
	local Ranch = t.Content("Ranch")
	local Course = t.Shared("Flight", "Course")
	local Vector2, CFrame = t.Roblox.Vector2, t.Roblox.CFrame
	local SHORT = { climb = 5, dive = 4 } -- for what does not need a whole flight
	local PHONE = Vector2.new(568, 320)

	local function start(options: any?)
		options = options or {}
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight" } })
		local p = h:Join()
		for _, line in options.lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = options.clients or { "flight" },
			viewport = options.viewport or PHONE,
			touch = options.touch,
			network = options.network,
		})
		c:Advance(0.5)
		return h, p, c, c.kernel:Get("Flight")
	end

	-- The bang: the server's flight and the phone's, the same numbers on both sides.
	local function launch(h, p, c, flight, more: any?)
		more = more or {}
		local options: any = { by = "jump", base = more.base or 180, jumpers = { "staticat" }, crew = {} }
		for _, line in more.crew or {} do
			table.insert(options.crew, { line = line })
		end
		options.full, options.chain = more.full, if more.full then 5 else nil
		options.rule, options.script, options.seconds = more.rule, more.script, more.seconds
		options.egg, options.id, options.seed = more.egg, more.id, more.seed
		options.opens, options.nest = more.opens, more.nest
		local plan = assert(h:System("Flight"):Fly(p, options))
		local plot = Sky.plot(1)
		local ended = {}
		c.kernel:_cue("Flight.Ended"):Connect(function(result)
			table.insert(ended, result)
		end)
		c.world:Run(function()
			flight:Flyer()
			flight:Begin({
				id = plan.id,
				seed = plan.seed,
				by = "jump",
				base = more.guess or options.base,
				jumpers = options.jumpers,
				crew = more.crew or {},
				grades = {},
				full = more.full == true,
				from = plot * CFrame.new((Ranch.ends(4))),
				more = {
					rule = more.rule,
					script = more.script,
					seconds = more.seconds,
					egg = more.egg,
					opens = more.opens,
					nest = more.nest,
					quiet = more.quiet,
				},
			})
		end)
		return plan, ended
	end

	local function answer(c, flight, plan)
		c.world:Run(function()
			flight:Answer(plan.id, true, { grades = {}, beat = 1, full = false, flight = plan })
		end)
	end

	-- A finger that steers along the line of the course until the flight is home. One frame = 1/30 s.
	local function play(c, flight, plan, options: any?)
		options = options or {}
		local course = Course.climb(plan)
		local finger = nil
		local gain = 0.17
		local centre = Vector2.new(300, 180)
		local clock, used = 0, 0
		while flight:Busy() and clock < 90 do
			local inside = flight._now()
			if inside and options.thumb then
				local phase = inside.phase
				if phase == "climb" or phase == "dive" then
					finger = finger or c:Finger(centre)
					local at = math.min(inside.leg.Now + 0.07, inside.leg.Finish)
					local x, y = Course.lineAt(if phase == "climb" then course else inside.leg.Course, at)
					if inside.over then
						x, y = -x, -y
					end
					finger:Move(centre + Vector2.new(x / gain, -y / gain))
				elseif finger then
					finger:Up()
					finger = nil
				end
			end
			if options.each and inside then
				used += options.each(inside, clock) or 0
			end
			c:Advance(1 / 30, 1 / 30)
			clock += 1 / 30
		end
		if finger then
			finger:Up()
		end
		c:Advance(3)
		return clock, used
	end

	return { start = start, launch = launch, answer = answer, play = play, SHORT = SHORT }
end
