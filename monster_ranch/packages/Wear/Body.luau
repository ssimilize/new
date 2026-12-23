--!native
--!optimize 2
--[[
	Body: what is under the clothes, as fields (Field.luau) and as skin.

		Body.fields -> { torso, arm(side), leg(side), hand(side), foot(side), all }      in the space of the bind pose
		Body.limb   -> { arm, hand, leg, foot }                       of the right limb, hanging straight down from its joint
		Body.make(w, { suit = colour })                               puts the skin on, without what clothes cover
]]

local Field = require(script.Parent.Field)
local Figure = require(script.Parent.Figure)

type Any = any

local Body = {}
local M = Figure.M

local rod, egg, join, column, put = Field.rod, Field.egg, Field.join, Field.column, Field.put

local elbow, wrist = -M.upper, -M.upper - M.fore
local knee, ankle = -M.thigh, -M.thigh - M.shin

-- ─── The right limbs, hanging down ──────────────────────────────────────────────────

local arm = join(
	0.05,
	rod({ 0, 0, 0 }, { 0, elbow, 0 }, M.arm, M.arm * 0.93),
	rod({ 0, elbow, 0 }, { 0, wrist, 0 }, M.arm * 0.94, M.wrist)
)

-- A big soft hand, a little open, as in a drawn film: three round fingers and a thumb in front, the palm to the body.
local w = wrist
local function finger(z: number, out: number, long: number, r: number): Any
	return join(
		0.03,
		rod({ 0.012, w - 0.17, z * 0.86 }, { 0.006, w - 0.33 - long * 0.5, z }, r, r),
		rod({ 0.006, w - 0.33 - long * 0.5, z }, { -0.06, w - 0.41 - long, z * 0.95 + out }, r, r * 0.92)
	)
end
local hand = join(
	0.03,
	join(
		0.09,
		egg(0.0, w - 0.15, 0.005, 0.128, 0.19, 0.21),
		rod({ 0, w + 0.06, 0 }, { 0, w - 0.08, 0 }, M.wrist, 0.135)
	),
	-- The fingers lie side by side: one soft form with two notches, not three beads.
	join(
		0.03,
		finger(-0.132, -0.004, 0.0, 0.08),
		finger(0.004, 0.0, 0.03, 0.082),
		finger(0.138, 0.004, -0.008, 0.078)
	),
	join(
		0.03,
		rod({ -0.02, w - 0.06, -0.13 }, { -0.04, w - 0.17, -0.255 }, 0.088, 0.082),
		rod({ -0.04, w - 0.17, -0.255 }, { -0.06, w - 0.3, -0.285 }, 0.082, 0.074)
	)
)

local leg = join(
	0.06,
	rod({ 0, 0, 0 }, { 0, knee, 0.01 }, M.leg, M.leg * 0.85),
	rod({ 0, knee, 0.01 }, { 0, ankle, 0.02 }, M.leg * 0.86, M.ankle)
)

local a = ankle
local foot = Field.both(
	0.05,
	join(
		0.12,
		rod({ 0, a + 0.05, 0.02 }, { 0, a - 0.1, 0.03 }, M.ankle, M.ankle),
		egg(0, a - 0.2, 0.08, 0.2, 0.17, 0.22),
		egg(0.01, a - 0.23, -0.24, 0.24, 0.16, 0.3)
	),
	Field.plane(0, -1, 0, 0.35 - a - 0.01)
)

Body.limb = { arm = arm, hand = hand, leg = leg, foot = foot }

-- ─── All of it, in the bind pose ────────────────────────────────────────────────────

local trunk = column({
	{ 1.6, 0.4, 0.33, 0.36 },
	{ 1.78, 0.52, 0.37, 0.42 },
	{ 2.0, 0.46, 0.35, 0.37 },
	{ 2.16, 0.42, 0.33, 0.33 },
	{ 2.45, 0.46, 0.35, 0.33 },
	{ 2.68, 0.47, 0.34, 0.33 },
	{ 2.84, 0.38, 0.29, 0.29 },
	{ 2.98, 0.26, 0.24, 0.25 },
}, 0.16)
local torso = join(0.12, trunk, rod({ 0, 2.85, 0.02 }, { 0, 3.4, 0.03 }, M.neck, M.neck))

local sides = { [1] = {}, [-1] = {} }
for side, one in sides :: any do
	local word = if side > 0 then "right" else "left"
	local shoulder, hip = Figure.bind(word .. "shoulder"), Figure.bind(word .. "hip")
	one.arm = put(if side > 0 then arm else Field.flip(arm), shoulder)
	one.hand = put(if side > 0 then hand else Field.flip(hand), shoulder)
	one.leg = put(if side > 0 then leg else Field.flip(leg), hip)
	one.foot = put(if side > 0 then foot else Field.flip(foot), hip)
end

local function of(name: string): (number) -> Any
	return function(side)
		return (sides :: any)[side][name]
	end
end

Body.fields = {
	torso = torso,
	arm = of("arm"),
	leg = of("leg"),
	hand = of("hand"),
	foot = of("foot"),
	all = join(0.13, join(0.1, torso, sides[1].leg, sides[-1].leg), sides[1].arm, sides[-1].arm),
}

local CELL = 0.14

function Body.make(worker: Any, options: Any)
	options = options or {}
	local Skin = worker.Skin
	local skin = worker.colours.skin
	local covers = worker.covers
	local function keep(x: number, y: number, z: number): boolean
		for _, cover in covers do
			if cover(x, y, z) < -0.025 then
				return false
			end
		end
		return true
	end
	-- The head throws its shade on the neck.
	local function under(_: number, y: number, z: number): number
		return y - 2.98 - 0.1 * z
	end
	local reach = M.shoulder.X + (M.upper + M.fore) * 0.5736 + 0.35
	local body = Skin.over(
		Body.fields.all,
		{ -reach, 0.2, -0.6, reach, 3.45, 0.65 },
		CELL,
		{ colour = skin, keep = keep }
	)
	if options.suit then
		-- A plain one-piece: whoever wears nothing else is still dressed.
		worker.Cut.split(body, function(x, y, z)
			local neck = 2.86 - 0.12 * math.clamp(-z * 3, -1, 1) - y
			local leg = y - 1.52
			local sleeve = 0.66 - math.abs(x)
			return math.min(neck, leg, sleeve)
		end, options.suit)
	end
	worker:Put(body, { name = "body", finish = "skin", bind = "body", tones = { drawn = under } })
	if #body.f > 0 and not options.gloves then
		local palm = Skin.over(hand, { -0.25, w - 0.62, -0.46, 0.2, w + 0.12, 0.3 }, 0.066, { colour = skin })
		if options.glove then
			-- A glove without fingers is only paint.
			worker.Cut.split(palm, function(_, y, z)
				return y - w + 0.29 - 0.5 * math.max(0, -z - 0.2)
			end, options.glove)
		end
		worker:Put(palm, {
			name = "hand",
			on = "arm",
			finish = "skin",
			bind = "limb",
			line = 0.02,
			thin = 1.4,
			tones = false,
		})
	end
	if not options.shoes then
		local sole = Skin.over(foot, { -0.3, a - 0.4, -0.6, 0.32, a + 0.28, 0.4 }, 0.09, { colour = skin })
		worker:Put(sole, { name = "foot", on = "leg", finish = "skin", bind = "limb", tones = false })
	end
end

return Body
