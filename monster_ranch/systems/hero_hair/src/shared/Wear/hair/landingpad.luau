--!native
--[[
	Landing Pad: a bowl as smooth as glass whose ends flip out and up all around, into one round brim like that of a saucer. On the brim
	stand small landing lights; one after the other flashes, as if something wanted to come down on her head.
	Page: notes/anime_heads.md.
]]
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Flow = require(Build.Flow)
local Hem = require(Build.Hem)
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0xF28B4B -- the hair it was drawn in
local rad, sin, cos, abs, max, min, floor =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.floor
local soft = Shell.soft

local LIFT = 0.25
-- One cut through the brim: studs out from the wall of the bowl, height from the middle of the head. From the neck along its underside to
-- the lip, over it and back up to the wall.
local BRIM = {
	{ 0.04, -0.7 },
	{ 0.28, -0.73 },
	{ 0.48, -0.63 },
	{ 0.6, -0.45 },
	{ 0.6, -0.34 },
	{ 0.52, -0.34 },
	{ 0.41, -0.49 },
	{ 0.24, -0.57 },
	{ 0.08, -0.52 },
	{ 0, -0.38 },
	{ 0, -0.18 },
}
local LIP = 5 -- the row on its very edge
local LOCKS = 12

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x7A2412, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0xB8401C, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x9A3418, 0.66),
		light = Tone.glint(w, OWN),
		glint = Tone.glint(w, OWN),
	}, { tipMuch = 0 })
end

return {
	id = "landingpad",
	slot = "hair",
	name = "Landing Pad",
	set = "pilotzero",
	tier = 3,
	channels = { "hair", "tip", "glow" },
	-- The landing lights: one flash runs round the brim.
	live = require(Live.Glint)({ spot = "lamp", every = 2.4, size = 0.7, run = true, colour = "glow" }),
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.8, lift = 0.06, cell = 0.3, ink = false, ring = 200, ears = false },
	back = function(w, hair)
		start(w, hair)
		local c, HEAD, near, far, mix = w.colours, w.M.head, w.Head.near, w.far, w.Colour.mix
		local function flat(turn: number, high: number): number
			local s, k, r = sin(rad(turn)), cos(rad(turn)), 1.6
			for _ = 1, 24 do
				r = max(r - near(s * r, high, -k * r) * 0.9, 0.05)
			end
			return r
		end
		-- How much brim there is: none before her face.
		local function much(turn: number): number
			return 0.1 + 0.9 * soft((min(turn, 360 - turn) - 52) / 20)
		end
		-- Before her face the bowl goes down close to the skin: there the fringe lies over it.
		local function ahead(turn: number): number
			return soft((68 - min(turn, 360 - turn)) / 16)
		end
		-- A place of the brim: the row (may lie between two), seen from the middle of the head.
		local walls = {}
		local function wall(turn: number): number
			local r = walls[turn]
			if not r then
				r = flat(turn, -0.12) + LIFT * (1 - 0.6 * ahead(turn))
				walls[turn] = r
			end
			return r
		end
		local function brim(turn: number, row: number, more: number?): Vector3
			local a, b = BRIM[floor(row)], BRIM[min(floor(row) + 1, #BRIM)]
			local t = row - floor(row)
			local size = much(turn)
			-- Every lock ends a little rounder than the brim: hair, not tin.
			local v = turn / 360 * LOCKS % 1
			local out = (a[1] + (b[1] - a[1]) * t)
			out *= 0.88 * size * (1 + 0.2 * (sin(math.pi * v) ^ 0.6 - 0.6))
			local y = -0.38 + (a[2] + (b[2] - a[2]) * t + 0.38) * (0.4 + 0.6 * size)
			-- In front it goes up under the fringe.
			y += 0.95 * (1 - soft((min(turn, 360 - turn) - 40) / 18))
			local r = wall(turn) + out + (more or 0) - 0.09 * (1 - soft((min(turn, 360 - turn) - 48) / 14))
			return V(sin(rad(turn)) * r, y, -cos(rad(turn)) * r)
		end

		-- ── The bowl and the brim in one piece ──
		local count = if far then 20 else 48
		local rows = if far then { 1, 3, LIP, 7.5, 10.4 } else { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }
		local ups = if far then { 24, 50, 74 } else { 4, 18, 32, 46, 59, 71, 81 }
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local pp, qq, hh = {}, {}, {}
		local many = #rows + #ups + 1
		local function vertex(p: Vector3, along: number, q: number, h: number): number
			local id = shape:Vertex(HEAD.X + p.X, HEAD.Y + p.Y, HEAD.Z + p.Z)
			pp[id], qq[id], hh[id] = along, q, h
			return id
		end
		-- Studs from the lip up to the crown, the same for all of them.
		local LONG = 2.5
		local first = {}
		for i = 0, count do
			local turn = 360 * i / count
			local places = {}
			-- Its beginning lies on the skin.
			local low = brim(turn, 1)
			local inner = flat(turn, max(low.Y + 0.06, -0.7)) + 0.02
			places[1] = V(sin(rad(turn)) * inner, low.Y + 0.08, -cos(rad(turn)) * inner)
			for _, row in rows do
				table.insert(places, brim(turn, row))
			end
			local top = places[#places]
			local from = math.deg(math.atan2(top.Y, wall(turn)))
			for _, up in ups do
				local e = rad(from + (90 - from) * (up / 90))
				local x, y, z = sin(rad(turn)) * cos(e), sin(e), -cos(rad(turn)) * cos(e)
				local r = 1.6
				for _ = 1, 24 do
					r = max(r - near(x * r, y * r, z * r) * 0.9, 0.2)
				end
				r += LIFT * (1 - 0.6 * ahead(turn) * (1 - max(y, 0) ^ 2)) + Shell.DOME * max(y, 0) ^ 2
				-- (Between the ears and the wall below it bulges, it never narrows.)
				if y < 0.45 then
					r = max(r, wall(turn) / max(cos(e), 0.5) * (1 - 0.12 * max(y, 0)))
				end
				table.insert(places, V(x * r, y * r, z * r))
			end
			-- How far along: 0 on the lip, below it on the underside.
			local sums, lip = { 0 }, 1
			for k = 2, #places do
				sums[k] = sums[k - 1] + (places[k] - places[k - 1]).Magnitude
				if rows[k - 1] == LIP then
					lip = k
				end
			end
			for k, p in places do
				local id = vertex(p, (sums[k] - sums[lip]) / LONG, i / count * LOCKS, if k <= 2 then 0 else 1)
				if k == 1 then
					first[i] = id
				end
			end
		end
		for i = 0, count - 1 do
			for r = 0, many - 2 do
				local a, b = first[i] + r, first[i + 1] + r
				shape:Quad(a, a + 1, b + 1, b, c.hair, -1, owner)
			end
		end
		local crown = 1.6
		for _ = 1, 24 do
			crown -= near(0, crown, 0) * 0.9
		end
		local whorl = vertex(V(0, crown + LIFT + Shell.DOME, 0), 1, 0, 1)
		for i = 0, count - 1 do
			shape:Triangle(whorl, first[i + 1] + many - 1, first[i] + many - 1, c.hair, -1, owner)
		end
		shape:Touch()
		shape.p, shape.q, shape.h, shape.long = pp, qq, hh, LONG
		local shade, line, glint = hair.shadeOf, hair.line, Tone.glint(w, OWN)
		local function under(before: any): any
			return if type(shade) == "function" then shade(before) else shade
		end
		-- The ends are pale on both sides of the lip.
		local function paint(p: number, q: number): any
			-- (Only where there is a brim; before her face it would be the edge of a cap.)
			local there = soft((much(q / LOCKS * 360) - 0.3) / 0.45)
			local t = if p >= 0 then 1 - p / 0.13 else 1 + p / 0.19
			return mix(c.hair, c.tip, soft(t * 1.35) * there)
		end
		if far then
			local f, tones = shape.f, shape.c
			for i = 1, #f, 3 do
				local p = (pp[f[i]] + pp[f[i + 1]] + pp[f[i + 2]]) / 3
				local tone = paint(p, (qq[f[i]] + qq[f[i + 1]] + qq[f[i + 2]]) / 3)
				if p < -0.2 then
					tone = under(tone)
				end
				tones[i], tones[i + 1], tones[i + 2] = tone, tone, tone
			end
		else
			local ring, heart = Flow.ring(w, { at = 50, wide = 6.5 })
			local sets = {}
			for j = 1, LOCKS do
				sets[j] = Flow.set(j * 3.1, 3)
			end
			local function strands(field: any): any
				return function(
					x: number,
					_: number,
					z: number,
					_: number,
					_: number,
					_: number,
					p: number,
					q: number
				): number
					local j = floor(q) % LOCKS
					local half = math.sqrt((x - HEAD.X) ^ 2 + (z - HEAD.Z) ^ 2) * math.pi / LOCKS
					return field(sets[j + 1], (q - floor(q)) * 2 - 1, p, half, LONG)
				end
			end
			shape.rules = {
				{
					field = function()
						return 1
					end,
					inside = function(_, _, _, _, _, _, _, p, q)
						return paint(p, q)
					end,
				},
				-- The hollow in which the wall turns into the brim lies in the shade: that is what makes it a saucer.
				{
					field = function(
						x: number,
						y: number,
						z: number,
						_: number,
						_: number,
						_: number,
						p: number,
						q: number
					): number
						if p < 0 then
							return (-0.115 - p + 0.02 * sin(q * 6.3)) * LONG
						end
						local v = q - floor(q)
						local low, high =
							0.085 + 0.012 * sin(q * 4),
							0.2 + 0.075 * (1 - abs(v * 2 - 1)) + 0.03 * sin(q * 2.4)
						_ = x + y + z
						return min(p - low, high - p) * LONG
					end,
					inside = function(_, _, _, _, _, _, before)
						return under(before)
					end,
				},
				{
					field = ring,
					inside = function(_, _, _, _, _, _, before)
						return mix(before, glint, 0.5)
					end,
				},
				{ field = heart, inside = glint },
				{
					field = strands(Flow.slips),
					inside = function(_, _, _, _, _, _, before)
						return mix(before, under(before), 0.6)
					end,
				},
				{
					field = strands(Flow.threads),
					inside = function(_, _, _, _, _, _, before)
						return mix(before, glint, 0.3)
					end,
				},
				{
					field = strands(Flow.lines),
					inside = function(_, _, _, _, _, _, before)
						return mix(before, line, 0.6)
					end,
				},
				-- Where two locks part, the lip has a short cut.
				{
					field = function(
						x: number,
						_: number,
						z: number,
						_: number,
						_: number,
						_: number,
						p: number,
						q: number
					): number
						local r = math.sqrt((x - HEAD.X) ^ 2 + (z - HEAD.Z) ^ 2)
						local off = abs(q - floor(q + 0.5)) * r * 2 * math.pi / LOCKS
						local long = if p < 0 then 0.13 else 0.3
						return if abs(p) > long
							then -(abs(p) - long) * LONG - 0.001
							else 0.022 * (1 - abs(p) / long) ^ 0.7 - off
					end,
					inside = function(_, _, _, _, _, _, before)
						return mix(before, line, 0.85)
					end,
				},
			}
		end
		-- The brim comes after her, one side before the other: a saucer that is not quite level.
		local edge: any = {
			from = 0.02,
			low = -0.62,
			many = 7,
			out = 0.42,
			stiff = 0.5,
			damp = 0.24,
			heavy = 0.26,
			wind = 0.62,
			most = 26,
		}
		edge[1], edge[2] = 48, 312
		local hem = Hem.new(w, edge)
		local bind: any = hem
		if type(hem) == "function" then
			bind = function(x: number, y: number, z: number, into: { number }): number
				-- The lip stands higher than the hollow before it, but it goes with it.
				local a, b = x - HEAD.X, z - HEAD.Z
				local turn = math.deg(math.atan2(a, -b)) % 360
				local out = math.sqrt(a * a + b * b) - 1.3
				if out > 0 and y < HEAD.Y - 0.2 and min(turn, 360 - turn) > 48 then
					y = min(y, HEAD.Y - 0.38 - 0.3 * min(out / 0.3, 1))
				end
				return hem(x, y, z, into)
			end
		end
		w:Put(shape, {
			name = "saucer",
			bind = bind,
			home = "neck",
			finish = hair.finish,
			line = 0.03,
			tones = false,
			thin = false,
			far = true,
		})

		-- ── The lights ──
		local LAMPS = 11
		for i = 0, LAMPS - 1 do
			local turn = 75 + 210 * i / (LAMPS - 1)
			local at = HEAD + brim(turn, LIP + 0.5, 0) + V(0, 0.035, 0)
			local share = {}
			local n = if type(bind) == "function" then bind(at.X, at.Y, at.Z, share) else 0
			local best, most = 0, -1
			for k = 1, n do
				if share[k * 2] > most then
					best, most = share[k * 2 - 1], share[k * 2]
				end
			end
			w:Spot("lamp", if n > 0 then { bones = { best } } else "neck", at)
			if far and i % 2 == 1 then
				continue
			end
			local put = Small.on(
				w,
				CFrame.new(at),
				if n > 0
					then function(_: number, _: number, _: number, into: { number }): number
						for k = 1, n * 2 do
							into[k] = share[k]
						end
						return n
					end
					else "neck"
			)
			put.name, put.finish, put.line, put.tones, put.thin, put.far =
				"lamp", "shine", 0.024, false, false, true
			w:Put(
				Small.bead(
					w,
					if far then 0.11 else 0.088,
					mix(c.glow, 0xFFFFFF, 0.12),
					{ sides = 6, rows = 4 }
				),
				put
			)
		end
	end,
	front = function(w, hair)
		start(w, hair)
		-- The rim of the bowl over her brows, one soft bow; at the sides it runs down into the brim.
		Fan.put(w, hair, {
			name = "fringe",
			crown = true,
			swing = true,
			cuts = {
				{ -72, -0.36 },
				{ -50, 0.12 },
				{ -26, 0.27 },
				{ 0, 0.32 },
				{ 26, 0.27 },
				{ 50, 0.12 },
				{ 72, -0.36 },
			},
			tips = {
				{ -60, -0.2, -2, 0.7 },
				{ -38, 0.13, -2, 0.6 },
				{ -13, 0.23, -1, 0.55 },
				{ 13, 0.23, 1, 0.55 },
				{ 38, 0.13, 2, 0.6 },
				{ 60, -0.2, 2, 0.7 },
			},
			lift = 0.23,
			puff = 0.03,
			step = 0,
			hug = 0.5,
			across = 4,
			rows = 7,
			fade = 6,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.57,
			shade = hair.shadeOf,
			dark = 0.16,
		})
	end,
}
