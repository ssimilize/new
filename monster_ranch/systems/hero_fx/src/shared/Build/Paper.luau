--!native
--[[
	Paper: folded things (set paperwind). Every face is one flat piece of paper with two sides and a dark rim; nothing is round.
	Everything looks to -Z and lies around its origin; a crane of size 1 is 2.5 wide and 1.9 long.

		Paper.crane(kit, coat) -> crane       coat 1 .. 3
		crane:Put(place, size, open)          open 0 = wings together over the back, 1 = flat out, -0.4 = beaten down
		crane:Hide()
		Paper.great(kit) -> crane             the same bird drawn from the front, for when he is as large as a house: 3.2 wide, his
		                                      breast at the origin, his head at 1.1, his tail down to -1.3
		great:Put(place, size, spread, beat)  spread 0 = wings shut, 1 = open; beat = degrees up. great:Hide()
		Paper.sheet(kit, coat) -> sheet       a square of 1.5 that lies flat, the side up is coloured
		sheet:Put(place, size, folded)        folded 0 = open, 1 = once, 2 = twice; between them it folds. sheet:Hide()
		Paper.plane(kit, coat) -> thing       a dart, 1.5 long
		Paper.gust(kit) -> thing              wind as one draws it: a line around the origin, radius 1, it blows to the left
		Paper.curl(kit) -> thing              the same as a flat drawing, 3 wide, it blows to the right
		Paper.doll(kit, n) -> thing           one of a chain, 2.6 from hand to hand, 4.7 high, its feet at the origin
		Paper.leaf(shape, points, front, back?, rim?, ink?)       one piece of paper into a shape: a flat convex outline
]]

local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local Brush = Toon.Brush
local sin, cos, rad = math.sin, math.cos, math.rad
local FLAT = { line = 0, tones = false }

local Paper = {}

local THIN = 0.012

function Paper.leaf(shape: Any, points: { Vector3 }, front: number, back: number?, rim: number?, ink: number?)
	local owner = shape:Part("ball")
	local normal = (points[2] - points[1]):Cross(points[3] - points[1]).Unit
	local n = #points
	local wide = rim or 0.035
	local grown = {}
	for i, p in points do
		local a, b = (p - points[(i - 2) % n + 1]).Unit, (points[i % n + 1] - p).Unit
		local one, two = a:Cross(normal), b:Cross(normal)
		local way = one + two
		grown[i] = p + way * (wide * 2 / math.max(way:Dot(way), 0.5))
	end
	local function face(list: { Vector3 }, lift: number, colour: number, turned: boolean)
		local ids = {}
		for i, p in list do
			local q = p + normal * lift
			ids[i] = shape:Vertex(q.X, q.Y, q.Z)
		end
		for i = 2, n - 1 do
			if turned then
				shape:Triangle(ids[1], ids[i + 1], ids[i], colour, -1, owner)
			else
				shape:Triangle(ids[1], ids[i], ids[i + 1], colour, -1, owner)
			end
		end
	end
	if ink then
		face(grown, 0, ink, false)
		face(grown, 0, ink, true)
	end
	face(points, THIN, front, false)
	face(points, -THIN, back or front, true)
end

-- { paper, its shade, the other side, its shade }
local function coats(w: Any, c: Any): { { number } }
	local mix = w.Colour.mix
	local white = mix(c.main, 0xFFFFFF, 0.5)
	return {
		{ white, mix(white, c.tip, 0.34), mix(c.tip, 0xFFFFFF, 0.1), mix(c.tip, c.second, 0.22) },
		{ mix(c.accent, 0xFFFFFF, 0.12), mix(c.accent, 0xC8405E, 0.35), white, mix(white, c.accent, 0.3) },
		{ mix(c.tip, 0xFFFFFF, 0.12), mix(c.tip, c.second, 0.25), white, mix(white, c.tip, 0.34) },
	}
end
Paper.coats = coats

function Paper.ink(w: Any, c: Any): number
	return w.Colour.mix(c.second, 0x0A2018, 0.45)
end

-- ─── The crane ───────────────────────────────────────────────────────────────────────

local Crane = {}
Crane.__index = Crane
local ROOT = V(0.1, 0.13, 0)

function Paper.crane(kit: Any, coat: number): Any
	local body = Toon.thing(kit, "paper.crane" .. coat, function(w, c)
		local shape = w.Shape.new()
		local ink, own = Paper.ink(w, c), coats(w, c)[coat]
		local light, shade, deep = own[1], own[2], w.Colour.mix(own[2], ink, 0.22)
		for side = -1, 1, 2 do
			local function leaf(a: Vector3, b: Vector3, d: Vector3, colour: number)
				local m = V(side, 1, 1)
				if side == 1 then
					Paper.leaf(shape, { a * m, b * m, d * m }, colour, colour, 0.03, ink)
				else
					Paper.leaf(shape, { a * m, d * m, b * m }, colour, colour, 0.03, ink)
				end
			end
			-- The body: a boat with a ridge.
			local front, rear, keel = V(0, 0.1, -0.42), V(0, 0.1, 0.42), V(0, -0.26, 0)
			local ridge, hip = V(0, 0.32, 0), V(0.23, 0.08, 0)
			leaf(front, keel, hip, shade)
			leaf(keel, rear, hip, deep)
			leaf(front, hip, ridge, light)
			leaf(hip, rear, ridge, shade)
			-- Neck and tail are narrow boats too, folded up.
			leaf(V(0, -0.04, -0.2), V(0, 0.92, -0.78), V(0.1, 0.12, -0.26), light)
			leaf(V(0, -0.04, 0.2), V(0.1, 0.12, 0.26), V(0, 0.98, 0.98), shade)
			-- The head, folded down.
			leaf(V(0, 0.92, -0.78), V(0, 0.68, -1.14), V(0.045, 0.76, -0.7), light)
		end
		return shape
	end, FLAT)
	local function wing(side: number): Any
		return Toon.thing(kit, "paper.wing" .. coat .. side, function(w, c)
			local shape = w.Shape.new()
			local ink, own = Paper.ink(w, c), coats(w, c)[coat]
			local function leaf(a: Vector3, b: Vector3, d: Vector3, up: number, down: number)
				local m = V(side, 1, 1)
				local list = if side == 1 then { a * m, b * m, d * m } else { a * m, d * m, b * m }
				Paper.leaf(shape, list, up, down, 0.03, ink)
			end
			-- Two halves with a fold between them; the one behind lies a little lower.
			leaf(V(0, 0, -0.34), V(0, 0.02, 0.02), V(1.22, 0.06, 0.02), own[1], own[3])
			leaf(V(0, 0.02, 0.02), V(0, -0.04, 0.4), V(1.22, 0.06, 0.02), own[2], own[4])
			-- The tip is folded the other way: one sees the other side.
			leaf(V(0.74, 0.03, -0.12), V(0.86, 0.045, 0.02), V(1.23, 0.075, 0.02), own[3], own[1])
			return shape
		end, FLAT)
	end
	return setmetatable({ body = body, right = wing(1), left = wing(-1) }, Crane)
end

function Crane:Put(place: CFrame, size: number, open: number)
	local up = rad(84 * (1 - open))
	self.body:Put(place, size)
	self.right:Put(place * CFrame.new(ROOT * size) * CFrame.Angles(0, 0, up), size)
	self.left:Put(place * CFrame.new(ROOT * V(-1, 1, 1) * size) * CFrame.Angles(0, 0, -up), size)
end

function Crane:Hide()
	self.body:Hide()
	self.right:Hide()
	self.left:Hide()
end

-- From the front a folded crane is a line. This one is drawn as one would like to see him: every fold is one tone.
local Great = {}
Great.__index = Great

function Paper.great(kit: Any): Any
	local function tones(w: Any, c: Any): Any
		local mix = w.Colour.mix
		local white = mix(c.main, 0xFFFFFF, 0.6)
		return {
			ink = Paper.ink(w, c),
			white = white,
			grey = mix(white, c.tip, 0.3),
			deep = mix(c.tip, c.second, 0.18),
			coral = mix(c.accent, 0xFF6A5C, 0.35),
			red = mix(c.accent, 0xC8405E, 0.45),
			gold = c.metal,
		}
	end
	local body = Toon.thing(kit, "paper.great", function(w, c)
		local card, k = Toon.card(w), tones(w, c)
		local rim = 0.022
		-- The tail: five long kites behind him.
		for _, a in { -46, 46, -23, 23, 0 } do
			local s, d = sin(rad(a)), cos(rad(a))
			local function q(u: number, v: number): (number, number)
				return u * d - v * s, -0.25 + u * s + v * d
			end
			local ax, ay = q(0, 0)
			local bx, by = q(0.13, -0.72)
			local ex, ey = q(0, -1.08)
			local fx, fy = q(-0.13, -0.72)
			card:Rim({ ax, ay, fx, fy, ex, ey, bx, by }, rim, k.ink)
			card:Fill({ ax, ay, fx, fy, ex, ey }, k.white)
			card:Fill({ ax, ay, ex, ey, bx, by }, k.grey)
			card:Fill({ fx, fy, ex, ey, bx, by }, k.coral)
			card:Fill({ 0.5 * (fx + bx), 0.5 * (fy + by), ex, ey, bx, by }, k.red)
		end
		card:Up(0.02)
		-- The neck, bent once, and the head folded to the side.
		local neck = { -0.13, 0.2, 0.13, 0.2, 0.1, 0.62, 0.02, 1.02, -0.13, 1.0, -0.06, 0.6 }
		card:Rim(neck, rim, k.ink)
		card:Fill({ -0.13, 0.2, 0.02, 0.2, 0.02, 0.61, -0.06, 0.6 }, k.white)
		card:Fill({ 0.02, 0.2, 0.13, 0.2, 0.1, 0.62, 0.02, 0.61 }, k.grey)
		card:Fill({ -0.06, 0.6, 0.02, 0.61, -0.05, 1.01, -0.13, 1.0 }, k.white)
		card:Fill({ 0.02, 0.61, 0.1, 0.62, 0.02, 1.02, -0.05, 1.01 }, k.deep)
		local head = { -0.15, 0.97, 0.05, 0.94, 0.46, 0.88, 0.1, 1.1, -0.08, 1.16 }
		card:Rim(head, rim, k.ink)
		card:Fill({ -0.15, 0.97, 0.05, 0.94, 0.2, 0.92, 0.1, 1.1, -0.08, 1.16 }, k.white)
		card:Fill({ -0.12, 1.04, 0.13, 1.08, 0.1, 1.1, -0.08, 1.16 }, k.coral)
		card:Fill({ 0.19, 0.92, 0.46, 0.88, 0.13, 1.08 }, k.gold)
		card:Fill(Brush.oval(0.06, 1.01, 0.022, 0.028), k.ink)
		-- The breast: a kite of four faces.
		local breast = { 0, 0.46, -0.25, 0.04, 0, -0.52, 0.25, 0.04 }
		card:Rim(breast, rim, k.ink)
		card:Fill({ 0, 0.46, -0.25, 0.04, 0, 0.0 }, k.white)
		card:Fill({ 0, 0.46, 0, 0.0, 0.25, 0.04 }, k.grey)
		card:Fill({ -0.25, 0.04, 0, -0.52, 0, 0.0 }, k.grey)
		card:Fill({ 0, 0.0, 0, -0.52, 0.25, 0.04 }, k.deep)
		return card.shape
	end, FLAT)
	local function wing(side: number): Any
		return Toon.thing(kit, "paper.greatwing" .. side, function(w, c)
			local card, k = Toon.card(w), tones(w, c)
			local function fold(list: { number }, colour: number)
				local own = {}
				for i = 1, #list, 2 do
					own[i], own[i + 1] = list[i] * side, list[i + 1]
				end
				card:Fill(own, colour)
				-- They lie side by side, not on each other.
				card:Up(-0.012)
			end
			local edge = {
				0,
				0.16,
				0.55,
				0.62,
				1.55,
				0.78,
				1.36,
				0.3,
				1.32,
				-0.12,
				1.06,
				0.02,
				0.98,
				-0.42,
				0.76,
				-0.16,
				0.62,
				-0.58,
				0.44,
				-0.26,
				0.2,
				-0.5,
				0,
				-0.28,
			}
			for i = 1, #edge, 2 do
				edge[i] *= side
			end
			card:Rim(edge, 0.024, k.ink)
			fold({ 0, 0.16, 0.55, 0.62, 0, -0.28 }, k.white)
			fold({ 0, -0.28, 0.55, 0.62, 0.44, -0.26 }, k.grey)
			fold({ 0.44, -0.26, 0.55, 0.62, 0.76, -0.16 }, k.white)
			fold({ 0.76, -0.16, 0.55, 0.62, 1.06, 0.02 }, k.grey)
			fold({ 1.06, 0.02, 0.55, 0.62, 1.36, 0.3 }, k.white)
			fold({ 1.36, 0.3, 0.55, 0.62, 1.55, 0.78 }, k.grey)
			-- The feathers are the other side of the paper.
			fold({ 1.06, 0.02, 1.36, 0.3, 1.32, -0.12 }, k.coral)
			fold({ 0.76, -0.16, 1.06, 0.02, 0.98, -0.42 }, k.red)
			fold({ 0.44, -0.26, 0.76, -0.16, 0.62, -0.58 }, k.coral)
			fold({ 0, -0.28, 0.44, -0.26, 0.2, -0.5 }, k.red)
			card:Up(0.014)
			fold({ 1.55, 0.78, 1.2, 0.725, 1.42, 0.45 }, k.coral)
			return card.shape
		end, FLAT)
	end
	return setmetatable({ body = body, right = wing(1), left = wing(-1) }, Great)
end

function Great:Put(place: CFrame, size: number, spread: number, beat: number)
	local flat = V(size, size, math.min(size, 1.5))
	self.body:Put(place, flat)
	local shut = rad(84 * (1 - spread))
	for side, wing in { [1] = self.right, [-1] = self.left } do
		-- Right in the drawing is -X.
		wing:Put(
			place
				* CFrame.new(-side * 0.1 * size, 0.12 * size, 0.03 * size)
				* CFrame.Angles(0, side * shut, 0)
				* CFrame.Angles(0, 0, -side * rad(beat)),
			flat
		)
	end
end

function Great:Hide()
	self.body:Hide()
	self.right:Hide()
	self.left:Hide()
end

-- ─── The sheet ───────────────────────────────────────────────────────────────────────

local Sheet = {}
Sheet.__index = Sheet
local HALF = 1.06

function Paper.sheet(kit: Any, coat: number): Any
	local function piece(name: string, points: { Vector3 }, over: boolean): Any
		return Toon.thing(kit, "paper." .. name .. coat, function(w, c)
			local shape = w.Shape.new()
			local ink, own = Paper.ink(w, c), coats(w, c)[coat]
			Paper.leaf(shape, points, own[if over then 2 else 1], own[if over then 4 else 3], 0.035, ink)
			return shape
		end, FLAT)
	end
	-- Folded along X first, then along Z.
	return setmetatable({
		a = piece("half", { V(-HALF, 0, 0), V(HALF, 0, 0), V(0, 0, -HALF) }, false),
		b = piece("half2", { V(HALF, 0, 0), V(-HALF, 0, 0), V(0, 0, HALF) }, true),
		q = piece("quarter", { V(0, 0, 0), V(HALF, 0, 0), V(0, 0, -HALF) }, false),
		r = piece("quarter2", { V(0, 0, 0), V(0, 0, -HALF), V(-HALF, 0, 0) }, true),
	}, Sheet)
end

function Sheet:Put(place: CFrame, size: number, folded: number)
	if folded < 1 then
		self.a:Put(place, size)
		self.b:Put(place * CFrame.Angles(rad(-176 * folded), 0, 0), size)
		self.q:Hide()
		self.r:Hide()
	else
		local s = math.min(folded - 1, 1)
		self.q:Put(place, size)
		self.r:Put(place * CFrame.Angles(0, 0, rad(-176 * s)), size)
		self.a:Hide()
		self.b:Hide()
	end
end

function Sheet:Hide()
	for _, one in { self.a, self.b, self.q, self.r } do
		one:Hide()
	end
end

function Paper.plane(kit: Any, coat: number): Any
	return Toon.thing(kit, "paper.plane" .. coat, function(w, c)
		local shape = w.Shape.new()
		local ink, own = Paper.ink(w, c), coats(w, c)[coat]
		local nose, rear, keel = V(0, 0, -0.85), V(0, 0, 0.6), V(0, -0.3, 0.52)
		Paper.leaf(shape, { nose, V(0.03, 0, 0.6), V(0.62, 0.12, 0.66) }, own[1], own[3], 0.035, ink)
		Paper.leaf(shape, { nose, V(-0.62, 0.12, 0.66), V(-0.03, 0, 0.6) }, own[2], own[4], 0.035, ink)
		Paper.leaf(shape, { nose, keel, rear }, own[3], own[4], 0.035, ink)
		return shape
	end, FLAT)
end

-- ─── Wind ────────────────────────────────────────────────────────────────────────────

function Paper.gust(kit: Any): Any
	return Toon.thing(kit, "paper.gust", function(w, c)
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local mix = w.Colour.mix
		local ink, white = mix(c.tip, c.second, 0.5), mix(c.glow, 0xFFFFFF, 0.72)
		local many = 34
		-- Two bands on a cylinder, the dark one a little wider and a little nearer to her, seen from both sides.
		for _, layer in { { 0.05, 0, ink }, { 0, 0.012, white }, { 0, -0.012, white } } do
			local low, high = {}, {}
			for i = 0, many do
				local s = i / many
				local a = rad(235 * s)
				local curl = math.max(0, s - 0.8) / 0.2
				local far = 1 + layer[2] - 0.42 * curl * curl
				local wide = 0.13 * math.sin(math.pi * math.min(1, s * 1.02) ^ 0.8) ^ 0.7 + layer[1]
				local up = 0.18 * s + 0.1 * sin(s * 9) + 0.25 * curl * curl
				low[i] = shape:Vertex(sin(a) * far, up - wide, cos(a) * far)
				high[i] = shape:Vertex(sin(a) * far, up + wide, cos(a) * far)
			end
			for i = 0, many - 1 do
				local out = layer[2] >= 0
				local into = layer[2] <= 0
				if out then
					shape:Triangle(low[i], low[i + 1], high[i + 1], layer[3], -1, owner)
					shape:Triangle(low[i], high[i + 1], high[i], layer[3], -1, owner)
				end
				if into then
					shape:Triangle(low[i], high[i + 1], low[i + 1], layer[3], -1, owner)
					shape:Triangle(low[i], high[i], high[i + 1], layer[3], -1, owner)
				end
			end
		end
		return shape
	end, FLAT)
end

function Paper.curl(kit: Any): Any
	return Toon.thing(kit, "paper.curl", function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local ink, white = mix(c.second, c.tip, 0.25), mix(c.glow, 0xFFFFFF, 0.75)
		local rows = {
			{
				{ -1.5, 0.1 },
				{ -0.6, 0.24 },
				{ 0.3, 0.12 },
				{ 1.0, 0.2 },
				{ 1.42, 0.56 },
				{ 1.24, 0.92 },
				{ 0.9, 0.82 },
				{ 0.98, 0.56 },
			},
			{
				{ -1.1, -0.24 },
				{ -0.2, -0.16 },
				{ 0.6, -0.26 },
				{ 1.05, -0.52 },
				{ 0.86, -0.8 },
				{ 0.6, -0.64 },
			},
		}
		for _, points in rows do
			card:Line(points, { 0.06, 0.24, 0.28, 0.28, 0.26, 0.22, 0.18, 0.12 }, ink)
		end
		for _, points in rows do
			card:Line(points, { 0.01, 0.13, 0.17, 0.17, 0.15, 0.12, 0.08, 0.03 }, white)
		end
		return card.shape
	end, FLAT)
end

-- ─── The chain of dolls ──────────────────────────────────────────────────────────────

function Paper.doll(kit: Any, n: number): Any
	return Toon.thing(kit, "paper.doll" .. n, function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local ink = Paper.ink(w, c)
		local white = mix(c.main, 0xFFFFFF, 0.6)
		local cloth = ({ c.accent, c.tip, mix(c.metal, 0xFFFFFF, 0.1), c.tip, c.accent })[n]
		-- Cut out of one sheet: every edge is straight.
		-- The arms meet the neighbours at the hands: a hexagon with a cut between the legs.
		local body = {
			1.3,
			2.24,
			1.3,
			2.62,
			0.4,
			2.86,
			-0.4,
			2.86,
			-1.3,
			2.62,
			-1.3,
			2.24,
			-0.52,
			2.2,
			-0.98,
			0.72,
			-0.54,
			0.72,
			-0.54,
			0,
			-0.08,
			0,
			-0.08,
			0.72,
			0.08,
			0.72,
			0.08,
			0,
			0.54,
			0,
			0.54,
			0.72,
			0.98,
			0.72,
			0.52,
			2.2,
		}
		local head = {}
		for i = 0, 11 do
			local a = rad(i * 30 + 15)
			table.insert(head, cos(a) * 1.04)
			table.insert(head, 3.62 + sin(a) * 0.96)
		end
		card:Rim(body, 0.07, ink)
		card:Rim(head, 0.07, ink)
		card:Fill(body, white)
		-- The dress, and the diamonds one cuts into the folded edge.
		card:Fill({ 0.42, 2.72, -0.42, 2.72, -0.46, 2.1, -0.96, 0.76, 0.96, 0.76, 0.46, 2.1 }, cloth)
		for i = -1, 1 do
			local x = i * 0.5
			card:Fill({ x, 1.32, x - 0.14, 1.1, x, 0.88, x + 0.14, 1.1 }, white)
		end
		card:Fill({ 0.42, 2.72, 0, 2.5, -0.42, 2.72, 0, 2.3 }, white)
		card:Fill(head, white)
		-- Hair: three folded points.
		local tuft = mix(c.tip, white, if n % 2 == 0 then 0.1 else 0.35)
		card:Rim({
			1.06,
			3.7,
			0.92,
			4.32,
			0.5,
			4.95,
			0.22,
			4.62,
			-0.12,
			5.12,
			-0.4,
			4.6,
			-0.86,
			4.74,
			-0.94,
			4.2,
			-1.06,
			3.7,
			-0.5,
			4.16,
			0.06,
			3.94,
			0.56,
			4.18,
		}, 0.06, ink)
		card:Fill({
			1.06,
			3.7,
			0.92,
			4.32,
			0.5,
			4.95,
			0.22,
			4.62,
			-0.12,
			5.12,
			-0.4,
			4.6,
			-0.86,
			4.74,
			-0.94,
			4.2,
			-1.06,
			3.7,
			-0.5,
			4.16,
			0.06,
			3.94,
			0.56,
			4.18,
		}, tuft)
		-- The face, as one draws it with a felt pen.
		for side = -1, 1, 2 do
			card:Fill(Brush.oval(side * 0.4, 3.52, 0.1, 0.16), ink)
			card:Fill(Brush.oval(side * 0.66, 3.24, 0.15, 0.09), mix(c.accent, white, 0.25))
		end
		card:Line({ { -0.22, 3.2 }, { 0, 3.08 }, { 0.22, 3.2 } }, { 0.05, 0.08, 0.05 }, ink)
		return card.shape
	end, FLAT)
end

return Paper
