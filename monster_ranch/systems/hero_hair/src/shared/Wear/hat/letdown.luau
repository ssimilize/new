--!native
--[[
	The Let-Down: a crown blown up out of golden foil. One of its five points has a puncture: it hangs over the ring, wrinkled, with a
	plaster on it. When she lands it gets up for a moment, as proud as the others, and sinks again. Page: design/hero/lands/foil.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Clay = require(Systems.HeroWear.Build.Clay)
local Foil = require(Systems.HeroWear.Build.Foil)
local V = Vector3.new
local rad, sin, cos, sqrt, max = math.rad, math.sin, math.cos, math.sqrt, math.max

local SET = CFrame.new(0.08, 1.2, 0.02) * CFrame.Angles(rad(5), 0, 0) * CFrame.Angles(0, 0, rad(-9))
local R, THICK = 0.6, 0.17
local LIMP = 3 -- the one with the puncture: behind, at her right, where one sees it
local function turn(i: number): number
	return -36 + 72 * (i - 1)
end
-- A frame at the foot of a point: +Y up, -Z out of the crown.
local function foot(i: number): CFrame
	return CFrame.Angles(0, rad(-turn(i)), 0) * CFrame.new(0, 0.1, -R)
end

local ACTS = {
	{ "hat", V(0.08, 1.1, 0.02), Act.loose({ much = 0.8 }) },
	{
		"limp",
		SET * foot(LIMP).Position,
		function(s: any, own: any): CFrame
			-- 0 = it hangs, 1 = it stands. A gust and a landing blow it up; the air is out again soon.
			local up = if s.event == "land" and s.since < 1.6 then sin(s.since / 1.6 * math.pi) ^ 0.6 else 0
			up = max(up, math.clamp((s.speed - 16) / 20, 0, 0.5), s.flat * 0.6)
			local k = Act.spring(own, "k", up, 7, 0.24, s.dt)
			local shake = 3 * sin(s.time * 1.9) + math.clamp(s.jolt.Y * 0.03, -10, 10)
			local axis = SET:VectorToWorldSpace(foot(LIMP).RightVector)
			return CFrame.fromAxisAngle(axis, rad(118 * k + shake))
		end,
		"hat",
	},
}

return {
	id = "letdown",
	slot = "hat",
	name = "The Let-Down",
	set = "dontletgo",
	tier = 4,
	channels = { "second", "main", "metal", "glow" },
	make = function(w)
		local act = Act.new(w, ACTS)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local gold = c.second
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			-- (It clears only the ring it sits on: whatever stands up beside it, a pigtail or an ear, stays as it is. Any wider, and a pigtail
			-- hung on the crown with three corners and was drawn out into a plank in flight.)
			if p.Y < -0.1 or r > R + THICK + 0.05 then
				return -1
			end
			return max(r - 0.72, p.Y - 0.9)
		end, true)
		local function put(shape: any, name: string, at: CFrame, bind: any, line: number)
			local place = SET * at
			local own = Small.at(w, place.Position, place.Rotation)
			own.name, own.far, own.bind, own.line = name, true, bind, line
			own.thin, own.tones = false, false
			w:Put(shape, own)
		end
		-- ── The ring ──
		local ring, n = {}, if far then 10 else 24
		for i = 0, n - 1 do
			local a = 2 * math.pi * i / n
			ring[i + 1] = V(sin(a) * R, 0, -cos(a) * R)
		end
		local band = Clay.roll(w, ring, THICK, { closed = true, colour = gold, uneven = 0, sides = 9 })
		Foil.mirror(w, band, gold, {
			calm = 0.3,
			reach = 0.07,
			step = 0.11,
			seam = 0.018,
			-- (Welded along its waist.)
			weld = function(x: number, y: number, z: number): (number, number)
				return if x * x + z * z > R * R then math.abs(y) else 1, math.atan2(x, -z) * 0.6
			end,
		})
		put(band, "ring", CFrame.identity, act.hat, 0.034)

		-- ── Four that stand, each with a red bead of air on top ──
		for i = 1, 5 do
			if i == LIMP then
				continue
			end
			local point = w.Loft.make({
				{ -0.02, 0.16, 0.13 },
				{ 0.1, 0.23, 0.165 },
				{ 0.24, 0.225, 0.16 },
				{ 0.4, 0.145, 0.11 },
				{ 0.53, 0.06, 0.055 },
				{ 0.58, 0.02, 0.02 },
			}, { sides = if far then 6 else 12, crisp = 180, colour = gold, bottom = false, top = true })
			Foil.mirror(w, point, gold, {
				turn = i * 40,
				reach = 0.07,
				step = 0.09,
				seam = 0.014,
				weld = function(x: number, _: number, z: number): (number, number)
					return math.abs(z) + (if x == 0 then 1 else 0), x
				end,
			})
			local at = foot(i) * CFrame.Angles(rad(-10), 0, 0)
			put(point, "point", at, act.hat, 0.03)
			put(
				Small.bead(w, 0.095, c.main, { sides = 8, rows = 5 }),
				"bead",
				at * CFrame.new(0, 0.63, 0),
				act.hat,
				0.026
			)
		end

		-- ── And the one that hangs ──
		local at = foot(LIMP)
		local path = {
			V(0, 0.04, 0.0),
			V(0, 0.2, -0.06),
			V(0.01, 0.24, -0.22),
			V(0.02, 0.1, -0.34),
			V(0.0, -0.12, -0.37),
			V(-0.02, -0.34, -0.33),
		}
		local WIDE = { 0.15, 0.17, 0.15, 0.15, 0.11, 0.05 }
		local places = w.Lock.along(w.Lock.soft(path, 5), if far then 5 else 11)
		local limp = Clay.roll(w, places, function(t: number): number
			local k = t * (#WIDE - 1)
			local i = math.min(math.floor(k), #WIDE - 2)
			return WIDE[i + 1] + (WIDE[i + 2] - WIDE[i + 1]) * (k - i)
		end, { colour = gold, uneven = 0.05, sides = 8, ends = 0.8 })
		Foil.mirror(w, limp, gold, {
			seam = 0,
			reach = 0.2,
			step = 0.07,
			-- (Wrinkled all over: the air is out.)
			weld = function(x: number, y: number, z: number): (number, number)
				return 0.05, y * 0.9 + x * 0.6 + z * 0.3
			end,
		})
		put(limp, "limp", at, act.limp, 0.03)
		if not far then
			local pad = mix(c.glow, c.main, 0.22)
			for _, tilt in { 42, -42 } do
				local strip = w.Loft.make({
					{ -0.13, 0.04, 0.02 },
					{ -0.11, 0.05, 0.028 },
					{ 0.11, 0.05, 0.028 },
					{ 0.13, 0.04, 0.02 },
				}, { sides = 8, crisp = 40, colour = pad })
				w.Cut.split(strip, function(_, y)
					return 0.042 - math.abs(y)
				end, mix(pad, 0xFFFFFF, 0.6))
				put(
					strip,
					"plaster",
					at * CFrame.new(0.01, 0.0, -0.5) * CFrame.Angles(rad(4), 0, rad(tilt)),
					act.limp,
					0.02
				)
			end
			put(
				Small.bead(w, 0.085, c.main, { sides = 8, rows = 4 }),
				"bead",
				at * CFrame.new(-0.02, -0.42, -0.32),
				act.limp,
				0.026
			)
		end
	end,
}
