--!native
--[[
	Is It Deep Here?: a bathing cap of thick rubber with one very large flower on it. The flower is afraid of water: whenever she lands, or
	something splashes, it shuts, waits, and opens again one petal after the other. No hair has ever got wet under it.
	Won from Moo, the first champion of Jelly Lagoon (systems/folk Cast: moo), who wears the same one with her swimming ring.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Leaf = require(Systems.HeroWings.Build.Leaf)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp, math.atan2

local MID = V(0, 0.02, 0.06) -- the middle of the dome
local RX, RY, RZ = 1.36, 1.42, 1.38
-- The flower sits high at her right, a little to the front, and looks up and out.
local OUT = V(0.62, 0.68, -0.18).Unit
local FLOWER = CFrame.lookAlong(MID + V(OUT.X * RX, OUT.Y * RY, OUT.Z * RZ) * 0.99, OUT, V(0, 1, 0))
local PETALS = 6

local ACTS = { { "hat", V(0, 0.5, 0.06), Act.loose({ much = 0.35 }) } }
for i = 1, PETALS do
	local a = rad((i - 1) * 360 / PETALS + 14)
	local hinge = FLOWER * V(sin(a) * 0.17, cos(a) * 0.17, -0.07)
	ACTS[i + 1] = {
		"p" .. i,
		hinge,
		function(s, own)
			-- What frightens it: a landing, a bump, a splash. Shut at once, open again one after the other.
			local since = Act.felt(s, "land", "bump", "fright", "splash")
			local hard = clamp((abs(s.jolt.Y) - 9) * 0.1, 0, 1)
			if hard > 0.5 then
				own.wet = s.time
			end
			local t = min(since or 9, s.time - (own.wet or -9))
			local shut = if t < 0.9 + i * 0.16 then 1 else 0
			local close = Act.spring(own, "c" .. i, shut, if shut == 1 then 22 else 7, 0.35, s.dt)
			local breath = 4 * sin(s.time * 1.2 + i * 0.4)
			local turn = FLOWER.Rotation * CFrame.Angles(0, 0, -a)
			return turn * CFrame.Angles(rad(-76 * close + breath * (1 - close)), 0, 0) * turn:Inverse()
		end,
		"hat",
	}
end

return {
	id = "deephere",
	slot = "hat",
	name = "Is It Deep Here?",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local sea, deep, lit = 0x39C6C0, 0x1E97A6, 0xB8F6EE
		local cream, pink, rosy, heart = 0xFFF6E0, 0xFF9ACB, 0xFF5FA6, 0xFFD34D
		Press(w, function(a, b, z)
			local x, y, c = a / RX, (b - MID.Y) / RY, (z - MID.Z) / RZ
			local r = sqrt(x * x + y * y + c * c)
			local low = 0.36 - 0.2 * (z / 1.3) - b
			if low > 0 then
				return if low > 0.3 then -1 else -3 * low - (1 - min(r, 1)) * 2
			end
			return (r - 0.94) * 1.36
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "satin"
			own.tones = false
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The cap: a dome, lower behind than in front, with a rolled edge ──
		local function edge(degrees: number): number
			-- How high its edge lies: free of her brow in front, over the ears, deep in her neck.
			local a = rad(degrees)
			return 0.36 + 0.19 * cos(a) - 0.05 * cos(a * 2)
		end
		local ROWS = if far then { 0, 26, 50, 72, 89.8 } else { 0, 12, 25, 38, 51, 64, 77, 89.8 }
		local rows = {}
		for i, up in ROWS do
			local k = cos(rad(up))
			rows[i] = { MID.Y + RY * sin(rad(up)), RX * k, RZ * k - MID.Z * 0, RZ * k, 0, MID.Z }
		end
		local cap = w.Loft.make(rows, {
			sides = if far then 12 else 28,
			crisp = 180,
			bottom = false,
			top = false,
			colour = sea,
			lift = function(degrees, row)
				-- The lower rows lie closer together where the edge is high.
				local share = sin(rad(ROWS[row]))
				return (edge(degrees) - MID.Y) * (1 - share)
			end,
			wave = function(degrees, row)
				-- Drawn up, the rings below would be too wide: they follow the ball.
				local up = rad(ROWS[row])
				local y = MID.Y + RY * sin(up) + (edge(degrees) - MID.Y) * (1 - sin(up))
				local want = sqrt(max(1 - ((y - MID.Y) / RY) ^ 2, 0))
				return want / max(cos(up), 1e-3)
			end,
		})
		if not far then
			-- Rubber scales in rows, each one its own bow with a light in it.
			local function scale(x: number, y: number, z: number): (number, number, number)
				local q = V(x / RX, (y - MID.Y) / RY, (z - MID.Z) / RZ)
				local up = math.deg(math.asin(clamp(q.Y / max(q.Magnitude, 1e-4), -1, 1)))
				local round = math.deg(atan2(x, -(z - MID.Z)))
				local row = (up + 4) // 16
				local many = max(5, math.floor(17 * cos(rad(row * 16 + 4)) + 0.5))
				local k = (round / 360 * many + row * 0.5) % 1 - 0.5
				local across = k * 360 / many * cos(rad(up)) * rad(RX)
				local along = ((up + 4) % 16 - 8) * rad(RY)
				return across, along, up
			end
			Cut.split(cap, function(x, y, z)
				local u, v, up = scale(x, y, z)
				return if up > 74 then -1 else 0.0125 - abs(sqrt(u * u * 0.9 + (v - 0.2) ^ 2) - 0.36)
			end, deep)
			Cut.split(cap, function(x, y, z)
				local u, v, up = scale(x, y, z)
				return if up > 74
					then -1
					else min(0.02 - abs(sqrt(u * u * 0.9 + (v - 0.2) ^ 2) - 0.27), 0.055 - abs(u + 0.05))
			end, lit)
			-- One long light of the sky, at her left.
			Cut.split(cap, function(x, y, z)
				local a = atan2(x, -(z - MID.Z))
				local up = math.asin(clamp((y - MID.Y) / RY, -1, 1))
				return 0.1 * (1 - ((up - 0.78) / 0.34) ^ 2) - abs(a + 1.2 - 0.3 * up) * cos(up) * 1.2
			end, lit)
		end
		put(cap, "cap", act.hat, {
			tones = {
				tint = function(colour)
					return if colour == sea then mix(sea, deep, 0.62) else mix(colour, deep, 0.45)
				end,
				drawn = function(x: number, y: number, z: number): number
					local p = V(x, y, z) - w.M.head
					return p.X * 0.55 - 0.45 + 0.3 * p.Z - 0.55 * (p.Y - 0.5)
				end,
			},
		})
		local many = if far then 12 else 30
		local function ringed(r: number, colour: number, out: number, down: number): any
			local around = if far then 3 elseif r < 0.06 then 4 else 6
			local list = {}
			for i = 0, around do
				local a = 2 * math.pi * i / around
				list[i + 1] = {
					-r * sin(a),
					RX + out - r * cos(a),
					RZ + out - r * cos(a),
					RZ + out - r * cos(a),
					0,
					MID.Z,
				}
			end
			return w.Loft.make(list, {
				sides = many,
				crisp = 180,
				bottom = false,
				top = false,
				colour = colour,
				lift = function(degrees)
					return edge(degrees) + down
				end,
				wave = function(degrees)
					return sqrt(max(1 - ((edge(degrees) - MID.Y) / RY) ^ 2, 0.2))
				end,
			})
		end
		put(ringed(0.085, cream, 0.0, 0.0), "edge", act.hat)
		if not far then
			put(ringed(0.04, rosy, 0.015, 0.14), "cord", act.hat, { line = 0.024 })
		end

		-- ── The flower ──
		for i = 1, PETALS do
			local a = rad((i - 1) * 360 / PETALS + 14)
			local turn = FLOWER * CFrame.Angles(0, 0, -a)
			local long, wide = 0.66 + 0.05 * sin(i * 2.4), 0.66
			local petal = Leaf.make({
				at = function(u, v)
					local side = v * 2 - 1
					local half = wide * 0.5 * (0.22 + 0.78 * sin(math.pi * min(u * 0.74 + 0.02, 1)) ^ 0.8)
					if u > 0.75 then
						-- A round end with a small notch.
						half *= sqrt(max(0, 1 - ((u - 0.75) / 0.25) ^ 2)) * 0.62 + 0.38 * (1 - (u - 0.75) / 0.25)
					end
					local y = 0.1
						+ u * long
						- (if u > 0.9 then 0.07 * (1 - abs(side)) * (u - 0.9) * 10 else 0)
					local up = 0.05 + 0.24 * u * u + 0.1 * side * side * sin(math.pi * u)
					return turn * V(side * half, y, -up - 0.012 * (i % 2))
				end,
				cells = if far then { 3, 2 } else { 6, 4 },
				thick = 0.05,
				crisp = 80,
				colour = pink,
			})
			if not far then
				local undo = turn:Inverse()
				Cut.split(petal, function(x, y, z)
					-- Darker from the heart, in three tongues.
					local p = undo * V(x, y, z)
					return 0.29 + 0.1 * cos(p.X * 26) - p.Y
				end, rosy)
				Cut.split(petal, function(x, y, z)
					local p = undo * V(x, y, z)
					return 0.028 * (1 - ((p.Y - 0.54) / 0.13) ^ 2) - abs(p.X + 0.1)
				end, 0xFFE0F0)
			end
			put(petal, "petal", act["p" .. i], { finish = "matt", line = 0.03 })
		end
		local eye = Small.disc(w, {
			{ 0.05, 0.12 },
			{ -0.08, 0.2 },
			{ -0.17, 0.19 },
			{ -0.225, 0.12 },
			{ -0.24, 0.01 },
		}, heart, if far then 7 else 14)
		if not far then
			Cut.split(eye, function(x, y, z)
				-- Seeds, in rounds.
				local r = sqrt(x * x + y * y)
				local ring = (r / 0.062 + 0.5) // 1
				local n = max(1, ring * 6)
				local k = (atan2(x, y) / (2 * math.pi) * n + ring * 0.3) % 1 - 0.5
				return if z > -0.1
					then -1
					else 0.015 - sqrt((k * 2 * math.pi / n * r) ^ 2 + (r - ring * 0.062) ^ 2)
			end, 0xE8912B)
		end
		put(Small.move(w, eye, FLOWER), "heart", act.hat, { line = 0.028, finish = "matt" })
	end,
}
