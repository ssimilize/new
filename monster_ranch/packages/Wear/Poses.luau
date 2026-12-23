--!native
--[[
	Poses: how she stands and moves. Pure numbers; the same for the screen, the specs and the workshop.

		local mover = Poses.new()
		mover:Set(name, share?)        blends by itself, with a little too much of it at the end, as a body does
		mover:Step(dt)
		mover.angles                   { [joint] = Vector3 in degrees }: for Figure.solve
		mover:Root(feet) -> CFrame     where the root stands: the lower foot (or knee) is on the ground, or she floats
		mover.wings                    { up, sweep, bend, beat, pace, flat }: see Sway
		mover.face                     the look that goes with the pose, or nil
		Poses.ROWS[name]               add one: a row is all it needs

	A row: arm = { forward, out } elbow, leg = { forward, out } knee, foot, waist, neck: degrees for both sides; more = { [joint] =
	Vector3 } for one of them. Forward and out are plus; waist and neck: plus is back and up. tilt = the whole body, minus is
	on her belly, head first. ground = false: in the air, `high` studs up. quick = how fast she gets there.
	move(t, add, share) adds what never stands still: add(joint, x, y, z), add("tilt", x), add("high", studs).
]]

local Figure = require(script.Parent.Figure)

type Any = any

local Poses = {}
Poses.__index = Poses

local sin, cos, abs, max, min, exp = math.sin, math.cos, math.abs, math.max, math.min, math.exp

local function v(x: number, y: number?, z: number?): Vector3
	return Vector3.new(x, y or 0, z or 0)
end

local BENDS = {
	"waist",
	"neck",
	"leftshoulder",
	"rightshoulder",
	"leftelbow",
	"rightelbow",
	"leftwrist",
	"rightwrist",
	"lefthip",
	"righthip",
	"leftknee",
	"rightknee",
	"leftankle",
	"rightankle",
}

local FOLDED = { up = -30, sweep = 30, bend = -12, beat = 2.5, pace = 1.6, flat = 0 }
local HALF = { up = -8, sweep = 26, bend = -3, beat = 6, pace = 2.4, flat = 0 }
local OPEN = { up = 12, sweep = 6, bend = 4, beat = 5, pace = 2.2, flat = 0 }

local function breath(t: number, add: Any)
	local b = sin(t * 2.1)
	add("waist", 0.9 * b, 1.6 * sin(t * 0.9))
	add("neck", -1.2 * b, -2.2 * sin(t * 0.9 + 0.6), 1.2 * sin(t * 0.7))
	add("leftshoulder", 1.5 * sin(t * 2.1 - 0.5), 0, -1.6 * b)
	add("rightshoulder", 1.5 * sin(t * 2.1 - 0.5), 0, 1.6 * b)
end

local function hover(t: number, add: Any)
	add("high", 0.16 * sin(t * 2))
	add("tilt", 2 * sin(t * 2 + 1.2))
	add("leftshoulder", 4 * sin(t * 2 - 0.6), 0, -4 * sin(t * 2 - 0.3))
	add("rightshoulder", 4 * sin(t * 2 - 0.9), 0, 4 * sin(t * 2 - 0.5))
	add("lefthip", 4 * sin(t * 2 - 1.2))
	add("righthip", 4 * sin(t * 2 - 1.9))
	add("leftknee", -5 * (1 + sin(t * 2 - 1.8)))
	add("rightknee", -5 * (1 + sin(t * 2 - 2.5)))
end

local ROWS: { [string]: Any } = {
	-- Weight on one leg, the chest open, one fist loose: somebody who is about to do something.
	stand = {
		arm = { 2, 16 },
		elbow = 16,
		leg = { 0, 5 },
		neck = 2,
		quick = 15,
		wings = FOLDED,
		move = breath,
		more = {
			righthip = v(9, -10, 6),
			rightknee = v(-8),
			waist = v(1, 5, -2),
			neck = v(2, -7, 3),
			leftshoulder = v(-6, 0, -19),
			rightshoulder = v(8, 0, 17),
			rightelbow = v(26),
			rightankle = v(-1),
		},
	},
	run = {
		arm = { 0, 12 },
		elbow = 82,
		leg = { 0, 2 },
		waist = -13,
		neck = 12,
		quick = 34,
		wings = HALF,
		face = "determined",
		move = function(t, add)
			local p = t * 13.5
			local s, c = sin(p), cos(p)
			add("righthip", 12 + 50 * s)
			add("lefthip", 12 - 50 * s)
			add("rightknee", -34 - 44 * c)
			add("leftknee", -34 + 44 * c)
			add("rightankle", 14 * s)
			add("leftankle", -14 * s)
			add("rightshoulder", -52 * s, 0, 4)
			add("leftshoulder", 52 * s, 0, -4)
			add("rightelbow", -16 * s)
			add("leftelbow", 16 * s)
			add("waist", 3 * abs(c), -9 * s, 3 * s)
			add("neck", -2 * abs(c), 8 * s, -2 * s)
			add("high", 0.3 * abs(c) ^ 1.4)
		end,
	},
	-- Off the ground, one fist up, one knee up.
	hop = {
		arm = { 10, 40 },
		elbow = 40,
		leg = { 0, 6 },
		ground = false,
		high = 0.5,
		waist = 8,
		neck = 14,
		foot = -28,
		quick = 24,
		wings = OPEN,
		face = "joy",
		more = {
			rightshoulder = v(-20, 0, 114),
			rightelbow = v(4, 0, 40),
			leftshoulder = v(-24, 0, -44),
			leftelbow = v(58),
			lefthip = v(74, 0, -6),
			leftknee = v(-104),
			righthip = v(-14, 0, 6),
			rightknee = v(-24),
		},
		move = function(t, add)
			add("rightshoulder", 0, 0, 5 * sin(t * 9))
		end,
	},
	-- On the plank, before the big one lands.
	ready = {
		arm = { -22, 34 },
		elbow = 48,
		leg = { 52, 14 },
		knee = 84,
		foot = 32,
		waist = -30,
		neck = 40,
		quick = 20,
		wings = HALF,
		face = "determined",
		move = function(t, add)
			local b = sin(t * 7)
			add("waist", 2 * b)
			add("lefthip", 2.5 * b)
			add("righthip", 2.5 * b)
			add("leftknee", -5 * b)
			add("rightknee", -5 * b)
			add("leftankle", 2.5 * b)
			add("rightankle", 2.5 * b)
		end,
	},
	brace = {
		arm = { 58, 34 },
		elbow = 92,
		leg = { 82, 18 },
		knee = 124,
		foot = 40,
		waist = -34,
		neck = 34,
		quick = 26,
		wings = FOLDED,
		face = "dizzy",
		move = function(t, add)
			add("waist", 0.8 * sin(t * 41))
			add("neck", 1.2 * sin(t * 37))
			add("leftshoulder", 1.5 * sin(t * 43))
			add("rightshoulder", 1.5 * sin(t * 39))
		end,
	},
	-- One fist ahead, the other arm back, one knee drawn up: through the sky like a comet.
	fly = {
		arm = { 0, 20 },
		elbow = 10,
		leg = { -8, 5 },
		ground = false,
		high = 0.9,
		tilt = -66,
		waist = 14,
		neck = 46,
		foot = -46,
		quick = 14,
		face = "determined",
		wings = { up = -10, sweep = 20, bend = -3, beat = 24, pace = 5.6, flat = 1 },
		more = {
			rightshoulder = v(-34, 0, 120),
			rightelbow = v(4, 0, 54),
			leftshoulder = v(-34, 0, -34),
			leftelbow = v(24),
			lefthip = v(46, 0, -6),
			leftknee = v(-92),
		},
		move = function(t, add)
			local b = sin(t * 5.6)
			add("high", 0.14 * b)
			add("tilt", 1.6 * b, 0, 3 * sin(t * 1.7))
			add("righthip", 4 * sin(t * 5.6 - 1))
			add("rightknee", -5 - 5 * sin(t * 5.6 - 1.6))
			add("lefthip", 3 * sin(t * 5.6 - 0.8))
			add("leftshoulder", 5 * sin(t * 5.6 - 0.9))
			add("neck", -2 * b, 4 * sin(t * 1.7))
		end,
	},
	-- Head first, everything laid back.
	dive = {
		arm = { -26, 18 },
		elbow = 6,
		leg = { -6, 2 },
		ground = false,
		high = 1.4,
		tilt = -132,
		waist = 8,
		neck = 44,
		foot = -56,
		quick = 16,
		face = "determined",
		wings = { up = -44, sweep = 24, bend = -10, beat = 2, pace = 13, flat = 1 },
		move = function(t, add)
			add("lefthip", 4 * sin(t * 13))
			add("righthip", -4 * sin(t * 13))
			add("leftshoulder", 1.5 * sin(t * 17))
			add("rightshoulder", 1.5 * sin(t * 19))
		end,
	},
	tuck = {
		arm = { 62, 4 },
		elbow = 84,
		leg = { 122, 8 },
		knee = 130,
		ground = false,
		high = 0.9,
		waist = -40,
		neck = -22,
		foot = -10,
		quick = 26,
		wings = FOLDED,
		face = "joy",
	},
	-- Down on the belly, arms and legs rowing.
	fall = {
		arm = { 26, 112 },
		elbow = 36,
		leg = { -14, 24 },
		knee = 48,
		ground = false,
		high = 1,
		tilt = -58,
		waist = 16,
		neck = 38,
		foot = -26,
		quick = 14,
		face = "surprised",
		wings = { up = -4, sweep = 40, bend = 0, beat = 13, pace = 12, flat = 1 },
		move = function(t, add)
			add("leftshoulder", 20 * sin(t * 11), 0, 9 * cos(t * 11))
			add("rightshoulder", 20 * sin(t * 11 + 2), 0, 9 * cos(t * 11 + 2))
			add("lefthip", 14 * sin(t * 9))
			add("righthip", -14 * sin(t * 9))
			add("leftknee", 12 * sin(t * 9 + 1))
			add("rightknee", -12 * sin(t * 9 + 1))
		end,
	},
	-- Something bigger than she is, over the head.
	carry = {
		arm = { -10, 130 },
		elbow = 4,
		leg = { 10, 14 },
		knee = 24,
		foot = 14,
		waist = 4,
		neck = 10,
		quick = 18,
		wings = HALF,
		face = "determined",
		more = { leftelbow = v(4, 0, -42), rightelbow = v(4, 0, 42) },
		move = function(t, add)
			add("waist", 0, 0, 2.4 * sin(t * 3))
			add("leftshoulder", 2 * sin(t * 6))
			add("rightshoulder", 2 * sin(t * 6 + 1))
			add("neck", 0, 0, -2 * sin(t * 3))
		end,
	},
	-- Both hands around something that opens, leaning in.
	open = {
		arm = { 66, 8 },
		elbow = 38,
		leg = { 8, 12 },
		knee = 18,
		foot = 10,
		waist = -14,
		neck = 10,
		quick = 16,
		wings = HALF,
		face = "happy",
		move = function(t, add)
			add("leftelbow", 5 * sin(t * 5))
			add("rightelbow", 5 * sin(t * 5 + 1.4))
			breath(t, add)
		end,
	},
	-- One knee and one fist on the ground, the other arm thrown back, the eyes up.
	land = {
		arm = { 40, 10 },
		elbow = 10,
		leg = { 90, 14 },
		knee = 104,
		foot = 14,
		waist = -46,
		neck = 58,
		quick = 30,
		face = "determined",
		wings = { up = 10, sweep = -6, bend = 5, beat = 3, pace = 2, flat = 0 },
		more = {
			rightshoulder = v(52, 0, 6),
			rightelbow = v(6),
			leftshoulder = v(-62, 0, -44),
			leftelbow = v(12),
			lefthip = v(104, 0, -26),
			leftknee = v(-112),
			leftankle = v(18),
			righthip = v(8, 0, 12),
			rightknee = v(-98),
			rightankle = v(-48),
		},
	},
	cheer = {
		arm = { -14, 128 },
		elbow = 0,
		leg = { 0, 10 },
		waist = 8,
		neck = 14,
		quick = 24,
		wings = OPEN,
		face = "joy",
		more = { leftelbow = v(6, 0, -24), rightelbow = v(6, 0, 24) },
		move = function(t, add)
			local p = t * 8.4
			local up = max(0, sin(p))
			local down = max(0, -sin(p))
			add("high", 0.75 * up)
			add("leftshoulder", 0, 0, 22 * down - 6 * up)
			add("rightshoulder", 0, 0, -22 * down + 6 * up)
			add("lefthip", 30 * down)
			add("righthip", 30 * down)
			add("leftknee", -58 * down - 34 * up)
			add("rightknee", -58 * down - 14 * up)
			add("leftankle", 27 * down - 20 * up)
			add("rightankle", 27 * down - 20 * up)
			add("waist", -12 * down)
			add("neck", 6 * down, 0, 5 * sin(p / 2))
		end,
	},
	-- In the air without hurry: one knee up, arms open.
	float = {
		arm = { 14, 48 },
		elbow = 26,
		leg = { 8, 6 },
		knee = 22,
		ground = false,
		high = 0.7,
		tilt = -6,
		waist = 4,
		neck = 8,
		foot = -40,
		quick = 9,
		move = hover,
		face = "happy",
		wings = { up = 10, sweep = 16, bend = 4, beat = 13, pace = 3.2, flat = 0.4 },
		more = { lefthip = v(44, 0, -8), leftknee = v(-84), rightknee = v(-12) },
	},
	-- Awake: fists low, chest out, the ground lets go of her.
	power = {
		arm = { -10, 34 },
		elbow = 34,
		leg = { -4, 12 },
		knee = 14,
		ground = false,
		high = 0.8,
		waist = 13,
		neck = 6,
		foot = -34,
		quick = 20,
		face = "power",
		wings = { up = 15, sweep = -2, bend = 6, beat = 6, pace = 3, flat = 0 },
		move = function(t, add)
			hover(t, add)
			add("leftshoulder", 0.8 * sin(t * 47))
			add("rightshoulder", 0.8 * sin(t * 43))
		end,
	},
	-- Everything pulled together, just before it breaks out.
	gather = {
		arm = { 34, -14 },
		elbow = 74,
		leg = { 34, 10 },
		knee = 58,
		ground = false,
		high = 0.45,
		waist = -20,
		neck = -16,
		foot = -16,
		quick = 12,
		face = "blink",
		wings = { up = -26, sweep = -40, bend = -15, beat = 1, pace = 9, flat = 0 },
		move = function(t, add)
			add("waist", 0.9 * sin(t * 33))
			add("neck", 0.9 * sin(t * 29))
		end,
	},
	wave = {
		arm = { 2, 16 },
		elbow = 16,
		leg = { 0, 5 },
		neck = 4,
		quick = 18,
		wings = FOLDED,
		face = "joy",
		more = {
			rightshoulder = v(-16, 0, 88),
			rightelbow = v(4, 0, 40),
			waist = v(1, 4, -4),
			neck = v(4, 0, -7),
			lefthip = v(8, 0, -6),
			leftknee = v(-10),
		},
		move = function(t, add)
			breath(t, add)
			add("rightshoulder", 0, 0, 5 * sin(t * 11))
			add("rightelbow", 0, 0, 22 * sin(t * 11 - 0.6))
			add("rightwrist", 0, 0, 14 * sin(t * 11 - 1.3))
		end,
	},
	-- The picture everybody wants of themselves: hand on the hip, two fingers up, a wink.
	star = {
		arm = { 0, 16 },
		elbow = 16,
		leg = { 0, 9 },
		neck = 4,
		quick = 20,
		wings = OPEN,
		face = "wink",
		move = breath,
		more = {
			rightshoulder = v(-20, 0, 90),
			rightelbow = v(4, 0, 46),
			rightwrist = v(0, 0, -10),
			leftshoulder = v(-16, 0, -50),
			leftelbow = v(20, 0, 84),
			waist = v(4, -8, 6),
			neck = v(4, 6, -12),
			righthip = v(16, -12, 8),
			rightknee = v(-34),
			rightankle = v(-22),
		},
	},
}

Poses.ROWS = ROWS
Poses.BENDS = BENDS

local ready: { [Any]: Any } = {}
local function row(name: string): Any
	local source = ROWS[name] or ROWS.stand
	local out = ready[source]
	if out then
		return out
	end
	out = {
		source = source,
		tilt = source.tilt or 0,
		high = source.high or 0,
		ground = source.ground ~= false,
		quick = source.quick or 16,
		wings = source.wings or FOLDED,
	}
	local function both(joint: string, x: number, z: number?)
		out["left" .. joint], out["right" .. joint] = v(x, 0, -(z or 0)), v(x, 0, z or 0)
	end
	out.waist, out.neck = v(source.waist or 0), v(source.neck or 0)
	both("shoulder", source.arm[1], source.arm[2])
	both("elbow", source.elbow or 8)
	both("wrist", source.wrist or 0)
	both("hip", source.leg[1], source.leg[2] or 3)
	both("knee", -(source.knee or 0))
	both("ankle", source.foot or 0)
	for joint, turn in source.more or {} do
		out[joint] = turn
	end
	ready[source] = out
	return out
end

local WINGS = { "up", "sweep", "bend", "beat", "pace", "flat" }

function Poses.new(name: string?): Any
	local first = row(name or "stand")
	local self = setmetatable({
		name = name or "stand",
		face = first.source.face,
		angles = {},
		wings = table.clone(first.wings),
		tilt = 0,
		roll = 0,
		high = 0,
		time = 0,
		_row = first,
		_share = 1,
		_speed = {},
		_still = {},
		_add = {},
		_ground = if first.ground then 1 else 0,
	}, Poses)
	for _, joint in BENDS do
		self._still[joint], self._speed[joint] = first[joint], Vector3.zero
		self.angles[joint] = first[joint]
	end
	self._still.tilt, self._still.high = v(first.tilt), v(first.high)
	self._speed.tilt, self._speed.high = Vector3.zero, Vector3.zero
	self.tilt, self.high = first.tilt, first.high
	self:Step(0)
	return self
end

-- share: how much of it (0 = standing).
function Poses:Set(name: string, share: number?)
	if self.name == name and self._share == (share or 1) then
		return
	end
	if self.name ~= name then
		self._was, self._wasTime, self._fade = self._row, self.time, 1
		self.time = 0
	end
	self.name, self._share = name, share or 1
	self._row = row(name)
	self.face = self._row.source.face
end

function Poses:Step(dt: number)
	local now, share = self._row, self._share
	local stand = row("stand")
	self.time += dt
	local still, speed, add = self._still, self._speed, self._add
	table.clear(add)
	-- What never stands still: of this pose, and fading, of the one before.
	local function run(source: Any, t: number, much: number)
		if source.move and much > 0.01 then
			source.move(t, function(joint: string, x: number, y: number?, z: number?)
				add[joint] = (add[joint] or Vector3.zero) + v(x, y, z) * much
			end)
		end
	end
	local fade = self._fade or 0
	if fade > 0 then
		fade = max(0, fade - dt / 0.22)
		self._fade = fade
		self._wasTime += dt
		run(self._was.source, self._wasTime, fade)
	end
	run(now.source, self.time, (1 - fade) * share)
	local quick = now.quick
	local steps = max(1, math.ceil(dt * 60))
	local h = dt / steps
	local function spring(joint: string, goal: Vector3)
		local x, s = still[joint], speed[joint]
		for _ = 1, steps do
			s = (s + (goal - x) * (quick * quick * h)) / (1 + 2 * 0.62 * quick * h + quick * quick * h * h)
			x += s * h
		end
		still[joint], speed[joint] = x, s
	end
	for _, joint in BENDS do
		spring(joint, if share == 1 then now[joint] else stand[joint]:Lerp(now[joint], share))
		self.angles[joint] = still[joint] + (add[joint] or Vector3.zero)
	end
	spring("tilt", v(now.tilt * share))
	spring("high", v(now.high * share))
	local tilt = add.tilt or Vector3.zero
	self.tilt, self.roll = still.tilt.X + tilt.X, tilt.Z
	self.high = still.high.X + (if add.high then add.high.X else 0)
	local blend = 1 - exp(-dt * 7)
	self._ground += ((if now.ground then 1 else 1 - share) - self._ground) * (1 - exp(-dt * 12))
	for _, key in WINGS do
		self.wings[key] += (now.wings[key] - self.wings[key]) * blend
	end
end

local SOLES = { v(0, -0.35, -0.55), v(0, -0.35, 0.27) }
local out = {}

-- Feet or knees touch the ground of `feet`; with `high` she is so much above it.
function Poses:Root(feet: CFrame): CFrame
	local turn = CFrame.Angles(math.rad(self.tilt), 0, math.rad(self.roll))
	Figure.solve(turn, self.angles, out)
	local low = 0
	for _, side in { "left", "right" } do
		local ankle = out[Figure.INDEX[side .. "ankle"]]
		for _, sole in SOLES do
			low = min(low, (ankle * sole).Y)
		end
		low = min(low, out[Figure.INDEX[side .. "knee"]].Position.Y - 0.3)
	end
	local ground = self._ground
	local lift = -low * ground + Figure.FOOT * (1 - ground) + self.high
	return feet * CFrame.new(0, lift, 0) * turn
end

return Poses
