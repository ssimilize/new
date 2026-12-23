--!native
--[[
	Flame: a drop of fire, round below and with a tip that leans. A light core lies in a shell of deeper fire: of the shell
	only the far side is there (as with ink), so from every side one sees the core with an even rim around it, broad at the
	tip, as one draws it.

		Flame.put(w, { at = Vector3 (its middle, a third up), high, wide, lean = studs its tip goes aside, turn = degrees,
		               rim, middle, core = colours, seed,
		               full = true: the light fills the drop below, only the tip is deep }, options of w:Put)
]]
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)

type Any = any

local Flame = {}

-- Half width by height, both as shares: a drop.
local FORM = {
	{ 0, 0.1 },
	{ 0.03, 0.44 },
	{ 0.09, 0.72 },
	{ 0.18, 0.93 },
	{ 0.29, 1 },
	{ 0.41, 0.93 },
	{ 0.53, 0.74 },
	{ 0.65, 0.51 },
	{ 0.77, 0.31 },
	{ 0.88, 0.15 },
	{ 0.96, 0.05 },
	{ 1, 0.004 },
}

local FEW = { FORM[1], FORM[3], FORM[4], FORM[5], FORM[6], FORM[8], FORM[10], FORM[12] }

function Flame.put(w: Any, o: Any, options: Any)
	local at: Vector3, high, half = o.at, o.high, o.wide / 2
	local turn, lean = math.rad(o.turn or 0), o.lean or high * 0.12
	local cx, cz = math.cos(turn), math.sin(turn)
	local seed = o.seed or 0
	local base = at.Y - high * 0.33
	-- The middle of the drop at a height: it swings one way and ends in the other.
	local function aside(share: number): number
		local s = math.clamp(share - 0.25, 0, 1) / 0.75
		return lean * (1.25 * s * s - 0.5 * math.sin(s * math.pi) * (1 - s))
	end
	-- One drop within the other: from, to = shares of the height it fills; wide = share of the width; grow = studs more.
	local function drop(
		from: number,
		to: number,
		wide: number,
		grow: number,
		colour: number,
		few: boolean?
	): Any
		local rows = {}
		for i, one in if few then FEW else FORM do
			local share = from + one[1] * (to - from)
			local a, r = aside(share), one[2] * half * wide + grow * (if one[1] >= 1 then 0.2 else 1)
			local y = base
				+ share * high
				+ grow * (if one[1] <= 0 then -1 elseif one[1] >= 1 then 2.2 else 2 * one[1] - 1)
			rows[i] = { y, r, r, r, at.X + a * cx, at.Z + a * cz }
		end
		return w.Loft.make(
			rows,
			{ sides = if w.far then 8 elseif few then 10 else 13, crisp = 80, colour = colour }
		)
	end
	local function licks(level: number, tall: number, many: number, off: number): any
		return function(x: number, y: number, z: number): number
			local share = (y - base) / high
			local a = aside(share)
			local round = math.atan2(z - at.Z - a * cz, x - at.X - a * cx)
			local lick = math.abs(math.sin(round * many / 2 + off + seed))
			return (share - level - tall * (0.5 - lick)) * high
		end
	end
	local function put(shape: Any, more: Any)
		local new = table.clone(options)
		for key, value in more do
			new[key] = value
		end
		new.far = true
		w:Put(shape, new)
	end
	-- The shell is seen from inside only; the ink around it is that of the whole drop.
	local shell = drop(0, 1, 1, 0, o.rim)
	w.Cut.split(shell, licks(0.68, 0.14, 4, 2), o.edge or Shape.Colour.mix(o.rim, 0xE2541B, 0.45))
	shell:Flip()
	shell._hull = function(line: number): Any
		return drop(0, 1, 1, line, 0)
	end
	put(shell, {})
	if w.far then
		-- Small things lose their ink from afar, and without it a flame is only a crumb.
		local ink = drop(0, 1, 1, 0.045, w.ink or 0x241A3A, true)
		ink:Flip()
		put(ink, { finish = "ink", line = false })
	end
	local inner = if o.full
		then drop(0.03, 0.74, 0.9, 0, o.middle, true)
		else drop(0.05, 0.76, 0.8, 0, o.middle, true)
	inner:Flip()
	put(inner, { line = false })
	put(
		if o.full then drop(0.05, 0.5, 0.76, 0, o.core, true) else drop(0.09, 0.56, 0.58, 0, o.core, true),
		{ line = false }
	)
end

return Flame
