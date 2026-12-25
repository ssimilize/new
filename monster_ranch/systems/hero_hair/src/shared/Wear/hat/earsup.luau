--!native
--[[
	Ears Up: the hat of a baker on the Moon. Its dough is still rising, with craters where bubbles have burst, and out of it have grown two
	hare's ears. They lie. Once in a while both shoot up, the left one a blink later, and for a moment she knows something.
	For whoever beats Master Crust, who changes his mind as soon as his ears are up. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Plush = require(Systems.HeroWear.Build.Plush)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, max, min, sqrt, noise =
	math.rad, math.sin, math.cos, math.max, math.min, math.sqrt, math.noise

local SET = CFrame.new(0.05, 0.76, 0.1) * CFrame.Angles(rad(5), 0, rad(-5))
local ROOT = V(0.44, 1.2, 0.02) -- where the right ear grows out of the dough: so high that it lies on it, not in it
local LONG, KNEE = 1.72, 0.74 -- an ear, and where it bends
local JOY = { star = 1.6, gift = 1.6, cheer = 1.8, love = 1.2, use = 1, laugh = 1 }

local function ear(side: number, tip: boolean): (any, any) -> CFrame
	return function(s, own)
		-- Every seven seconds, for one and a bit.
		local t = s.time % 7.3 - (if side > 0 then 4 else 4.09)
		local up = if t > 0 and t < 1.35 then 1 else 0
		local joy = JOY[s.event]
		if joy and s.since < joy and s.since > (if side > 0 then 0 else 0.09) then
			up = 1
		end
		-- In the wind of flying they stream back.
		local fast = math.clamp((s.speed - 12) / 20, 0, 1)
		local x = 62 * fast * (1 - 0.5 * up) + math.clamp(s.air.Z * 0.8 + s.jolt.Z * 0.05, -14, 22)
		local z = if tip then -(1 - up) * (56 - 40 * fast) else -(1 - up) * (72 - 30 * fast) - 9 * up
		z += math.clamp(s.jolt.Y * 0.06 + s.air.Y * 0.4, -16, 14)
		local quick = (if tip then 13 else 17) + 7 * up
		x = Act.spring(own, "x", if tip then x * 0.35 else x, quick, 0.22, s.dt)
		z = Act.spring(own, "z", z, quick, 0.24, s.dt)
		return CFrame.Angles(rad(x + fast * 4 * sin(s.time * 15 + side)), 0, rad(z * side))
	end
end

-- The dough breathes: it comes up slowly, and sinks a little when somebody lands.
local function rise(s: any, own: any): CFrame
	local place = Act.loose({ much = 1.1 })(s, own)
	local y = Act.spring(own, "dough", math.clamp(-math.abs(s.jolt.Y) * 0.0016, -0.14, 0), 9, 0.2, s.dt)
	return place * CFrame.new(0, y + 0.02 * sin(s.time * 0.9), 0)
end

-- Where a bubble has burst: { turn, how high, size }
local CRATERS = {
	{ 26, 34, 0.24 },
	{ -38, 12, 0.17 },
	{ -12, 58, 0.14 },
	{ 78, 14, 0.2 },
	{ 118, 44, 0.16 },
	{ 158, 16, 0.26 },
	{ 186, 52, 0.15 },
	{ 212, 8, 0.15 },
	{ -96, 30, 0.23 },
	{ -124, 62, 0.13 },
}

return {
	id = "earsup",
	slot = "hat",
	name = "Ears Up",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut, F = w.far, w.Colour.mix, w.Cut, w.Field
		local dough, toast, brown, night, star, pink =
			0xFFF3DC, 0xF5BE68, 0xD98A3C, 0x2B2A73, 0xFFE58A, 0xFFA9A0
		local mirror = V(-1, 1, 1)
		local act = Act.new(w, {
			{ "hat", SET.Position, Act.loose({ much = 0.8 }) },
			{ "dough", SET * V(0, 0.3, 0), rise, "hat" },
			{ "right", SET * ROOT, ear(1, false), "dough" },
			{ "left", SET * (ROOT * mirror), ear(-1, false), "dough" },
			{ "tipright", SET * (ROOT + V(0, KNEE, 0)), ear(1, true), "right" },
			{ "tipleft", SET * (ROOT * mirror + V(0, KNEE, 0)), ear(-1, true), "left" },
		})
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.2 then -1 else 3 * p.Y - (0.95 - min(r, 0.95)) * 2
			end
			return max(r - 0.94, p.Y - 1.05)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0), SET)
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "matt"
			own.tones = { tint = Plush.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The dough: one heavy lump that hangs over the band, a second one on top, squashed to her left ──
		local form = F.join(
			0.2,
			F.egg(0, 0.66, 0.02, 1.2, 0.42, 1.16),
			F.egg(0.62, 0.62, -0.3, 0.6, 0.4, 0.62),
			F.egg(-0.66, 0.56, 0.24, 0.62, 0.42, 0.66),
			F.egg(-0.1, 0.98, 0.05, 0.8, 0.34, 0.76)
		)
		local pits = {}
		for i, one in CRATERS do
			local a, b = rad(one[1]), rad(one[2])
			local out = V(sin(a) * cos(b), sin(b), -cos(a) * cos(b))
			-- On the dough itself: a way out from its middle until it ends.
			local from, long = V(0, 0.68, 0.02), 0.2
			while
				long < 2 and form(from.X + out.X * long, from.Y + out.Y * long, from.Z + out.Z * long) < 0
			do
				long += 0.03
			end
			pits[i] = { from + out * long, one[3] }
		end
		local lump = w.Skin.over(function(x: number, y: number, z: number): number
			local d = form(x, y, z)
			if far then
				return d
			end
			for _, pit in pits do
				local e = (V(x, y, z) - pit[1]).Magnitude / pit[2]
				if e < 1.4 then
					d += pit[2] * (if e < 1 then 0.32 * (1 - e * e) else -0.2 * sin((e - 1) / 0.4 * math.pi))
				end
			end
			return d
		end, { -1.45, 0.12, -1.4, 1.45, 1.5, 1.4 }, if far then 0.42 else 0.215, { colour = dough })
		if not far then
			-- Baked first where it is highest, unevenly.
			Cut.split(lump, function(x, y, z)
				return 0.8 * (y - 1.12 + 0.5 * noise(x * 1.9 + 3, y, z * 1.9)) + 0.02
			end, toast)
			-- In the hard light of one lamp: a dark side, and across from it a bright rim.
			Cut.split(lump, function(x, y, z)
				local best = -1
				for _, pit in pits do
					local d = V(x, y, z) - pit[1]
					if d.Magnitude < pit[2] * 1.2 then
						best = max(best, pit[2] * 0.94 - (d - V(-0.24, -0.16, 0.1) * pit[2]).Magnitude * 1.05)
					end
				end
				return best
			end, brown)
		end
		put(lump, "dough", act.dough)

		-- ── The band: a strip of night, with stars cut out of biscuit ──
		local band = w.Loft.make({
			{ -0.06, 0.92 },
			{ -0.06, 1.02 },
			{ 0.02, 1.06 },
			{ 0.32, 1.06 },
			{ 0.4, 1.0 },
			{ 0.44, 0.9 },
		}, {
			sides = if far then 12 else 24,
			crisp = 60,
			bottom = false,
			top = false,
			colour = night,
			lift = function(degrees, row)
				return if row > 3 then 0 else 0.03 * cos(rad(degrees * 2))
			end,
		})
		if not far then
			Cut.split(band, function(x, y, z)
				if sqrt(x * x + z * z) < 1 then
					return -1
				end
				local turn = math.atan2(x, -z) / (2 * math.pi) * 10 + 0.5
				local n = math.floor(turn)
				local u, v = (turn - n - 0.5) * 0.66, y - 0.17 - 0.03 * sin(n * 2.4)
				-- Five points, each star turned a little.
				local a, r = math.atan2(u, v) + n, sqrt(u * u + v * v)
				local k = math.abs((a / (2 * math.pi) * 5) % 1 - 0.5) * 2
				return 0.062 + 0.056 * k - r
			end, star)
			Cut.split(band, function(x, y, z)
				return if sqrt(x * x + z * z) < 1 then -1 else 0.034 - y
			end, toast)
		end
		put(band, "band", act.hat)

		-- ── The ears ──
		for side = 1, -1, -2 do
			local word = if side > 0 then "right" else "left"
			local root, at = act[word], V(ROOT.X * side, ROOT.Y, ROOT.Z)
			local one = w.Loft.make({
				{ -0.2, 0.15, 0.13 },
				{ 0.05, 0.16, 0.13 },
				{ 0.35, 0.235, 0.12 },
				{ KNEE, 0.285, 0.115 },
				{ 1.18, 0.25, 0.105 },
				{ 1.52, 0.15, 0.085 },
				{ LONG, 0.02, 0.02 },
			}, { sides = if far then 6 else 12, crisp = 180, bottom = false, colour = dough })
			-- Inside warm; the end has been in the oven a minute too long.
			Cut.split(one, function(x, y, z)
				return if z > -0.02 or y < 0.1
					then -1
					else 0.62 * (0.27 - 0.2 * max(0, (y - 0.8) / 0.8) ^ 2 - 0.12 * max(0, 1 - y / 0.5))
						- math.abs(x)
			end, pink)
			Cut.split(one, function(x, y)
				return y - 1.28 - 0.05 * sin(x * 16 + side)
			end, toast)
			if not far then
				Cut.split(one, function(x, y)
					return y - 1.54 - 0.03 * sin(x * 18)
				end, mix(brown, toast, 0.35))
			end
			local bind = root
			if not far then
				local tip = act["tip" .. word]
				local knee = (w.M.head + SET * (at + V(0, KNEE, 0))).Y
				bind = w.Bind.mix(root, tip, function(_, y)
					return Act.soft((y - knee + 0.24) / 0.48)
				end)
			end
			put(
				Small.move(w, one, CFrame.new(at) * CFrame.Angles(0, rad(-14 * side), 0)),
				"ear",
				bind,
				{ line = 0.032 }
			)
		end
	end,
}
