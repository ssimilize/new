--[[
	Magic: what one sees of the twelve powers and the nine stuffs in the ring. It decides nothing: Show tells it who has done what
	with which clash, the event of the server says so.

		Magic.new(ctx, stand, folder) -> magic
		magic:Ready(fighter, power | nil)            it goes with this beat: seen round its body until the clash
		magic:Use(power, me, it, { won, slid })      now, with the hit
		magic:Shows(stuff, me, it)                   its stuff did what it does
		magic:Duet(power, power, it)                 two friends in the same beat: one of the twelve wonders, over that one
		magic:Sprung(me, it)                         the echo of me has hit
		magic:Beat()                                 the next beat begins: what holds somebody counts down
		magic:Gone(fighter)                          another one stands there
		magic:Step(dt)      magic:Clear()

	A row of Powers: ready(s), use(s), hold(s) are called in every frame and say what is there now; the hand of system powers
	draws it (without that system only the bursts are seen). s = { me, it, t, k = key, c = colour, u = its height / 10, won, once }.
	`on` = who is held afterwards, `beats` = how long. Told apart without colour by direction, as out in the world: bolt and
	comet come down, updraft goes up, float hangs, hole and lasso pull in, slam runs out flat, bloom closes, echo and copy double.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, abs, min, clamp, pi = math.sin, math.cos, math.abs, math.min, math.clamp, math.pi
local UP = Vector3.yAxis
local LAID = A(pi / 2, 0, 0) -- a hoop flat on the ground
local WHITE = Color3.new(1, 1, 1)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- As in systems/powers (Shows.COLOURS). None is gold: gold is Big.
local COLOURS = {
	bolt = rgb(0xE9FF5A),
	updraft = rgb(0x9FF5CF),
	copy = rgb(0xFF6FD0),
	comet = rgb(0xFF8A2B),
	bubble = rgb(0x9BE4FF),
	float = rgb(0xC6A8FF),
	blackhole = rgb(0x8B3DFF),
	slam = rgb(0xFFE7BC),
	lasso = rgb(0xF4574E),
	cloud = rgb(0xA9C4EC),
	bloom = rgb(0x5FD45A),
	echo = rgb(0x2FD8C8),
}

local Magic = {}
Magic.__index = Magic
Magic.LONG = 1.1

function Magic.new(ctx, stand, folder)
	local Powers = ctx:Get("Powers")
	local play = nil
	if Powers and Powers.Stage then
		play = Powers:Stage({
			kit = ctx.World.Kit,
			stage = ctx.Stage,
			parent = folder,
			height = function(x, z)
				return stand:_height(x, z)
			end,
		})
	end
	return setmetatable({
		ctx = ctx,
		stand = stand,
		play = play,
		hand = play and play.hand,
		ready = {}, -- [fighter] = s
		uses = {}, -- s, with t from the hit
		holds = {}, -- [fighter] = { s }
		traps = {}, -- [fighter] = s: its echo hangs in the ring
		t = 0,
		n = 0,
	}, Magic)
end

-- ─── To draw with, in the space of the picture ───────────────────────────────────────

local function mid(f): Vector3
	return f.at + UP * f.tall * 0.5
end

local function top(f): Vector3
	return f.at + UP * f.tall
end

function Magic:_ball(s, name: string, at: Vector3, r: number, colour: Color3?, look: any?)
	if self.hand and r > 0.01 then
		self.hand:Ball(s.k .. name, self.stand:World(at), r, colour or s.c, look)
	end
end

function Magic:_hoop(s, name: string, at: Vector3, r: number, thick: number, colour: Color3?, turn: CFrame?)
	if self.hand and r > 0.01 then
		local where = CFrame.new(self.stand:World(at)) * (turn or LAID)
		self.hand:Hoop(s.k .. name, where, r, thick, colour or s.c, 14)
	end
end

function Magic:_rope(s, name: string, points: { Vector3 }, thick: number, colour: Color3?)
	if self.hand then
		local there = {}
		for index, point in points do
			there[index] = self.stand:World(point)
		end
		self.hand:Rope(s.k .. name, there, thick, colour or s.c)
	end
end

function Magic:_bolt(s, name: string, a: Vector3, b: Vector3, wild: number, thick: number, colour: Color3?)
	if self.hand then
		local from, to = self.stand:World(a), self.stand:World(b)
		self.hand:Bolt(s.k .. name, from, to, wild, thick, colour or s.c, 6)
	end
end

function Magic:_burst(name: string, at: Vector3, size: number, colour: Color3?)
	self.stand.stage.Fx:Burst(name, at, { size = size, colour = colour })
end

function Magic:_sound(name: string, at: Vector3, pitch: number?, volume: number?)
	self.stand.stage.Sound:Play(name, { at = at, pitch = pitch, volume = volume })
end

-- True in the one frame in which it is `t` old.
local function past(s, t: number): boolean
	return s.was < t and s.t >= t
end

-- ─── The twelve ──────────────────────────────────────────────────────────────────────

local Rows: { [string]: any } = {}

Rows.bolt = {
	on = "it",
	ready = function(m, s)
		if s.t % 0.7 < 0.2 then -- a spark from ear to ear
			local w = s.me.tall * 0.3
			m:_bolt(s, "a", top(s.me) - V(w, 0, 0), top(s.me) + V(w, 0, 0), w * 0.5, 0.18 * s.u)
		end
	end,
	use = function(m, s)
		if s.t < 0.3 then
			local head = top(s.it)
			local h = s.it.tall
			m:_bolt(s, "a", head + V(0.5 * h, 1.6 * h, 0), head, 0.35 * h, 0.05 * h, WHITE)
			m:_bolt(s, "b", head + V(-0.3 * h, 1.7 * h, 0), head, 0.5 * h, 0.03 * h)
		end
		if past(s, 0.02) then
			m:_burst("sparks", top(s.it), s.it.tall / 7, s.c)
		end
	end,
	-- Stiff, hair on end, and it crackles.
	hold = function(m, s)
		s.me.hint = 1.09
		if s.t % 0.5 < 0.14 then
			local h, n = s.me.tall, math.floor(s.t / 0.5)
			local a = n * 2.4
			local p = s.me.at + V(cos(a) * 0.45 * h, 0.2 * h, 0.4 * h)
			m:_bolt(s, "c", p, p + V(-cos(a) * 0.5 * h, 0.7 * h, 0), 0.2 * h, 0.025 * h)
		end
	end,
}

Rows.updraft = {
	on = "it",
	beats = 2,
	ready = function(m, s)
		local u = s.t % 1
		m:_hoop(s, "a", s.me.at + UP * s.me.tall * u, s.me.tall * 0.42, 0.12 * s.u)
	end,
	use = function(m, s)
		local h = s.it.tall
		for i = 0, 3 do
			local u = clamp((s.t - i * 0.1) / 0.6, 0, 1)
			if u > 0 and u < 1 then
				m:_hoop(
					s,
					"a" .. i,
					s.it.at + UP * h * 1.7 * u,
					h * (0.3 + 0.35 * u),
					0.03 * h * (1 - u * 0.6)
				)
			end
		end
		if past(s, 0.05) then
			m:_burst("feathers", mid(s.it), h / 7, s.c)
		end
	end,
	hold = function(m, s)
		local h = s.me.tall
		for i = 0, 1 do
			local u = (s.t * 0.7 + i / 2) % 1
			m:_hoop(s, "a" .. i, s.me.at + UP * h * 1.25 * u, h * (0.34 + 0.14 * u), 0.02 * h)
		end
	end,
}

Rows.copy = {
	ready = function(m, s)
		-- Two of it: a pane slides out at its side.
		local h = s.me.tall
		local side = 0.32 * h * abs(sin(s.t * 2.4))
		for _, way in { -1, 1 } do
			m:_hoop(
				s,
				"a" .. way,
				mid(s.me) + V(way * side, 0, 0.1 * h),
				0.42 * h,
				0.018 * h,
				nil,
				A(0, 0, 0)
			)
		end
	end,
	use = function(m, s)
		if past(s, 0) then
			s.ghost = s.me:Ghost(s.c, 0.45, s.me.before)
			m:_burst("sparkle", mid(s.me), s.me.tall / 7, s.c)
		end
		if s.ghost then
			-- Its last body jumps in from the other side, a moment later.
			local u = clamp(s.t / 0.35, 0, 1)
			local from = s.me.home + V(-0.7 * s.me.tall, 0, 0)
			local at = from:Lerp(s.it.at, 0.7 * sin(u * pi)) + UP * 0.4 * s.it.tall * sin(u * pi)
			s.ghost:PivotTo(m.stand:Frame(C(at) * s.ghostTurn))
			if past(s, 0.17) then
				m:_burst("smack", s.it.at + UP * s.it.tall * 0.4, s.it.tall / 7, s.c)
				m:_sound("bounce", s.it.at, 1.5, 0.7)
			end
		end
	end,
}

Rows.comet = {
	ready = function(m, s)
		local a = s.t * 5
		local r = s.me.tall * 0.55
		m:_ball(
			s,
			"a",
			top(s.me) + V(cos(a) * r, 0.1 * r, sin(a) * r),
			0.05 * s.me.tall,
			nil,
			{ material = "Neon" }
		)
	end,
	use = function(m, s)
		local down = if s.won then s.it else s.me
		local h = down.tall
		local u = clamp(s.t / 0.22, 0, 1)
		local spot = top(down) - UP * 0.2 * h
		if u < 1 then
			local far = V(1.3 * h, 2.4 * h, 0)
			m:_ball(s, "a", spot + far * (1 - u), 0.13 * h, nil, { material = "Neon" })
			for i = 1, 4 do
				local v = min(1, 1 - u + i * 0.1)
				m:_ball(
					s,
					"b" .. i,
					spot + far * v,
					0.11 * h * (1 - i * 0.2),
					rgb(0xFFD0A0),
					{ material = "Neon" }
				)
			end
		end
		if past(s, 0.22) then
			if s.won then
				m:_burst("comet", spot, h / 6, s.c)
				m.stand.stage.Camera:Shake(0.5)
				m.stand.stage.Buzz("heavy")
				m:_sound("thud", down.at, 0.8)
			else -- nobody was there to be hit: it goes up in smoke
				m:_burst("smoke", spot, h / 7)
				m:_sound("deflate", down.at, 1.4)
			end
		end
	end,
}

local function bubble(m, s, much: number)
	local h = s.me.tall
	local r = h * 0.66 * much * (1 + 0.03 * sin(s.t * 7))
	m:_ball(s, "a", mid(s.me), r, nil, { material = "Glass", see = 0.72 })
	m:_ball(s, "b", mid(s.me) + V(-0.34, 0.42, 0.34) * r, r * 0.09, WHITE, { material = "Neon" })
end
Rows.bubble = {
	ready = function(m, s)
		bubble(m, s, min(1, s.t / 0.2))
	end,
	use = function(m, s)
		if s.t < 0.75 then
			bubble(m, s, 1 + 0.22 * sin(s.t * 22) * math.exp(-s.t * 5))
		end
		if past(s, 0.02) then
			m:_sound("bounce", s.me.at, 0.8)
		elseif past(s, 0.75) then
			m:_burst("bubbles", mid(s.me), s.me.tall / 6, s.c)
			m:_sound("pop", s.me.at, 1.3)
		end
	end,
}

Rows.float = {
	-- It hangs in the air and waits to see.
	ready = function(m, s)
		local h = s.me.tall
		s.me.lift = 0.34 * h * min(1, s.t / 0.4) + 0.04 * h * sin(s.t * 3)
		for i = 0, 2 do
			m:_hoop(s, "a" .. i, s.me.at + UP * h * (0.06 + 0.1 * i), h * (0.42 - 0.08 * i), 0.018 * h)
		end
	end,
	use = function(m, s)
		local h = s.me.tall
		local u = clamp(s.t / 0.5, 0, 1)
		if u < 1 then
			m:_hoop(s, "a", s.me.at + UP * 0.05 * h, h * (0.4 + 0.6 * u), 0.03 * h * (1 - u))
		end
		if past(s, 0.02) then
			m:_burst("feathers", mid(s.me), h / 8, s.c)
		end
	end,
}

Rows.blackhole = {
	on = "it",
	ready = function(m, s)
		m:_ball(
			s,
			"a",
			top(s.me) + UP * 0.22 * s.me.tall,
			0.07 * s.me.tall * min(1, s.t / 0.3),
			rgb(0x1A0B33)
		)
		m:_hoop(
			s,
			"b",
			top(s.me) + UP * 0.22 * s.me.tall,
			0.1 * s.me.tall,
			0.02 * s.me.tall,
			nil,
			A(1.1, s.t * 3, 0)
		)
	end,
	use = function(m, s)
		local h = s.it.tall
		local hole = top(s.it) + UP * 0.45 * h
		local grow = min(1, s.t / 0.15) * clamp((1 - s.t) / 0.15, 0, 1)
		m:_ball(s, "h", hole, 0.24 * h * grow, rgb(0x1A0B33))
		m:_hoop(s, "r", hole, 0.33 * h * grow, 0.04 * h, nil, A(1.15, s.t * 5, 0))
		-- What was loose goes in, one after the other.
		for i = 1, 5 do
			local u = clamp((s.t - 0.1 * i) / 0.4, 0, 1)
			if u > 0 and u < 1 then
				local a = i * 1.9 + u * 9
				local r = 0.8 * h * (1 - u)
				m:_ball(
					s,
					"o" .. i,
					hole + V(cos(a) * r, -0.7 * h * (1 - u), sin(a) * r),
					0.045 * h,
					rgb(0xC9A2FF),
					{
						material = "Neon",
					}
				)
			end
		end
		if past(s, 0.95) then
			m:_burst("poof", hole, h / 12, s.c)
			m:_sound("squeak", hole, 0.5, 0.7) -- a small burp
		end
	end,
	hold = function(m, s)
		local h = s.me.tall
		local hole = top(s.me) + UP * 0.32 * h
		m:_ball(s, "h", hole, 0.1 * h, rgb(0x1A0B33))
		m:_hoop(s, "r", hole, 0.15 * h, 0.02 * h, nil, A(1.15, s.t * 4, 0))
	end,
}

Rows.slam = {
	ready = function(_, s)
		s.me.hint = 1 + 0.07 * sin(s.t * 16) -- it stamps already
	end,
	use = function(m, s)
		local h = s.me.tall
		for i = 0, 2 do
			local u = clamp((s.t - i * 0.09) / 0.5, 0, 1)
			if u > 0 and u < 1 then
				m:_hoop(s, "a" .. i, s.it.at + UP * 0.02 * h, h * (0.2 + 1.3 * u), 0.05 * h * (1 - u))
			end
		end
		if past(s, 0) then
			m:_burst("land", s.it.at, h / 4)
			m.stand.stage.Fx:Wave(s.it.at, { size = h / 6 })
			m.stand.stage.Camera:Shake(0.7)
			m.stand.stage.Buzz("heavy")
		end
	end,
}

local function loop(m, s, name: string, at: Vector3, r: number, thick: number)
	m:_hoop(s, name, at, r, thick, nil, LAID * A(0.12 * sin(s.t * 9), 0.12 * cos(s.t * 9), 0))
end
Rows.lasso = {
	on = "it",
	ready = function(m, s)
		local h = s.me.tall
		loop(
			m,
			s,
			"a",
			top(s.me) + V(0.1 * h * cos(s.t * 9), 0.28 * h, 0.1 * h * sin(s.t * 9)),
			0.32 * h,
			0.022 * h
		)
		m:_rope(
			s,
			"b",
			{ top(s.me), top(s.me) + UP * 0.28 * h + V(0.32 * h * cos(s.t * 9), 0, 0) },
			0.018 * h
		)
	end,
	use = function(m, s)
		local from, h = top(s.me), s.it.tall
		local thick = 0.02 * (h + s.me.tall)
		if s.t < 0.75 then
			local u = min(1, s.t / 0.14)
			local at = from:Lerp(mid(s.it), u) + UP * 0.5 * h * sin(u * pi)
			-- Pulled tight; or it was too small to hold that one, and the rope slips over its head.
			local r = 0.55 * h * (if s.pulls then 1 - 0.35 * clamp((s.t - 0.14) / 0.1, 0, 1) else 1)
			if not s.pulls and s.t > 0.3 then
				at += UP * h * 1.4 * (s.t - 0.3)
				r *= 1 - (s.t - 0.3)
			end
			loop(m, s, "a", at, r, thick)
			local sag = at:Lerp(from, 0.5) - UP * 0.12 * h * (if s.t < 0.2 then 1 else 0)
			m:_rope(s, "b", { from, sag, at }, thick)
		end
		if past(s, 0.2) then
			m:_sound(if s.pulls then "whoosh" else "squeak", s.it.at, 1.1)
			if s.pulls then
				s.it.body:Squash(-0.3)
			end
		end
	end,
	hold = function(m, s)
		local h = s.me.tall
		loop(m, s, "a", s.me.at + UP * 0.35 * h, 0.4 * h, 0.03 * h)
	end,
}

local function fog(m, s, at: Vector3, h: number, much: number)
	for i = 1, 6 do
		local a = i * 1.05 + s.t * 0.25
		local r = (0.2 + 0.05 * sin(s.t * 1.7 + i)) * h * much
		m:_ball(
			s,
			"f" .. i,
			at + V(cos(a) * 0.42 * h, (0.3 + 0.13 * (i % 3)) * h, 0.3 * h + sin(a) * 0.2 * h),
			r,
			if i % 2 == 0 then s.c else rgb(0xDCE8FA),
			{ see = 0.25 }
		)
	end
end
Rows.cloud = {
	ready = function(m, s)
		fog(m, s, s.it.at, s.it.tall, min(1, s.t / 0.3))
	end,
	use = function(m, s)
		if s.t < 0.35 then
			fog(m, s, s.it.at, s.it.tall, 1 - s.t / 0.35)
		end
		if past(s, 0) then
			m:_burst("poof", mid(s.it), s.it.tall / 6, s.c)
		end
	end,
}

local function petals(m, s, shut: number)
	local h = s.me.tall
	for i = 1, 6 do
		local a = i * pi / 3 + 0.3
		local r = h * (0.85 - 0.42 * shut)
		m:_ball(
			s,
			"p" .. i,
			s.me.at + V(cos(a) * r, h * (0.08 + 0.42 * shut), sin(a) * r),
			h * 0.27,
			if i % 2 == 0 then rgb(0xFF9FCB) else rgb(0xFFC4DF)
		)
	end
end
Rows.bloom = {
	ready = function(m, s)
		petals(m, s, 0.12 + 0.06 * sin(s.t * 3))
	end,
	use = function(m, s)
		local shut = if s.t < 0.12 then s.t / 0.12 elseif s.t < 0.55 then 1 else 1 - (s.t - 0.55) / 0.3
		if shut > 0 then
			petals(m, s, shut)
		end
		if past(s, 0.55) then -- and a star flies off as a petal
			m:_burst("petals", top(s.me), s.me.tall / 5)
			m:_sound("pop", s.me.at, 1.4)
		end
	end,
}

Rows.echo = {
	ready = function(m, s)
		local u = s.t % 0.9 / 0.9
		m:_hoop(
			s,
			"a",
			mid(s.me),
			s.me.tall * (0.35 + 0.35 * u),
			0.025 * s.me.tall * (1 - u),
			nil,
			A(0, 0, 0)
		)
	end,
	use = function(m, s)
		local u = clamp(s.t / 0.7, 0, 1)
		for i = 0, 2 do
			local v = clamp(u * 1.4 - i * 0.2, 0, 1)
			if v > 0 and v < 1 then
				m:_hoop(
					s,
					"a" .. i,
					mid(s.me),
					s.me.tall * (0.3 + 0.8 * v),
					0.03 * s.me.tall * (1 - v),
					nil,
					A(0, 0, 0)
				)
			end
		end
		if past(s, 0.3) and not s.slid then
			m:_trap(s.me, s.c)
		end
	end,
}

-- ─── What it does ────────────────────────────────────────────────────────────────────

function Magic:_new(power: string, me, it): any
	self.n += 1
	return {
		power = power,
		row = Rows[power],
		k = "ring" .. self.n,
		c = (COLOURS :: any)[power] or WHITE,
		me = me,
		it = it,
		u = me.tall / 10,
		t = 0,
		was = -1,
	}
end

function Magic:Ready(fighter, power: string?, it: any)
	local had = self.ready[fighter]
	if power and Rows[power] then
		if not had or had.power ~= power then
			self.ready[fighter] = self:_new(power, fighter, it)
			self:_sound("ring.pick", fighter.at, 1.3)
		end
	elseif had then
		self.ready[fighter] = nil
		fighter.lift = 0
		if had.power == "slam" then
			fighter.hint = nil
		end
	end
end

function Magic:Use(power: string, me, it, told: any)
	self:Ready(me, nil)
	local row = Rows[power]
	if not row then
		return
	end
	local s = self:_new(power, me, it)
	s.won, s.slid, s.pulls = told.won, told.slid, me.size >= it.size
	if power == "copy" then
		s.ghostTurn = A(0, math.rad(me.turn) + pi, 0)
	end
	self.ctx.Stage.Sound:Play(
		"power." .. power,
		{ body = min(1, me.size), at = self.stand:World(me.at), volume = 0.9 }
	)
	if told.slid then
		s.row = Rows.slid
	elseif row.on == "it" and not (power == "lasso" and not s.pulls) then
		self:_hold(power, it, me, row.beats or 1)
	end
	table.insert(self.uses, s)
end

function Magic:Duet(one: string, other: string, it)
	local rows = ReplicatedStorage.Systems:FindFirstChild("Powers")
	local row = self.play and rows and require(rows.Meetings).of(one, other)
	if not row then
		return
	end
	local at = self.stand:World(it.home)
	self.play:Show({
		id = -1,
		power = row.gives,
		meet = row.id,
		size = clamp(it.size, 1, 2),
		stuff = "none",
		shape = "ring",
		x = at.X,
		z = at.Z,
		tx = at.X,
		tz = at.Z,
		reach = it.tall * 2,
		land = "toon",
		keys = {},
		user = 0,
		step = 1,
		from = false,
		last = 2.4,
	}, true)
end

-- Aimed at foil: it runs along the mirror and is off, over everybody's heads.
Rows.slid = {
	use = function(m, s)
		local h = s.it.tall
		local hit = mid(s.it) + V(-0.2 * h, 0.1 * h, 0.3 * h)
		if s.t < 0.6 then
			local at = if s.t < 0.12
				then top(s.me):Lerp(hit, s.t / 0.12)
				else hit + V(1.6, 3.2, 0.4) * h * ((s.t - 0.12) / 0.48)
			m:_ball(s, "a", at, 0.09 * h, nil, { material = "Neon" })
		end
	end,
}

function Magic:_hold(name: string, who, by, beats: number)
	local s = self:_new(name, who, by)
	s.beats, s.row = beats, Rows[name]
	self.holds[who] = self.holds[who] or {}
	table.insert(self.holds[who], s)
end

-- The body it has now stays hanging there, a thin outline that still trembles.
function Magic:_trap(me, colour: Color3)
	self:_untrap(me)
	local ghost = me:Ghost(colour, 0.6)
	if ghost then
		self.traps[me] = {
			ghost = ghost,
			at = me.home:Lerp(me.at, 0.5) + V(0.35 * me.tall, 0, -0.2 * me.tall),
			turn = A(0, math.rad(me.turn) + pi, 0),
			t = 0,
		}
	end
end

function Magic:_untrap(me)
	local trap = self.traps[me]
	if trap then
		trap.ghost:Destroy()
		self.traps[me] = nil
	end
end

function Magic:Sprung(me, it)
	self:_burst("ring", mid(it), it.tall / 6, COLOURS.echo)
	self:_burst("smack", mid(it), it.tall / 8, COLOURS.echo)
	self:_sound("power.echo", it.at, 1.2)
	it.body:Squash(0.4)
	self:_untrap(me)
end

-- ─── The nine stuffs ─────────────────────────────────────────────────────────────────

-- What sticks: a thread of wool from one to the other, and a tuft on its nose.
Rows.wool = {
	hold = function(m, s)
		local h = s.me.tall
		local nose = s.me:Mouth()
		m:_ball(s, "a", nose + UP * 0.05 * h, 0.09 * h, rgb(0xFFF3DC))
		local to = mid(s.it)
		m:_rope(
			s,
			"b",
			{ nose, nose:Lerp(to, 0.5) - UP * 0.14 * h, to },
			0.016 * (h + s.it.tall),
			rgb(0xFFF3DC)
		)
	end,
}
-- Wet feet: whatever it becomes, one sees the prints.
Rows.wet = {
	hold = function(m, s)
		if s.t % 0.35 < s.was % 0.35 then
			m:_burst("paint", s.me.at + V(sin(s.t * 7) * 0.3 * s.me.tall, 0, 0.2 * s.me.tall), s.me.tall / 12)
		end
	end,
}
-- Over the edge, and it has not noticed.
Rows.drips = {
	hold = function(m, s)
		s.me.hint = 0.93 + 0.05 * sin(s.t * 13)
		if s.t % 0.25 < s.was % 0.25 then
			m:_burst("splash", s.me.at + UP * 0.3 * s.me.tall, s.me.tall / 12, rgb(0x2B2350))
		end
	end,
}

local Stuffs: { [string]: (any, any, any) -> () } = {
	foil = function(m, me)
		m:_burst("sparkle", mid(me), me.tall / 5, WHITE)
		m:_sound("ring.star", me.at, 1.8, 0.8) -- ping
		me.body:Squash(-0.15)
	end,
	jelly = function(m, me)
		me.body:Squash(0.55)
		m:_burst("splat", mid(me), me.tall / 9)
		m:_sound("bounce", me.at, 0.7)
	end,
	clay = function(m, me)
		me.body:Squash(0.7)
		m:_burst("dust", me.at, me.tall / 7)
		m:_sound("thud", me.at, 1.4, 0.7)
	end,
	plush = function(m, me, it)
		m:_burst("feathers", mid(it), it.tall / 8, rgb(0xFFF3DC))
		m:_hold("wool", it, me, 1)
	end,
	paint = function(m, me, it)
		m:_burst("paint", mid(it), it.tall / 7)
		m:_hold("wet", it, me, 1)
	end,
	film = function(m, me)
		m:_burst("stars", mid(me), me.tall / 8, WHITE)
	end,
	ink = function(m, me)
		m:_burst("splash", mid(me), me.tall / 6, rgb(0x2B2350))
		m:_hold("drips", me, me, 1)
	end,
	moon = function(m, me)
		m:_burst("stars", top(me), me.tall / 6, rgb(0xDDE6FF))
		m:_sound("ring.star", me.at, 0.7, 0.6)
	end,
	fluff = function(m, me)
		m:_burst("poof", mid(me), me.tall / 6, WHITE)
	end,
}

function Magic:Shows(stuff: string, me, it)
	local show = Stuffs[stuff]
	if show then
		show(self, me, it)
	end
end

-- ─── The clock ───────────────────────────────────────────────────────────────────────

function Magic:Beat()
	for who, list in self.holds do
		for index = #list, 1, -1 do
			local s = list[index]
			if s.fresh then
				s.beats -= 1
			end
			s.fresh = true -- the beat in which it was hit does not count
			if s.beats <= 0 then
				table.remove(list, index)
				who.hint = nil
			end
		end
		if #list == 0 then
			self.holds[who] = nil
		end
	end
end

function Magic:Gone(fighter)
	self:Ready(fighter, nil)
	local rope = nil
	for _, s in self.holds[fighter] or {} do
		rope = if s.power == "lasso" then s else rope -- that one is what pulled the newcomer in
	end
	self.holds[fighter] = if rope then { rope } else nil
	fighter.hint = nil
end

function Magic:Step(dt: number)
	self.t += dt
	local function run(s, fn: string)
		s.was, s.t = if s.begun then s.t else -1, if s.begun then s.t + dt else 0
		s.begun = true
		if s.row[fn] then
			s.row[fn](self, s)
		end
	end
	for _, s in self.ready do
		run(s, "ready")
	end
	for _, list in self.holds do
		for _, s in list do
			if s.fresh then
				run(s, "hold")
			end
		end
	end
	for index = #self.uses, 1, -1 do
		local s = self.uses[index]
		run(s, "use")
		if s.t > Magic.LONG then
			table.remove(self.uses, index)
			if s.ghost then
				s.ghost:Destroy()
			end
		end
	end
	for _, trap in self.traps do
		trap.t += dt
		local shake = V(0.02 * sin(trap.t * 31), 0.02 * sin(trap.t * 23), 0) * (1 + sin(trap.t * 2))
		trap.ghost:PivotTo(self.stand:Frame(C(trap.at + shake) * trap.turn))
	end
	if self.play then
		self.play:Step(dt)
	end
end

function Magic:Clear()
	for _, s in self.uses do
		if s.ghost then
			s.ghost:Destroy()
		end
	end
	for me in self.traps do
		self:_untrap(me)
	end
	table.clear(self.uses)
	table.clear(self.ready)
	table.clear(self.holds)
	if self.play then
		self.play:Clear()
	end
end

return Magic
