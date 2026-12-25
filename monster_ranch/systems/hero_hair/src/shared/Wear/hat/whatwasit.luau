--!native
--[[
	What Was I Saying: the hat of an admiral, one half day, one half night, broken off golden along its edge as everything on the Moon.
	Where others wear a cockade there stands a round glass, and in it a goldfish has the command: it swims three rounds, stops, and looks
	at everything as if for the first time.
	For whoever beats Admiral Glass, who remembers for three beats. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Plush = require(Systems.HeroWear.Build.Plush)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, noise =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.noise

local SET = CFrame.new(0, 0.74, 0.08) * CFrame.Angles(rad(4), 0, rad(-4))
local BOWL, GLASS = V(0, 1.12, 0.1), 0.5 -- the middle of the glass and how large it is
local ROUND = 7.4 -- seconds: three rounds, and the time to forget them
local JOY = { star = 1.6, gift = 1.6, cheer = 2, love = 1.6, laugh = 1.6 }

local function swim(s: any, own: any): CFrame
	local t = s.time % ROUND
	-- Three rounds, always faster, then it stands: for whoever is behind her it looks out of the back of the glass.
	local turn = 1080 * Act.soft(t / 4.4) ^ 1.15
	local joy = JOY[s.event]
	if joy and s.since < joy then
		turn += 360 * Act.soft(s.since / joy)
	end
	local up = 0.035 * sin(s.time * 2.3)
		+ Act.spring(own, "up", math.clamp(-s.jolt.Y * 0.0014, -0.1, 0.14), 7, 0.2, s.dt)
	local lean = if t < 4.4 then 14 * sin(math.pi * t / 4.4) else 9 * sin((t - 4.4) * 2.6)
	return CFrame.new(0, up, 0) * CFrame.Angles(0, rad(turn), 0) * CFrame.Angles(0, 0, rad(lean))
end

return {
	id = "whatwasit",
	slot = "hat",
	name = "What Was I Saying",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local day, night, gold, brown, star, crater =
			0xEDEBF6, 0x2B2A73, 0xF5BE68, 0xD98A3C, 0xFFE58A, 0xBDB6DE
		local fish, fin, white = 0xFF8A2E, 0xFFC247, 0xFFFFFF
		local act = Act.new(w, {
			{ "hat", SET.Position, Act.loose({ much = 0.8 }) },
			{ "fish", SET * BOWL, swim, "hat" },
		})
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.2 then -1 else 3 * p.Y - (0.95 - min(r, 0.95)) * 2
			end
			return max(sqrt((p.X / 1.3) ^ 2 + p.Z ^ 2) - 0.92, p.Y - 0.8)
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

		-- ── Two brims, turned up before and behind; at both ends they meet in a point ──
		local outline = Small.smooth({
			{ -1.86, 0.1, true },
			{ -1.5, 0.02 },
			{ -0.95, -0.12 },
			{ 0, -0.17 },
			{ 0.95, -0.12 },
			{ 1.5, 0.02 },
			{ 1.86, 0.1, true },
			{ 1.45, 0.42 },
			{ 0.95, 0.8 },
			{ 0.42, 0.93 },
			{ 0, 0.8 },
			{ -0.42, 0.93 },
			{ -0.95, 0.8 },
			{ -1.45, 0.42 },
		}, if far then 1 else 2)
		for _, side in { -1, 1 } do
			local brim =
				Small.plate(w, outline, { thick = 0.17, rings = 4, middle = { 0, 0.32 }, colour = day })
			-- (Asked before it is bent: x and y are still those of the plate.)
			local function edge(x: number, y: number): number
				local top = 0.93
					- 0.32 * max(0, abs(x) - 0.42) ^ 1.25 * 1.3
					- (if abs(x) < 0.42 then 0.1 * (1 - abs(x) / 0.42) else 0)
				return y - top + 0.13 + 0.05 * noise(x * 5, side, 0.3)
			end
			Cut.split(brim, function(x, y)
				return -x + 0.1 * sin(y * 4)
			end, night)
			if not far then
				-- Craters by day, stars by night.
				for _, one in
					{ { 0.62, 0.42, 0.17 }, { 1.12, 0.2, 0.12 }, { 0.3, 0.06, 0.09 }, { 0.98, 0.52, 0.07 } }
				do
					Cut.split(brim, function(x, y)
						return one[3] - sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2)
					end, crater)
					Cut.split(brim, function(x, y)
						local d = sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2)
						return min(
							one[3] - d,
							sqrt((x - one[1] + one[3] * 0.3) ^ 2 + (y - one[2] - one[3] * 0.25) ^ 2)
								- one[3] * 0.92
						)
					end, white)
				end
				Cut.split(brim, function(x, y)
					local best = -1
					for _, one in
						{
							{ -0.5, 0.5, 0.11 },
							{ -1.02, 0.36, 0.08 },
							{ -0.32, 0.12, 0.05 },
							{ -0.8, 0.05, 0.055 },
							{ -1.4, 0.16, 0.05 },
						}
					do
						local u, v = x - one[1], y - one[2]
						local a, r = math.atan2(u, v), sqrt(u * u + v * v)
						local k = abs((a / (2 * math.pi) * 5) % 1 - 0.5) * 2
						best = max(best, one[3] * (0.48 + 0.52 * k) - r)
					end
					return best
				end, star)
			end
			-- Broken off: inside it is a biscuit.
			Cut.split(brim, edge, gold)
			if not far then
				Cut.split(brim, function(x, y)
					return min(
						edge(x, y) - 0.02,
						0.022
							- sqrt(
								((x * 6.1) % 1 - 0.5) ^ 2 / 37 + (edge(x, y) - 0.065 - 0.02 * sin(x * 23)) ^ 2
							)
					)
				end, brown)
			end
			for i = 1, #brim.x do
				local x, y = brim.x[i], brim.y[i]
				local out = 0.98 * max(0, 1 - (x / 1.9) ^ 2) + 0.14 * y
				brim.z[i] = side * (out + 0.02) + brim.z[i]
			end
			brim:Touch()
			put(brim, "brim", act.hat)
		end
		-- The crown between them: nobody looks into the hat.
		put(
			w.Loft.make({
				{ -0.08, 1.1, 0.82 },
				{ 0.42, 1.0, 0.78 },
				{ 0.62, 0.7, 0.55 },
				{ 0.68, 0.3, 0.3 },
			}, {
				sides = if far then 6 else 14,
				bottom = false,
				crisp = 180,
				colour = mix(night, 0x000000, 0.15),
			}),
			"crown",
			act.hat,
			{ line = 0.02 }
		)

		-- ── The glass on a golden foot, half full, and who lives there ──
		put(
			w.Loft.make({
				{ 0.58, 0.36 },
				{ 0.66, 0.4 },
				{ 0.72, 0.36 },
				{ 0.76, 0.28 },
			}, { sides = if far then 6 else 14, bottom = false, top = false, crisp = 50, colour = gold }),
			"foot",
			act.hat,
			{ line = 0.026 }
		)
		local rows = {}
		local many = if far then 4 else 8
		for i = 0, many do
			-- Open above.
			local a = math.pi * (0.06 + 0.72 * i / many)
			rows[i + 1] =
				{ BOWL.Y - GLASS * cos(a), GLASS * sin(a), GLASS * sin(a), GLASS * sin(a), 0, BOWL.Z }
		end
		put(
			w.Loft.make(
				rows,
				{ sides = if far then 7 else 16, bottom = false, top = false, crisp = 180, colour = 0xCFE8FF }
			),
			"glass",
			act.hat,
			{ finish = if far then "satin" else "glass", line = if far then 0.03 else false, tones = false }
		)
		if far then
			return
		end
		local water = {}
		for i = 0, 5 do
			local a = math.pi * (0.04 + 0.52 * i / 5)
			water[i + 1] =
				{ BOWL.Y - 0.455 * cos(a), 0.455 * sin(a), 0.455 * sin(a), 0.455 * sin(a), 0, BOWL.Z }
		end
		put(
			w.Loft.make(water, { sides = 14, bottom = false, top = true, crisp = 60, colour = 0x7FD0FF }),
			"water",
			act.hat,
			{ finish = "clear", line = false, tones = false }
		)
		put(
			Small.move(
				w,
				Small.ring(w, 0.32, 0.032, white, { sides = 16, around = 5 }),
				CFrame.new(BOWL + V(0, 0.385, 0))
			),
			"lip",
			act.hat,
			{ line = 0.018, tones = false }
		)
		put(
			Small.move(
				w,
				Small.plate(w, {
					{ -0.05, -0.16 },
					{ 0.03, -0.1 },
					{ 0.055, 0.02 },
					{ 0.03, 0.14 },
					{ -0.03, 0.19 },
					{ -0.02, 0.03 },
				}, { rings = 1, thick = 0.02, colour = white }),
				CFrame.new(BOWL + V(0.33, 0.1, 0.37)) * CFrame.Angles(0, rad(-138), 0)
			),
			"gleam",
			act.hat,
			{ line = false, tones = false, finish = "night" }
		)
		-- The fish looks to +Z, out of the back of the hat, when it stands.
		local body = Small.ball(w, 0.19, fish, { sides = 11, rows = 7, flat = 0.95, front = 1.35 })
		Cut.split(body, function(x, y, z)
			return if z < 0.06 then -1 else 0.075 - sqrt((abs(x) - 0.095) ^ 2 + (y - 0.05) ^ 2)
		end, white)
		Cut.split(body, function(x, y, z)
			return if z < 0.06 then -1 else 0.04 - sqrt((abs(x) - 0.085) ^ 2 + (y - 0.05) ^ 2)
		end, 0x1D1A4C)
		Cut.split(body, function(x, y, z)
			return if z < 0.1 then -1 else 0.028 - sqrt(x * x + (y + 0.07) ^ 2)
		end, brown)
		local at = CFrame.new(BOWL + V(0, -0.02, 0))
		put(Small.move(w, body, at * CFrame.new(0, 0, 0.1)), "fish", act.fish, { line = 0.022 })
		local tail = Small.plate(w, {
			{ 0, -0.02 },
			{ 0.13, -0.17 },
			{ 0.2, -0.13 },
			{ 0.12, 0.02 },
			{ 0.2, 0.17 },
			{ 0.12, 0.2 },
			{ 0, 0.05 },
		}, { rings = 1, thick = 0.05, colour = fin })
		put(
			Small.move(w, tail, at * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, rad(90), 0)),
			"tail",
			act.fish,
			{ line = 0.018 }
		)
		local up = Small.plate(
			w,
			{ { -0.1, 0 }, { 0.12, 0 }, { 0.08, 0.1 }, { -0.04, 0.14 } },
			{ rings = 1, thick = 0.04, colour = fin }
		)
		put(
			Small.move(w, up, at * CFrame.new(0, 0.15, 0.08) * CFrame.Angles(0, rad(90), 0)),
			"fin",
			act.fish,
			{ line = 0.016 }
		)
	end,
}
