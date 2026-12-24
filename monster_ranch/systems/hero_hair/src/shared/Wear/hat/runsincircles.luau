--!native
--[[
	Runs in Circles: a top hat that is the oldest cinema there is: a drum, around it twelve pictures of one cat, each a step farther.
	It turns by exactly one picture, twelve times a second: so every picture stands still, and the cat in it runs. A lamp burns inside.
	Page: design/hero/lands/film.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Film = require(Systems.HeroWear.Build.Film)
local V = Vector3.new
local rad, sqrt, abs, atan2, floor, max, min =
	math.rad, math.sqrt, math.abs, math.atan2, math.floor, math.max, math.min

-- It sits a little to her left and a little back: whoever is behind her looks at the pictures.
local SET = CFrame.new(-0.12, 0.5, 0.1) * CFrame.Angles(rad(7), 0, rad(11))
local AXIS = SET.UpVector
local R, LOW, HIGH = 0.8, 0.14, 0.66 -- the drum: how wide, where the pictures begin and end
local TOP = 1.02
local HAPPY = { star = 1.5, cheer = 1.8, gift = 1.5, laugh = 1.4, love = 1.5 }

return {
	id = "runsincircles",
	slot = "hat",
	name = "Runs in Circles",
	set = "taketwo",
	tier = 5,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local act = Act.new(w, {
			{ "hat", SET.Position, Act.loose({ much = 0.6 }) },
			{
				"drum",
				SET.Position,
				function(s, own)
					-- The faster she is, the faster the cat; when something good happens it runs as fast as it can. Never a turn that is
					-- not one whole picture, or one would see the drum go round.
					local joy = HAPPY[s.event]
					local rate = if joy and s.since < joy then 24 else 9 + min(s.speed or 0, 30) * 0.3
					own.film = (own.film or 0) + rate * min(s.dt, 0.1)
					return CFrame.fromAxisAngle(AXIS, -rad(360 / Film.MANY) * (floor(own.film) % Film.MANY))
				end,
				"hat",
			},
		})
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			return if r > 1.16 or p.Y < -0.1 then -1 else max(r - R + 0.06, min(p.Y - 0.04, 0.2), p.Y - TOP)
		end)
		local place = Small.at(w, V(0, 0, 0), SET)
		local function put(name: string, shape: any, bind: any, more: any?)
			local own = table.clone(place)
			own.name, own.bind, own.line, own.far, own.thin = name, bind, 0.034, true, false
			own.finish, own.tones = "satin", { tint = Film.tone }
			for k, v in more or {} do
				own[k] = v
			end
			w:Put(shape, own)
		end

		-- ── The brim: satin, rolled up at both sides ──
		local brim = w.Loft.make({
			{ -0.06, 0.72 },
			{ -0.05, 1.08, 1.0, 1.0 },
			{ -0.01, 1.15, 1.06, 1.06 },
			{ 0.05, 1.15, 1.06, 1.06 },
			{ 0.06, 1.08, 1.0, 1.0 },
			{ 0.03, 0.78 },
		}, { sides = if far then 9 else 24, crisp = 70, colour = c.main, top = false })
		-- (Bent: high at her ears, low before and behind.)
		for i = 1, #brim.x do
			local x, z = brim.x[i], brim.z[i]
			brim.y[i] += 0.13 * max(abs(x) - 0.55, 0) ^ 1.4 * 1.6 - 0.09 * max(abs(z) - 0.55, 0)
		end
		if not far then
			w.Cut.split(brim, function(x, y, z)
				return min(sqrt((x / 1.15) ^ 2 + (z / 1.06) ^ 2) - 0.955, y + 0.2)
			end, c.accent)
			w.Cut.split(brim, function(x, _, z, _, ny)
				local r, a = sqrt(x * x + z * z), atan2(x, z)
				return if ny < 0.2 then -0.1 else min(0.035 - abs(r - 0.95), 0.16 - abs(a - 0.55) * 0.3)
			end, 0xFFFFFF)
		end
		put("brim", brim, act.hat)

		-- ── The drum ──
		local SIDES = if far then Film.MANY else Film.MANY * 2
		local drum = w.Loft.make({
			{ 0.02, R - 0.02 },
			{ 0.04, R + 0.02 },
			{ 0.11, R + 0.02 },
			{ LOW, R - 0.01 },
			{ HIGH, R - 0.01 },
			{ HIGH + 0.02, R + 0.01 },
			{ TOP - 0.06, R + 0.01 },
			{ TOP - 0.05, R + 0.035 },
			{ TOP, R + 0.035 },
			{ TOP + 0.01, R - 0.03 },
			{ TOP - 0.1, R - 0.08 },
			{ TOP - 0.11, 0.02 },
		}, { sides = SIDES, crisp = 50, top = false, bottom = false, colour = c.main })
		local paper = mix(c.second, c.glow, 0.72)
		local hot = mix(c.glow, 0xFFFFFF, 0.6)
		local half = (HIGH - LOW) / 2
		local every = 2 * math.pi / Film.MANY
		local size = half * 0.8
		Film.on(w, drum, function(x, y, z, nx, _, nz, old)
			local r = sqrt(x * x + z * z)
			local a = atan2(x, -z) / every
			local n = floor(a)
			local p = a - n - 0.5
			if y > TOP - 0.13 and r < R - 0.05 then
				-- The lid: from under it the lamp shines out.
				return if r > R - 0.17 then hot elseif r > R - 0.2 then w.ink else c.main
			elseif y > LOW and y < HIGH then
				if abs(p) > 0.46 then
					return c.main
				elseif far then
					return paper
				end
				local v = (y - (LOW + HIGH) / 2) / half
				-- (Seen from outside it runs to the right; the drum turns to the left.)
				local got =
					Film.cat((n % Film.MANY) / Film.MANY)(p * every * R / size, (v * half + 0.03) / size)
				if got == 1 then
					return w.ink
				elseif got > 1 then
					return 0xFFFFFF
				elseif v < -0.72 then
					return c.accent
				end
				-- Bright in the middle, where the lamp is behind it.
				return if (p * 1.7) ^ 2 + v * v < 0.42 then hot else paper
			elseif y > HIGH + 0.05 and y < TOP - 0.1 then
				-- The slits one looks through.
				local d = abs(p) * every * R
				return if d < 0.03 then hot elseif d < 0.045 then w.ink else c.main
			elseif y > TOP - 0.055 or y < 0.115 then
				return if nx * -0.6 - nz * 0.4 > 0.3 then c.metal else c.accent
			end
			return old
		end)
		put("drum", drum, act.drum, { finish = "satin", tones = false })

		-- ── What it turns on ──
		put(
			"knob",
			w.Loft.make({
				{ TOP - 0.12, 0.1 },
				{ TOP - 0.02, 0.07 },
				{ TOP + 0.02, 0.12 },
				{ TOP + 0.1, 0.13 },
				{ TOP + 0.17, 0.08 },
				{ TOP + 0.19, 0.02 },
			}, { sides = if far then 5 else 10, crisp = 60, colour = c.metal, bottom = false }),
			act.hat,
			{ finish = "gold", line = 0.028 }
		)
	end,
}
