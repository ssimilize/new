--!native
--[[
	Any Moment Now: five leaves of the beanstalk as a hat, and on the curl above them hangs a drop of dew. It grows, it stretches, it is just
	about to fall, and thinks better of it. It has been doing that since Grandpa Bean was a small bean.
	Won from Grandpa Bean, the third champion of Toon Meadows (systems/folk Cast: bean), who wears the same one.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Leaf = require(Systems.HeroWings.Build.Leaf)
local Sweep = require(Systems.HeroWings.Build.Sweep)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp

local SET = CFrame.new(0.02, 1.02, 0.08) * CFrame.Angles(rad(6), 0, rad(-5))
local CURL = {
	V(0, 0.0, 0),
	V(0.03, 0.34, 0.02),
	V(0.16, 0.66, 0.02),
	V(0.46, 0.84, 0.0),
	V(0.74, 0.72, -0.03),
	V(0.78, 0.5, -0.05),
}
local TIP = CURL[#CURL]
local LEAVES = {
	-- degrees round (0 = front), how long, how wide, how far it hangs, which third moves it
	{ 20, 1.5, 0.98, 0.46, 1 },
	{ 93, 1.72, 1.04, 0.74, 2 },
	{ 163, 1.62, 1.06, 0.8, 3 },
	{ 236, 1.66, 1.0, 0.66, 1 },
	{ 306, 1.56, 0.96, 0.52, 2 },
}

local ACTS = { { "hat", SET.Position, Act.loose({ much = 0.8 }) } }
for g = 1, 3 do
	ACTS[g + 1] = {
		"leaf" .. g,
		SET.Position,
		function(s, own)
			-- They flap when she lands and lie back in the wind, each a little later than the one before.
			local up = Act.spring(own, "u" .. g, clamp(-s.jolt.Y * 0.0045, -0.07, 0.2), 9 - g, 0.16, s.dt)
			local tilt =
				Act.spring(own, "t" .. g, clamp(s.jolt.X * 0.07 - s.turn * 0.04, -9, 9), 9 - g, 0.18, s.dt)
			return CFrame.new(0, up, 0)
				* CFrame.Angles(rad(1.6 * sin(s.time * 1.5 + g * 2)), rad(tilt * 0.6), rad(tilt * 0.4))
		end,
		"hat",
	}
end
ACTS[5] = {
	"curl",
	SET.Position,
	function(s, own)
		local x = Act.spring(own, "x", clamp(s.jolt.X * 0.12 - s.turn * 0.08, -24, 24), 8, 0.12, s.dt)
		local z = Act.spring(own, "z", clamp(s.jolt.Z * 0.1 + s.air.Z * 0.5, -14, 26), 8, 0.12, s.dt)
		return CFrame.Angles(rad(z + 2 * sin(s.time * 1.1)), 0, rad(x + 3 * sin(s.time * 0.9)))
	end,
	"hat",
}
ACTS[6] = {
	"drop",
	SET * TIP,
	function(s, own)
		-- Nine seconds: it lets go very slowly, is a hand's breadth down, trembles, and is up again.
		local t = (s.time % 9) / 9
		local down = if t < 0.72
			then 0.2 * (t / 0.72) ^ 3
			elseif t < 0.8 then 0.2
			else 0.2 * (1 - Act.soft((t - 0.8) / 0.05))
		local fright = if t > 0.6 and t < 0.8 then 0.012 * sin(s.time * 60) else 0
		local bounce = Act.spring(own, "b", if t > 0.8 and t < 0.84 then 0.1 else 0, 16, 0.12, s.dt)
		local x = Act.spring(own, "dx", clamp(s.jolt.X * 0.2 - s.turn * 0.14, -40, 40), 7, 0.1, s.dt)
		local z = Act.spring(own, "dz", clamp(s.jolt.Z * 0.16 + s.air.Z * 0.9, -30, 46), 7, 0.1, s.dt)
		return CFrame.new(fright, bounce - down, 0) * CFrame.Angles(rad(z), 0, rad(x))
	end,
	"curl",
}

return {
	id = "neverfell",
	slot = "hat",
	name = "Any Moment Now",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local greens = { 0x4FA83A, 0x66BE4B, 0x57B242, 0x6FC754, 0x4FA83A }
		local pale, dark, stalk = 0xB9E68A, 0x2F7A34, 0x3D8A2E
		local dew, blue = 0xBDEBFF, 0x5AB9F2
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			return if r > 1.25 or p.Y < -0.7 then -1 else p.Y + 0.04 + 0.34 * (r / 1.1) ^ 2
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0), SET)
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.034, "matt"
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		for i, one in LEAVES do
			local a, long, wide, hang = rad(one[1]), one[2], one[3], one[4]
			local turn = CFrame.Angles(0, -a, 0)
			local colour = greens[i]
			local function half(u: number): number
				-- A bean leaf: broad soon, then a drawn-out point.
				return wide * 0.5 * max(sin(math.pi * u ^ 0.62), 0) ^ 0.8 * (1 - 0.18 * u)
			end
			local function at(u: number, v: number): Vector3
				local side = (v * 2 - 1)
				local x = side * half(clamp(u, 0.0001, 0.9999))
				local out = u * long
				-- Up a little, then down over her hair; the tip turns up again.
				local y = 0.1 * sin(u * 3) - hang * u * u + 0.2 * max(0, u - 0.8) ^ 2 * 25 * 0.3
				-- Folded along the middle, wavy at its edge.
				y += 0.13 * abs(side) * sin(math.pi * u) + 0.035 * abs(side) * sin(u * 15 + side * 2 + i)
				return turn * V(x, y + 0.012 * i, -out)
			end
			local leaf = Leaf.make({
				at = at,
				cells = if far then { 3, 2 } else { 7, 4 },
				thick = 0.045,
				crisp = 70,
				colour = colour,
			})
			local undo = turn:Inverse()
			if not far then
				Cut.split(leaf, function(x, y, z)
					-- The veins: one down the middle, five on each side that bend towards the tip.
					local p = undo * V(x, y, z)
					local u = -p.Z / long
					if u < 0.06 or u > 0.96 then
						return -1
					end
					local mid = 0.026 * (1 - 0.7 * u) - abs(p.X)
					local k = (u - abs(p.X) * 0.42) / 0.155
					local n = (k + 0.5) // 1
					local rib = if n < 1 or n > 5
						then -1
						else 0.011 * (1 - abs(p.X) / (half(u) + 0.02)) - abs(k - n) * 0.155 * long * 0.5
					return max(mid, rib)
				end, mix(colour, pale, 0.75))
				Cut.split(leaf, function(x, y, z)
					-- One half always lies in its own shade.
					local p = undo * V(x, y, z)
					return if p.X > 0 then min(p.X - 0.03, 0.2) else -1
				end, function(_, _, _, _, _, _, c)
					return if c == colour then mix(colour, dark, 0.34) else c
				end)
			end
			put(leaf, "leaf", act["leaf" .. one[5]], { tones = false })
		end
		-- Where they meet: a small green knob with a collar.
		put(
			w.Loft.make({ { -0.08, 0.2 }, { 0.05, 0.24 }, { 0.12, 0.2 }, { 0.17, 0.1 }, { 0.18, 0.02 } }, {
				sides = if far then 6 else 10,
				crisp = 80,
				bottom = false,
				top = false,
				colour = stalk,
				wave = function(degrees)
					return 1 + 0.12 * cos(rad(degrees * 5))
				end,
			}),
			"knob",
			act.hat
		)

		-- ── The curl, with a second one that never got anywhere ──
		put(
			Sweep.make({
				path = CURL,
				wide = { 0.075, 0.06, 0.05, 0.042, 0.034, 0.026 },
				sides = if far then 4 else 7,
				rings = if far then 5 else 14,
				ends = { 0, 1 },
				colour = stalk,
			}),
			"curl",
			act.curl
		)
		if not far then
			local small = {}
			for i = 0, 9 do
				local t = i / 9
				local a = rad(-90 + 560 * t)
				local r = 0.17 * (1 - 0.68 * t)
				small[i + 1] = V(-0.1 - 0.16 * min(t * 3, 1) + cos(a) * r, 0.36 + sin(a) * r, 0.06)
			end
			table.insert(small, 1, V(0, 0.06, 0.02))
			put(
				Sweep.make({
					path = small,
					wide = { 0.042, 0.034, 0.028, 0.022, 0.016 },
					sides = 5,
					rings = 22,
					ends = { 0, 1 },
					colour = mix(stalk, pale, 0.3),
				}),
				"tendril",
				act.curl,
				{ line = 0.024 }
			)
		end

		-- ── The drop ──
		local R = 0.2
		local drop = w.Loft.make({
			{ -R * 2.35, 0.012 },
			{ -R * 2.3, R * 0.45 },
			{ -R * 2.0, R * 0.84 },
			{ -R * 1.5, R },
			{ -R * 0.95, R * 0.8 },
			{ -R * 0.45, R * 0.36 },
			{ 0, 0.03 },
		}, { sides = if far then 6 else 14, crisp = 180, colour = dew, bottom = false, top = false })
		if not far then
			Cut.split(drop, function(x, y, z)
				-- It carries the sky below and the light above, as every drop does: upside down.
				return -R * 1.75 - y + 0.25 * x - 0.0 * z
			end, blue)
			Cut.split(drop, function(x, y, z)
				local d = 0.055 - sqrt((x + 0.085) ^ 2 + ((y + R * 1.1) * 0.62) ^ 2)
				local e = 0.024 - sqrt((x + 0.03) ^ 2 + (y + R * 1.72) ^ 2)
				return if z > 0
					then max(0.05 - sqrt((x - 0.085) ^ 2 + ((y + R * 1.1) * 0.62) ^ 2), -1)
					else max(d, e)
			end, 0xFFFFFF)
		end
		put(
			Small.move(w, drop, CFrame.new(TIP)),
			"drop",
			act.drop,
			{ finish = "satin", tones = false, line = 0.03 }
		)
	end,
}
