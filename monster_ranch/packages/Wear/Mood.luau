--!native
--[[
	Mood: what her face does with itself. It takes the look she should have (from her pose, or said by somebody) and what happens
	to her, and answers every frame which face to show, where the eyes go, how far each lid is down, how the pupils stand.
	Pure and without chance: the same hero does the same on two screens. Seen best in design: systems/hero_hair/tools/moods.

		local mood = Mood.new(seed?)
		mood:Feel(name)             something happened: a row of Mood.FEEL ("star" "bump" "gift" "love" "fright" ...)
		mood:Say(seconds)           she talks: the mouth goes, now and then a glance
		mood:Step(dt, s) -> face    s = { look = name of Face.LOOKS or nil, held = true: said by somebody, nothing of her own;
		                            x, y = where somebody lets her look, -1 to 1, or nil: she looks around by herself;
		                            speed, fall = studs a second along the ground and down; air = true; turn = degrees a second to
		                            her left; idle = true: she stands there with nothing to do; awake = 0 to 1; pupil = eye.pupil;
		                            glad = true: she is at home, or somebody she likes is near }
		face = { look, blink = { left, right }: 0 open, 1 half, 2 shut; x, y, sx, sy, turn, roll, jx, jy, shine: see Gaze;
		         head = { yaw, pitch } degrees the head goes along with a glance of her own }

	A new face never jumps in: the lids come half down over the old one and open on the new one, as in a drawn film.
]]
local Face = require(script.Parent.Face)

type Any = any

local Mood = {}
Mood.__index = Mood

local sin, cos, abs, min, max, exp, floor =
	math.sin, math.cos, math.abs, math.min, math.max, math.exp, math.floor
local pi = math.pi

-- Something happens: faces one after the other, { look, seconds }.
Mood.FEEL = {
	star = { { "sparkle", 0.7 }, { "joy", 0.6 } },
	ring = { { "o", 0.3 }, { "laugh", 0.7 } },
	launch = { { "effort", 0.28 }, { "surprised", 0.42 }, { "laugh", 0.9 } },
	bump = { { "squeeze", 0.4 }, { "dizzy", 0.9 }, { "wobble", 0.5 } },
	fright = { { "surprised", 0.35 }, { "wobble", 0.9 } },
	gift = { { "surprised", 0.35 }, { "sparkle", 1.3 }, { "joy", 0.7 } },
	love = { { "shy", 0.5 }, { "love", 1.5 } },
	pet = { { "calm", 1.1 }, { "smile", 0.7 } },
	kiss = { { "kiss", 0.9 }, { "smile", 0.5 } },
	fail = { { "surprised", 0.3 }, { "cry", 1.4 }, { "sad", 0.8 } },
	cross = { { "angry", 1.1 }, { "pout", 0.9 } },
	proud = { { "smug", 1.2 }, { "smile", 0.6 } },
	cheer = { { "joy", 0.9 }, { "laugh", 0.6 } },
	laugh = { { "laugh", 0.8 }, { "joy", 0.9 } },
	use = { { "o", 0.25 }, { "joy", 0.9 }, { "smile", 0.6 } }, -- what she holds does what it can (Systems/Hero/Held)
	land = { { "effort", 0.2 }, { "wobble", 0.45 }, { "smile", 0.6 } },
}

-- With nothing to do: { after so many seconds, look, for so long, x, y }. Then it begins again.
local IDLE = {
	{ 5, "smile", 1.8 },
	{ 10.5, "o", 1.2, 0.9, 0.5 },
	{ 15, "smile", 1.4 },
	{ 20, "smug", 1.6, -0.7, 0.1 },
	{ 26, "yawn", 1.7 },
	{ 27.8, "sleepy", 2.6, 0.1, -0.5 },
	{ 33, "sleepy", 1.6, 0, -0.9 },
	{ 34.6, "calm", 2.6 },
	{ 37.2, "surprised", 0.55 },
	{ 37.8, "wobble", 0.7, -0.8, 0 },
	{ 38.7, "tease", 1.1 },
	{ 46, "wink", 1.0 },
}
local ROUND = 50

-- After a fight, for as long as she thinks of it: in place of a quiet face. { look, seconds }, again and again.
local SPIRITS = {
	won = { { "smug", 4 }, { "joy", 2.2 }, { "smile", 3 }, { "sparkle", 1.2 } },
	lost = { { "pout", 3.6 }, { "sad", 2 }, { "shy", 2.4 }, { "determined", 3 } },
}
local QUIET = { neutral = true, happy = true, smile = true, calm = true, determined = true }

-- Where she looks when nobody says it: { x, y, seconds }. Mostly at whoever looks at her.
local GLANCES = {
	{ 0, 0, 2.6 },
	{ 0.55, 0.1, 0.9 },
	{ 0.05, 0, 2.1 },
	{ -0.62, 0.05, 0.8 },
	{ -0.5, 0.42, 0.7 },
	{ 0, -0.05, 2.9 },
	{ 0.3, -0.55, 0.6 },
	{ 0, 0.05, 1.7 },
	{ -0.85, -0.05, 0.5 },
	{ 0.85, 0.08, 0.7 },
	{ 0, 0, 2.3 },
}

-- A lid falls and rises: { until, how far }.
local BLINK = { { 0.034, 1 }, { 0.1, 2 }, { 0.16, 1 } }

-- Faces that come at once: whoever is startled has no time to blink.
local SUDDEN =
	{ surprised = true, squeeze = true, effort = true, dizzy = true, blink = true, power = true, wink = true }

-- What each pupil does by itself: (time, state, feeling 0..1).
local PUPILS: { [string]: (number, Any, number) -> () } = {
	heart = function(t, s, much)
		-- Two beats and a rest.
		local p = t * (1.1 + 0.7 * much) % 1
		local beat = max(0, sin(p * pi * 5)) * (if p < 0.2 then 1 elseif p > 0.4 then 0 else 0.6) * 0.24
		s.sx *= 1 + beat
		s.sy *= 1 + beat * 0.8
	end,
	star = function(t, s, much)
		s.turn = 0.12 * sin(t * 1.7) + (if much > 0 then t * 2.4 * much else 0)
		s.sx *= 1 + 0.07 * sin(t * 3.1)
		s.sy *= 1 + 0.07 * sin(t * 3.1)
	end,
	clock = function(t, s)
		-- It ticks: a jump each second, with a little too much of it.
		local whole, part = floor(t), t % 1
		s.turn = (
			whole
			+ min(part * 9, 1)
			+ (if part < 0.25 then 0.35 * sin(part * 25) * (1 - part * 4) else 0)
		)
			* pi
			/ 6
	end,
	gear = function(t, s, much)
		s.turn = t * (0.9 + 2 * much)
	end,
	flower = function(t, s)
		s.turn = 0.35 * sin(t * 0.8)
		s.sx *= 1 + 0.05 * sin(t * 1.9)
	end,
	snow = function(t, s)
		s.turn = t * 0.5
	end,
	spiral = function(t, s, much)
		s.turn = t * (1.6 + 3 * much)
	end,
	flame = function(t, s, much)
		local wild = 1 + much
		s.sy *= 1 + (0.1 * sin(t * 11) + 0.07 * sin(t * 17.3 + 1)) * wild
		s.sx *= 1 - 0.07 * sin(t * 11) * wild
		s.turn = 0.1 * sin(t * 7.1) * wild
	end,
	ring = function(t, s)
		-- A drop falls in, the ripples go out.
		local p = t * 0.55 % 1
		s.sx *= 0.86 + 0.3 * p
		s.sy *= 0.86 + 0.3 * p
	end,
	moon = function(t, s)
		s.turn = 0.3 * sin(t * 0.9)
	end,
	bolt = function(t, s, much)
		local p = t * 1.3 % 1
		local jolt = if p < 0.12 then sin(p * 90) else 0
		s.turn = 0.2 * jolt * (1 + much)
		s.sx *= 1 + 0.12 * abs(jolt)
	end,
	paw = function(t, s)
		local p = t * 0.5 % 1
		s.turn = if p < 0.3 then 0.25 * sin(p / 0.3 * pi * 4) else 0
	end,
	drop = function(t, s)
		s.sy *= 1 + 0.08 * sin(t * 2.6)
		s.sx *= 1 - 0.06 * sin(t * 2.6)
	end,
	glint = function(t, s)
		local k = 1 + 0.16 * sin(t * 4.3) * sin(t * 1.3)
		s.sx *= k
		s.sy *= k
	end,
	diamond = function(t, s)
		s.sx *= 0.82 + 0.18 * abs(cos(t * 1.4))
	end,
	pixel = function(t, s)
		-- Two pictures, as on a little screen.
		local k = if t * 2 % 1 < 0.3 then 1.16 else 1
		s.sx *= k
		s.sy *= k
	end,
	slit = function(t, s, much)
		-- Thin in the light, wide when something is worth it.
		s.sx *= 0.86 + 0.14 * sin(t * 0.7) + 0.7 * much
	end,
}

function Mood.new(seed: number?): Any
	local n = seed or 0
	return setmetatable({
		time = 0,
		seed = n,
		shown = "neutral",
		x = 0,
		y = 0,
		tx = 0,
		ty = 0,
		glance = n % #GLANCES + 1,
		hold = 1 + n * 0.37 % 1.4,
		next = 1.6 + n * 0.77 % 2,
		blinks = n % 5,
		blinking = nil,
		cover = nil,
		size = 1,
		light = 0,
		quiet = 0,
		out = { blink = { 0, 0 }, head = { 0, 0 } },
	}, Mood)
end

-- A face with nothing to say. Only then one sees how the last fight went: a surprise and a laugh come first.
function Mood.Quiet(face: string?): boolean
	return face == "joy" or QUIET[face or "neutral"] == true
end

--[[
	How she carries it, seen from behind and from afar too: pride 1 = chest out, chin up, and she bops to a tune of her own with her wings
	spread; -1 = a round back, her head hangs and goes slowly from side to side, her wings let down. Degrees over whatever pose she has;
	-> her wings.
]]
local PROUD = { up = 20, sweep = 2, bend = 8, beat = 7, pace = 3.2, flat = 0 }
local DOWN = { up = -46, sweep = 2, bend = -16, beat = 1, pace = 1, flat = 0 }

function Mood.Bear(angles: Any, pride: number, time: number, wings: Any): Any
	local waist, neck = angles.waist or Vector3.zero, angles.neck or Vector3.zero
	-- Who leans that way already (a gallop, a hard brake) needs less of it.
	local much = math.abs(pride) * math.clamp(1 - waist.X * math.sign(pride) / 40, 0.3, 1)
	if pride > 0 then
		local bop = math.sin(time * 7.6)
		angles.waist = waist + Vector3.new(10, 0, 3.5 * bop) * much
		angles.neck = neck + Vector3.new(7 + 4 * math.abs(bop), 0, 7 * bop) * much
	else
		local slow = math.sin(time * 1.5)
		angles.waist = waist + Vector3.new(-17, 0, 0) * much
		angles.neck = neck + Vector3.new(-20, 9 * slow, 3 * slow) * much
	end
	if not wings then
		return wings
	end
	local own, to = {}, if pride > 0 then PROUD else DOWN
	for key, value in wings do
		own[key] = value + ((to :: Any)[key] - value) * much
	end
	return own
end

function Mood:Feel(name: string)
	local row = Mood.FEEL[name]
	if row then
		self.event, self.felt = name, self.time
		self.scene, self.part, self.left = row, 1, row[1][2]
	end
end

function Mood:Say(seconds: number)
	self.says = max(self.says or 0, seconds)
end

local function lid(t: number): number
	for _, part in BLINK do
		if t < part[1] then
			return part[2]
		end
	end
	return 0
end

function Mood:Step(dt: number, s: Any): Any
	self.time += dt
	local time, out = self.time, self.out
	local look, gx, gy = s.look or "neutral", nil, nil

	-- ── Which face ──
	local plain = look == "neutral" and not s.held
	if self.scene then
		self.left -= dt
		if self.left <= 0 then
			self.part += 1
			local row = self.scene[self.part]
			if row then
				self.left = row[2]
			else
				self.scene = nil
			end
		end
	end
	self.quiet = if s.idle and plain and not self.scene and not self.says then self.quiet + dt else 0
	-- Joy of a fast ride stays with who has won; who has lost does not beam.
	local quiet = QUIET[look] or look == "joy" and s.spirit == "lost"
	local spirit = if quiet and not s.held then SPIRITS[s.spirit or ""] else nil
	if not s.spirit then
		self.spirit = nil
	end
	if self.scene and not s.held then
		look = self.scene[self.part][1]
	elseif s.held then
		-- Somebody has said it.
		gx = nil
	elseif s.air and (s.fall or 0) > 70 then
		-- The dive: brave, then the wind gets under her lips.
		self.gust = (self.gust or 0) + dt
		local p = self.gust % 3.4
		if p > 1.1 and p < 2.5 then
			look = if floor(self.gust * 11) % 2 == 0 then "gale" else "gale2"
		end
	elseif spirit then
		if self.spirit ~= s.spirit then -- each begins with its own first face
			self.spirit, self.after = s.spirit, 0
		end
		self.quiet, self.after = 0, self.after + dt
		local t, whole = 0, 0
		for _, row in spirit do
			whole += row[2]
		end
		for _, row in spirit do
			t += row[2]
			if self.after % whole < t then
				look = row[1]
				break
			end
		end
	elseif self.quiet > 0 then
		local t = self.quiet % ROUND
		for _, row in IDLE do
			if t >= row[1] and t < row[1] + row[3] then
				look, gx, gy = row[2], row[4], row[5]
			end
		end
	end
	-- At home, beside a friend: her quiet face is a smile, and now and then a wider one.
	if s.glad and look == "neutral" and not s.held then
		look = if time % 8.5 < 6.3 then "smile" else "happy"
	end
	if not s.air or (s.fall or 0) < 50 then
		self.gust = nil
	end
	if self.says then
		self.says -= dt
		if self.says <= 0 then
			self.says = nil
		elseif not s.held or look == "neutral" or look == "smile" or look == "happy" then
			-- Syllables: open, half, closed, never even.
			local p = time * 8.5
			local k = floor(p) * 7 % 11
			look = if k < 4 then "talk" elseif k < 7 then "talk2" elseif k < 9 then "neutral" else "smile"
			self.talking = true
		end
	end
	local quick = self.talking or string.sub(look, 1, 4) == "gale"
	self.talking = nil

	-- ── From one face to the next ──
	if self.cover then
		self.cover += dt
		if self.cover > 0.034 and self.shown ~= look then
			self.shown = look
		end
		if self.cover > 0.09 then
			self.cover = nil
		end
	elseif look ~= self.shown then
		if quick or SUDDEN[look] then
			self.shown = look
			if look == "surprised" then
				self.size = 0.6
			end
		else
			self.cover = 0
		end
	end
	local row = Face.OF[self.shown] or Face.OF.neutral

	-- ── The lids ──
	if self.blinking then
		self.blinking += dt
		if self.blinking > BLINK[#BLINK][1] then
			self.blinking = nil
			self.blinks += 1
			self.next = if self.blinks % 5 == 0 then 0.09 else 1.9 + (self.blinks * 0.77) % 2.7
		end
	else
		self.next -= dt
		if self.next <= 0 then
			self.blinking = 0
		end
	end
	local down = if self.blinking then lid(self.blinking) else 0
	if self.cover then
		down = max(down, 1)
	end
	if self.shown == "surprised" or self.shown == "dizzy" then
		down = 0
	end
	out.blink[1], out.blink[2] = down, down

	-- ── Where she looks ──
	if s.x then
		gx, gy = s.x, s.y or 0
	elseif not gx then
		if row.at then
			gx, gy = row.at[1], row.at[2]
		elseif s.air or (s.speed or 0) > 4 then
			-- Into the turn, up on the way up, down on the way down.
			gx = min(max((s.turn or 0) / 90, -1), 1) * 0.9
			gy = min(max(-(s.fall or 0) / 60, -0.8), 0.7)
		else
			self.hold -= dt
			if self.hold <= 0 then
				self.glance = self.glance % #GLANCES + 1
				self.hold = GLANCES[self.glance][3] * (0.85 + 0.3 * (self.seed * 0.61 % 1))
				if abs(GLANCES[self.glance][1] - self.tx) > 0.7 and not self.blinking then
					self.blinking = 0 -- with a long way goes a blink
				end
			end
			gx, gy = GLANCES[self.glance][1], GLANCES[self.glance][2]
		end
	end
	if s.x then
		self.x, self.y = gx, gy -- whoever says it has smoothed it already
	else
		-- An eye does not slide: it waits, then it is there in three frames.
		if abs(gx - self.tx) + abs(gy - self.ty) > 0.12 then
			self.tx, self.ty = gx, gy
		end
		local go = 1 - exp(-dt * 42)
		self.x += (self.tx - self.x) * go
		self.y += (self.ty - self.y) * go
	end
	-- It never stands quite still either.
	local k = floor(time * 1.7 + self.seed)
	out.x = min(max(self.x + 0.05 * sin(k * 2.4), -1), 1)
	out.y = min(max(self.y + 0.05 * sin(k * 3.9), -1), 1)
	-- The head comes after a glance of her own, by half and later.
	local head = out.head
	local after = 1 - exp(-dt * 5)
	local own = not s.x and not s.air and s.idle
	head[1] += ((if own then self.tx * 13 else 0) - head[1]) * after
	head[2] += ((if own then self.ty * 8 else 0) - head[2]) * after

	-- ── What the eye does ──
	local awake = s.awake or 0
	local feels = max(row.shine or 0, awake)
	self.size += ((row.big or 1) - self.size) * (1 - exp(-dt * 9))
	self.light += (feels - self.light) * (1 - exp(-dt * 7))
	out.sx, out.sy, out.turn = self.size, self.size, 0
	local pupil = PUPILS[row.pupil or s.pupil or ""]
	if pupil then
		pupil(time, out, self.light)
	else
		local breath = 1 + 0.025 * sin(time * 1.3)
		out.sx *= breath
		out.sy *= breath
	end
	out.roll = if row.eyes == "spiral" then time * -7 else 0
	-- Lights that tremble: moved to tears, or beside herself with joy.
	local tremble = if row.wet then 0.011 else 0.012 * self.light
	out.jx = tremble * sin(time * 23)
	out.jy = tremble * cos(time * 19)
	out.shine = self.light * (0.75 + 0.25 * sin(time * 8)) + 0.1 + 0.1 * sin(time * 1.1)
	out.look = self.shown
	return out
end

return Mood
