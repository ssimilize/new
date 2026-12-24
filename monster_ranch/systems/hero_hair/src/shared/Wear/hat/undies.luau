--!native
--[[
	Long Story: the biggest underpants of the world have a small brother. It is worn as everybody has worn one once: upside down, the
	waistband over the brow, and what are two holes for legs stand up like ears. Hearts (on their heads, of course), a patch from
	mending it once, and both pegs still on it. In the wind the legs flap; when something good happens they clap.
	For whoever puts right what Baron Most did to Toon Meadows (systems/story Kit/washing: toon/undies is the big one).
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Plush = require(Systems.HeroWear.Build.Plush)
local Clay = require(Systems.HeroWear.Build.Clay)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

-- Counted from the middle of the head, its right side: where a leg begins and where its hole is.
local HIP, END = V(0.44, 1.2, 0.08), V(1.14, 2.02, 0.12)
local WAY = (END - HIP).Unit
local WIDE = 0.5
local JOY = { star = 1, gift = 1.2, cheer = 1.4, love = 1, laugh = 1 }

local function leg(side: number): (any, any) -> CFrame
	return function(s, own)
		local fast = math.clamp((s.speed - 10) / 24, 0, 1)
		local joy = JOY[s.event]
		local clap = if joy and s.since < joy then 22 * abs(sin(s.since * 13)) else 0
		-- One is always a little later than the other.
		local quick = if side > 0 then 10 else 8.5
		local x =
			Act.spring(own, "x", math.clamp(s.air.Z * 1.1 + s.jolt.Z * 0.06, -20, 34), quick, 0.16, s.dt)
		local z = Act.spring(
			own,
			"z",
			math.clamp(s.jolt.Y * 0.07 + s.air.Y * 0.7, -26, 20) * side
				+ math.clamp(s.turn * 0.06 + s.jolt.X * 0.06, -16, 16)
				+ clap * side,
			quick,
			0.16,
			s.dt
		)
		return CFrame.Angles(
			rad(x + fast * 6 * sin(s.time * 17 + side)),
			0,
			rad(z + 2 * sin(s.time * 1.6 + side) + fast * 7 * sin(s.time * 14 + 2 * side))
		)
	end
end

return {
	id = "undies",
	slot = "hat",
	name = "Long Story",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut, F = w.far, w.Colour.mix, w.Cut, w.Field
		local cloth, red, blue, gold, green, dark = 0xFFF6E4, 0xFF5A66, 0x5CC6FF, 0xFFB52E, 0x86EC58, 0x8F2C48
		local act = Act.new(w, {
			{ "hat", V(0, 0.6, 0.06), Act.mass({ quick = 11, much = 0.3 }) },
			{ "right", HIP, leg(1), "hat" },
			{ "left", HIP * V(-1, 1, 1), leg(-1), "hat" },
		})
		Press(w, function(a, b, z)
			local r = sqrt(a * a + (z - 0.03) ^ 2)
			if b < 0.42 then
				return if b < 0.2 then -1 else 3 * (b - 0.42) - (1.1 - min(r, 1.1)) * 2
			end
			return max(r - 1.16 + 0.75 * max(0, b - 0.6) ^ 1.5, b - 1.3)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "matt"
			own.tones = { tint = Plush.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The seat over her head, and out of it two legs, cut off straight ──
		local seat = F.column({
			{ 0.3, 1.25, 1.24, 1.27, 0, 0.03 },
			{ 0.62, 1.27, 1.23, 1.28, 0, 0.04 },
			{ 0.95, 1.17, 1.05, 1.13, 0, 0.06 },
			{ 1.3, 0.86, 0.72, 0.82, 0, 0.1 },
		}, 0.14)
		local tube = F.rod(
			{ HIP.X, HIP.Y, HIP.Z },
			{ END.X + WAY.X, END.Y + WAY.Y, END.Z + WAY.Z },
			0.52,
			0.5
		)
		local function cut(x: number, y: number, z: number): number -- how far beyond the hole
			return (abs(x) - END.X) * WAY.X + (y - END.Y) * WAY.Y + (z - END.Z) * WAY.Z
		end
		local pants = w.Skin.over(function(x: number, y: number, z: number): number
			local one = max(tube(abs(x), y, z), cut(x, y, z))
			-- (Between the legs it is drawn in, as the big one is.)
			return F.smin(seat(x, y, z), one, 0.16)
		end, { -1.75, 0.2, -1.35, 1.75, 2.55, 1.42 }, if far then 0.4 else 0.3, { colour = cloth })
		Cut.split(pants, function(x, y, z)
			return if y < 1.2 then -1 else cut(x, y, z) + 0.035
		end, dark)
		if not far then
			-- The seams: over the middle, and round where a leg begins.
			local seam = mix(cloth, 0xC79A6A, 0.6)
			Cut.split(pants, function(x, y, z)
				return max(0.011 - abs(x), if y < 1.0 then -1 else 0.011 - abs(cut(x, y, z) + 0.78))
			end, seam)
			-- Hearts, upside down as everything here. { turn, height, how large, tilt } on the seat, then two on every leg.
			local hearts = {}
			for _, one in
				{
					{ 24, 0.82, 1.5, 8 },
					{ -27, 0.78, 1.7, -12 },
					{ 74, 0.8, 1.6, 10 },
					{ -80, 0.86, 1.4, -6 },
					{ 127, 0.8, 1.7, -8 },
					{ 180, 0.84, 1.9, 6 },
					{ -128, 0.8, 1.6, 12 },
				}
			do
				local a = rad(one[1])
				local out = V(sin(a), 0, -cos(a))
				table.insert(
					hearts,
					{ V(0, one[2], 0.05) + out * 1.2, V(cos(a), 0, sin(a)), V(0, 1, 0), one[3], one[4] }
				)
			end
			for _, one in { { 1, -1, 1.6 }, { -1, -1, 1.5 }, { 1, 1, 1.7 } } do
				local up = V(WAY.X * one[1], WAY.Y, WAY.Z)
				local at = HIP:Lerp(END, 0.6)
				local out = V(0, 0, one[2])
				table.insert(hearts, {
					V(at.X * one[1], at.Y, at.Z) + out * WIDE,
					up:Cross(out).Unit,
					up,
					one[3],
					0,
				})
			end
			Cut.split(pants, function(x, y, z)
				local best = -1
				for _, h in hearts do
					local d = V(x, y, z) - h[1]
					if d.Magnitude < 0.44 then
						local u, v = d:Dot(h[2]) / h[4], -d:Dot(h[3]) / h[4]
						local s, c = sin(rad(h[5])), cos(rad(h[5]))
						u, v = abs(u * c - v * s), u * s + v * c
						best = max(
							best,
							h[4]
								* max(
									0.066 - sqrt((u - 0.046) ^ 2 + (v - 0.035) ^ 2),
									min(0.105 - u + min(v, 0), 0.04 - v)
								)
						)
					end
				end
				return best
			end, red)
			-- The patch on the back of her left leg, twelve stitches round it.
			local up = V(-WAY.X, WAY.Y, WAY.Z)
			local mid, across = HIP:Lerp(END, 0.56) * V(-1, 1, 1) + V(0, 0, WIDE), up:Cross(V(0, 0, 1)).Unit
			local function on(x: number, y: number, z: number): (number, number)
				local d = V(x, y, z) - mid
				if d.Magnitude > 0.5 or z < mid.Z - 0.3 then
					return 9, 9
				end
				local u, v = d:Dot(across), d:Dot(up)
				return u * 0.97 + v * 0.22, v * 0.97 - u * 0.22
			end
			Cut.split(pants, function(x, y, z)
				local u, v = on(x, y, z)
				return 0.21 - max(abs(u), abs(v))
			end, gold)
			Cut.split(pants, function(x, y, z)
				local u, v = on(x, y, z)
				if u > 1 then
					return -1
				end
				local a, b = abs(u), abs(v)
				if a < b then
					a, b = b, a
				end
				local k = (b / 0.115 + 0.5) % 1 - 0.5
				return min(0.016 - abs(k) * 0.115, 0.05 - abs(a - 0.21), 0.2 - b)
			end, w.ink)
		end
		local function share(side: number): (number, number, number) -> number
			return function(x, y, z)
				if x * side < 0 then
					return 0
				end
				return Act.soft((cut(x, y, z) + 0.86) / 0.4) * Act.soft((x * side - 0.1) / 0.3)
			end
		end
		local right, left = act.with("right", share(1)), act.with("left", share(-1))
		local HEAD = w.M.head
		put(
			pants,
			"seat",
			if far
				then right -- (all of it is bound to her neck)
				else function(x: number, y: number, z: number, out: { number }): number
					return (if x > HEAD.X then right else left)(x, y, z, out)
				end
		)

		-- ── The waistband: elastic, gathered, a white line in it ──
		local band = w.Loft.make({
			{ 0.2, 1.22 },
			{ 0.17, 1.31 },
			{ 0.24, 1.37 },
			{ 0.32, 1.385 },
			{ 0.4, 1.385 },
			{ 0.52, 1.36 },
			{ 0.57, 1.29 },
			{ 0.55, 1.18 },
		}, {
			sides = if far then 12 else 24,
			crisp = 180,
			bottom = false,
			top = false,
			colour = function(row)
				return if row == 4 then 0xFFFFFF else blue
			end,
			wave = function(degrees, row)
				return if far or row == 1 or row == 8 then 1 else 1 + 0.016 * cos(rad(degrees * 12))
			end,
			lift = function(degrees)
				return -0.09 * cos(rad(degrees * 2)) + 0.05 * cos(rad(degrees)) - 0.02
			end,
		})
		put(w.Shape.new():Add(band, CFrame.new(0, 0, 0.03)), "band", act.hat)

		-- ── A red hem round each hole, and a peg that nobody took off ──
		for side = 1, -1, -2 do
			local bone = act[if side > 0 then "right" else "left"]
			local middle = END * V(side, 1, 1)
			local up = V(WAY.X * side, WAY.Y, WAY.Z)
			local a = up:Cross(V(0, 0, 1)).Unit
			local b = up:Cross(a).Unit
			local ring = {}
			local many = if far then 7 else 12
			for i = 1, many do
				local t = 2 * math.pi * i / many
				ring[i] = middle
					+ (a * cos(t) + b * sin(t)) * (WIDE + 0.01)
					+ up * (0.03 * sin(3 * t + side) - 0.01)
			end
			put(
				Clay.roll(w, ring, 0.085, {
					closed = true,
					colour = red,
					uneven = if far then 0 else 0.08,
					sides = if far then 4 else 6,
					seed = 3 + side,
				}),
				"hem",
				bone
			)
			-- (On the outer side of the hole, so that it stands off like an earring.)
			local place = CFrame.fromMatrix(
				middle - a * (WIDE * 0.62) * side + b * (WIDE * 0.72) * side + up * 0.06,
				b,
				up,
				b:Cross(up)
			) * CFrame.Angles(0, rad(38 * side), rad(-16 * side))
			local wood = if side > 0 then gold else green
			for _, half in { -1, 1 } do
				local prong = w.Loft.make({
					{ -0.26, 0.035, 0.06, 0.06 },
					{ -0.2, 0.055, 0.075, 0.075 },
					{ 0.04, 0.06, 0.08, 0.08 },
					{ 0.28, 0.05, 0.08, 0.08 },
					{ 0.32, 0.03, 0.06, 0.06 },
				}, { sides = if far then 4 else 6, crisp = 50, colour = wood })
				put(
					Small.move(
						w,
						prong,
						place * CFrame.new(0.062 * half, 0, 0) * CFrame.Angles(0, 0, rad(-7 * half))
					),
					"peg",
					bone,
					{ line = 0.026 }
				)
			end
			if not far then
				put(
					Small.move(
						w,
						Small.ring(w, 0.075, 0.022, 0xB9B4D6, { sides = 8, around = 4 }),
						place * CFrame.new(0, 0.02, 0) * CFrame.Angles(rad(90), 0, 0)
					),
					"spring",
					bone,
					{ line = 0.016, tones = false, finish = "satin" }
				)
			end
		end
	end,
}
