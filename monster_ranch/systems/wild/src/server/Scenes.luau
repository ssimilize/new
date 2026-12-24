--!native
--[[
	Scenes: what a herd does together every now and then, the thing one knows a family by from afar (shared/Habits).
	Pure numbers: a scene says for every member where its place is at second t, and what it does there.

		Scenes.list[name] = { seconds, least, slot = fn(i, n, t, u, with, s) -> x, z, act, face, pace }
			i 0 .. n-1    n members    t seconds since all have come together    u how long a body is here (studs)
			with   the options of the family's row       s.seed a number of this one time, s.speed studs a second of a walk
			x, z   from the middle of the scene; act = what it does when it stands there; face = where it looks (radians,
			       0 = north, turning left as everywhere) or nil: where it is going
			pace   how fast it goes there, in walks (default 1.4); over 2.5 it runs
]]

local sin, cos, floor, max, min, pi, sqrt, atan2 =
	math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.sqrt, math.atan2
local TAU = 2 * pi

-- Looks from (x, z) to (tx, tz).
local function to(x: number, z: number, tx: number, tz: number): number
	return atan2(-(tx - x), -(tz - z))
end

local function hash(a: number, b: number): number
	return (sin(a * 127.1 + b * 311.7) * 43758.5453) % 1
end

local function round(n: number, u: number, room: number?): number
	return max(1.3 * u, n * u * (room or 1.35) / TAU)
end

-- A place in a heap: the sunflower's way of packing.
local function heap(i: number, u: number): (number, number)
	local a, r = i * 2.39996, u * sqrt(i)
	return cos(a) * r, sin(a) * r
end

-- A long loop through the land, by how far one has come on it.
local function path(d: number, size: number): (number, number)
	local a = d / size
	return sin(a) * size, sin(2 * a) * size * 0.45
end

local function along(d: number, size: number): (number, number, number)
	local x, z = path(d, size)
	local x2, z2 = path(d + 0.5, size)
	return x, z, to(x, z, x2, z2)
end

local list = {}

list.line = {
	seconds = 20,
	least = 3,
	slot = function(i, n, t, u, with, s)
		local room = if with.tight then 1.15 else 1.6
		local size = max(4.5 * u, n * u * room / 3.4)
		local speed = s.speed * (if with.slow then 1 elseif with.go then 3.2 else 1.6)
		local go, stop = with.go or 1e9, with.stop or 0
		local whole = floor(t / (go + stop))
		local now = t - whole * (go + stop)
		local gone = (whole * go + min(now, go)) * speed
		local still = now > go
		local back = i * u * room
		local freeze = with.freeze
		if with.late and i == n - 1 then
			-- The last one dreams; it comes running when the others stand already, and runs into them.
			local behind = max(0, 1 - max(0, now - go) / 0.55)
			back += behind * 3.5 * u
			still = still and behind <= 0
			freeze = "bump"
		end
		local x, z, r = along(gone - back, size)
		return x, z, if still then freeze or "stand" else "stand", r, if with.slow then 1.6 else 4
	end,
}

-- One long scarf: slowly in a bow through the land, everybody holds on to the one before (client/Perch knits it).
list.scarf = {
	seconds = 60,
	least = 3,
	does = "scarf",
	slot = function(i, n, t, u, _with, s)
		local room = 1.25
		local size = max(4.5 * u, n * u * room / 3)
		local x, z, r = along(t * s.speed * 1.3 - i * u * room, size)
		return x, z, "scarf", r, 1.9
	end,
}

list.ring = {
	seconds = 16,
	least = 4,
	slot = function(i, n, t, u, with, s)
		local inner = with.two and i % 2 == 1
		local count = if with.two then (if inner then n // 2 else (n + 1) // 2) else n
		local place = if with.two then i // 2 else i
		local r = round(count, u) + (if with.two and not inner then 1.6 * u else 0)
		local way = if inner then -1 else 1
		local time = t
		if with.tick then
			time = (floor(t / (2 * with.tick)) + min(1, t % (2 * with.tick) / with.tick)) * with.tick * 1.6
		end
		if t > 13 then
			local a = place / count * TAU + way * (13 * s.speed * 1.2 / r)
			local x, z = cos(a) * r, sin(a) * r
			return x, z, with.last or "cheer", to(x, z, 0, 0)
		end
		local a = place / count * TAU + way * time * s.speed * 1.2 / r
		local x, z = cos(a) * r, sin(a) * r
		return x, z, "stand", to(x, z, x - sin(a) * way, z + cos(a) * way), 2
	end,
}

list.wave = {
	seconds = 16,
	least = 3,
	slot = function(i, n, t, u, with)
		local x, z, face
		if with.ring then
			local r = round(n, u, 1.6)
			local a = i / n * TAU
			x, z = cos(a) * r, sin(a) * r
			face = to(x, z, 0, 0)
		else
			local r = max(4 * u, n * u * 1.25 / 1.9) -- a shallow bow, all look to its middle
			local a = (i - (n - 1) / 2) * 1.25 * u / r
			x, z = sin(a) * r, cos(a) * r - r
			face = to(x, z, 0, -r * 1.4)
		end
		local act = with.rest or "stand"
		if with.last and t > 13 then
			act = with.last
		else
			local turn = 0.42 -- seconds from one to the next
			local length = n * turn + 1.6
			local pass = floor(t / length)
			local at = if pass % 2 == 0 or with.ring then i else n - 1 - i
			local since = t - pass * length - at * turn
			if since >= 0 and since < 1.3 then
				act = with.act
			end
			if with.topple and pass % 2 == 0 and i == n - 1 and since >= 0.6 and since < 2.2 then
				act = "tumble"
			end
		end
		return x, z, act, face
	end,
}

list.copy = {
	seconds = 17,
	least = 3,
	slot = function(i, n, t, u, with)
		local list = with.list
		local beat = 2.6
		if i == 0 then
			return 0, -2.6 * u, list[floor(t / beat) % #list + 1], pi -- before the class
		end
		local wide = max(2, math.ceil(sqrt((n - 1) * 1.6)))
		local row, place = (i - 1) // wide, (i - 1) % wide
		local x, z = (place - (wide - 1) / 2) * 1.5 * u, row * 1.5 * u
		local late = t - 1.1 - 0.12 * place
		return x, z, if late < 0 then "sit" else list[floor(late / beat) % #list + 1], to(x, z, 0, -2.6 * u)
	end,
}

list.star = {
	seconds = 15,
	least = 3,
	slot = function(i, n, t, u, with)
		local whole = 5
		local now = t % whole
		local a = i / n * TAU + floor(t / whole) * 0.7
		if now < 2 then -- in the middle, nose to nose, down on the belly
			local r = max(0.8 * u, n * u * 0.8 / TAU)
			local x, z = cos(a) * r, sin(a) * r
			return x, z, if now > 1.2 then "shiver" else "lie", to(x, z, 0, 0), 3
		end
		local r = 5.5 * u + n * 0.25 * u
		local x, z = cos(a) * r, sin(a) * r
		return x, z, with.act or "cheer", to(0, 0, x, z), 5.5
	end,
}

list.waltz = {
	seconds = 18,
	least = 2,
	slot = function(i, n, t, u)
		local pair, side = i // 2, i % 2
		local pairs_ = max(1, n // 2)
		if i == n - 1 and n % 2 == 1 then
			return 0, 0, "sit", 0 -- nobody left: it keeps the time
		end
		local big = if pairs_ == 1 then 0 else round(pairs_, u, 3.4)
		local a = pair / pairs_ * TAU + t * 0.12
		local b = t * 0.95 * (if pair % 2 == 0 then 1 else -1) + side * pi
		local mx, mz = cos(a) * big, sin(a) * big
		local x, z = mx + cos(b) * 0.8 * u, mz + sin(b) * 0.8 * u
		return x, z, "stand", to(x, z, mx, mz), 1.6
	end,
}

list.eight = {
	seconds = 18,
	least = 3,
	slot = function(i, n, t, u, _with, s)
		local size = max(3.6 * u, n * u * 1.7 / 5.2)
		local x, z, r = along(t * s.speed * 3.2 - i * 6.1 * size / n, size)
		return x, z, "stand", r, 4
	end,
}

list.audience = {
	seconds = 16,
	least = 3,
	slot = function(i, n, t, u, with)
		if i == 0 then
			return 0, -2.4 * u, if t > 13.5 then "proud" else with.teller, pi
		end
		local row = 0
		local left = i - 1
		while left >= 4 + 2 * row do
			left -= 4 + 2 * row
			row += 1
		end
		local seats = min(4 + 2 * row, n - 1 - (i - 1 - left))
		local r = (2.6 + row * 1.35) * u
		local a = (left - (seats - 1) / 2) * 1.35 * u / r
		local x, z = sin(a) * r, cos(a) * r - 2.4 * u
		local act = "sit"
		if t > 13.5 then
			act = "cheer"
		elseif hash(i, floor(t / 2.4)) < 0.45 then
			act = with.hears
		end
		return x, z, act, to(x, z, 0, -2.4 * u)
	end,
}

list.concert = {
	seconds = 17,
	least = 3,
	slot = function(i, n, t, u)
		local r = max(3 * u, n * u * 1.3 / pi)
		local a = (i + 0.5) / n * pi
		local x, z = -cos(a) * r, -sin(a) * r * 0.8
		local turn = 2.6
		local mine = floor(t / turn) % n == i
		if t > 14 then
			return x, z, "call", pi
		elseif mine then
			return x * 0.55, z * 0.55, "trick1", pi, 2.2
		end
		return x, z, if hash(i, floor(t / 1.7)) < 0.4 then "dance" else "sit", pi
	end,
}

list.statues = {
	seconds = 15,
	least = 3,
	slot = function(i, n, t, u, _with, s)
		local x, z = heap(i + 1, 1.5 * u)
		local who = floor(hash(s.seed, 3) * n)
		local r = hash(i, s.seed) * TAU
		if t < 9 then
			return x, z, "curl", r
		elseif t < 10.4 then
			return x, z, if i == who then "sneeze" else "curl", r
		elseif t < 12 then
			return x, z, if i == who then "shy" else "surprised", to(x, z, 0, 0)
		end
		return x, z, "giggle", to(x, z, 0, 0)
	end,
}

list.procession = {
	seconds = 24,
	least = 3,
	slot = function(i, n, t, u, with, s)
		local size = max(5 * u, n * u * 1.5 / 3.4)
		local go, stop = 6, 2.6
		local whole = floor(t / (go + stop))
		local now = t - whole * (go + stop)
		local gone = (whole * go + min(now, go)) * s.speed * 0.8
		local x, z, r = along(gone - i * 1.45 * u, size)
		return x, z, if now > go + i * 0.12 then with.stop else "stand", r, 1.3
	end,
}

list.pile = {
	seconds = 20,
	least = 3,
	slot = function(i, _n, t, u, with)
		local x, z = heap(i + 0.6, 0.62 * u)
		local act = with.act
		if t > 17 then
			act = with.last or "yawn"
		elseif t > 5 and i == 0 and t < 8 then
			act = "yawn"
		end
		return x, z, act, to(0, 0, x, z)
	end,
}

list.huddle = {
	seconds = 20,
	least = 4,
	slot = function(i, n, t, u)
		-- Every four seconds the two outermost push into the middle, everybody else moves one place out.
		local step = floor(t / 4)
		local place = (i + step * 2) % n
		local x, z = heap(place + 0.4, 0.68 * u)
		return x, z, if place >= n - 3 then "shiver" else "stand", to(x, z, 0, 0), 1.2
	end,
}

list.spiral = {
	seconds = 16,
	least = 3,
	slot = function(i, n, t, u, _with, s)
		local whole = 8
		local now = t % whole
		local wide = round(n, u) + 2.2 * u
		if now < 5.6 then
			local r = wide + (max(0.8 * u, n * u * 0.55 / TAU) - wide) * (now / 5.6)
			local a = i / n * TAU + (t - now) + now * now * 0.17 * (s.speed / max(1, u)) + now * 0.5
			local x, z = cos(a) * r, sin(a) * r
			return x, z, "stand", a + pi, 3.4
		end
		local a = i / n * TAU + (t - now) + 2
		local r = wide * 1.35
		return cos(a) * r, sin(a) * r, "tumble", to(0, 0, cos(a), sin(a)), 5.5
	end,
}

list.chain = {
	seconds = 18,
	least = 3,
	slot = function(i, n, t, u, _with, s)
		local whole = 6
		local now = t % whole
		local gap = if now < 4 then 0.95 + 1.5 * (now / 4) else 0.95 -- slowly apart, and clack
		local x, z, r = along(t * s.speed * 0.5 - i * gap * u, max(5 * u, n * u * 0.45))
		if now >= 4 and now < 5.3 then
			return x, z, if i == 0 then "surprised" else "bump", r, 6
		end
		return x, z, "stand", r, if now >= 4 then 6 else 1
	end,
}

list.fairyring = {
	seconds = 18,
	least = 4,
	slot = function(i, n, t, u)
		local r = round(n, u, 1.7)
		local a = i / n * TAU
		local x, z = cos(a) * r, sin(a) * r
		local now = t % 6
		return x, z, if now < 3.6 then "graze" elseif now < 4.2 then "stand" else "boing", to(x, z, 0, 0)
	end,
}

list.weave = {
	seconds = 20,
	least = 4,
	slot = function(i, n, t, u)
		-- Two files, one north, one south, that walk through the gaps of the other.
		local file, place = i % 2, i // 2
		local count = (n + 1) // 2
		local whole = 5
		local step = floor(t / whole)
		local side = if (step + file) % 2 == 0 then 1 else -1
		local x = (place - (count - 1) / 2) * 2.4 * u + (if file == 0 then -0.6 else 0.6) * u
		local z = side * 2.2 * u
		return x, z, if t % whole > 3.8 then "tilt" else "stand", if side > 0 then 0 else pi, 1.5
	end,
}

list.gaze = {
	seconds = 16,
	least = 3,
	slot = function(i, n, t, u, with)
		local r = max(4 * u, n * u * 1.3 / 2)
		local a = (i - (n - 1) / 2) * 1.35 * u / r
		local x, z = sin(a) * r, cos(a) * r - r
		local face = 0
		if with.east then
			x, z, face = -z, x, -pi / 2
		end
		local mine = t - 3 - i * 0.5
		local act = if mine < 0 then "sit" else (with.act or "proud")
		return x, z, if t > 13 then "awe" else act, face
	end,
}

list.campfire = {
	seconds = 20,
	least = 3,
	slot = function(i, n, t, u)
		local r = round(n, u, 1.5) + 0.8 * u
		local a = i / n * TAU
		local x, z = cos(a) * r, sin(a) * r
		local turn = 2.4
		local now = floor(t / turn)
		if now % n == i then
			-- over the fire, to the other side and back around
			if t % turn < 1.1 then
				return -x * 0.75, -z * 0.75, "hop", to(x, z, 0, 0), 4.5
			end
			return x, z, "happy", to(x, z, 0, 0), 4
		end
		return x, z, if hash(i, now) < 0.3 then "call" else "sit", to(x, z, 0, 0)
	end,
}

list.sumo = {
	seconds = 18,
	least = 2,
	slot = function(i, n, t, u)
		local pair, side = i // 2, if i % 2 == 0 then -1 else 1
		local pairs_ = max(1, n // 2)
		if i == n - 1 and n % 2 == 1 then
			return 0, -(1 + pairs_ * 0.4) * 2 * u, "cheer", pi -- who has nobody is the referee
		end
		local a = pair / pairs_ * TAU
		local big = if pairs_ == 1 then 0 else round(pairs_, u, 3.6)
		local mx, mz = cos(a) * big, sin(a) * big
		local sway = sin(t * 0.9 + pair * 1.7) * 0.7 * u
		local x, z = mx + side * 0.62 * u + sway, mz
		if t > 14.5 then
			return mx + side * 1.1 * u, z, if t > 15 then "giggle" else "tumble", -side * -pi / 2
		end
		return x, z, "shove", if side < 0 then -pi / 2 else pi / 2, 1.6
	end,
}

list.flock = {
	seconds = 18,
	least = 3,
	slot = function(i, n, t, u, _with, s)
		-- An arrow; every five seconds the point falls back and the next one leads.
		local place = (i + floor(t / 5)) % n
		local wing = if place % 2 == 0 then 1 else -1
		local deep = (place + 1) // 2
		local size = 7 * u
		local x, z, r = along(t * s.speed * 3 - deep * 1.1 * u, size)
		local off = wing * deep * 0.9 * u
		return x + cos(r) * off, z - sin(r) * off, "stand", r, 4.4
	end,
}

list.leapfrog = {
	seconds = 20,
	least = 3,
	slot = function(i, n, t, u)
		-- A row that moves on because the last one always goes to the front.
		local turn = 1.7
		local now = floor(t / turn)
		local jumps = floor((now + i) / n) -- how often this one has been to the front
		local place = i + jumps * n
		local gap = 1.4 * u
		local x = place * gap - now * gap * 0.5 - n * gap / 2
		local moving = (now + i) % n == 0
		return x,
			(if moving and t % turn < 0.9 then 1.1 * u else 0),
			if moving then "boing" else "sit",
			-pi / 2,
			5
	end,
}

-- Star pictures: places in bodies, in the order in which they are filled.
local PICTURES = {
	{
		{ -3, 1 },
		{ -1.6, 0.2 },
		{ -0.3, 0.4 },
		{ 1, 1 },
		{ 1.2, 2.6 },
		{ 3.2, 2.9 },
		{ 3.4, 1.2 },
		{ -4.4, 0.4 },
	},
	{
		{ 0, -3 },
		{ 1, -1 },
		{ 3, -1 },
		{ 1.5, 0.5 },
		{ 2, 2.6 },
		{ 0, 1.4 },
		{ -2, 2.6 },
		{ -1.5, 0.5 },
		{ -3, -1 },
		{ -1, -1 },
	},
	{
		{ 0, 2.6 },
		{ -1.5, 1 },
		{ -2.6, -0.6 },
		{ -1.4, -2 },
		{ 0, -1 },
		{ 1.4, -2 },
		{ 2.6, -0.6 },
		{ 1.5, 1 },
	},
}

list.stars = {
	seconds = 18,
	least = 4,
	slot = function(i, _n, t, u, _with, s)
		local picture = PICTURES[(s.seed + floor(t / 9)) % #PICTURES + 1]
		local spot = picture[i % #picture + 1]
		local x, z = spot[1] * 1.7 * u, spot[2] * 1.7 * u
		if i >= #picture then
			x, z = x + 0.9 * u, z + 0.9 * u
		end
		local now = t % 9
		return x, z, if now < 3.5 or hash(i, floor(t / 0.9)) < 0.55 then "awe" else "boing", 0, 4
	end,
}

list.orbit = {
	seconds = 20,
	least = 3,
	slot = function(i, _n, t, u, _with, s)
		if i == 0 then
			return 0, 0, "doze", 0
		end
		local track = (i - 1) % 3
		local r = (1.9 + track * 1.25) * u
		local way = if track == 1 then -1 else 1
		local a = i * 2.4 + way * t * s.speed * (2 - track * 0.35) / r
		local x, z = cos(a) * r, sin(a) * r
		return x, z, "stand", to(x, z, x - sin(a) * way, z + cos(a) * way), 2.6
	end,
}

-- Nobody knows: a flower field that is none. They sit still; here and there one pops up, looks round and is gone again.
list.hide = {
	seconds = 16,
	least = 2,
	slot = function(i, n, t, u)
		local x, z = heap(i + 0.8, 1.7 * u)
		local beat = floor(t / 1.5)
		if t > 13.5 then
			return x, z, "boing", to(x, z, 0, 0)
		end
		return x, z, if hash(i, beat) < 2 / n and beat > 0 then "peek" else "curl", hash(i, 1) * TAU
	end,
}

-- Without anybody to creep up to they do it to each other: a row behind the one in front (Notice does it with a player).
list.creep = {
	seconds = 18,
	least = 3,
	slot = function(i, n, t, u, _with, s)
		if i == 0 then
			return 0, -6 * u, if t % 6 > 4.4 then "look" else "graze", if t % 6 > 4.4 then pi else 0
		end
		local whole = floor(t / 6)
		local gone = whole * 4 + min(t % 6, 4)
		local x = (i - n / 2) * 1.3 * u
		local z = max(-6 * u + 1.6 * u, 3 * u - gone * s.speed * 0.45)
		if z <= -4.4 * u then
			return x, z, "cheer", 0
		end
		return x, z, if t % 6 >= 4 then "shy" else "stand", 0, 0.8
	end,
}

return { list = list, to = to, hash = hash }
