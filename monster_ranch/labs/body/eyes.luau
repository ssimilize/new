--[[
	Eyes: the eye of the ride and the guard behind it, frame by frame, with large monsters beside her. Fifty places of Toon Meadows, three
	stories in each: she stands there and has just become a kitten; somebody walks past her; somebody beside her grows. Never is the eye
	in the body of somebody who is not glass, never does it jump by more than half its way to her in one frame, never does it go in and out.

		lune run labs/body/eyes [places = 50] [frames = 300] [only this place]
]]
local process = require("@lune/process")
local bench = require("./bench")
local Sight, Rules, lines, solids, height, FRAME =
	bench.Sight, bench.Rules, bench.lines, bench.solids, bench.height, bench.FRAME
local V3 = bench.roblox.Vector3.new
local PLACES = tonumber(process.args[1]) or 50
local FRAMES = tonumber(process.args[2]) or 300
local ONLY = tonumber(process.args[3])
local GUARD = process.args[4] ~= "alone" -- alone: the eye without the guard

local STORIES = { "shrinks", "passes", "grows" }
local bad, worst, turns, glazed, changes = {}, 0, 0, 0, 0
for place = 1, PLACES do
	for number, story in STORIES do
		if ONLY and ONLY > 0 and place ~= ONLY then
			continue
		end
		local seed = place * 7919 + number * 104729
		local function r(): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed / 2147483648
		end
		local x, z = -480 + r() * 960, -480 + r() * 960
		local who = {
			at = V3(x, height(x, z), z),
			yaw = r() * 6.28,
			size = if story == "shrinks" then 1 + math.floor(r() * 3) else math.floor(r() * 2),
			speed = 0,
			moving = false,
			critter = {},
		}
		local others = {}
		for i = 1, 1 + math.floor(r() * 3) do
			local size = 1 + math.floor(r() * 3)
			local tall, turn, far = Rules.SIZES[size + 1].studs, r() * 6.28, r()
			local line = lines[1 + math.floor(r() * #lines)]
			local hull = Sight.hull(line, size + 1)
			local off = (hull.r * tall + 1) * (0.7 + far)
			local one = {
				critter = {},
				line = line .. size,
				x = x + math.cos(turn) * off,
				z = z + math.sin(turn) * off,
				rx = math.cos(turn * 3),
				rz = math.sin(turn * 3),
				tall = tall,
				hull = hull,
				size = size,
				to = turn + 3.14 + (r() - 0.5),
			}
			one.y = height(one.x, one.z)
			others[i] = one
		end
		local list, look = {}, nil :: any
		local balls = {}
		local ride = bench.start(who, list, balls, not GUARD)
		local eye = ride.eye
		look = ride.look
		who.tall = Rules.SIZES[who.size + 1].studs
		local before, way, sign, flips, inside, jump = nil, nil, 0, 0, 0, 0
		local first
		for frame = -90, FRAMES do
			if frame == 0 and story == "shrinks" then
				who.size = 0
			end
			who.tall += (Rules.SIZES[who.size + 1].studs - who.tall) * (1 - math.exp(-FRAME * 14))
			table.clear(list)
			table.clear(balls)
			for _, one in others do
				if story == "passes" then
					one.x += math.cos(one.to) * 14 * FRAME
					one.z += math.sin(one.to) * 14 * FRAME
					one.y = height(one.x, one.z)
				elseif story == "grows" and frame > 0 then
					one.tall += (Rules.SIZES[4].studs - one.tall) * (1 - math.exp(-FRAME * 9))
				end
				one.large = one.tall > who.tall * 1.6
				one.vx = if story == "passes" then math.cos(one.to) * 14 else 0
				one.vz = if story == "passes" then math.sin(one.to) * 14 else 0
				one.goal = if story == "grows" and frame > 0 then Rules.SIZES[4].studs else nil
				if one.tall > who.tall * 0.5 then
					table.insert(list, one)
				end
				table.insert(
					balls,
					{ at = V3(one.x, one.y + one.tall * 0.45, one.z), r = one.tall * 0.36, who = one.critter }
				)
			end
			local cframe, _, focus = ride.step(FRAME)
			local at = cframe.Position
			local far = (at - focus).Magnitude
			if frame > 0 then
				-- seen: whoever is around the eye without being glass
				for _, one in list do
					if not eye.glass[one.critter] and Sight.within(one, at, 0) then
						inside += 1
						first = first or frame
					end
				end
				for _, one in others do
					local on = eye.glass[one.critter] ~= nil
					if on then
						glazed += 1
					end
					if on ~= (one.on or false) then
						one.on = on
						changes += if on then 1 else 0
					end
				end
				-- the eye against her: when she moves it moves along
				if ONLY and ONLY > 0 and frame % 3 == 0 then
					local from =
						Sight.from(Sight.rig(who.size, 0, who.tall), focus, eye.yaw, eye.pitch, height)
					look.skip = eye.glass
					local share, _, least, most = Sight.clear(look, focus, from)
					for _, one in others do
						if Sight.within(one, at, 0) then
							print(
								"   in",
								one.line,
								eye.glass[one.critter],
								"distance eye to focus",
								far,
								"wanted",
								eye.share * (from - focus).Magnitude,
								"at",
								at - focus,
								"cam",
								ride.clean.Position - focus
							)
						end
					end
					print(
						string.format(
							"%s %4d far %5.2f share %.2f least %.2f most %.2f eye %.2f lift %.0f yaw %.2f %s",
							story,
							frame,
							far,
							share,
							least,
							most,
							eye.share,
							eye.lift,
							eye.yaw,
							if Sight.inside(look, at, 0) then "INSIDE" else ""
						)
					)
				end
				local step = ((at - focus) - before).Magnitude / math.max((before :: any).Magnitude, 1)
				if ONLY and ONLY > 0 and step > 0.3 then
					print(
						string.format(
							"   STEP %.2f at %d: eye off %.1f %.1f %.1f, clean %.1f %.1f %.1f, over ground %.1f ",
							step,
							frame,
							(at - focus).X,
							(at - focus).Y,
							(at - focus).Z,
							(ride.clean.Position - focus).X,
							(ride.clean.Position - focus).Y,
							(ride.clean.Position - focus).Z,
							at.Y - height(at.X, at.Z)
						)
					)
				end
				if step > jump then
					jump = step
				end
				local out = far - way
				if math.abs(out) > 0.02 * way then
					local now = math.sign(out)
					if now ~= sign and sign ~= 0 then
						flips += 1
					end
					sign = now
				end
			end
			before, way = at - focus, far
		end
		worst = math.max(worst, jump)
		turns += flips
		if inside > 0 or jump > 0.5 or flips > 3 then
			local names = {}
			for _, one in others do
				table.insert(names, one.line)
			end
			table.insert(
				bad,
				string.format(
					"place %d %s (%.0f, %.0f): %d frames inside (first %s), largest step %.2f, %d times in and out; %s",
					place,
					story,
					x,
					z,
					inside,
					tostring(first),
					jump,
					flips,
					table.concat(names, " ")
				)
			)
		end
	end
end
for _, line in bad do
	print(line)
end
print(
	string.format(
		"%d of %d stories bad; largest step %.2f of the way, %d turns in all; %d times somebody becomes glass, %.1f s in all",
		#bad,
		PLACES * #STORIES,
		worst,
		turns,
		changes,
		glazed / 60
	)
)
