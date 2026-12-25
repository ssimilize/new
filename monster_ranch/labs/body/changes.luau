--[[
	Changes: the eye while she becomes another size, with the real body numbers (Motion) and the real spring of her size (Body:_to):
	every size to every other, standing, at a gallop and at the top of a jump, for many monsters. In every sixtieth of a second: is the
	eye inside her own drawn body, how far does it jump, is the hero (or she) in the picture?

		lune run labs/body/changes [line of one monster] [from] [to]
]]
local process = require("@lune/process")
local bench = require("./bench")
local Sight, Rules, solids, height, FRAME = bench.Sight, bench.Rules, bench.solids, bench.height, bench.FRAME
local V3 = bench.roblox.Vector3.new
local Motion, Config = bench.Loader.get("Systems.Mount.Motion"), bench.Loader.get("Systems.Mount.Config")
local Seats, Spring = bench.Loader.get("Systems.Mount.Seats"), bench.Loader.get("Packages.Spring")
local ONLY, FROM, TO = process.args[1], tonumber(process.args[2]), tonumber(process.args[3])
local CROWN = { V3(0, 0.795, -0.17), V3(0, 0.821, -0.176), V3(0, 0.887, -0.268), V3(0, 0.989, -0.345) }
local SWING = 0.12 -- Body
local WORDS = { "kitten", "horse", "house", "hill" }

local lines = {}
for i = 1, #bench.lines, if ONLY then 1 else 3 do
	if not ONLY or bench.lines[i] == ONLY then
		table.insert(lines, bench.lines[i])
	end
end
if not ONLY and not table.find(lines, "staticat") then
	table.insert(lines, "staticat")
end

local world: any = { ground = height }
for _, name in { "Floor", "Push", "Roof" } do
	world[string.lower(name)] = function(...)
		return solids[name](solids, ...)
	end
end

local bad, frames, all, worst, wild = {}, 0, 0, 0, ""
for _, line in lines do
	for from = FROM or 0, FROM or 3 do
		for to = TO or 0, TO or 3 do
			if from == to then
				continue
			end
			for number, story in { "stands", "runs", "jumps" } do
				local x, z = 60, -300 -- free lawn
				local me = Motion.new(x, height(x, z), z, 0, from)
				local tall, swell = Rules.SIZES[from + 1].studs, nil :: any
				local critter = {}
				local function hull(): any
					return Sight.hull(line, me.size + 1)
				end
				local function who(): any
					return {
						at = V3(me.x, me.y, me.z),
						yaw = me.yaw,
						size = me.size,
						tall = tall,
						speed = Motion.speed(me) / Rules.SIZES[me.size + 1].speed,
						moving = Motion.speed(me) > 2,
						air = me.air,
						head = if me.size >= 2 then CROWN[me.size + 1] * tall else nil,
						seats = Seats[line],
						hull = hull(),
						critter = critter,
					}
				end
				local now = who()
				local ride = bench.start(now, {}, {})
				local inside, first, jump, before, lost, at_ = 0, nil :: any, 0, nil :: any, 0, 0
				local since = nil :: number?
				for frame = -240, 200 do
					local go = { x = 0, z = if story == "runs" then -1 else 0, hold = false, press = false }
					if story == "jumps" and frame >= -40 then
						go.press, go.hold = frame == -40, true
					end
					-- at the top of the jump, or at once
					if frame >= 0 and not since and (story ~= "jumps" or me.vy <= 0) then
						since = 0
						local was = tall
						Motion.resize(me, to)
						local studs = Rules.SIZES[to + 1].studs
						local way = math.abs(math.log(studs) - math.log(was))
						local much = -math.log(math.min(SWING / way, 0.5))
						swell = {
							at = math.log(was),
							speed = 0,
							goal = math.log(studs),
							pace = 1.15 / Config.CHANGE,
							damping = much / math.sqrt(math.pi * math.pi + much * much),
						}
					end
					Motion.step(me, go, FRAME, world)
					if swell then
						swell.at, swell.speed =
							Spring.solve(swell.at, swell.speed, swell.goal, swell.pace, swell.damping, FRAME)
						tall = math.exp(swell.at)
					end
					local new = who()
					for key in now do
						now[key] = nil
					end
					for key, value in new do
						now[key] = value
					end
					local cframe, fov, focus = ride.step(FRAME)
					if since then
						since += 1
						frames += 1
						local eye = cframe.Position
						local own = {
							x = now.at.X,
							y = now.at.Y,
							z = now.at.Z,
							rx = math.cos(now.yaw),
							rz = -math.sin(now.yaw),
							tall = tall,
							hull = now.hull,
						}
						-- her far seat is measured with every feather: there the rough hull counts for nothing
						local seat = ride.eye.near > 0.9 and since > 60
						if not seat and Sight.within(own, eye, 0) then
							inside += 1
							all += 1
							first = first or since
						end
						local head = V3(me.x, me.y + tall * 0.75, me.z)
						local there = cframe:PointToObjectSpace(head)
						local half = math.tan(math.rad(fov) / 2)
						if there.Z > -0.1 or math.abs(there.Y) > -there.Z * half * 1.05 then
							lost += 1
						end
						local step = (eye - (before or eye)).Magnitude
						if step > jump then
							jump, at_ = step, since
						end
						if ONLY and FROM and TO and since % 4 == 1 or ONLY and FROM and TO and since < 26 then
							print(
								string.format(
									"%s %3d tall %5.1f y %5.1f eye off %6.1f %6.1f %6.1f focus y %5.1f near %.2f over %.0f share %.2f%s",
									story,
									since,
									tall,
									me.y,
									eye.X - me.x,
									eye.Y - me.y,
									eye.Z - me.z,
									focus.Y - me.y,
									ride.eye.near,
									ride.eye.over,
									ride.eye.share,
									if Sight.within(own, eye, 0) then " INSIDE" else ""
								)
							)
						end
						before = eye
					end
				end
				if jump > worst then
					worst, wild =
						jump,
						string.format(
							"%s, %s to %s, %s, frame %d",
							line,
							WORDS[from + 1],
							WORDS[to + 1],
							story,
							at_
						)
				end
				if inside > 0 or lost > 6 then
					table.insert(
						bad,
						string.format(
							"%-10s %-6s to %-6s %-6s: %3d frames inside (from %s), out of the picture %3d, largest step %.1f studs at %d",
							line,
							WORDS[from + 1],
							WORDS[to + 1],
							story,
							inside,
							tostring(first),
							lost,
							jump,
							at_
						)
					)
				end
			end
		end
	end
end
for i, text in bad do
	if i <= 60 then
		print(text)
	end
end
print(
	string.format(
		"%d monsters, %d frames: %d inside her own body, %d changes bad, largest step %.1f studs (%s)",
		#lines,
		frames,
		all,
		#bad,
		worst,
		wild
	)
)
