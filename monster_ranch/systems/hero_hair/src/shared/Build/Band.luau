--!native
--[[
	Band: a ring of cloth or metal around the head or the neck (a scarf, a headband, the band of a hat, a crown without its
	points): columns around her, rows from its upper to its lower edge, round at both. Its inside is left out.

		Band.make(w, {
			top = fn(turn) | number      its upper edge: height from the middle of the head
			low = fn(turn) | number      its lower edge
			skin = fn(turn, height) -> radius      what it lies on (default: the head, and never less than `least`)
			lift = fn(turn, s) | number            how far it stands off, s = 0 above .. 1 below
			least = 0
			from, to = -180, 180         only a part of the way around
			round = 0.3                  the share of the way, at each edge, in which it bends in to the skin
			step = 7, rows = 7           columns every so many degrees, rows
			colour
		}) -> Shape in the space of the bind pose, field(a, b, c): how far a place is from its outside (for painted lines)
		Band.head(w, turn, height) -> radius       the head there, seen from its axis
]]

local Band = {}

local function call(f: any, a: number, b: number?): number
	return if type(f) == "function" then f(a, b) else f
end

function Band.head(w: any, turn: number, height: number): number
	local s, k = math.sin(math.rad(turn)), math.cos(math.rad(turn))
	local near, r = w.Head.near, 1.6
	for _ = 1, 24 do
		r = math.max(r - near(s * r, height, -k * r) * 0.9, 0)
	end
	return r
end

function Band.make(w: any, o: any): any
	local HEAD = w.M.head
	local from, to = o.from or -180, o.to or 180
	local whole = to - from >= 360
	local step, rows = o.step or 7, o.rows or 7
	if w.far then
		local less = o.far or 2.6 -- how much coarser it is from afar; over a face that stands out, little
		step, rows = step * less, math.max(2, math.ceil(rows * 1.17 / less))
	end
	local count = math.ceil((to - from) / step)
	local round, least = o.round or 0.3, o.least or 0
	local skin = o.skin or function(turn, height)
		return Band.head(w, turn, height)
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local columns = if whole then count else count + 1
	for i = 0, columns - 1 do
		local turn = from + (to - from) * i / count
		local s, k = math.sin(math.rad(turn)), math.cos(math.rad(turn))
		local top, low = call(o.top, turn), call(o.low, turn)
		for r = 0, rows do
			-- Closer together at the edges.
			local t = 0.5 - 0.5 * math.cos(math.pi * r / rows)
			t = t * 0.7 + 0.3 * r / rows
			local height = top + (low - top) * t
			local edge = math.min(t, 1 - t) / round
			local share = if edge >= 1 then 1 else math.sin(math.acos(math.clamp(1 - edge, 0, 1)))
			local far = math.max(skin(turn, height), least)
				+ call(o.lift, turn, t) * share
				- 0.02 * (1 - share)
			shape:Vertex(HEAD.X + s * far, HEAD.Y + height, HEAD.Z - k * far)
		end
	end
	local n = rows + 1
	for i = 0, count - 1 do
		local a, b = i * n + 1, (i + 1) % columns * n + 1
		for r = 0, rows - 1 do
			shape:Quad(a + r, b + r, b + r + 1, a + r + 1, o.colour or 0xFFFFFF, -1, owner)
		end
	end
	shape:Touch()
	return shape,
		function(a: number, b: number, c: number): number
			local turn = math.deg(math.atan2(a, -c))
			local top, low = call(o.top, turn), call(o.low, turn)
			local t = math.clamp((top - b) / math.max(top - low, 0.01), 0, 1)
			local far = math.max(skin(turn, math.clamp(b, low, top)), least) + call(o.lift, turn, t)
			return math.sqrt(a * a + c * c) - far
		end
end

return Band
