--!native
--[[
	Moon: the moon as it stands on that day, and how it is drawn on cloth: half a circle and half an ellipse, a sleeping face that
	stays readable in every phase, because the part without light is still seen.

		Moon.phase(seconds) -> 0..1          seconds as os.time() counts them. 0 = new, 0.25 = first quarter (her right half shines),
		                                     0.5 = full, 0.75 = last quarter. Pure: every screen has the same moon.
		Moon.tonight() -> 0..1               the phase of now; Moon.clock (os.time) may be another clock for a picture or a spec
		Moon.lit(u, v, r, phase) -> studs    above 0 where the sun shines on a disc of radius r around 0, 0: a rule for Cut
		Moon.tints(w, ground) -> { light, dark, ring }     its colours on cloth of that colour, all from w.colours
		Moon.paint(w, shape, flat, { r, phase?, ground, ring? })     draws it: disc, light, soft spots, face, a thin silver ring
		                                     flat(x, y, z, a, b, c) -> u, v from its middle, seen from outside, or nil: not there

	A spec would say (days counted from the new moon of 6 January 2000, 18:14 UTC):
		phase(947182440) = 0; phase(947182440 + 29.530589 * 86400 / 2) = 0.5; phase of 24 December 2026, 01:28 UTC = 0.50 (full)
		lit(0.3, 0, 0.4, 0.25) > 0 > lit(-0.3, 0, 0.4, 0.25)
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Tint = require(script.Parent.Tint)

local Moon = {}

local sqrt, max, min, cos = math.sqrt, math.max, math.min, math.cos

local NEW, ROUND = 947182440, 29.530589 * 86400

Moon.clock = os.time

function Moon.phase(seconds: number): number
	return ((seconds - NEW) / ROUND) % 1
end

function Moon.tonight(): number
	return Moon.phase(Moon.clock())
end

function Moon.lit(u: number, v: number, r: number, phase: number): number
	local side = if phase < 0.5 then 1 else -1
	local k = cos(2 * math.pi * phase) -- 1 = new, 0 = half, -1 = full: how far the border bows to the lit side
	local high = sqrt(max(r * r - v * v, 0))
	local bow = k * v / max(high, 0.06)
	return min((u * side - k * high) / sqrt(1 + bow * bow), r - sqrt(u * u + v * v))
end

function Moon.tints(w: any, ground: number): any
	local c, mix = w.colours, w.Colour.mix
	return {
		light = Tint.seen(mix(c.accent, c.glow, 0.25), ground, 0.22),
		dark = Tint.seen(
			mix(ground, if Tint.bright(ground) > 0.5 then c.accent else 0xFFFFFF, 0.2),
			ground,
			0.1
		),
		ring = Tint.seen(c.metal, ground, 0.2),
	}
end

function Moon.paint(w: any, shape: any, flat: any, o: any)
	local Cut, mix = w.Cut, w.Colour.mix
	local r, phase = o.r, o.phase or Moon.tonight()
	local t = Moon.tints(w, o.ground)
	local function at(rule: any): any
		return function(x, y, z, a, b, c)
			local u, v = flat(x, y, z, a, b, c)
			if not u or u * u + v * v > (r + 0.3) ^ 2 then
				return -0.3
			end
			return rule(u, v)
		end
	end
	-- One colour in the light, another one beside it.
	local function two(light: number, dark: number): any
		return function(x, y, z, a, b, c)
			local u, v = flat(x, y, z, a, b, c)
			return if u and Moon.lit(u, v, r, phase) > 0 then light else dark
		end
	end
	if o.ring ~= false then
		local out = r + 0.045
		Cut.split(
			shape,
			at(function(u, v)
				return 0.016 - math.abs(sqrt(u * u + v * v) - out)
			end),
			t.ring
		)
	end
	Cut.split(
		shape,
		at(function(u, v)
			return r - sqrt(u * u + v * v)
		end),
		two(t.light, t.dark)
	)
	-- Soft spots, as everybody knows them from it.
	local k = r / 0.44
	Cut.split(
		shape,
		at(function(u, v)
			local best = -0.3
			for _, one in
				{
					{ -0.19, 0.26, 0.085 },
					{ 0.27, 0.19, 0.055 },
					{ 0.12, -0.31, 0.075 },
					{ -0.3, -0.19, 0.045 },
				}
			do
				best = max(best, one[3] * k - sqrt((u - one[1] * k) ^ 2 + (v - one[2] * k) ^ 2))
			end
			return min(best, r - 0.012 - sqrt(u * u + v * v))
		end),
		two(mix(t.light, Lay.tone(t.light), 0.6), mix(t.dark, t.light, 0.1))
	)
	-- The face sleeps.
	local rose = 0xF08A74
	Cut.split(
		shape,
		at(function(u, v)
			local a, b = (math.abs(u) - 0.262 * k) / 1.25, v + 0.075 * k
			return 0.05 * k - sqrt(a * a + b * b)
		end),
		two(mix(t.light, rose, 0.5), mix(t.dark, rose, 0.3))
	)
	local face = Cut.strokes({
		Lay.arc(-0.155 * k, 0.06 * k, 0.17 * k, 0.062 * k, 0.018 * k, 0.012 * k),
		Lay.arc(0.155 * k, 0.06 * k, 0.17 * k, 0.062 * k, 0.018 * k, 0.012 * k),
		Lay.arc(0, -0.085 * k, 0.12 * k, 0.05 * k, 0.016 * k, 0.011 * k),
	})
	Cut.split(
		shape,
		at(function(u, v)
			return face(u, v, 0)
		end),
		two(mix(t.light, w.ink, 0.82), mix(t.dark, t.light, 0.62))
	)
end

return Moon
