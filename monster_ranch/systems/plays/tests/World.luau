--[[
	World: a server on which one can play: real bodies, lights, friends and bag; where the players run is said by the spec.
		local w = require("./World")(t, { systems?, game? = "hot", time? })
		w.h, w.Big, w.Mount, w.Bag, w.Plays      w.Join(land?, x?, z?) -> player     x, z from the middle of its lawn
		w.Go(player, x, z)                       there at once                      w.At(player) -> x, z from the middle of the lawn
		w.Live(seconds, fn?)                     fn(now) ten times a second         w.Row() -> the row of the lawn
		w.Until(phase, most, fn?) -> seconds     until the lawn has this phase
		w.Run(player, x, z, dt, speed?)          a step in that direction, as fast as her size is here
		w.Chase(player)                          a function for Live: she plays Hot Big as a child would
]]
return function(t, options)
	local o = options or {}
	local Lands = t.Content("Lands")
	local w = { land = o.land or "toon" }
	local systems = { "big", "land", "friends", "mount", "bag", "story" }
	for _, id in o.systems or {} do
		table.insert(systems, id)
	end
	table.insert(systems, "plays")
	w.systems = systems
	if o.names then
		return w
	end
	Lands.choose({ "toon", "plush", "jelly" })
	if not o.h then -- only this game on all lawns
		t.Shared("Plays", "Config").GAMES = { o.game or "hot" }
	end
	local h = o.h or t.TestKernel.new({ systems = systems, startTime = o.time or 1_800_000_100 }) -- a scene has one already
	w.h, w.Big, w.Mount, w.Bag, w.Plays =
		h, h:System("Big"), h:System("Mount"), h:System("Bag"), h:System("Plays")
	w.Rules, w.Hot, w.Config =
		t.Shared("Plays", "Rules"), t.Shared("Plays", "Games.Hot"), t.Shared("Plays", "Config")
	for _, lawn in w.Rules.lawns() do
		if lawn.land == w.land then
			w.at = lawn
		end
	end
	local at = {}
	w.pace = {}
	function w.Row()
		return w.Plays:Row(w.land)
	end
	function w.Go(player, x, z, r)
		at[player] = { x = x, z = z }
		w.Mount:Put(player, w.at.x + x, w.at.y, w.at.z + z, "spec", r)
	end
	function w.At(player)
		return at[player].x, at[player].z
	end
	function w.Join(x, z)
		local p = h:Join()
		h:Advance(1)
		h:Call(p, "Story.Seen", { step = "mama" }) -- the first minute is over
		h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		h:Advance(0.1)
		if x then
			w.Go(p, x, z)
		end
		return p
	end
	function w.Live(seconds, fn)
		for _ = 1, math.ceil(seconds * 10 - 0.001) do
			if fn then
				fn(h.kernel.Clock.Unix())
			end
			h:Advance(0.1)
		end
	end
	function w.Until(phase, most, fn)
		for n = 0, most * 10 do
			if w.Row().phase == phase then
				return n / 10
			end
			w.Live(0.1, fn)
		end
		error(string.format("no %s in %d s: it is %s", phase, most, w.Row().phase))
	end
	function w.Run(player, x, z, dt, speed)
		local mx, mz = w.At(player)
		local d = math.sqrt((x - mx) ^ 2 + (z - mz) ^ 2)
		local go = math.min(speed * dt, d)
		if d > 0.01 then
			mx, mz = mx + (x - mx) / d * go, mz + (z - mz) / d * go
		end
		local r = math.sqrt(mx * mx + mz * mz)
		if r > w.Config.PLAY then
			mx, mz = mx / r * w.Config.PLAY, mz / r * w.Config.PLAY
		end
		w.Go(player, mx, mz)
	end
	function w.Folk(key)
		return w.Row().who[key]
	end
	w.told = {}
	-- after it while it is young, away with it, away from it when it is old
	function w.Chase(player)
		local key = "u" .. player.UserId
		return function(now)
			local state = w.Row().now
			if w.Row().phase ~= "play" or not state or (state.fly and state.fly.key == key) then
				return
			end
			local lawn = w.Plays:_lawn(w.land)
			local mx, mz = w.At(player)
			local hold = state.hold
			if hold and hold.key == key then
				local best, far = nil, 1e9
				for other, body in lawn.bodies do
					local d = (body.x - w.at.x - mx) ^ 2 + (body.z - w.at.z - mz) ^ 2
					if other ~= key and d < far then
						best, far = body, d
					end
				end
				local held = now - hold.since
				local bx, bz = best.x - w.at.x, best.z - w.at.z
				local speed = w.Hot.pace(w.Hot.size(held), true)
				if held > 9 then
					w.Run(player, bx, bz, 0.1, speed)
				else
					w.Run(player, mx * 1.4 - bx * 0.8, mz * 1.4 - bz * 0.8, 0.1, speed)
				end
			elseif hold then
				local body = lawn.bodies[hold.key]
				local late = now - state.born > 14
				local bx, bz = body.x - w.at.x, body.z - w.at.z
				if late then
					w.Run(player, mx * 1.4 - bx, mz * 1.4 - bz, 0.1, w.Hot.FREE)
				else
					w.Run(player, bx, bz, 0.1, w.Hot.FREE)
				end
			end
		end
	end
	return w
end
