--!native
--!optimize 2
--[[
	Gaze: one eye of a painted face that moves. The eye is painted once in layers (Features/Eye, c.layers); then where she looks,
	how far the lids are down and what the pupil does is laid together again, only for the little square around the eye.
	Pure: buffers in, buffer out.

		local eye = Gaze.new(face, name, side, which, options?)      which: 1 = left as seen, 2 = right; side: texels of the whole
		                                    picture; options: { rest = fn (lets a frame pass), over = picture of Front laid over
		                                    white, or nil }
		eye.moves                           false: this look keeps the eye shut or laughing, Write has nothing to say
		eye:Write(state, was?) -> pixels, x, y, wide, high, now       RGBA, for WritePixelsBuffer. was = the `now` of the last
		                                    Write on the same picture: then only the ball is written while the lids stay as
		                                    they are; nil after another face was laid down. The buffer is used again: no
		                                    keeping it. Eyes are shared by all who look the same
		eye.pupil                           which pupil it has ("heart", "clock" ...): Mood moves each in its own way

	state = { x, y = where she looks, -1 to 1 (as seen: right, up); sx, sy, turn = the pupil wider, higher, turned (radians);
	          roll = the iris turned; jx, jy = the lights trembling, studs; shine = 0 to 1: the iris lights up from below;
	          lid = 0 open, 1 half, 2 shut }
	All of it may be left out. With nothing said it is the eye of Face.paint.
]]
local Brush = require(script.Parent.Brush)
local Face = require(script.Parent.Face)

type Any = any

local Gaze = {}
Gaze.__index = Gaze

local floor, ceil, max, min, abs = math.floor, math.ceil, math.max, math.min, math.abs
local sin, cos = math.sin, math.cos

local HALF = 0.36 -- studs from the middle of the eye to the edge of its square, or more where a lash goes further

-- ─── Layers ─────────────────────────────────────────────────────────────────────────

-- A brush that paints on black and on white at once: the difference says how much of what lies below is still seen.
local Twin = {}
Twin.__index = Twin

local function twin(like: Any, free: boolean?): Any
	local view = { left = like.left, top = like.top, wide = like.side / like.scale }
	return setmetatable({
		dark = Brush.new(like.side, view, 0x000000),
		light = Brush.new(like.side, view, 0xFFFFFF),
		free = free,
	}, Twin)
end

-- What moves is not cut off at the lid: that is done when it is laid down.
function Twin:_free(options: Any): Any
	if self.free and options and options.inside == self.ball then
		return { alpha = options.alpha }
	end
	return options
end

function Twin:Mask(path: Any): Any
	return self.dark:Mask(path)
end

function Twin:Fill(path: Any, paint: any, options: Any): Any
	local mask = self.dark:Mask(path)
	options = self:_free(options)
	self.dark:_lay(mask, paint, options)
	self.light:_lay(mask, paint, options)
	return mask
end

Twin.Stroke = Brush.Stroke

function Twin:Glow(u: number, v: number, ru: number, rv: number, colour: number, alpha: number, options: Any)
	options = self:_free(options)
	self.dark:Glow(u, v, ru, rv, colour, alpha, options)
	self.light:Glow(u, v, ru, rv, colour, alpha, options)
end

-- { x, y, wide, tall, data }: colours that count for as much as they cover, and how much that is. nil: nothing there.
function Twin:Cut(): Any
	local side, dark, light = self.dark.side, self.dark.pixels, self.light.pixels
	local x0, y0, x1, y1 = side, side, -1, -1
	for y = 0, side - 1 do
		for x = 0, side - 1 do
			local at = (y * side + x) * 4
			if buffer.readu32(dark, at) ~= buffer.readu32(light, at) - 0xFFFFFF then
				x0, x1, y0, y1 = min(x0, x), max(x1, x), min(y0, y), max(y1, y)
			end
		end
	end
	if x1 < x0 then
		return nil
	end
	local wide, tall = x1 - x0 + 1, y1 - y0 + 1
	local data = buffer.create(wide * tall * 4)
	for y = 0, tall - 1 do
		for x = 0, wide - 1 do
			local from, to = ((y + y0) * side + x + x0) * 4, (y * wide + x) * 4
			local seen = 0
			for k = 0, 2 do
				local d = buffer.readu8(dark, from + k)
				buffer.writeu8(data, to + k, d)
				seen = max(seen, 255 - (buffer.readu8(light, from + k) - d))
			end
			buffer.writeu8(data, to + 3, min(seen, 255))
		end
	end
	return { x = x0, y = y0, wide = wide, tall = tall, data = data }
end

-- ─── One eye ────────────────────────────────────────────────────────────────────────

-- The window of the eye as bytes over the whole square.
local function bytes(mask: Any, side: number): Any
	local data = buffer.create(side * side)
	local x0, y0, x1, y1 = side, side, -1, -1
	for y = 0, mask.tall - 1 do
		for x = 0, mask.wide - 1 do
			local share = buffer.readf32(mask.data, (y * mask.row + x) * 4)
			if share > 0.002 then
				local px, py = x + mask.x, y + mask.y
				buffer.writeu8(data, py * side + px, floor(share * 255 + 0.5))
				x0, x1, y0, y1 = min(x0, px), max(x1, px), min(y0, py), max(y1, py)
			end
		end
	end
	return { data = data, x = x0, y = y0, wide = x1 - x0 + 1, tall = y1 - y0 + 1 }
end

local function blend(pixels: buffer, at: number, r: number, g: number, b: number, seen: number)
	-- r, g, b count for `seen` already.
	local rest = 1 - seen
	buffer.writeu8(pixels, at, min(buffer.readu8(pixels, at) * rest + r + 0.5, 255))
	buffer.writeu8(pixels, at + 1, min(buffer.readu8(pixels, at + 1) * rest + g + 0.5, 255))
	buffer.writeu8(pixels, at + 2, min(buffer.readu8(pixels, at + 2) * rest + b + 0.5, 255))
end

function Gaze.new(face: Any, name: string, side: number, which: number, options: Any?): Any
	local o: Any = options or {}
	local rest = o.rest or function() end
	local look = Face.OF[name] or Face.OF.neutral
	local s = if which == 1 then -1 else 1
	local row = Face.eye(face)
	local at, half = row.at, if row.petals then 0.42 else HALF
	for _, p in row.wing or {} do
		half = max(half, abs(p[1]) + 0.06, abs(p[2]) + 0.06)
	end
	local scale = side / Face.WIDE
	local wide = ceil(half * 2 * scale)
	local x = min(max(floor((at[1] * s - half - Face.VIEW.left) * scale), 0), side - wide)
	local y = max(floor((Face.VIEW.top - at[2] - half) * scale), 0)
	local kind = look.eyes or "open"
	if type(kind) == "table" then
		kind = kind[which]
	end
	local self: Any = setmetatable({
		x = x,
		y = y,
		wide = wide,
		tall = wide,
		scale = scale,
		moves = kind == "open" or kind == "spiral",
	}, Gaze)
	if not self.moves then
		return self
	end

	-- What the head throws on the picture lies over everything.
	if o.over then
		local places, shares = {}, {}
		for py = 0, wide - 1 do
			for px = 0, wide - 1 do
				local value = buffer.readu32(o.over, ((py + y) * side + px + x) * 4) % 16777216
				if value ~= 0xFFFFFF then
					table.insert(places, py * wide + px)
					table.insert(shares, value)
				end
			end
		end
		self.places, self.shares = places, shares
	end

	local shut = Face.part(face, name, side, x, y, wide, { eyes = "shut", rest = rest }).pixels
	self:_over(shut, 0, 0, wide, wide)
	rest()

	local function layered(lid: number?, first: boolean): Any
		local view = Brush.new(
			wide,
			{ left = Face.VIEW.left + x / scale, top = Face.VIEW.top - y / scale, wide = wide / scale },
			0
		)
		local layers: Any = {
			iris = twin(view, true),
			pupil = twin(view, true),
			lights = twin(view, true),
			shade = twin(view),
			top = twin(view),
		}
		local own = {}
		own[which] = layers
		local still = Face.part(face, name, side, x, y, wide, { lid = lid, layers = own, rest = rest }).pixels
		rest()
		local e = layers.eye
		local ball = bytes(e.window, wide)
		local set: Any = { still = still, ball = ball, iv = e.iv }
		set.shade, set.top = layers.shade:Cut(), layers.top:Cut()
		rest()
		if first then
			self.iris, self.pupilLayer, self.lights =
				layers.iris:Cut(), layers.pupil:Cut(), layers.lights:Cut()
			self.pupil = e.pupil
			self.iu = (e.iu - Face.VIEW.left) * scale - x
			self.iv = (Face.VIEW.top - e.iv) * scale - y
			self.rv = e.rv * scale
			self.level = e.iv
			-- How far it can go before too little of it is left to see.
			local bw, bh = ball.wide / scale, ball.tall / scale
			self.rx = min(max(bw / 2 - e.ru * 0.62, 0.02), 0.085) * scale
			self.ry = min(max(bh / 2 - e.rv * 0.62, 0.02), 0.06) * scale
			if not self.lights then -- a bead, a button, a screen
				self.rx, self.ry = 0.045 * scale, 0.035 * scale
			end
			rest()
		end
		-- Lashes and lids lie over the ball only where there is one: elsewhere they never change.
		local top = set.top
		if top then
			for py = 0, top.tall - 1 do
				for px = 0, top.wide - 1 do
					local from = (py * top.wide + px) * 4
					local seen = buffer.readu8(top.data, from + 3)
					local to = (py + top.y) * wide + px + top.x
					if seen > 0 and buffer.readu8(ball.data, to) == 0 then
						blend(
							still,
							to * 4,
							buffer.readu8(top.data, from),
							buffer.readu8(top.data, from + 1),
							buffer.readu8(top.data, from + 2),
							seen / 255
						)
					end
				end
			end
		end
		rest()
		return set
	end
	self.sets = { layered(nil, true), layered(0.52, false), { still = shut } }
	self:_crop()
	return self
end

local function cut(
	from: buffer,
	side: number,
	x: number,
	y: number,
	wide: number,
	tall: number,
	bytesEach: number
): buffer
	local out = buffer.create(wide * tall * bytesEach)
	for row = 0, tall - 1 do
		buffer.copy(out, row * wide * bytesEach, from, ((row + y) * side + x) * bytesEach, wide * bytesEach)
	end
	return out
end

-- Of the square only what is ever different is kept, of the lids only what lies over the ball.
function Gaze:_crop()
	local side, sets = self.wide, self.sets
	local x0, y0, x1, y1 = side, side, -1, -1
	local shut = sets[3].still
	for n = 1, 2 do
		local still, ball = sets[n].still, sets[n].ball
		x0, y0 = min(x0, ball.x), min(y0, ball.y)
		x1, y1 = max(x1, ball.x + ball.wide - 1), max(y1, ball.y + ball.tall - 1)
		for y = 0, side - 1 do
			for x = 0, side - 1 do
				local at = (y * side + x) * 4
				if buffer.readu32(still, at) ~= buffer.readu32(shut, at) then
					x0, x1, y0, y1 = min(x0, x), max(x1, x), min(y0, y), max(y1, y)
				end
			end
		end
	end
	local wide, tall = x1 - x0 + 1, y1 - y0 + 1
	local function moved(layer: Any)
		if layer then
			layer.x -= x0
			layer.y -= y0
		end
	end
	for n, set in sets do
		set.still = cut(set.still, side, x0, y0, wide, tall, 4)
		local ball = set.ball
		if not ball then
			continue
		end
		for _, name in { "shade", "top" } do
			local layer = set[name]
			if layer then
				local lx, ly = max(layer.x, ball.x), max(layer.y, ball.y)
				local lw = min(layer.x + layer.wide, ball.x + ball.wide) - lx
				local lh = min(layer.y + layer.tall, ball.y + ball.tall) - ly
				set[name] = if lw > 0 and lh > 0
					then {
						x = lx,
						y = ly,
						wide = lw,
						tall = lh,
						data = cut(layer.data, layer.wide, lx - layer.x, ly - layer.y, lw, lh, 4),
					}
					else nil
				moved(set[name])
			end
		end
		ball.data = cut(ball.data, side, x0, y0, wide, tall, 1)
		moved(ball)
		if n == 1 then
			moved(self.iris)
			moved(self.pupilLayer)
			moved(self.lights)
		end
	end
	if self.places then
		local places, shares = {}, {}
		for i, place in self.places do
			local px, py = place % side - x0, place // side - y0
			if px >= 0 and py >= 0 and px < wide and py < tall then
				table.insert(places, py * wide + px)
				table.insert(shares, self.shares[i])
			end
		end
		self.places, self.shares = if #places > 0 then places else nil, shares
	end
	self.iu -= x0
	self.iv -= y0
	self.x += x0
	self.y += y0
	self.wide, self.tall = wide, tall
end

-- Buffers to lay things together in, by their size: whoever asks writes them away at once.
local small: { [number]: buffer } = {}

-- The shade of the head on a part of a picture that begins at (x, y) of the square and is `wide` across.
function Gaze:_over(pixels: buffer, x: number, y: number, wide: number, tall: number)
	local places = self.places
	if not places then
		return
	end
	local side, shares = self.wide, self.shares
	for i, place in places do
		local px, py = place % side - x, place // side - y
		if px >= 0 and py >= 0 and px < wide and py < tall then
			local at, share = (py * wide + px) * 4, shares[i]
			buffer.writeu8(pixels, at, buffer.readu8(pixels, at) * (share // 65536) / 255)
			buffer.writeu8(pixels, at + 1, buffer.readu8(pixels, at + 1) * (share // 256 % 256) / 255)
			buffer.writeu8(pixels, at + 2, buffer.readu8(pixels, at + 2) * (share % 256) / 255)
		end
	end
end

-- Lays a layer down inside the ball, moved by whole texels. much: it lights up, from row `from` down to row `to`. bare: it
-- lies over the rim of the ball as well (lashes).
local function lay(
	out: buffer,
	side: number,
	ball: Any,
	layer: Any,
	dx: number,
	dy: number,
	much: number,
	from: number,
	to: number,
	bare: boolean?
)
	local data, inside = layer.data, ball.data
	local lx, ly, lw = layer.x + dx, layer.y + dy, layer.wide
	local x0, x1 = max(lx, ball.x), min(lx + lw, ball.x + ball.wide) - 1
	for y = max(ly, ball.y), min(ly + layer.tall, ball.y + ball.tall) - 1 do
		local row, own = y * side, (y - ly) * lw - lx
		local light = if much > 0 then much * max(0, min(1, (y - from) / (to - from))) else 0
		for x = x0, x1 do
			local at = (own + x) * 4
			local seen = buffer.readu8(data, at + 3)
			if seen == 0 then
				continue
			end
			local share = buffer.readu8(inside, row + x)
			if share == 0 then
				continue
			end
			local place = (row + x) * 4
			if bare then
				share = 255
			end
			if light == 0 and seen == 255 and share == 255 then
				buffer.writeu32(out, place, buffer.readu32(data, at))
				continue
			end
			share /= 255
			local a = seen / 255
			local r, g, b = buffer.readu8(data, at), buffer.readu8(data, at + 1), buffer.readu8(data, at + 2)
			if light > 0 then
				r, g, b = r + (seen - r) * light, g + (seen - g) * light, b + (seen - b) * light
			end
			local rest2 = 1 - a * share
			buffer.writeu8(out, place, buffer.readu8(out, place) * rest2 + r * share + 0.5)
			buffer.writeu8(out, place + 1, buffer.readu8(out, place + 1) * rest2 + g * share + 0.5)
			buffer.writeu8(out, place + 2, buffer.readu8(out, place + 2) * rest2 + b * share + 0.5)
		end
	end
end

-- The same, turned and stretched around (u, v) of the square, between four texels.
local function spin(
	out: buffer,
	side: number,
	ball: Any,
	layer: Any,
	u: number,
	v: number,
	dx: number,
	dy: number,
	sx: number,
	sy: number,
	turn: number
)
	local data, inside = layer.data, ball.data
	local lw, lh = layer.wide, layer.tall
	local c, s = cos(turn), sin(turn)
	-- Where the corners of its box go.
	local ax, ay, bx, by = side, side, 0, 0
	for i = 0, 3 do
		local p = (layer.x + (if i % 2 == 0 then 0 else lw) - u) * sx
		local q = (layer.y + (if i < 2 then 0 else lh) - v) * sy
		local px, py = u + dx + p * c - q * s, v + dy + p * s + q * c
		ax, bx, ay, by = min(ax, px), max(bx, px), min(ay, py), max(by, py)
	end
	for y = max(floor(ay), ball.y), min(ceil(by), ball.y + ball.tall - 1) do
		for x = max(floor(ax), ball.x), min(ceil(bx), ball.x + ball.wide - 1) do
			local share = buffer.readu8(inside, y * side + x)
			if share == 0 then
				continue
			end
			local p, q = x + 0.5 - u - dx, y + 0.5 - v - dy
			local fx = (p * c + q * s) / sx + u - layer.x - 0.5
			local fy = (q * c - p * s) / sy + v - layer.y - 0.5
			local ix, iy = floor(fx), floor(fy)
			if ix < -1 or iy < -1 or ix >= lw or iy >= lh then
				continue
			end
			fx, fy = fx - ix, fy - iy
			local r, g, b, a = 0, 0, 0, 0
			for k = 0, 3 do
				local tx, ty = ix + k % 2, iy + k // 2
				if tx >= 0 and ty >= 0 and tx < lw and ty < lh then
					local part = (if k % 2 == 0 then 1 - fx else fx) * (if k < 2 then 1 - fy else fy)
					local at = (ty * lw + tx) * 4
					r += buffer.readu8(data, at) * part
					g += buffer.readu8(data, at + 1) * part
					b += buffer.readu8(data, at + 2) * part
					a += buffer.readu8(data, at + 3) * part
				end
			end
			if a > 0.5 then
				share /= 255
				blend(out, (y * side + x) * 4, r * share, g * share, b * share, a / 255 * share)
			end
		end
	end
end

function Gaze:Write(state: Any, was: Any?): (buffer, number, number, number, number, Any)
	local side, sets = self.wide, self.sets
	local lid = state.lid or 0
	if lid >= 2 then
		return sets[3].still, self.x, self.y, side, self.tall, sets[3]
	end
	local set = sets[if lid >= 1 then 2 else 1]
	local ball, still = set.ball, set.still
	local size = buffer.len(still)
	local out = small[size]
	if not out then
		out = buffer.create(size)
		small[size] = out
	end
	-- Whole texels: an eye goes in jumps, and on the screen a texel of it is smaller than one of the screen.
	local gx, gy = (state.x or 0) * self.rx, -(state.y or 0) * self.ry
	local drop = (self.level - set.iv) * self.scale
	local dx, dy = floor(gx + 0.5), floor(gy + drop + 0.5)
	buffer.copy(out, 0, still)
	local shine = state.shine or 0
	local middle = self.iv + dy
	if self.iris then
		if state.roll and state.roll ~= 0 then
			spin(out, side, ball, self.iris, self.iu, self.iv, dx, dy, 1, 1, state.roll)
		else
			lay(
				out,
				side,
				ball,
				self.iris,
				dx,
				dy,
				shine * 0.62,
				middle - self.rv * 0.35,
				middle + self.rv * 0.85
			)
		end
	end
	if self.pupilLayer then
		local sx, sy, turn = state.sx or 1, state.sy or 1, state.turn or 0
		if abs(sx - 1) < 0.01 and abs(sy - 1) < 0.01 and turn == 0 then
			lay(out, side, ball, self.pupilLayer, dx, dy, 0, 0, 1)
		else
			spin(out, side, ball, self.pupilLayer, self.iu, self.iv, dx, dy, sx, sy, turn)
		end
	end
	if set.shade then
		lay(out, side, ball, set.shade, 0, 0, 0, 0, 1)
	end
	if self.lights then
		-- They are the sky in her eye: they go along only a little.
		lay(
			out,
			side,
			ball,
			self.lights,
			floor(gx * 0.45 + (state.jx or 0) * self.scale + 0.5),
			floor(gy * 0.45 + drop - (state.jy or 0) * self.scale + 0.5),
			0,
			0,
			1
		)
	end
	if set.top then
		lay(out, side, ball, set.top, 0, 0, 0, 0, 1, true)
	end
	if was ~= set then
		self:_over(out, 0, 0, side, self.tall)
		return out, self.x, self.y, side, self.tall, set
	end
	-- Nothing else than the ball has changed.
	local wide, tall = ball.wide, ball.tall
	size = wide * tall * 4
	local part = small[size]
	if not part or part == out then
		part = buffer.create(size)
		small[size] = part
	end
	for y = 0, tall - 1 do
		buffer.copy(part, y * wide * 4, out, ((y + ball.y) * side + ball.x) * 4, wide * 4)
	end
	self:_over(part, ball.x, ball.y, wide, tall)
	return part, self.x + ball.x, self.y + ball.y, wide, tall, set
end

return Gaze
