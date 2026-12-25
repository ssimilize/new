--[[
	Rides: the eye while she walks over the dog, his head and tongue, the rim of the pond, between the great trees and past the beanstalk,
	in all four sizes. In every sixtieth of a second: does the eye stand between the skin of the dog and his black line, is it in her own
	body, does one see her (less than half of her head and of the hero in the picture is bad), and how often does it change sides.

		lune run labs/body/rides [only this way] [only this size 0..3]
		lune run labs/body/rides stands          she stands at 200 places round the edge of the dog. INK=0 before either: without Ink
]]
local process = require("@lune/process")
local bench = require("./bench")
local Sight, Rules, solids, height, FRAME = bench.Sight, bench.Rules, bench.solids, bench.height, bench.FRAME
local V3 = bench.roblox.Vector3.new
local Dog = bench.Loader.get("Systems.Land.Dog")
local Seats, Motion = bench.Loader.get("Systems.Mount.Seats"), bench.Loader.get("Systems.Mount.Config")
-- in pictures of its own: every note is printed when both are given
local WAY, SIZE = process.args[1], tonumber(process.args[2])
local CROWN = { V3(0, 0.795, -0.17), V3(0, 0.821, -0.176), V3(0, 0.887, -0.268), V3(0, 0.989, -0.345) }
local HEAD = { { 0.61, -0.15, 0.2 }, { 0.69, -0.14, 0.15 }, { 0.76, -0.23, 0.2 }, { 0.85, -0.29, 0.2 } } -- high, before her middle, radius

-- Ways: lists of points she goes along.
local ways: { [string]: { any } } = {}
local back = {}
for i = 0, 12 do
	local x, z = Dog.line(0.03 + i / 12 * 0.94)
	table.insert(back, { x, z })
end
ways.back = back
local across = {}
for i = 0, 6 do -- up his side, over and down again
	local x, z, a = Dog.line(0.15 + i * 0.12)
	local off = if i % 2 == 0 then -48 else 48
	table.insert(across, { x + math.cos(a) * off, z + math.sin(a) * off })
end
ways.across = across
local hx, hz = Dog.HEAD[1], Dog.HEAD[2]
ways.head = {
	{ hx - 40, hz + 10 },
	{ hx, hz },
	{ hx + 30, hz + 20 },
	{ hx + 60, hz + 5 },
	{ hx + 20, hz - 30 },
	{ hx - 30, hz - 20 },
	{ hx + 70, hz + 40 },
}
ways.paws = {
	{ Dog.PAWS[1][1] - 30, Dog.PAWS[1][2] },
	{ Dog.PAWS[1][1] + 30, Dog.PAWS[1][2] + 10 },
	{ Dog.PAWS[2][1], Dog.PAWS[2][2] },
	{ Dog.PAWS[2][1] + 40, Dog.PAWS[2][2] - 20 },
}
-- over his tongue and beside it, where the grass is as high as a kitten and the tongue twice as high
ways.tongue = {
	{ -30, 180 },
	{ -20, 225 },
	{ -15, 262 },
	{ 0, 225 },
	{ 4, 190 },
	{ 16, 225 },
	{ 22, 256 },
	{ 40, 226 },
	{ -10, 226 },
	{ 45, 240 },
	{ 30, 205 },
	{ -35, 205 },
}
local rim = {}
for i = 0, 10 do
	local a = i / 10 * 6.2
	table.insert(rim, { Dog.X + math.cos(a) * Dog.RADIUS * 0.6, Dog.Z + math.sin(a) * Dog.RADIUS * 0.6 })
end
ways.pond = rim
-- between the largest things of the land, one after the other
local large = {}
for _, thing in solids.things or {} do
	if thing.tall > 45 then
		table.insert(large, thing)
	end
end
table.sort(large, function(a, b)
	return a.x * 7 + a.z < b.x * 7 + b.z
end)
local trees = {}
for i = 1, math.min(#large, 14) do
	local one = large[i]
	table.insert(trees, { one.x + one.wide + 6, one.z + 4 })
end
ways.trees = trees

local behind: any = nil -- what hid her last
local function hidden(from: any, to: any, seeing: any): boolean
	local way = to - from
	local far = way.Magnitude
	local dir = way / far
	for i = 1, 12 do
		local p = from + way * (i / 13)
		if p.Y < height(p.X, p.Z) - 0.3 then
			behind = "the ground"
			return true
		end
	end
	local yes = false
	solids:Cast(from, dir, far * 0.97, 0, function(thing: any, enter: number)
		if not thing.soft and enter >= 0 and not seeing[thing] then
			yes = true
			behind = thing.recipe
		end
	end)
	return yes
end

-- Is the eye between the skin of the dog and his line? True distances to the skin around it, against the line as Shape.Hull draws it.
local function inked(eye: any): boolean
	for dx = -2.4, 2.4, 0.6 do
		for dz = -2.4, 2.4, 0.6 do
			local x, z = eye.X + dx, eye.Z + dz
			local top = Dog.top(x, z)
			if top then
				local a, b = Dog.top(x + 0.5, z) or top - 2, Dog.top(x, z + 0.5) or top - 2
				local up = 1 / math.sqrt(1 + ((a - top) / 0.5) ^ 2 + ((b - top) / 0.5) ^ 2)
				local line = 1.5 * 1.2 * (1 - 0.45 * up)
				local dy = eye.Y - top
				if dx * dx + dy * dy + dz * dz < line * line then
					return true
				end
			end
		end
	end
	return false
end

local function inPicture(cframe: any, fov: number, p: any): boolean
	local there = cframe:PointToObjectSpace(p)
	local half = math.tan(math.rad(fov) / 2)
	return there.Z < -0.1
		and math.abs(there.Y) < -there.Z * half
		and math.abs(there.X) < -there.Z * half * 2.16
end

-- She stands: 200 places round the edge of the dog (his flanks, tongue, paws), as a kitten and as a horse, looking somewhere.
local function stands()
	local seed = 7
	local function r(): number
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end
	local places = {}
	while #places < 200 do
		local x, z = -330 + r() * 660, -330 + r() * 660
		if #places % 3 == 0 then
			x, z = -35 + r() * 85, 200 + r() * 50 -- the tongue
		end
		-- near his edge: on him or in the grass before him
		local near, on = false, Dog.top(x, z) ~= nil
		for a = 0, 7 do
			local px, pz = x + math.cos(a) * 6, z + math.sin(a) * 6
			near = near or (Dog.top(px, pz) ~= nil) ~= on
		end
		if near then
			table.insert(places, { x, z, r() * 6.28 })
		end
	end
	for size = 0, 1 do
		local ink, unseen, list = 0, 0, {}
		for _, at in places do
			local x, z = at[1], at[2]
			local tall = Rules.SIZES[size + 1].studs
			local y = height(x, z)
			local ride = bench.start({
				at = V3(x, y, z),
				yaw = at[3],
				size = size,
				tall = tall,
				speed = 0,
				moving = false,
				critter = {},
			}, {}, {})
			local cframe, fov
			for _ = 1, 90 do
				cframe, fov = ride.step(FRAME)
			end
			local eye, h = cframe.Position, HEAD[size + 1]
			local head =
				V3(x + math.sin(at[3]) * h[2] * tall, y + h[1] * tall, z + math.cos(at[3]) * h[2] * tall)
			local bad = {}
			if inked(eye) then
				ink += 1
				table.insert(bad, "ink")
			end
			if not inPicture(cframe, fov, head) or hidden(eye, head, ride.eye.seeing) then
				unseen += 1
				table.insert(bad, "unseen")
			end
			if #bad > 0 and #list < 6 then
				table.insert(
					list,
					string.format(
						"%s (%.0f, %.0f) yaw %.1f eye off %.1f %.1f %.1f share %.2f lift %.0f %s",
						table.concat(bad, "+"),
						x,
						z,
						at[3],
						eye.X - x,
						eye.Y - y,
						eye.Z - z,
						ride.eye.share,
						ride.eye.lift,
						tostring(behind)
					)
				)
			end
		end
		print(string.format("stands size %d: %d places, ink %d, unseen %d", size, #places, ink, unseen))
		for _, line in list do
			print("   " .. line)
		end
	end
end
if WAY == "stands" then
	stands()
	return
end

local whys: { [string]: number } = {}
local all = { ink = 0, own = 0, unseen = 0, turns = 0, seconds = 0, frames = 0 }
local names = {}
for name in ways do
	table.insert(names, name)
end
table.sort(names)
for _, name in names do
	for size = 0, 3 do
		if WAY and WAY ~= "all" and name ~= WAY or SIZE and size ~= SIZE or #ways[name] < 2 then
			continue
		end
		local points = ways[name]
		local x, z = points[1][1], points[1][2]
		local tall = Rules.SIZES[size + 1].studs
		local who: any = {
			at = V3(x, height(x, z), z),
			yaw = 0,
			size = size,
			tall = tall,
			speed = 1,
			moving = true,
			critter = {},
			seats = Seats.staticat,
			hull = Sight.hull("staticat", size + 1),
			head = if size >= 2 then CROWN[size + 1] * tall else nil,
		}
		local ride = bench.start(who, {}, {})
		local hull = Sight.hull("staticat", size + 1)
		local pace = Rules.SIZES[size + 1].speed * 0.8
		local count = { ink = 0, own = 0, unseen = 0, turns = 0, frames = 0 }
		local sign, low, high, firsts = 0, math.huge, 0, {}
		local y = who.at.Y
		for i = 2, #points do
			local tx, tz = points[i][1], points[i][2]
			for _ = 1, 60 * 40 do
				local dx, dz = tx - x, tz - z
				local left = math.sqrt(dx * dx + dz * dz)
				if left < pace * FRAME * 2 then
					break
				end
				local to = math.atan2(-dx, -dz)
				local turn = (to - who.yaw + math.pi) % (2 * math.pi) - math.pi
				who.yaw += math.clamp(turn, -3 * FRAME, 3 * FRAME)
				if math.abs(turn) < 1 then
					x -= math.sin(who.yaw) * pace * FRAME
					z -= math.cos(who.yaw) * pace * FRAME
				end
				y += (height(x, z) - y) * (1 - math.exp(-FRAME * 12))
				y = math.max(y, height(x, z))
				who.at = V3(x, y, z)
				local cframe, fov, focus = ride.step(FRAME)
				count.frames += 1
				if count.frames < 60 then
					continue
				end
				local eye = cframe.Position
				local function note(what: string)
					count[what] += 1
					if not firsts[what] then
						firsts[what] =
							string.format("%s %.1f s at (%.0f, %.0f)", what, count.frames / 60, x, z)
					end
					if WAY and SIZE and count.frames % (if what == "own" then 2 else 6) == 0 then
						local off = eye - focus
						print(
							string.format(
								"%5.1f %-7s she (%.0f, %.0f, %.0f) eye off %.1f %.1f %.1f, over ground %.1f near %.2f share %.2f lift %.0f+%.0f pitch %.2f",
								count.frames / 60,
								what,
								x,
								y,
								z,
								off.X,
								off.Y,
								off.Z,
								eye.Y - height(eye.X, eye.Z),

								ride.eye.near,
								ride.eye.share,
								ride.eye.lift,
								ride.eye.over,
								ride.eye.pitch
							)
						)
					end
				end
				if inked(eye) then
					note("ink")
				end
				local own = {
					x = x,
					y = y,
					z = z,
					rx = math.cos(who.yaw),
					rz = -math.sin(who.yaw),
					tall = tall,
					hull = hull,
				}
				if Sight.within(own, eye, 0) then
					note("own")
				end
				-- her head, or the hero on it
				local s, c = math.sin(who.yaw), math.cos(who.yaw)
				local h = HEAD[size + 1]
				local at = V3(x + s * h[2] * tall, y + h[1] * tall, z + c * h[2] * tall)
				local hero = if who.head
					then V3(x + s * who.head.Z, y + who.head.Y + 3, z + c * who.head.Z)
					else at + V3(0, tall * 0.3, 0)
				local good, r = 0, h[3] * tall
				local within = false -- on this bench nothing stops her: she goes through things, and in one nobody sees her
				solids:Cast(at, V3(0, 1, 0), 0.1, r + 0.5, function(thing: any, enter: number)
					within = within or not thing.soft and enter <= 0
				end)
				behind = nil
				for _, off in
					{
						V3(0, 0, 0),
						V3(0, r, 0),
						V3(0, -r, 0),
						cframe.RightVector * r,
						cframe.RightVector * -r,
					}
				do
					local p = at + off * 0.7
					if inPicture(cframe, fov, p) and not hidden(eye, p, ride.eye.seeing) then
						good += 1
					end
				end
				local him = inPicture(cframe, fov, hero) and not hidden(eye, hero, ride.eye.seeing)
				if not within and ((size < 2 or ride.eye.near < 0.5) and good < 3 or not him) then
					whys[behind or "out of the picture"] = (whys[behind or "out of the picture"] or 0) + 1
					note("unseen")
				end
				-- in and out
				local far = (eye - focus).Magnitude
				-- a change of place: a fifth of the way back, after it had gone the other way
				low, high = math.min(low, far), math.max(high, far)
				if sign <= 0 and far > low * 1.2 then
					count.turns += if sign == 0 then 0 else 1
					sign, high = 1, far
				elseif sign >= 0 and far < high / 1.2 then
					count.turns += if sign == 0 then 0 else 1
					sign, low = -1, far
				end
			end
		end
		local seconds = count.frames / 60
		local list = {}
		for why, n in whys do
			table.insert(list, why .. " " .. n)
		end
		table.clear(whys)
		if #list > 0 then
			firsts.unseen = (firsts.unseen or "") .. " (" .. table.concat(list, ", ") .. ")"
		end
		print(
			string.format(
				"%-7s size %d  %4.0f s: ink %4d  own body %4d  unseen %4d  in and out %.2f a second   %s",
				name,
				size,
				seconds,
				count.ink,
				count.own,
				count.unseen,
				count.turns / seconds,
				table.concat({ firsts.ink or "", firsts.own or "", firsts.unseen or "" }, "  ")
			)
		)
		for key, value in count do
			all[key] += value
		end
		all.seconds += seconds
	end
end
print(
	string.format(
		"all %.0f s, %d pictures: ink %d, own body %d, unseen %d, in and out %.2f a second",
		all.seconds,
		all.frames,
		all.ink,
		all.own,
		all.unseen,
		all.turns / all.seconds
	)
)
