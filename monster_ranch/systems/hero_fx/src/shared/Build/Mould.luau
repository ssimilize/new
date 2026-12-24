--!native
--[[
	Mould: jelly for effects. A clear body one sees something in, never a flat pattern: its own far wall, dark and clear, seen
	through a lighter one, both the same by night (Neon that is see-through); a solid lip with ink along its hem; one long wet light
	and one dot after it; and what is caught in it.

		Mould.jelly(kit, key, { form, colour, moods?, floor = false?, solid = fn(draw, mood) }) -> jelly
			jelly:Show(mood | n, cframe, scale)       jelly:Hide()       its front looks to -Z: Toon.upright(kit, place)
			draw:Lip(r, colour?)                      the bead along its hem
			draw:Light(degrees, from t, to t, wide)   a wet light on it; degrees 0 = in front, + = left in the picture; t 0 above, 1 hem
			draw:Bubble(x, y, z, r)                   caught in it; x right in the picture, z nearer to us
			draw:Slice(x, y, z, r, colour)            a slice of fruit that looks at us
			draw:Card(z) -> card                      a drawing so near to us (Toon.card), for a face
			draw.k                                    the tones: ink main second accent metal glow white
		Mould.CUBE .DOME .BELL                    forms: { rows = { { y, r }, ... } from above to below, round = fn(degrees, t)? }
		Mould.cube(kit, n) -> jelly               n 1..5: raspberry lemon mint grape peach. Moods smile hold happy oh; foot at 0, 2 high
		Mould.pudding(kit) -> jelly               as large as she is: 6.7 high, lemon slices and bubbles in it, nothing before her face
		Mould.tin(kit) -> thing                   the mould it came out of, upside down, over the pudding; a ring on top
		Mould.plate(kit) -> thing                 lies flat, 1 stud to its edge
		Mould.spoon(kit) -> thing                 origin in its bowl, handle upwards, 9 long
		Mould.cherry(kit) -> flip                 1 oh, 2 smile, 3 wink; foot at 0, 0.9 to its shoulders
		Mould.ring(kit) -> thing                  a wave in jelly, lies flat, 1 stud to its edge; ring:Fade(0..1)
		Mould.fish(kit) -> jelly                  the jellyfish: its hem at 0, 1 stud wide on each side, 0.95 high. Moods sleep up happy
		Mould.arms(kit, many) -> arms             arms:Put(cframe, size, t, lit)      hang from its hem; lit 0..many shine
		Mould.door(kit) -> thing                  the door of a fridge for Reel:Over, 4.4 wide, its hinge at 0
		Mould.fridge(kit) .lagoon(kit) -> thing   rooms (Room), 44 to the wall
		Mould.spring(state, goal, dt, quick, calm) -> x      comes a beat late and swings over
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)
local Brush = Toon.Brush

type Any = any
local V = Vector3.new
local rad, sin, cos, abs, min, max, floor, sqrt, pi =
	math.rad, math.sin, math.cos, math.abs, math.min, math.max, math.floor, math.sqrt, math.pi
local oval = Toon.oval

local Mould = {}
local FLAT = { line = 0, tones = false }
local CLEAR = { line = 0, tones = false, finish = "flame" }
local FRONT, BACK = 0.52, 0.3 -- how much one sees through its near and its far wall

local function tones(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = Toon.ink(c),
		main = c.main,
		second = c.second,
		accent = c.accent,
		metal = c.metal,
		glow = c.glow,
		white = 0xFFFFFF,
		peach = 0xFF9A5C,
		mix = mix,
	}
end

function Mould.spring(state: Any, goal: number, dt: number, quick: number, calm: number): number
	state.x, state.v = state.x or goal, state.v or 0
	local n = max(1, math.ceil(dt * 90))
	local d = dt / n
	for _ = 1, n do
		state.v += ((goal - state.x) * quick * quick - 2 * calm * quick * state.v) * d
		state.x += state.v * d
	end
	return state.x
end

-- ─── Forms ───────────────────────────────────────────────────────────────────────────

local function flutes(many: number, deep: number, from: number): (number, number) -> number
	return function(degrees, t)
		local k = math.clamp((t - from) / 0.35, 0, 1)
		return 1 + deep * k * (abs(sin(rad(degrees * many / 2))) ^ 0.8 - 0.62)
	end
end

Mould.CUBE = {
	rows = {
		{ 2, 0 },
		{ 2.02, 0.6 },
		{ 1.95, 0.86 },
		{ 1.76, 0.98 },
		{ 0.9, 1 },
		{ 0.24, 1.05 },
		{ 0.03, 0.98 },
	},
	-- A box with round corners, one of them nearly in front.
	round = function(degrees: number): number
		local a = rad(degrees + 20)
		return (abs(cos(a)) ^ 5 + abs(sin(a)) ^ 5) ^ -0.2
	end,
	columns = 20,
}
Mould.DOME = {
	rows = {
		{ 6.7, 0 },
		{ 6.72, 0.9 },
		{ 6.6, 1.35 },
		{ 6.3, 1.66 },
		{ 5.4, 1.94 },
		{ 4.4, 2.2 },
		{ 4.15, 2.42 },
		{ 3.9, 2.5 },
		{ 2.4, 2.72 },
		{ 1.0, 2.94 },
		{ 0.1, 3.05 },
	},
	round = flutes(12, 0.12, 0.1),
	columns = 48,
}
local bell = { { 0.95, 0 } }
for i = 1, 11 do
	local a = rad(i * 9.2)
	bell[i + 1] = {
		0.95 * cos(a) ^ 1 + (if i > 9 then 0.02 * (i - 9) else 0),
		sin(a) ^ 0.88 * (if i == 11 then 0.95 else 1),
	}
end
Mould.BELL = { rows = bell, round = flutes(10, 0.085, 0.45), columns = 40 }

-- A place on a form; out = so many studs off it. t: 0 above, 1 at its hem.
local function on(form: Any, degrees: number, t: number, out: number): Vector3
	local rows = form.rows
	local far = math.clamp(t, 0, 1) * (#rows - 1)
	local i = min(floor(far), #rows - 2)
	local a, b, k = rows[i + 1], rows[i + 2], far - i
	local y, r = a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k
	r *= if form.round then form.round(degrees, t) else 1
	if r > 0.001 then
		r += out * min(1, 2.5 * t + 0.1)
	end
	return V(sin(rad(degrees)) * r, y + out * max(0, 1 - 2 * t), -cos(rad(degrees)) * r)
end
Mould.on = on

local function wall(
	shape: Any,
	form: Any,
	out: number,
	inside: boolean,
	tone: (number, number) -> number,
	floor: number? -- the colour of what it stands on: seen from above, through it
)
	local owner = shape:Part("lathe")
	local columns, rows = form.columns, #form.rows - 1
	local grid = {}
	for r = 0, rows do
		grid[r] = {}
		for i = 0, columns - 1 do
			local p = on(form, i / columns * 360, r / rows, out)
			grid[r][i] = shape:Vertex(p.X, p.Y, p.Z)
		end
	end
	for r = 0, rows - 1 do
		for i = 0, columns - 1 do
			local j = (i + 1) % columns
			local a, d, b, c = grid[r][i], grid[r][j], grid[r + 1][i], grid[r + 1][j]
			local colour = tone((i + 0.5) / columns * 360, (r + 0.5) / rows)
			if r > 0 then
				if inside then
					shape:Quad(a, b, c, d, colour, 0.2, owner)
				else
					shape:Quad(a, d, c, b, colour, 0.2, owner)
				end
			elseif inside then
				shape:Triangle(a, b, c, colour, 0.2, owner)
			else
				shape:Triangle(a, c, b, colour, 0.2, owner)
			end
		end
	end
	if floor then
		local middle = shape:Vertex(0, form.rows[rows + 1][1] + 0.01, 0)
		for i = 0, columns - 1 do
			shape:Triangle(middle, grid[rows][(i + 1) % columns], grid[rows][i], floor, 0.2, owner)
		end
	end
end

-- A round bead along places; its ink is a wider one of which only the far side is there.
local function bead(
	shape: Any,
	places: { Vector3 },
	closed: boolean,
	r: number,
	sides: number,
	colour: number,
	inside: boolean?
)
	local owner = shape:Part("rod")
	local n, rings = #places, {}
	for i, p in places do
		local a = places[if i > 1 then i - 1 elseif closed then n else 1]
		local b = places[if i < n then i + 1 elseif closed then 1 else n]
		local way = (b - a).Unit
		local side = way:Cross(V(0, 1, 0))
		side = if side.Magnitude > 0.05 then side.Unit else V(1, 0, 0)
		local up = side:Cross(way)
		local own = if closed or (i > 1 and i < n) then r else r * 0.4
		rings[i] = {}
		for k = 0, sides - 1 do
			local e = 2 * pi * (k + 0.5) / sides
			local q = p + (side * cos(e) + up * sin(e)) * own
			rings[i][k] = shape:Vertex(q.X, q.Y, q.Z)
		end
	end
	for i = 1, if closed then n else n - 1 do
		local a, b = rings[i], rings[i % n + 1]
		for k = 0, sides - 1 do
			local l = (k + 1) % sides
			if inside then
				shape:Quad(a[k], a[l], b[l], b[k], colour, -0.5, owner)
			else
				shape:Quad(a[k], b[k], b[l], a[l], colour, -0.5, owner)
			end
		end
	end
end

-- ─── What is solid in it ─────────────────────────────────────────────────────────────

local Draw = {}
Draw.__index = Draw

function Draw:Lip(r: number, colour: number?, sides: number?)
	local form = self.form
	local many = form.lip or form.columns
	local places = {}
	for i = 1, many do
		places[i] = on(form, i / many * 360, 1, r * 0.3)
	end
	bead(self.shape, places, true, r, sides or 5, colour or self.k.mix(self.colour, 0xFFFFFF, 0.55))
	bead(self.shape, places, true, r + self.ink, 4, self.k.ink, true)
end

function Draw:Light(degrees: number, from: number, to: number, wide: number, colour: number?)
	local shape = self.shape
	local owner = shape:Part("box")
	local steps = max(3, floor((to - from) * 14 + 0.5))
	local before
	for i = 0, steps do
		local t = i / steps
		local down = from + (to - from) * t
		local middle = on(self.form, degrees, down, 0.02)
		local off = (on(self.form, degrees + 1, down, 0.02) - middle).Unit
			* (wide * sqrt(max(0.03, 1 - (2 * t - 1) ^ 4)) * (1 - 0.35 * t))
		local l = shape:Vertex(middle.X - off.X, middle.Y - off.Y, middle.Z - off.Z)
		local r = shape:Vertex(middle.X + off.X, middle.Y + off.Y, middle.Z + off.Z)
		if before then
			shape:Quad(before[1], before[2], r, l, colour or 0xFFFFFF, 0.2, owner)
		end
		before = { l, r }
	end
end

function Draw:Card(z: number): Any
	local card = Toon.card(self.w)
	card.z = -z
	table.insert(self.cards, card)
	return card
end

function Draw:Bubble(x: number, y: number, z: number, r: number)
	local card, k = self:Card(z), self.k
	card:Fill(oval(x, y, r, r), k.mix(k.glow, 0xFFFFFF, 0.15))
	card:Fill(oval(x, y, r * 0.74, r * 0.74), k.mix(k.glow, 0xFFFFFF, 0.62))
	card:Fill(oval(x - r * 0.28, y + r * 0.3, r * 0.27, r * 0.22), 0xFFFFFF)
end

local function slice(card: Any, k: Any, x: number, y: number, r: number, colour: number, turn: number?)
	local round = if r < 0.2 then Brush.oval else oval -- (small ones of a large thing)
	card:Fill(round(x, y, r * 1.12, r * 1.12), k.ink)
	card:Fill(round(x, y, r, r), colour)
	card:Fill(round(x, y, r * 0.84, r * 0.84), k.mix(colour, 0xFFFFFF, 0.85))
	for i = 1, 7 do
		local a = i / 7 * 2 * pi + (turn or 0.2)
		local h = pi / 7 * 0.76
		local path = { x + cos(a) * r * 0.14, y + sin(a) * r * 0.14 }
		for _, e in { a - h, a, a + h } do
			table.insert(path, x + cos(e) * r * 0.74)
			table.insert(path, y + sin(e) * r * 0.74)
		end
		card:Fill(path, k.mix(colour, 0xFFFFFF, 0.22))
	end
end
function Draw:Slice(x: number, y: number, z: number, r: number, colour: number, turn: number?)
	slice(self:Card(z), self.k, x, y, r, colour, turn)
end

-- ─── A jelly ─────────────────────────────────────────────────────────────────────────

local Jelly = {}
Jelly.__index = Jelly

function Mould.jelly(kit: Any, key: string, o: Any): Any
	local form = o.form
	local function side(name: string, out: number, inside: boolean, clear: number): Any
		local thing = Toon.thing(kit, "mould." .. key .. name, function(w, c)
			local k = tones(w, c)
			local colour = if type(o.colour) == "function" then o.colour(k) else o.colour
			local mix = k.mix
			local deep, light = w.Colour.rich(mix(colour, c.second, 0.42), 0.25), mix(colour, 0xFFFFFF, 0.5)
			local edge = mix(colour, c.glow, 0.5)
			local function seen(value: number): number
				return if Toon.Fit then Toon.fit(value) else value
			end
			local shape = w.Shape.new()
			wall(shape, form, out, inside, function(degrees, t)
				if inside then
					return seen(if t > 0.8 then mix(deep, colour, 0.45) else deep)
				elseif t < 1.3 / (#form.rows - 1) then
					return seen(light)
				elseif t > 1 - 1.4 / (#form.rows - 1) then
					return seen(edge) -- light runs along the hem of every jelly
				end
				local f = if form.round then form.round(degrees, t) else 1
				return seen(
					if form.columns > 24 and f < 0.985
						then mix(colour, deep, 0.5)
						else mix(colour, light, 0.35 * (1 - t))
				)
			end, if inside and o.floor ~= false then seen(mix(deep, edge, 0.4)) else nil)
			return shape
		end, CLEAR)
		thing.part.Transparency = clear
		return thing
	end
	local walls =
		{ side("back", o.out or 0.05, true, o.back or BACK), side("front", 0, false, o.front or FRONT) }
	local moods, names = {}, {}
	for i, mood in o.moods or { "" } do
		names[mood] = i
		moods[i] = Toon.thing(kit, "mould." .. key .. "in" .. mood, function(w, c)
			local k = tones(w, c)
			local shape = w.Shape.new()
			local draw = setmetatable({
				w = w,
				c = c,
				k = k,
				form = form,
				shape = shape,
				cards = {},
				ink = o.ink or 0.035,
				colour = if type(o.colour) == "function" then o.colour(k) else o.colour,
			}, Draw)
			o.solid(draw, mood)
			for _, card in draw.cards do
				shape:Add(card.shape)
			end
			return shape
		end, FLAT)
	end
	return setmetatable({ walls = walls, inner = Toon.flip(kit, moods), names = names }, Jelly)
end

function Jelly:Show(mood: any, place: CFrame, scale: any)
	self.inner:Show(self.names[mood] or mood, place, scale)
	for _, thing in self.walls do
		thing:Put(place, scale)
	end
end
function Jelly:Hide()
	self.inner:Hide()
	for _, thing in self.walls do
		thing:Hide()
	end
end

-- ─── Cubes ───────────────────────────────────────────────────────────────────────────

local function face(card: Any, w: Any, k: Any, mood: string, x: number, y: number, s: number)
	if mood ~= "hold" then
		Pals.face(card, w, { x = x, y = y, size = s, mood = mood, ink = k.ink, cheek = 0xFFB3C4 })
		return
	end
	-- It holds its breath: eyes wide open, cheeks like balloons, a mouth that will not last.
	for side = -1, 1, 2 do
		card:Fill(oval(x + side * s * 0.74, y - s * 0.3, s * 0.27, s * 0.23), 0xFFB3C4)
		card:Fill(oval(x + side * s * 0.5, y + s * 0.06, s * 0.23, s * 0.27), k.ink)
		card:Fill(oval(x + side * s * 0.5, y + s * 0.06, s * 0.17, s * 0.21), 0xFFFFFF)
		card:Fill(oval(x + side * s * 0.46, y + s * 0.06, s * 0.08, s * 0.1), k.ink)
	end
	local points = {}
	for i = 0, 6 do
		points[i + 1] = { x + (i - 3) * s * 0.07, y - s * (0.36 + 0.045 * (i % 2)) }
	end
	card:Line(points, s * 0.09, k.ink, 1)
end

local CUBES: { (Any) -> number } = {
	function(k)
		return k.main
	end,
	function(k)
		return k.accent
	end,
	function(k)
		return k.glow
	end,
	function(k)
		return k.mix(k.second, 0xC79BFF, 0.55)
	end,
	function(k)
		return k.peach
	end,
}

function Mould.cube(kit: Any, n: number, moods: { string }?): Any
	return Mould.jelly(kit, "cube" .. n, {
		form = Mould.CUBE,
		colour = CUBES[n],
		moods = moods or { "smile", "hold", "happy", "oh" },
		ink = 0.05,
		front = 0.58,
		out = 0.09,
		solid = function(draw, mood)
			local k = draw.k
			draw:Lip(0.075, nil, 4)
			draw:Light(43, 0.42, 0.72, 0.09)
			draw:Light(43, 0.77, 0.81, 0.075)
			draw:Light(-10, 0.2, 0.27, 0.1)
			if n % 2 == 1 then
				draw:Slice(0.56, 0.42, 0.45, 0.25, if n == 3 then k.main else k.accent)
			else
				draw:Bubble(0.5, 0.6, 0.4, 0.17)
				draw:Bubble(-0.52, 0.42, 0.3, 0.11)
				draw:Bubble(0.2, 0.36, 0.35, 0.09)
			end
			face(draw:Card(1.2), draw.w, k, mood, 0, 1.24, 0.86)
		end,
	})
end

-- ─── As large as she is ──────────────────────────────────────────────────────────────

function Mould.pudding(kit: Any): Any
	return Mould.jelly(kit, "pudding", {
		form = Mould.DOME,
		colour = function(k)
			return k.main
		end,
		ink = 0.06,
		out = 0.08,
		front = 0.62,
		solid = function(draw)
			local k = draw.k
			draw:Lip(0.17)
			draw:Light(45, 0.2, 0.44, 0.13)
			draw:Light(45, 0.49, 0.53, 0.12)
			draw:Light(52, 0.72, 0.9, 0.13)
			draw:Light(-38, 0.12, 0.2, 0.12)
			draw:Slice(-1.75, 1.5, 0.9, 0.62, k.accent, 0.5)
			draw:Slice(1.9, 2.5, 0.4, 0.55, k.accent, 0.1)
			draw:Slice(0.2, 6.0, -0.5, 0.5, k.accent, 0.3)
			for _, b in
				{
					{ 1.5, 1.0, 1.4, 0.22 },
					{ 2.1, 1.3, 0.8, 0.13 },
					{ -1.7, 3.1, 0.9, 0.16 },
					{ -1.4, 2.6, 1.0, 0.1 },
					{ 1.55, 4.3, 0.4, 0.14 },
					{ -1.1, 5.3, 0.6, 0.18 },
					{ 0.9, 5.6, 0.5, 0.1 },
				}
			do
				draw:Bubble(b[1], b[2], b[3], b[4])
			end
		end,
	})
end

function Mould.tin(kit: Any): Any
	return Toon.thing(kit, "mould.tin", function(w, c)
		local k = tones(w, c)
		local shape = w.Shape.new()
		local dark, light = k.mix(k.metal, c.second, 0.5), k.mix(k.metal, 0xFFFFFF, 0.75)
		wall(shape, Mould.DOME, 0.16, false, function(degrees, t)
			local f = Mould.DOME.round(degrees, t)
			local a = (degrees + 180) % 360 - 180 -- 0 in front, + on the left of the picture
			if t < 0.2 then
				return light
			elseif f < 0.985 then
				return dark
			elseif a > 20 and a < 50 then
				return 0xFFFFFF
			elseif a < -48 then
				return k.mix(k.metal, c.main, 0.45) -- what it was filled with shows in it
			end
			return k.metal
		end)
		-- A rolled rim, and a ring to lift it by.
		local places, ring = {}, {}
		for i = 1, 24 do
			places[i] = on(Mould.DOME, i * 15, 1, 0.25) - V(0, 0, 0)
			local a = i / 24 * 2 * pi
			ring[i] = V(cos(a) * 0.62, 7.3 + sin(a) * 0.62, 0)
		end
		bead(shape, places, true, 0.2, 5, light)
		bead(shape, ring, true, 0.13, 5, c.accent)
		return shape
	end, { line = 0.07, tones = false })
end

local function lies(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "mould." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c), w)
		return card.shape:Turn(90, 0, 0)
	end, FLAT)
end

function Mould.plate(kit: Any): Any
	return lies(kit, "plate", function(card, k)
		card:Fill(oval(0, 0, 1.03, 1.03), k.ink)
		card:Fill(oval(0, 0, 1, 1), k.white)
		card:Ring(oval(0, 0, 0.9, 0.9), 0.05, k.glow)
		card:Fill(oval(0, 0, 0.72, 0.72), k.mix(k.metal, 0xFFFFFF, 0.2))
		card:Fill(oval(0, 0.02, 0.69, 0.68), 0xF6FAFF)
	end)
end

local Ring = {}
function Mould.ring(kit: Any): Any
	local thing = lies(kit, "ring", function(card, k)
		card.step = 0.004
		card:Ring(oval(0, 0, 0.93, 0.93), 0.13, k.mix(k.glow, 0xFFFFFF, 0.3))
		card:Ring(oval(0, 0, 0.965, 0.965), 0.045, k.mix(k.glow, 0xFFFFFF, 0.6))
	end)
	thing.Fade = Ring.Fade
	return thing
end
function Ring:Fade(much: number)
	self.part.Transparency = math.clamp(much, 0, 1)
end

local function flat(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "mould." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c), w)
		return card.shape
	end, FLAT)
end

function Mould.spoon(kit: Any): Any
	return flat(kit, "spoon", function(card, k)
		local dark, light = k.mix(k.metal, k.second, 0.42), k.mix(k.metal, 0xFFFFFF, 0.7)
		local path = Brush.smooth({
			{ 0, -1.25 },
			{ 0.62, -0.95 },
			{ 0.86, -0.1 },
			{ 0.68, 0.72 },
			{ 0.26, 1.24 },
			{ 0.17, 1.9 },
			{ 0.15, 5.5 },
			{ 0.32, 7.0 },
			{ 0.36, 7.6 },
			{ 0, 7.95 },
			{ -0.36, 7.6 },
			{ -0.32, 7.0 },
			{ -0.15, 5.5 },
			{ -0.17, 1.9 },
			{ -0.26, 1.24 },
			{ -0.68, 0.72 },
			{ -0.86, -0.1 },
			{ -0.62, -0.95 },
		}, true, 4)
		card:Rim(path, 0.1, k.ink)
		card:Fill(path, k.metal)
		card:Fill(oval(0, -0.12, 0.62, 0.9), dark)
		card:Fill(oval(0.06, -0.2, 0.52, 0.76), k.mix(k.metal, k.main, 0.35))
		card:Line({ { -0.42, 0.16 }, { -0.46, -0.24 }, { -0.3, -0.66 } }, { 0.08, 0.17, 0.05 }, 0xFFFFFF, 4)
		card:Line({ { -0.06, 1.7 }, { -0.05, 5.6 } }, { 0.07, 0.09 }, light, 2)
		card:Fill(oval(0, 7.36, 0.17, 0.25), k.accent)
	end)
end

function Mould.cherry(kit: Any): Any
	local list = {}
	for i, mood in { "oh", "smile", "wink" } do
		list[i] = flat(kit, "cherry" .. mood, function(card, k, w)
			card:Line({ { 0, 0.78 }, { 0.12, 1.3 }, { 0.46, 1.62 } }, 0.17, k.ink, 4)
			card:Line({ { 0, 0.78 }, { 0.12, 1.3 }, { 0.45, 1.6 } }, 0.08, 0x59B85A, 4)
			card:Fill(oval(0, 0.46, 0.54, 0.51), k.ink)
			card:Fill(oval(0, 0.46, 0.46, 0.43), 0xE8263F)
			card:Fill(oval(0.08, 0.34, 0.34, 0.28), 0xF6455A)
			card:Line({ { -0.32, 0.5 }, { -0.25, 0.7 } }, { 0.05, 0.09 }, 0xFFFFFF, 3)
			Pals.face(card, w, { y = 0.48, size = 0.42, mood = mood, ink = k.ink, cheek = false })
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── The jellyfish ───────────────────────────────────────────────────────────────────

function Mould.fish(kit: Any): Any
	return Mould.jelly(kit, "fish", {
		form = Mould.BELL,
		colour = function(k)
			return k.main
		end,
		moods = { "sleep", "up", "happy" },
		floor = false,
		ink = 0.014,
		out = 0.02,
		front = 0.45,
		solid = function(draw, mood)
			local k = draw.k
			draw:Lip(0.042, k.mix(k.glow, 0xFFFFFF, 0.25))
			draw:Light(48, 0.3, 0.58, 0.036)
			draw:Light(48, 0.64, 0.67, 0.032)
			draw:Light(-34, 0.2, 0.27, 0.03)
			-- Where others have four rings, it has a lunch.
			local card = draw:Card(0.1)
			card:Fill(Brush.oval(0, 0.38, 0.6, 0.3), k.mix(k.second, k.main, 0.2))
			card:Fill(Brush.oval(0, 0.4, 0.5, 0.22), k.mix(k.second, k.main, 0.5))
			draw:Slice(0, 0.7, 0.42, 0.13, k.accent)
			for _, f in
				{
					{ -0.52, 0.62, 0.05 },
					{ -0.4, 0.74, 0.03 },
					{ 0.5, 0.66, 0.06 },
					{ 0.66, 0.52, 0.035 },
					{ 0.32, 0.8, 0.032 },
					{ -0.7, 0.42, 0.035 },
				}
			do
				local z = sqrt(max(0.02, 1 - f[1] * f[1] - (f[2] / 0.95) ^ 2))
				draw:Card(z + 0.04):Fill(Brush.oval(f[1], f[2], f[3], f[3]), k.mix(k.accent, 0xFFFFFF, 0.35))
			end
			-- Awake it rolls its eyes up to where she stands, and all of its face goes with them.
			local eyes = draw:Card(if mood == "sleep" then 0.99 else 0.96)
			local y = if mood == "sleep" then 0.27 else 0.44
			for side = -1, 1, 2 do
				local x = side * 0.27
				eyes:Fill(Brush.oval(x + side * 0.17, y - 0.15, 0.09, 0.05), 0xFFB3C4)
				if mood == "sleep" then
					eyes:Line(
						{ { x - 0.12, y + 0.02 }, { x, y - 0.06 }, { x + 0.12, y + 0.02 } },
						0.042,
						k.ink,
						4
					)
				elseif mood == "happy" then
					eyes:Line(
						{ { x - 0.12, y - 0.03 }, { x, y + 0.1 }, { x + 0.12, y - 0.03 } },
						0.046,
						k.ink,
						4
					)
				else
					-- It looks at what stands on its forehead, with both eyes, and they meet.
					eyes:Fill(Brush.oval(x, y + 0.02, 0.165, 0.195), k.ink)
					eyes:Fill(Brush.oval(x, y + 0.02, 0.14, 0.17), 0xFFFFFF)
					eyes:Fill(Brush.oval(x - side * 0.06, y + 0.1, 0.07, 0.08), k.ink)
					eyes:Fill(Brush.oval(x - side * 0.075, y + 0.125, 0.025, 0.028), 0xFFFFFF)
				end
			end
			if mood == "up" then
				eyes:Fill(Brush.oval(0, y - 0.15, 0.05, 0.055), k.ink)
				eyes:Fill(Brush.oval(0, y - 0.165, 0.03, 0.03), 0xFF5B6E)
			elseif mood == "happy" then
				eyes:Fill(
					Brush.smooth(
						{ { -0.09, y - 0.1 }, { 0, y - 0.12 }, { 0.09, y - 0.1 }, { 0, y - 0.24 } },
						true,
						3
					),
					k.ink
				)
				eyes:Fill(Brush.oval(0, y - 0.18, 0.04, 0.025), 0xFF5B6E)
			else
				eyes:Line({ { -0.05, y - 0.13 }, { 0, y - 0.16 }, { 0.05, y - 0.13 } }, 0.03, k.ink, 3)
			end
		end,
	})
end

local Arms = {}
Arms.__index = Arms

-- An arm: a frilled ribbon or a thread, beads in it. It hangs from 0 down to -2.4.
local function arm(kit: Any, kind: number, lit: boolean): Any
	return flat(kit, "arm" .. kind .. (if lit then "lit" else ""), function(card, k)
		local broad = kind == 1
		local colour = if broad
			then k.main
			elseif kind == 2 then k.mix(k.glow, k.second, 0.25)
			else k.mix(k.second, 0xC79BFF, 0.4)
		if lit then
			colour = k.mix(colour, 0xFFFFFF, 0.35)
		end
		local long = ({ 1.7, 2.4, 2.05 })[kind]
		-- It starts straight down and swings wider and wider.
		local function swing(s: number): number
			return 0.3 * s ^ 0.8 * sin(s * 6.4 + kind * 2)
		end
		local left, right = {}, {}
		local STEPS = if broad then 26 else 18
		for i = 0, STEPS do
			local s = i / STEPS
			local x = swing(s)
			local wide = (if broad then 0.15 else 0.085) * (1 - 0.8 * s) + 0.008
			local frill = if broad then 0.045 * sin(i * 1.9) * (1 - s * 0.5) else 0
			table.insert(left, { x - wide - frill, -s * long })
			table.insert(right, 1, { x + wide - frill, -s * long })
		end
		local points = left
		for _, p in right do
			table.insert(points, p)
		end
		local path = Brush.smooth(points, true, 2)
		card.step = 0.006
		card:Rim(path, 0.028, k.ink)
		card:Fill(path, colour)
		for i = 1, 4 do
			local s = i / 4.6
			local x = swing(s)
			local r = 0.075 * (1 - 0.4 * s)
			if lit then
				card:Fill(oval(x, -s * long, r * 1.75, r * 1.75), k.mix(k.accent, 0xFFFFFF, 0.25))
			else
				card:Fill(oval(x, -s * long, r * 1.3, r * 1.3), k.ink)
			end
			card:Fill(oval(x, -s * long, r, r), if lit then 0xFFFFFF else k.mix(colour, k.ink, 0.35))
		end
	end)
end

function Mould.arms(kit: Any, many: number): Any
	local list = {}
	for i = 1, many do
		local kind = if i % 3 == 2 then 1 elseif i % 3 == 0 then 3 else 2
		list[i] = Toon.flip(kit, { arm(kit, kind, false), arm(kit, kind, true) })
		Toon.rest()
	end
	return setmetatable({ list = list }, Arms)
end

-- lean: how far they are left behind, radians; every one a little after its neighbour.
function Arms:Put(place: CFrame, size: number, t: number, lit: number, long: number?, lean: number?)
	local many = #self.list
	for i, flip in self.list do
		local u = (i - (many + 1) / 2) / ((many - 1) / 2)
		flip:Show(
			if i <= lit then 2 else 1,
			place
				* CFrame.new(-u * 0.78 * size, 0.04 * size, (0.55 * (1 - u * u) - 0.35 * (i % 2)) * size)
				* CFrame.Angles(0, 0, 0.1 * u + 0.13 * sin(t * 2.1 - i * 0.8) + (lean or 0)),
			V(size, size * (long or 1), size * 0.5)
		)
	end
end
function Arms:Hide()
	for _, flip in self.list do
		flip:Hide()
	end
end

-- ─── Where it happens ────────────────────────────────────────────────────────────────

function Mould.door(kit: Any): Any
	return flat(kit, "door", function(card, k, w)
		card.step = 0.004
		local enamel, dark = k.mix(k.glow, 0xFFFFFF, 0.42), k.mix(k.glow, k.second, 0.4)
		card:Fill(Pals.box(0, -1.24, 4.4, 1.24, 0.05), dark)
		card:Fill(Pals.box(0.04, -1.2, 4.32, 1.2, 0.22), enamel)
		card:Line({ { 0.34, 1.02 }, { 2.6, 1.02 } }, { 0.03, 0.07, 0.02 }, 0xFFFFFF, 2)
		-- A handle one can hang from.
		card:Fill(Pals.box(3.72, -0.72, 4.02, 0.72, 0.14), k.ink)
		card:Fill(Pals.box(3.76, -0.68, 3.98, 0.68, 0.11), k.metal)
		card:Line({ { 3.83, -0.5 }, { 3.83, 0.5 } }, { 0.03, 0.06, 0.03 }, 0xFFFFFF, 2)
		-- What a family hangs on it: a drawing of a jelly, held by a slice of lemon, and a cherry.
		card:Fill({ 1.02, -0.82, 2.72, -0.9, 2.78, 0.44, 1.08, 0.5 }, dark)
		card:Fill({ 1.0, -0.78, 2.7, -0.86, 2.76, 0.48, 1.06, 0.54 }, 0xFFFDF4)
		local pudding = Brush.smooth({
			{ 1.42, -0.5 },
			{ 1.6, 0.02 },
			{ 1.74, 0.12 },
			{ 2.06, 0.11 },
			{ 2.2, 0 },
			{ 2.4, -0.54 },
			{ 1.9, -0.6 },
		}, true, 3)
		card:Rim(pudding, 0.035, k.ink)
		card:Fill(pudding, k.main)
		Pals.face(card, w, { x = 1.91, y = -0.2, size = 0.3, mood = "happy", ink = k.ink })
		slice(card, k, 1.86, 0.52, 0.17, k.accent)
		card:Fill(oval(0.62, 0.62, 0.13, 0.13), k.ink)
		card:Fill(oval(0.62, 0.62, 0.105, 0.105), 0xE8263F)
		card:Fill(oval(0.58, 0.66, 0.03, 0.03), 0xFFFFFF)
		card:Fill(Toon.Brush.star(3.12, 0.72, 0.19, 0.09), k.ink)
		card:Fill(Toon.Brush.star(3.12, 0.72, 0.14, 0.066), k.main)
	end)
end

local PUDDING =
	{ -4, 0, -3.3, 3.2, -2.7, 3.7, -2.4, 5.0, -1.6, 5.5, 1.6, 5.5, 2.4, 5.0, 2.7, 3.7, 3.3, 3.2, 4, 0 }
local function sized(path: { number }, x: number, y: number): { number }
	local own = {}
	for i = 1, #path, 2 do
		own[i], own[i + 1] = path[i] * x, path[i + 1] * y
	end
	return own
end

function Mould.fridge(kit: Any): Any
	return Toon.thing(kit, "mould.fridge", function(w, c)
		local k = tones(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 44 })
		local wall, high, edge = 0xDDF7FF, 0xFFFFFF, mix(c.glow, 0x7FB8E8, 0.6)
		-- Two shelves, round the whole of it, and the lamp above.
		room:Wall({
			{ -4, wall },
			{ 13, high },
			{ 13, edge },
			{ 14, edge },
			{ 14, 0xC2EAF8 },
			{ 30, wall },
			{ 30, edge },
			{ 31.2, edge },
			{ 31.2, 0xD2F2FC },
			{ 55, high },
			{ 90, 0xFFF9DC },
		})
		room:Floor({ { 0, 0xFFFFFF }, { 12, 0xE8FAFF }, { 30, 0xC6ECF8 }, { 44, 0xB4E2F2 } })
		-- Who lives here: bottles, jars, half a lemon, another jelly.
		local function bottle(turn: number, up: number, colour: number, wide: number, tall: number)
			room:Draw(Pals.box(-wide - 0.25, 0, wide + 0.25, tall + 0.25, wide * 0.5), turn, up, k.ink, 1.2)
			room:Draw(Pals.box(-wide, 0.2, wide, tall, wide * 0.45), turn, up, colour, 1.5)
			room:Draw(
				Pals.box(-wide * 0.62, tall * 0.34, wide * 0.62, tall * 0.68, 0.3),
				turn,
				up,
				0xFFFDF4,
				1.8
			)
			room:Draw(Pals.box(-wide * 0.6, tall + 0.1, wide * 0.6, tall + 1.2, 0.3), turn, up, k.second, 1.8)
		end
		bottle(152, 14, c.accent, 1.9, 6)
		bottle(160, 14, c.main, 1.5, 4.4)
		bottle(199, 14, c.glow, 1.7, 7)
		bottle(208, 14, k.peach, 2.1, 5)
		bottle(171, 31.2, 0xE8263F, 1.6, 4.6)
		bottle(190, 31.2, mix(c.second, 0xC79BFF, 0.5), 1.8, 5.4)
		return room.shape
	end, Room.PLAIN)
end

function Mould.lagoon(kit: Any): Any
	return Toon.thing(kit, "mould.lagoon", function(w, c)
		local k = tones(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 44 })
		room:Wall({
			{ -4, 0xFFF0A8 },
			{ 0, 0xFFF0A8 },
			{ 9, 0xFFC08A },
			{ 22, 0xFF86B4 },
			{ 40, 0xB565DC },
			{ 62, 0x6A3CB8 },
			{ 90, mix(c.second, 0x3A1C8C, 0.4) },
		})
		room:Floor({
			{ 0, mix(c.glow, 0xFFFFFF, 0.4) },
			{ 6, c.glow },
			{ 18, mix(c.glow, 0x2FB6D8, 0.45) },
			{ 32, mix(0x2FB6D8, c.main, 0.25) },
			{ 44, 0xFFB0A8 },
		})
		-- The sun is a slice of lemon; it goes down behind islands that somebody has turned out.
		local function disc(r: number, colour: number, depth: number)
			room:Draw(oval(0, 0, r, r), 197, 20, colour, depth)
		end
		disc(5.6, 0xFFE24D, 0.8)
		disc(4.8, 0xFFFBE0, 1.0)
		for i = 1, 8 do
			local a, h = i / 8 * 2 * pi, pi / 8 * 0.78
			local path = { cos(a) * 0.7, sin(a) * 0.7 }
			for _, e in { a - h, a, a + h } do
				table.insert(path, cos(e) * 4.2)
				table.insert(path, sin(e) * 4.2)
			end
			room:Draw(path, 197, 20, 0xFFE24D, 1.2)
		end
		for i, one in
			{
				{ 146, 1.5, 1.7, c.main },
				{ 160, 0.95, 1.0, k.peach },
				{ 178, 1.2, 0.8, mix(c.second, 0xC79BFF, 0.45) },
				{ 201, 1.1, 1.0, c.main },
				{ 214, 1.6, 1.5, mix(c.glow, 0x2FB6D8, 0.4) },
			}
		do
			local x, y = one[2], one[3]
			local depth = 1.4 + i * 0.5
			local colour = mix(one[4], 0xFFD0B0, 0.28)
			room:Draw(sized(PUDDING, x, y), one[1], 0.2, colour, depth)
			room:Draw(
				sized({
					-2.5,
					4.9,
					-1.6,
					5.7,
					1.6,
					5.7,
					2.5,
					4.9,
					2.1,
					4.2,
					1.5,
					4.7,
					0.6,
					3.6,
					-0.4,
					4.6,
					-1.4,
					3.9,
					-1.9,
					4.5,
				}, x, y),
				one[1],
				0.2,
				mix(colour, 0xFFFFFF, 0.6),
				depth + 0.2
			)
			room:Draw(
				sized({ -2.9, 0.8, -2.3, 2.8, -1.9, 2.8, -2.4, 0.8 }, x, y),
				one[1],
				0.2,
				0xFFFFFF,
				depth + 0.2
			)
		end
		return room.shape
	end, Room.PLAIN)
end

return Mould
