--!native
--[[
	Act: hats that do something. A hat gets bones of its own, all in one chain; how each stands now is a small function of
	what she does (Wear.Move) and of the clock. Never a random number: two screens show the same.

		local act = Act.new(w, { { name, at, move, on? }, ... })
		        at: where it turns, counted from the middle of the head; move(s, own) -> CFrame around it, in the axes of the body;
		        on: the name of the bone it hangs on, one that stands before it. own: a table that stays
		act.jaw                    the binding of that bone, for w:Put and Small.on. For heroes of others all of it is "neck"
		act.with(name, share)      a binding between the hat (or the head) and that bone: share(a, b, c) 0..1, places from the
		                           middle of the head
		A bone called "hat" takes everything of this hat that is bound to "neck".

		Act.loose({ much = 1, at_rest = fn(s)?, stay = 0.5 })     a move for "hat": it lags when she turns, hops when she
		                           lands, flutters in the dive
		Act.mass({ quick = 9, much = 1 })     a move for a heap of hair (curls, an afro): it wobbles after the head like jelly
		Act.heap(w, { quick, much, move?, share? }) -> bind, whole     hair that wobbles: what lies on the head stays, the further out
		                           the more it goes; the crown, both sides and the back quiver after the rest, each in its own
		                           time. whole(place) = the binding of one curl that shall keep its form. Front and back of a
		                           head share one heap. move: another move of the whole; share(a, b, c): how loose a place is;
		                           more = { { name, at, move }, ... }: bones that hang on it, their bindings are the third result
		Act.nose({ drop = fn(s, own)? })     a move for the "hat" of glasses: they slip down her nose, bit by bit, are pushed
		                           up again, and hop when she lands
		Act.swing(w, { path, bones = 3, stiff, heavy, damp, wind, from })    a real pendulum (ears, plumes, tips of hats) -> binding,
		                           chain. path in the space of the bind pose; from: how much of its beginning stays on the hat
		Act.soft(t)                0..1, softly          Act.keys(t, { { time, value }, ... })     from one to the next, softly
		Act.felt(s, "star", ...)   seconds since that happened, if it was the last thing that did
]]

local Move = require(game:GetService("ReplicatedStorage").Packages.Wear.Move)

local Act = {}

local clamp = math.clamp

-- The springs of one hat lie in one table. Two parts that both say "x" would share one, and stand between their two goals: so each
-- part's keys carry its number. What parts tell each other through `own` stays shared.
local now = 0
local keys: { { [any]: string } } = {}
function Act.spring(own: any, key: any, goal: number, quick: number, calm: number, dt: number): number
	if now > 0 then
		local mine = keys[now]
		if not mine then
			mine = {}
			keys[now] = mine
		end
		local name = mine[key]
		if not name then
			name = now .. ":" .. key
			mine[key] = name
		end
		key = name
	end
	return Move.spring(own, key, goal, quick, calm, dt)
end

local function soft(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
Act.soft = soft

function Act.keys(t: number, keys: { { number } }): number
	if t <= keys[1][1] then
		return keys[1][2]
	end
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if t < b[1] then
			return a[2] + (b[2] - a[2]) * soft((t - a[1]) / (b[1] - a[1]))
		end
	end
	return keys[#keys][2]
end

function Act.felt(s: any, ...: string): number?
	for _, name in { ... } do
		if s.event == name then
			return s.since
		end
	end
	return nil
end

function Act.new(w: any, list: { any }): any
	local HEAD = w.M.head
	if w.far then
		return setmetatable({
			with = function()
				return "neck"
			end,
		}, {
			__index = function()
				return "neck"
			end,
		})
	end
	local points, from, index = {}, {}, {}
	for i, one in list do
		points[i], index[one[1]] = HEAD + one[2], i
		from[i] = if one[4] then assert(index[one[4]], "Act: " .. one[4] .. " comes later") else 0
	end
	points[#list + 1] = points[#list] + Vector3.new(0, 0.1, 0)
	local chain = w:Chain({
		name = "act",
		kind = "own",
		above = "neck",
		points = points,
		from = from,
		move = function(i, s)
			now = i
			local place = list[i][3](s, s.own)
			now = 0
			return place
		end,
	})
	local act: any = {}
	for name, i in index do
		act[name] = w.Hair.pin(chain, i)
	end
	w.loose = act.hat
	act.chain = chain
	local home = act.hat or w.Bind.bone(w.Figure.INDEX.neck)
	function act.with(name: string, share: (number, number, number) -> number): any
		return w.Bind.mix(home, act[name], function(x, y, z)
			return share(x - HEAD.X, y - HEAD.Y, z - HEAD.Z)
		end)
	end
	return act
end

function Act.loose(o: any?): (any, any) -> CFrame
	local more: any = o or {}
	local much, rest = more.much or 1, more.at_rest
	return function(s, own)
		local dt, jolt = s.dt, s.jolt
		local roll =
			Act.spring(own, "roll", clamp(jolt.X * 0.035 - s.turn * 0.018, -7, 7) * much, 13, 0.24, dt)
		local nod = Act.spring(own, "nod", clamp(-jolt.Z * 0.035, -7, 7) * much, 13, 0.24, dt)
		-- What falls on its feet: the hat comes a moment later.
		local up = Act.spring(own, "up", clamp(math.abs(jolt.Y) * 0.0011, 0, 0.12) * much, 16, 0.22, dt)
		local fast = clamp((s.speed - 14) / 26, 0, 1)
		up += fast * (0.03 + 0.022 * Move.wave(s.time * 19, 1)) * much + s.lift * 0.05 * (1 + math.sin(
			s.time * 3
		))
		nod += fast * 1.6 * Move.wave(s.time * 15, 2) * much
		local place = CFrame.new(0, up, 0) * Move.turn(nod, 0, roll)
		return if rest then place * rest(s, own) else place
	end
end

function Act.mass(o: any?): (any, any) -> CFrame
	local quick, much = o and o.quick or 9, o and o.much or 1
	return function(s, own)
		local dt, jolt, air = s.dt, s.jolt, s.air
		local x = clamp(jolt.X * 0.06 - s.turn * 0.045 + air.X * 0.26, -13, 13) * much
		local z = clamp(jolt.Z * 0.06 + air.Z * 0.26, -9, 12) * much
		local y = clamp(air.Y * 0.004 - jolt.Y * 0.0008, -0.1, 0.12) * much
		x, z = Act.spring(own, "x", x, quick, 0.2, dt), Act.spring(own, "z", z, quick, 0.2, dt)
		y = Act.spring(own, "y", y, quick * 1.2, 0.17, dt) + s.lift * 0.05 * math.sin(s.time * 3.1)
		return CFrame.new(0, y, 0) * Move.turn(z, 0, x)
	end
end

-- The parts of a heap that quiver on their own: where they are, seen from its middle. At right angles to each other, so that no
-- place belongs to more than two of them.
local LUMPS = { Vector3.new(0, 1, 0), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1) }
local LEAST = 0.58

local function quiver(i: number, way: Vector3, quick: number, much: number): (any, any) -> CFrame
	local own_ = quick * (1.25 + 0.2 * math.sin(i * 2.4))
	return function(s, own)
		local dt, jolt, air = s.dt, s.jolt, s.air
		local fast = clamp((s.speed - 10) / 24, 0, 1)
		local x = clamp(air.X * 0.0055 + jolt.X * 0.001, -0.14, 0.14)
		local y = clamp(air.Y * 0.0048 - jolt.Y * 0.0011, -0.15, 0.17)
		local z = clamp(air.Z * 0.0055 + jolt.Z * 0.001, -0.11, 0.16)
		x = Act.spring(own, "x" .. i, x * much, own_, 0.14, dt)
		y = Act.spring(own, "y" .. i, y * much, own_ * 1.1, 0.12, dt)
		z = Act.spring(own, "z" .. i, z * much, own_, 0.14, dt)
		-- It breathes at rest, flutters in the wind, boils in the awakening.
		local out = 0.01 * math.sin(s.time * 1.9 + i * 1.7)
			+ fast * 0.036 * math.sin(s.time * 13 + i * 2.1)
			+ s.lift * 0.06 * math.sin(s.time * 5 + i * 1.6)
		return CFrame.new(Vector3.new(x, y, z) + way * (out * much))
	end
end

function Act.heap(w: any, o: any?): (any, (Vector3) -> any, any)
	if w.far then
		return "neck", function()
			return "neck"
		end, Act.new(w, {})
	end
	if w.heap then
		return w.heap[1], w.heap[2], w.heap[3]
	end
	local near, HEAD, neck = w.Head.near, w.M.head, w.Figure.INDEX.neck
	local quick, much = o and o.quick or 9, o and o.much or 1
	local share = o and o.share
		or function(a: number, b: number, c: number): number
			return soft((near(a, b, c) - 0.04) / 0.55)
		end
	local list: { any } = { { "mass", Vector3.new(0, 0, 0.1), o and o.move or Act.mass(o) } }
	for i, way in LUMPS do
		list[i + 1] = { "lump" .. i, way * 1.2, quiver(i, way, quick, much), "mass" }
	end
	for _, one in o and o.more or {} do
		table.insert(list, { one[1], one[2], one[3], "mass" })
	end
	local act = Act.new(w, list)
	local bones = act.chain.bones
	local function bind(x: number, y: number, z: number, out: { number }): number
		local a, b, c = x - HEAD.X, y - HEAD.Y - 0.2, z - HEAD.Z - 0.1
		local loose = clamp(share(a, b + 0.2, c + 0.1), 0, 1)
		if loose < 0.002 then
			out[1], out[2] = neck, 1
			return 1
		end
		local long = math.max(math.sqrt(a * a + b * b + c * c), 1e-3)
		local n, sum = 2, 0
		for i, way in LUMPS do
			local d = (a * way.X + b * way.Y + c * way.Z) / long - LEAST
			if d > 0 then
				n += 1
				out[n * 2 - 1], out[n * 2] = bones[i + 1], d
				sum += d
			end
		end
		local part = math.min(sum / 0.3, 1)
		for i = 3, n do
			out[i * 2] *= loose * part / sum
		end
		out[1], out[2] = neck, 1 - loose
		out[3], out[4] = bones[1], loose * (1 - part)
		return n
	end
	local function whole(place: Vector3)
		return function(_: number, _: number, _: number, out: { number }): number
			return bind(place.X, place.Y, place.Z, out)
		end
	end
	w.heap = { bind, whole, act }
	return bind, whole, act
end

function Act.nose(o: any?): (any, any) -> CFrame
	local drop = o and o.drop
	return function(s, own)
		local slip = Act.keys(
			s.time % 19 - 6,
			{ { 0, 0 }, { 3, 0.03 }, { 5, 0.045 }, { 9, 0.1 }, { 9.12, -0.03 }, { 9.3, 0 } }
		)
		if s.speed > 8 or s.lift > 0.1 then
			slip = 0
		end
		local hop = Act.spring(own, "hop", clamp(math.abs(s.jolt.Y) * 0.0007, 0, 0.08), 18, 0.25, s.dt)
		local tilt = Act.spring(own, "tilt", clamp(s.jolt.X * 0.016 - s.turn * 0.006, -4, 4), 15, 0.25, s.dt)
		local place = CFrame.new(0, hop - slip * 0.8, -slip * 0.45) * Move.turn(0, 0, tilt)
		return if drop then place * drop(s, own) else place
	end
end

function Act.swing(w: any, o: any): (any, any)
	if w.far then
		return "neck", nil
	end
	local bones = o.bones or 3
	local shares = {}
	for i = 0, bones do
		shares[i + 1] = (o.from or 0) + (1 - (o.from or 0)) * i / bones
	end
	local chain = w:Chain({
		name = o.name or "swing",
		above = "neck",
		points = w.Lock.along(w.Lock.soft(o.path, 8), shares),
		stiff = o.stiff or 0.5,
		damp = o.damp or 0.35,
		heavy = o.heavy or 0.35,
		wind = o.wind or 0.8,
		dance = o.dance,
		kind = "tail", -- power lifts it only a little: it is sewn on
	})
	return w.Bind.chain(chain, o.up), chain
end

return Act
