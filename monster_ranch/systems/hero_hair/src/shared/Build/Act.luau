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

Act.spring = Move.spring -- (own, key, goal, quick, calm, dt)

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
			return list[i][3](s, s.own)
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
			Move.spring(own, "roll", clamp(jolt.X * 0.035 - s.turn * 0.018, -7, 7) * much, 13, 0.24, dt)
		local nod = Move.spring(own, "nod", clamp(-jolt.Z * 0.035, -7, 7) * much, 13, 0.24, dt)
		-- What falls on its feet: the hat comes a moment later.
		local up = Move.spring(own, "up", clamp(math.abs(jolt.Y) * 0.0011, 0, 0.12) * much, 16, 0.22, dt)
		local fast = clamp((s.speed - 14) / 26, 0, 1)
		up += fast * (0.03 + 0.022 * Move.wave(s.time * 19, 1)) * much + s.lift * 0.05 * (1 + math.sin(
			s.time * 3
		))
		nod += fast * 1.6 * Move.wave(s.time * 15, 2) * much
		local place = CFrame.new(0, up, 0) * Move.turn(nod, 0, roll)
		return if rest then place * rest(s, own) else place
	end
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
		local hop = Move.spring(own, "hop", clamp(math.abs(s.jolt.Y) * 0.0007, 0, 0.08), 18, 0.25, s.dt)
		local tilt = Move.spring(own, "tilt", clamp(s.jolt.X * 0.016 - s.turn * 0.006, -4, 4), 15, 0.25, s.dt)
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
