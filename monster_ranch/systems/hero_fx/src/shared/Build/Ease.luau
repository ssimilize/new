--!strict
--[[
	Ease: how drawn things move. t is seconds or a share from 0 to 1; everything is a plain number.

		Ease.at(t, from, to) -> 0..1        the share of the way between two moments
		Ease.soft(s) Ease.out(s) Ease.into(s)      s from 0 to 1: slow at both ends, slow at the end, slow at the start
		Ease.pop(t, quick?) -> 0..1.2       from nothing, a little too large, then right; t in seconds since it came
		Ease.hop(s) -> 0..1..0              the height of a jump
		Ease.squash(t, much?) -> wide, tall        what a soft thing does when it has landed t seconds ago
		Ease.bump(t, from, to, edge) -> 0..1..0    there between two moments, with soft edges
		Ease.wave(t, pace, late?) -> -1..1
]]

local Ease = {}

local sin, cos, exp, clamp, pi = math.sin, math.cos, math.exp, math.clamp, math.pi

function Ease.at(t: number, from: number, to: number): number
	return clamp((t - from) / (to - from), 0, 1)
end

function Ease.soft(s: number): number
	return s * s * (3 - 2 * s)
end

function Ease.out(s: number): number
	return 1 - (1 - s) * (1 - s) * (1 - s)
end

function Ease.into(s: number): number
	return s * s * s
end

function Ease.pop(t: number, quick: number?): number
	if t <= 0 then
		return 0
	end
	local q = t * (quick or 1)
	return 1 - exp(-q * 11) * cos(q * 15) * (1 - math.min(1, q * 0.4))
end

function Ease.hop(s: number): number
	return if s <= 0 or s >= 1 then 0 else 4 * s * (1 - s)
end

function Ease.squash(t: number, much: number?): (number, number)
	if t < 0 then
		return 1, 1
	end
	local s = (much or 0.35) * exp(-t * 9) * cos(t * 22)
	return 1 + s * 0.6, 1 - s
end

function Ease.bump(t: number, from: number, to: number, edge: number): number
	return clamp((t - from) / edge, 0, 1) * clamp((to - t) / edge, 0, 1)
end

function Ease.wave(t: number, pace: number, late: number?): number
	return sin((t * pace + (late or 0)) * 2 * pi)
end

return Ease
