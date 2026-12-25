--!native
--[[
	Nothing to See Here: the helmet of a constable in black satin, far too tall, with a silver star before and behind; and because it belongs
	to a hound, two long sad flaps hang from it. When it is on duty they march: left, right, left, stop.
	For whoever beats Constable Jowl, who marches in threes. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Film = require(Systems.HeroWear.Build.Film)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

local ROOT = V(1.33, 0.6, 0.12) -- where the right flap is buttoned on
local JOY = { star = 2, gift = 2, cheer = 2.2, love = 2, laugh = 2, launch = 1.4 }
local STEP = 0.36

local function flap(side: number, tip: boolean): (any, any) -> CFrame
	return function(s, own)
		local joy = JOY[s.event]
		local t = if joy and s.since < joy then s.since else s.time % 5.8 - 3.2
		-- Left, right, left, stop.
		local out = 0
		local n = math.floor(t / STEP)
		if t >= 0 and n < 3 and (n % 2 == 0) == (side < 0) then
			out = sin(math.pi * (t / STEP - n)) * 44
		end
		if tip then
			out *= 0.55
		end
		local z = out
			+ math.clamp(s.jolt.Y * 0.09 + s.air.Y * 0.8, -20, 46)
			+ math.clamp((s.jolt.X * 0.05 - s.turn * 0.05) * side, -8, 18)
		local x = math.clamp(s.air.Z * 1.6 + s.jolt.Z * 0.07, -18, 58)
		local quick = if tip then 12 else 19
		z = Act.spring(own, "z", max(z, -4), quick, 0.3, s.dt)
		x = Act.spring(own, "x", x, quick * 0.6, 0.2, s.dt)
		return CFrame.Angles(
			rad(-Film.held(own, "x" .. side .. tostring(tip), x, s)),
			0,
			rad(Film.held(own, "z" .. side .. tostring(tip), z, s) * side)
		)
	end
end

return {
	id = "movealong",
	slot = "hat",
	name = "Nothing to See Here",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local black, grey, silver, white, dark = 0x31313F, 0x8F8FA4, 0xD9DBE6, 0xFAF8F0, 0x17171F
		local mirror = V(-1, 1, 1)
		local act = Act.new(w, {
			{ "hat", V(0, 0.5, 0.05), Act.loose({ much = 1 }) },
			{ "right", ROOT, flap(1, false), "hat" },
			{ "left", ROOT * mirror, flap(-1, false), "hat" },
			{ "tipright", ROOT + V(0.08, -0.55, 0), flap(1, true), "right" },
			{ "tipleft", (ROOT + V(0.08, -0.55, 0)) * mirror, flap(-1, true), "left" },
		})
		Press(w, function(a, b, z)
			local r = sqrt(a * a + (z - 0.04) ^ 2)
			if b < 0.44 then
				return if b < 0.22 then -1 else 3 * (b - 0.44) - (1.1 - min(r, 1.1)) * 2
			end
			return max(r - 1.13 + 0.45 * max(0, b - 0.8) ^ 1.5, b - 1.7)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "satin"
			own.tones = { tint = Film.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The helmet ──
		local dome = w.Loft.make({
			{ 0.36, 1.14 },
			{ 0.26, 1.36, 1.5, 1.42 },
			{ 0.27, 1.42, 1.58, 1.5 },
			{ 0.33, 1.38, 1.52, 1.44 },
			{ 0.46, 1.23 },
			{ 0.62, 1.22 },
			{ 0.95, 1.19 },
			{ 1.3, 1.07 },
			{ 1.62, 0.84 },
			{ 1.84, 0.52 },
			{ 1.93, 0.2 },
			{ 1.94, 0.02 },
		}, {
			sides = if far then 12 else 26,
			crisp = 60,
			bottom = false,
			top = false,
			colour = black,
			lift = function(degrees, row)
				return if row > 4 then 0 else 0.07 * cos(rad(degrees)) - 0.05 * cos(rad(degrees * 2))
			end,
		})
		Cut.split(dome, function(x, y, z)
			return if sqrt(x * x + z * z) > 1.29 then -1 else 0.075 - abs(y - 0.56)
		end, silver)
		if not far then
			-- Satin under one lamp: a white streak down each side, a grey one beside it.
			for _, one in { { 0.13, grey, 0.085 }, { 0, white, 0.045 } } do
				Cut.split(dome, function(x, y, z)
					if y < 0.68 or y > 1.7 then
						return -1
					end
					local best = -1
					for _, at in { -52, 48, 128, 236 } do
						local off = (math.deg(math.atan2(x, -z)) - at + 180) % 360 - 180
						best = max(
							best,
							one[3] * sin((y - 0.68) / 1.02 * math.pi) ^ 0.5 - abs(rad(off) * 1.1 - one[1])
						)
					end
					return best
				end, one[2])
			end
			-- The seam from ear to ear over the crown.
			Cut.split(dome, function(_, y, z)
				return if y < 0.66 then -1 else 0.014 - abs(z)
			end, dark)
		end
		put(w.Shape.new():Add(dome, CFrame.new(0, 0, 0.04)), "helmet", act.hat)
		put(
			w.Shape.new():Add(
				w.Loft.make({
					{ 1.9, 0.22 },
					{ 1.98, 0.24 },
					{ 2.02, 0.13 },
					{ 2.1, 0.15 },
					{ 2.22, 0.17 },
					{ 2.32, 0.11 },
					{ 2.36, 0.01 },
				}, {
					sides = if far then 5 else 12,
					crisp = 50,
					bottom = false,
					top = false,
					colour = silver,
				}),
				CFrame.new(0, 0, 0.04)
			),
			"knob",
			act.hat,
			{ line = 0.028 }
		)

		-- ── The star, before and behind: eight points, a paw in the middle ──
		local points = {}
		for i = 0, 15 do
			local a = 2 * math.pi * i / 16
			local r = if i % 2 == 0 then 0.4 else 0.25
			points[i + 1] = { sin(a) * r, cos(a) * r }
		end
		for _, side in { -1, 1 } do
			local star = Small.plate(
				w,
				points,
				{ thick = 0.16, rings = if far then 1 else 2, middle = { 0, 0 }, colour = silver }
			)
			if not far then
				Cut.split(star, function(x, y, z)
					return if z > 0 then -1 else 0.19 - sqrt(x * x + y * y)
				end, dark)
				Cut.split(star, function(x, y, z)
					if z > 0 then
						return -1
					end
					local best = 0.07 - sqrt(x * x * 0.8 + (y + 0.045) ^ 2)
					for _, p in { { -0.09, 0.03 }, { -0.035, 0.085 }, { 0.035, 0.085 }, { 0.09, 0.03 } } do
						best = max(best, 0.03 - sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2))
					end
					return best
				end, white)
			end
			local place = CFrame.new(0, 1.12, 0.04 + side * 1.17)
				* CFrame.Angles(0, if side > 0 then math.pi else 0, 0)
				* CFrame.Angles(rad(17), 0, 0)
			put(Small.move(w, star, place), "star", act.hat, { line = 0.028 })
		end

		-- ── The flaps: long, soft, light inside ──
		for side = 1, -1, -2 do
			local word = if side > 0 then "right" else "left"
			local outline = Small.smooth({
				{ -0.2, 0.12 },
				{ -0.3, -0.3 },
				{ -0.4, -0.8 },
				{ -0.3, -1.18 },
				{ 0, -1.32 },
				{ 0.3, -1.18 },
				{ 0.42, -0.78 },
				{ 0.32, -0.3 },
				{ 0.2, 0.12 },
				{ 0, 0.18 },
			}, if far then 1 else 2)
			local one =
				Small.plate(w, outline, { thick = 0.18, rings = 4, middle = { 0, -0.7 }, colour = grey })
			Cut.split(one, function(_, _, z)
				-- (-Z is its outer side.)
				return z - 0.01
			end, white)
			if not far then
				Cut.split(one, function(x, y, z)
					return if z > 0
						then -1
						else 0.02 - abs(x - 0.03 * sin(y * 5)) - max(0, y + 0.25) - max(0, -1.0 - y)
				end, mix(grey, dark, 0.4))
			end
			local root = act[word]
			local bind = root
			if not far then
				local knee = w.M.head.Y + ROOT.Y - 0.55
				bind = w.Bind.mix(root, act["tip" .. word], function(_, y)
					return Act.soft((knee - y + 0.25) / 0.5)
				end)
			end
			local at = CFrame.new(ROOT.X * side, ROOT.Y, ROOT.Z)
				* CFrame.Angles(0, 0, rad(15 * side))
				* CFrame.Angles(0, rad(-90 * side), 0)
			put(Small.move(w, one, at), "flap", bind)
			put(
				Small.move(
					w,
					Small.bead(w, 0.1, silver, { sides = 7, rows = 4 }),
					at * CFrame.new(0, 0, -0.09)
				),
				"button",
				root,
				{ line = 0.022 }
			)
		end
	end,
}
