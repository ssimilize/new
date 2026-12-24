--!native
--[[
	Missed a Spot: she has washed a giant again, and part of the bath has come along: a heap of foam on her head with a rubber duck in it.
	The duck rocks with every step. Now and then a bubble leaves the foam, and at the back one flake slides down slowly.
	Page: systems/hero_hair/notes/anime_heads.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Press = require(Build.Press)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, sqrt, abs, max, clamp =
	math.rad, math.sin, math.cos, math.sqrt, math.abs, math.max, math.clamp

local DUCK = CFrame.new(-0.12, 1.92, 0.12) * CFrame.Angles(rad(-4), rad(24), rad(9))

return {
	id = "rubberduck",
	slot = "hat",
	name = "Missed a Spot",
	set = "pawcorps",
	tier = 3,
	channels = { "second", "metal", "glow" },
	make = function(w)
		Painted(w)
		local c, far, F, mix = w.colours, w.far, w.Field, w.Colour.mix
		local foam, shade = 0xFFFFFF, mix(c.glow, 0x9CC4EC, 0.62)
		local act = Act.new(w, {
			{ "hat", V(0, 0.9, 0.1), Act.mass({ quick = 11, much = 0.7 }) },
			{
				"duck",
				DUCK.Position - V(0, 0.24, 0),
				function(s, own)
					local x =
						Act.spring(own, "x", clamp(s.jolt.X * 0.1 - s.turn * 0.06, -24, 24), 9, 0.13, s.dt)
					local z =
						Act.spring(own, "z", clamp(s.jolt.Z * 0.1 + s.air.Z * 0.3, -20, 20), 9, 0.13, s.dt)
					local up = Act.spring(own, "y", clamp(-s.jolt.Y * 0.002, -0.06, 0.2), 10, 0.2, s.dt)
					-- A slow swell goes through the foam under it.
					return CFrame.new(0, up + 0.025 * sin(s.time * 1.6), 0)
						* CFrame.Angles(rad(z + 3 * sin(s.time * 1.6 + 1)), 0, rad(x + 4 * sin(s.time * 1.1)))
				end,
				"hat",
			},
			{
				"bubble",
				V(0.42, 1.5, 0.1),
				function(s)
					-- It swells out of the foam, wanders up, and is gone: back in the heap.
					local t = (s.time * 0.21) % 1
					local k = Act.soft(t * 3)
					return CFrame.new(
						0.18 * sin(t * 9) * k + 0.1 * t,
						-0.2 + 1.5 * t * k,
						0.1 * cos(t * 7) * k
					)
				end,
			},
			{
				"flake",
				V(0.18, 0.62, 1.12),
				function(s)
					local t = (s.time * 0.09 + 0.3) % 1
					-- Down the back of her hair, slower and slower; up again it goes inside.
					local down = 1 - (1 - math.min(t * 1.15, 1)) ^ 2
					local inside = Act.soft((t - 0.93) / 0.05)
					return CFrame.new(0, -0.85 * down, 0.2 * sin(down * 3) * 0.5 - 0.6 * inside)
				end,
			},
		})

		-- ── The foam ──
		local heap = {
			{ 0, 1.18, 0.12, 0.62 },
			{ 0.5, 1.12, 0.02, 0.42 },
			{ -0.54, 1.1, 0.08, 0.44 },
			{ 0.1, 1.1, -0.5, 0.4 },
			{ -0.34, 1.12, -0.36, 0.34 },
			{ 0.44, 1.02, 0.52, 0.4 },
			{ -0.4, 1.04, 0.58, 0.42 },
			{ 0.02, 0.96, 0.86, 0.36 },
			{ 0.2, 1.6, 0.16, 0.36 },
			{ -0.3, 1.56, 0.3, 0.32 },
			{ 0.78, 0.86, 0.2, 0.28 },
		}
		local eggs = {}
		for i, one in heap do
			eggs[i] = F.egg(one[1], one[2], one[3], one[4], one[4] * 0.92, one[4])
		end
		local field = F.join(0.05, table.unpack(eggs))
		Press(w, function(a, b, z)
			return if b < 0.75 then -1 else field(a, b, z) + 0.1
		end)
		local foamy = w.Skin.over(
			field,
			{ -1.1, 0.5, -1.0, 1.12, 2.1, 1.32 },
			if far then 0.34 else 0.205,
			{ colour = foam }
		)
		if not far then
			w.Cut.split(foamy, function(x, y, z)
				-- Under every bump its own shade.
				local best, own = math.huge, heap[1]
				for _, one in heap do
					local d = sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2 + (z - one[3]) ^ 2) - one[4]
					if d < best then
						best, own = d, one
					end
				end
				return (own[2] - own[4] * 0.42 - y) * 0.8 + 0.12 * (x - own[1])
			end, shade)
			w.Cut.split(foamy, function(x, y, z)
				-- Small bubbles in it, each a ring.
				local best = -1
				for _, one in
					{
						{ 0.62, 1.3, -0.3, 0.07 },
						{ -0.62, 1.36, 0.34, 0.06 },
						{ 0.2, 1.24, 1.0, 0.08 },
						{ -0.46, 1.2, 0.98, 0.055 },
						{ 0.42, 1.44, 0.7, 0.05 },
						{ -0.1, 1.36, -0.78, 0.06 },
						{ 0.84, 1.0, 0.36, 0.05 },
					}
				do
					local d = sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2 + (z - one[3]) ^ 2)
					best = max(best, 0.011 - abs(d - one[4] * 1.4))
				end
				return best
			end, mix(shade, w.ink, 0.45))
		end
		local function put(name: string, shape: any, bind: any, at: CFrame?, more: any?)
			local place = at or CFrame.identity
			local own = Small.at(w, place.Position, place.Rotation)
			own.name, own.bind, own.line, own.far, own.thin = name, bind, 0.034, true, false
			own.finish, own.tones = "matt", false
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end
		put("foam", foamy, act.hat)

		-- ── The duck: it looks where she looks, a little past it ──
		local yellow, orange = mix(c.metal, 0xFFDC3C, 0.75), 0xFF8A2C
		local body = w.Skin.over(
			F.join(
				0.09,
				F.egg(0, 0, 0.05, 0.27, 0.2, 0.33),
				F.egg(0, 0.32, -0.13, 0.2, 0.19, 0.19),
				F.egg(0, 0.12, 0.36, 0.09, 0.08, 0.12),
				F.egg(0.23, 0.03, 0.1, 0.07, 0.11, 0.18),
				F.egg(-0.23, 0.03, 0.1, 0.07, 0.11, 0.18)
			),
			{ -0.36, -0.26, -0.4, 0.36, 0.56, 0.54 },
			if far then 0.19 else 0.105,
			{ colour = yellow }
		)
		if not far then
			w.Cut.split(body, function(x, y, z)
				return -0.02 - y - 0.12 * z + 0.02 * sin(x * 16)
			end, mix(yellow, 0xE08A1E, 0.55))
			-- Eyes with a light in them.
			w.Cut.split(body, function(x, y, z)
				return if z > -0.12 then -1 else 0.045 - sqrt((abs(x) - 0.1) ^ 2 + ((y - 0.36) * 0.75) ^ 2)
			end, w.ink)
			w.Cut.split(body, function(x, y, z)
				return if z > -0.12 then -1 else 0.015 - sqrt((abs(x) - 0.09) ^ 2 + (y - 0.38) ^ 2)
			end, 0xFFFFFF)
			w.Cut.split(body, function(x, y, z)
				-- The line of a wing.
				return if abs(x) < 0.24 then -1 else 0.012 - abs(y - 0.02 - 0.5 * (z - 0.1) ^ 2 * 4 + 0.06)
			end, mix(yellow, w.ink, 0.6))
		end
		put("duck", body, act.duck, DUCK)
		local beak = w.Loft.make({
			{ -0.045, 0.03, 0.05, 0.02 },
			{ -0.012, 0.1, 0.13, 0.04 },
			{ 0.012, 0.1, 0.12, 0.04 },
			{ 0.06, 0.045, 0.03, 0.03 },
		}, { sides = if far then 5 else 8, colour = orange, crisp = 70 })
		put("beak", beak, act.duck, DUCK * CFrame.new(0, 0.29, -0.31), { line = 0.026 })

		if far then
			return
		end
		-- ── One bubble, one flake ──
		put(
			"bubble",
			Small.ball(w, 0.13, mix(c.glow, 0xFFFFFF, 0.3), { sides = 10, rows = 6 }),
			act.bubble,
			CFrame.new(0.42, 1.5, 0.1),
			{
				finish = "clear",
				line = false,
			}
		)
		put(
			"glint",
			Small.bead(w, 0.032, 0xFFFFFF, { sides = 5, rows = 3 }),
			act.bubble,
			CFrame.new(0.42 + 0.05, 1.5 + 0.07, 0.1 - 0.1),
			{ finish = "glow", line = false }
		)
		-- (A blob of foam with a tail, shaded like the heap: a single round flake looked like a hole in her hair.)
		local drops = {
			{ 0, 0, 0, 0.15 },
			{ 0.13, 0.08, -0.01, 0.1 },
			{ -0.12, 0.09, -0.01, 0.11 },
			{ 0.03, 0.22, -0.02, 0.08 },
		}
		local lumps = {}
		for i, one in drops do
			lumps[i] = F.egg(one[1], one[2], one[3], one[4], one[4], one[4] * 0.7)
		end
		local flake = w.Skin.over(
			F.join(0.03, table.unpack(lumps)),
			{ -0.27, -0.19, -0.14, 0.27, 0.34, 0.14 },
			0.09,
			{ colour = foam }
		)
		w.Cut.split(flake, function(x, y)
			local low = -1
			for _, one in drops do
				low = max(
					low,
					one[4] * 0.95
						- sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2)
						- (y - one[2]) * 0.9
						- one[4] * 0.95
				)
			end
			return low * 0.5
		end, shade)
		put("flake", flake, act.flake, CFrame.new(0.18, 0.62, 1.2), { line = 0.028 })
	end,
}
