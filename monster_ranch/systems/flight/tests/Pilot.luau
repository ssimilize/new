--[[
	Pilot: a phone for specs and measurements, with a thumb that is as good as you say, frames that stutter and a
	network that loses calls. It flies a course the way the client must and lets the judge read its calls.

		local Pilot = require("./Pilot")(t)
		local flight = Pilot.fly(plan, course, { fps = 30, lag = 0.25, loss = 0.1, seed = 3, thumb = Pilot.GOOD })
		flight.tally      what the phone counted        flight.judge.tally      what the server counted
]]

return function(t)
	local Config = t.Shared("Flight", "Config")
	local Course = t.Shared("Flight", "Course")
	local Judge = t.Shared("Flight", "Judge")
	local Tally = t.Shared("Flight", "Tally")
	local Rng = t.Package("Rng")

	local Pilot = {
		-- noise: studs the thumb is off; lapse: times a second it stops looking; side: takes the other branch;
		-- tricks: share of the ready moments it uses
		NEW = { noise = 2.4, lapse = 0.25, side = 0.5, tricks = 0.3, late = 0.06 },
		USUAL = { noise = 1.5, lapse = 0.1, side = 0.3, tricks = 0.6, late = 0.03 },
		GOOD = { noise = 0.9, lapse = 0.03, side = 0.15, tricks = 0.9, late = 0.01 },
		BEST = { noise = 0.2, lapse = 0, side = 0, tricks = 1, late = 0 },
		NONE = { noise = 0, lapse = 0, side = 0, tricks = 0, late = 0, still = true },
	}

	-- The other branch by eighth: { x, y } where stars hang beside the line.
	local function branches(course)
		local side = {}
		for _, item in course.items do
			if item.kind == "star" and not item.line then
				side[math.floor(item.t / Config.STEP + 1e-6)] = { item.x, item.y }
			end
		end
		return side
	end

	function Pilot.fly(plan, course, options)
		options = options or {}
		local thumb = options.thumb or Pilot.USUAL
		local rng = Rng.new(options.seed or 1)
		local fps, lag, loss = options.fps or 60, options.lag or 0, options.loss or 0
		local judge = options.judge or Judge.new(plan, course, options.worth)
		local tally = options.tally or Tally.new(plan, options.worth)
		local items, side = course.items, branches(course)

		local real, now = 0, 0 -- seconds since the launch; course time
		local x, y, handX, handY = 0, 0, 0, 0
		local offX, offY = 0, 0
		local index = 1
		local lapse, frozen, branch, forked = 0, nil, false, -1
		local shove = nil
		local way, caught, hit, used = { 0, 0, 0 }, {}, {}, {}
		local sampled, called = 0, 0
		local answered = 0
		local calls = {} -- { arrives, answers?, packet }

		local function sample(at, sx, sy)
			table.insert(way, math.floor(at * 100 + 1e-6))
			table.insert(way, math.floor(sx * 10 + 0.5))
			table.insert(way, math.floor(sy * 10 + 0.5))
		end
		local function keep(list, time)
			local out = {}
			for _, entry in list do
				if time(entry) >= answered - 1e-6 then
					table.insert(out, entry)
				end
			end
			return out
		end
		local function call()
			local from = {}
			for i = 1, #way, 3 do
				if way[i] / 100 > answered + 1e-6 then
					table.move(way, i, i + 2, #from + 1, from)
				end
			end
			local lost = rng:Chance(loss)
			local arrives = if lost and rng:Chance(0.5) then nil else real + lag * rng:Float(0.8, 1.6)
			table.insert(calls, {
				arrives = arrives,
				answers = if lost or not arrives then nil else arrives + lag * rng:Float(0.8, 1.6),
				packet = {
					way = from,
					caught = keep(caught, function(i)
						return if items[i].kind == "cell" then math.huge else items[i].t
					end),
					hit = keep(hit, function(i)
						return items[i].t
					end),
					used = keep(used, function(row)
						return row.t / 100
					end),
				},
			})
		end
		local function server()
			for _, row in calls do
				if row.arrives and row.arrives <= real then
					row.at = Judge.feed(judge, row.packet, row.arrives - lag + Config.EARLY)
					row.arrives = nil
				end
				if row.answers and row.answers <= real then
					answered = math.max(answered, row.at)
					row.answers = nil
				end
			end
		end

		-- Where the thumb wants the body in a moment.
		local function wish(at)
			if thumb.still then
				return 0, 0
			end
			local step = math.floor(at / Config.STEP)
			if side[step] then
				if forked ~= step - 1 and forked ~= step then
					branch = rng:Chance(thumb.side)
				end
				forked = step
				if branch then
					return side[step][1], side[step][2]
				end
			end
			return Course.lineAt(course, at)
		end

		local function item(i, bx, by)
			local row = items[i]
			if row.kind == "cell" then
				return
			end
			local touched = Tally.touches(tally, row, bx, by)
			if touched then
				table.insert(if row.kind == "hazard" then hit else caught, i)
			end
			local _, what = Tally.pass(tally, row, touched)
			if what == "hit" then
				local far = Config.HAZARDS[row.hazard].shove
				local angle = rng:Float(0, 2 * math.pi)
				shove = { left = 0.3, x = math.cos(angle) * far / 0.3, y = math.sin(angle) * far / 0.3 }
			end
		end

		local finish = course.seconds
		while true do
			local dt = 1 / fps * rng:Float(0.8, 1.2)
			if options.hitch and rng:Chance(options.hitch / fps) then
				dt += rng:Float(0.2, 0.7)
			end
			real += dt
			server()
			local before, bx, by = now, x, y
			now = math.min(finish, Tally.advance(tally, now, dt))
			if now > before then
				-- the thumb
				local wander = math.sqrt(dt / 0.25)
				offX += -offX * dt / 0.5 + rng:Float(-1.73, 1.73) * thumb.noise * wander
				offY += -offY * dt / 0.5 + rng:Float(-1.73, 1.73) * thumb.noise * wander
				lapse -= dt
				if lapse <= 0 and rng:Chance(thumb.lapse * dt) then
					lapse = 0.6
				end
				if lapse <= 0 then
					frozen = nil
				end
				local wx, wy = wish(math.min(finish, now + 0.08 - thumb.late))
				if lapse > 0 then
					frozen = frozen or { wx, wy }
					wx, wy = frozen[1], frozen[2]
				end
				local follow = 1 - math.exp(-dt / 0.08)
				handX += Tally.across(tally, { place = 0 }, wx - handX) * follow
				handY += (wy - handY) * follow
				-- the body
				local dx, dy = handX + offX - x, handY + offY - y
				local far = math.sqrt(dx * dx + dy * dy)
				local step = math.min(far, Config.SPEED * dt)
				if far > 0 then
					x += dx / far * step
					y += dy / far * step
				end
				if shove then
					local push = math.min(dt, shove.left)
					x += shove.x * push
					y += shove.y * push
					shove.left -= push
					shove = if shove.left > 0 then shove else nil
				end
				if Tally.active(tally, "bolt", now) then
					x, y = Course.lineAt(course, now)
				end
				x, y = math.clamp(x, -Config.ACROSS, Config.ACROSS), math.clamp(y, -Config.UP, Config.UP)

				-- items at their own moment
				local at = math.floor(now * 100 + 1e-6) / 100
				while items[index] and items[index].t <= at do
					local f = math.clamp((items[index].t - before) / (now - before), 0, 1)
					local ix, iy = bx + (x - bx) * f, by + (y - by) * f
					if Tally.active(tally, "bolt", items[index].t) then
						ix, iy = Course.lineAt(course, items[index].t)
					end
					item(index, ix, iy)
					index += 1
				end
				-- places, also inside a long frame
				while sampled + Config.SAMPLE < now or (now == finish and sampled < finish) do
					sampled = if now - sampled > 2 * Config.SAMPLE then sampled + Config.SAMPLE else now
					local f = (sampled - before) / (now - before)
					sample(sampled, bx + (x - bx) * f, by + (y - by) * f)
				end
				-- tricks
				for slot in plan.crew do
					if
						tally.ready[slot] <= at
						and at < finish - 1
						and rng:Chance(1 - (1 - thumb.tricks) ^ (dt * 1.5))
					then
						if Tally.trick(tally, slot, at) then
							table.insert(used, { slot = slot, t = math.floor(at * 100 + 0.5) })
						end
					end
				end
			end
			if options.frame then
				options.frame(now, x, y, tally)
			end
			if
				real - called >= Config.REPORT or (now == finish and sampled == finish and called < finish)
			then
				called = real
				call()
			end
			if answered >= finish - 1e-6 or (tally.over and answered >= tally.over) or real > finish * 3 then
				break
			end
		end
		return {
			tally = tally,
			judge = judge,
			seconds = real,
			way = way,
			caught = caught,
			hit = hit,
			used = used,
		}
	end

	-- ─── Against the real server ─────────────────────────────────────────────────────

	-- What of a flown leg lies in (from, to], as a call.
	local function piece(course, flown, id: number, from: number, to: number)
		local packet = { id = id, way = {}, caught = {}, hit = {}, used = {} }
		for i = 1, #flown.way, 3 do
			local at = flown.way[i] / 100
			if at > from + 1e-6 and at <= to + 1e-6 then
				table.move(flown.way, i, i + 2, #packet.way + 1, packet.way)
			end
		end
		for _, name in { "caught", "hit" } do
			for _, index in flown[name] do
				local item = course.items[index]
				if item.kind == "cell" or (item.t >= from - 1e-6 and item.t <= to + 1e-6) then
					table.insert(packet[name], index)
				end
			end
		end
		for _, use in flown.used do
			if use.t / 100 >= from - 1e-6 and use.t / 100 <= to + 1e-6 then
				table.insert(packet.used, use)
			end
		end
		return packet
	end

	-- Sends a flown leg while the server's clock runs, up to second `to`. Returns the packet of what is left.
	local function send(h, player, plan, leg: number, course, flown, to: number)
		local at = 0
		while at < to - 1.2 do
			h:Advance(1)
			at += 1
			local packet = piece(course, flown, plan.id, math.max(0, at - 1.4), at)
			packet.leg = leg
			h:Call(player, "Flight.Report", packet)
		end
		h:Advance(to - at)
		return piece(course, flown, plan.id, math.max(0, at - 0.4), to)
	end
	Pilot.send, Pilot.piece = send, piece

	-- A thumb over the way home: glow rings on its line, the cell when there is one.
	function Pilot.dive(plan, metres: number, coat: string?, options)
		local course = Course.dive(plan, metres, coat)
		local flown = Pilot.fly(plan, course, options)
		for index, item in course.items do
			if item.kind == "cell" and options.cell ~= false then
				-- Over into the cloud after the third ring, and back as soon as it has struck.
				local from, to = item.t + 0.1, item.t + 0.3 + Config.CELL_STAY
				for i = 1, #flown.way, 3 do
					local at = flown.way[i] / 100
					if at >= from and at <= to then
						flown.way[i + 1], flown.way[i + 2] = math.floor(item.x * 10), math.floor(item.y * 10)
					end
				end
				local kept = {}
				for _, caught in flown.caught do
					if course.items[caught].t < from or course.items[caught].t > to then
						table.insert(kept, caught)
					end
				end
				flown.caught = kept
				table.insert(flown.caught, index)
			end
		end
		return course, flown
	end

	-- A whole flight through the server's own door, after Flight:Start. options: thumb, seed, nest, tap (milliseconds),
	-- stop ("climb", "top", "dive": goes no further). Returns the Result, or what the last step answered.
	function Pilot.play(h, player, plan, options)
		options = options or {}
		local Scripts = t.Shared("Flight", "Scripts")
		local how = {
			thumb = options.thumb or Pilot.GOOD,
			seed = options.seed or plan.seed,
			fps = 30,
			worth = function(place)
				return h:System("Worlds"):StarValue(player, place)
			end,
		}
		local climb = Scripts.climb(plan) or Course.climb(plan)
		local up = Pilot.fly(plan, climb, how)
		if options.stop == "climb" then
			send(h, player, plan, 1, climb, up, plan.climb / 2)
			return up
		end
		local last = send(h, player, plan, 1, climb, up, plan.climb)
		last.t = math.floor(plan.climb * 100 + 0.5)
		local top = h:Call(player, "Flight.Top", last)
		h:Advance(plan.turn)
		if options.stop == "top" then
			return top, up
		end
		local pick = h:Call(player, "Flight.Pick", { id = plan.id, nest = options.nest or top.nest })
		local dive, down = Pilot.dive(plan, top.metres, pick.coat or nil, how)
		if options.stop == "dive" then
			send(h, player, plan, 2, dive, down, dive.seconds / 2)
			return pick, top, up
		end
		last = send(h, player, plan, 2, dive, down, dive.seconds)
		last.tap = options.tap
		return h:Call(player, "Flight.Land", last), pick, top, up
	end

	return Pilot
end
