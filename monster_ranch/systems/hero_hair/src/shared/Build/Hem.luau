--!native
--[[
	Hem: the lower edge of smooth hair comes after her. A bob, a fringe, a cape of hair in one piece has no locks that could
	swing: it gets a row of short pendulums all around its edge, and what lies between two of them goes with both.

		bind = Hem.new(w, { first, last, from = 0.1, low = -1 | fn(turn) -> height, many = 5, bones = 1, out = 0.24, ... })
			first, last    degrees around the head, as in Fan;   from: so high it begins to give, in the space of the head
			low            how far down it hangs;   out: studs it lies off the skin
			stiff = 0.55, damp = 0.36, heavy = 0.3, wind = 0.8
			give = fn(turn) -> 0..1: how much of the swing it follows there (over the ears less, or it bares them)
		Fan.put(w, hair, { swing = { from = 0.1, many = 5, ... } }) does it for a fan.

	From afar everything hangs on the head.
]]

local Hem = {}

local V = Vector3.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp

local function soft(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Hem.new(w: any, o: any): any
	if w.far then
		return "neck"
	end
	local near, HEAD, neck = w.Head.near, w.M.head, w.Figure.INDEX.neck
	local first, last, from = o[1], o[2], o.from or 0.1
	local whole = last - first >= 359.9
	local many, bones, out = o.many or 5, o.bones or 1, o.out or 0.24
	local function flat(turn: number, high: number): number
		local s, k, r = sin(rad(turn)), cos(rad(turn)), 1.6
		for _ = 1, 24 do
			r = math.max(r - near(s * r, high, -k * r) * 0.9, 0.05)
		end
		return r
	end
	local chains, lows = {}, {}
	for i = 1, many do
		local turn = first + (last - first) * (i - 0.5) / many
		local low = if type(o.low) == "function" then o.low(turn) else o.low
		local s, k = sin(rad(turn)), cos(rad(turn))
		-- Below the ears it hangs straight down.
		local top = flat(turn, from) + out
		local foot = if low < -0.1
			then math.max(flat(turn, low), flat(turn, -0.1) * 0.96) + out
			else flat(turn, low) + out
		local points = {}
		for n = 0, bones do
			local t = n / bones
			local r = top + (foot - top) * t
			points[n + 1] = HEAD + V(s * r, from + (low - from) * t, -k * r)
		end
		lows[i] = low
		chains[i] = w:Chain({
			name = "hem" .. i,
			above = "neck",
			points = points,
			stiff = (o.stiff or 0.55) * 0.76 * (1 + 0.1 * sin(i * 2.4)),
			damp = o.damp or 0.36,
			heavy = o.heavy or 0.3,
			wind = (o.wind or 0.8) * 1.4 * (1 + 0.2 * sin(i * 1.7 + 1)),
			most = (o.most or 32) * (1 + 0.16 * sin(i * 2.9)), -- more, and in flight it bares her neck; all alike, and it is a bell
			kind = "tail", -- power opens it a little, it does not stand on end
		})
	end
	return function(x: number, y: number, z: number, into: { number }): number
		local high = y - HEAD.Y
		if high >= from then
			into[1], into[2] = neck, 1
			return 1
		end
		local turn = math.deg(math.atan2(x - HEAD.X, HEAD.Z - z))
		turn = first + (turn - first) % 360
		if turn > last then -- a little past an end
			turn = if turn - last < first + 360 - turn then last else first
		end
		local at = (turn - first) / (last - first) * many + 0.5
		local a = math.floor(at)
		local t = soft(at - a)
		local b = a + 1
		if whole then
			a, b = (a - 1) % many + 1, (b - 1) % many + 1
		else
			a, b = clamp(a, 1, many), clamp(b, 1, many)
		end
		local count = 0
		local held = 0
		for n = 1, if a == b then 1 else 2 do
			local one = if n == 1 then a else b
			local share = if a == b then 1 elseif n == 1 then 1 - t else t
			if share > 0.001 then
				local deep = clamp((from - high) / math.max(from - lows[one], 0.05), 0, 1.2) * bones
				-- The head lets go of it over the first piece; one piece hands on to the next.
				local free = soft(deep / 0.55) * (if o.give then o.give(turn) else 1)
				held += share * (1 - free)
				local piece = clamp(math.floor(deep) + 1, 1, bones)
				into[count * 2 + 1], into[count * 2 + 2] = chains[one].bones[piece], share * free
				count += 1
			end
		end
		if held > 0.001 then
			into[count * 2 + 1], into[count * 2 + 2] = neck, held
			count += 1
		end
		return count
	end
end

return Hem
