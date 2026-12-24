--!native
--[[
	Roll with It: a lint roller nearly as tall as she is, and everything it has met so far sticks to it: a button, a coin, a feather, a
	thread, and a very small duck that does not mind. It rolls when she runs. Page: design/hero/lands/fluff.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Fluff = require(Build.Fluff)
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, sqrt, clamp, atan2, floor =
	math.rad, math.sin, math.cos, math.abs, math.sqrt, math.clamp, math.atan2, math.floor

local LOW, HIGH, R = 0.34, 1.34, 0.265 -- the roll

return {
	id = "rollwithit",
	slot = "hand",
	name = "Roll with It",
	set = "tumbledry",
	tier = 3,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local c, mix, Move, Cut = w.colours, w.Colour.mix, w.Move, w.Cut
		local far = w.far
		local black = w.ink
		Fluff.soft(w, function()
			local held
			held = Held.new(w, {
				lean = 13,
				bones = { { at = V(0, LOW, 0) } },
				move = function(_, s)
					local own = s.own
					-- Quick when she is, and one whole round whenever she asks for it.
					own.roll = (own.roll or 0) + (s.speed * 9 + 6) * math.min(s.dt, 0.1)
					local wag = Move.spring(own, "w", clamp(s.jolt.X * 0.05, -6, 6), 12, 0.2, s.dt)
					return Move.turn(0, own.roll % 360 + Held.round(s, 0.9, 2), wag)
				end,
			})
			local function own(name: string, more: any?): any
				local put = { name = name, line = 0.03, thin = false, far = true, finish = "matt" } :: any
				for k, v in more or {} do
					put[k] = v
				end
				return put
			end

			-- ── The handle: a lilac grip with rings, chrome above it ──
			local grip = w.Loft.make({
				{ -1.02, 0.05 },
				{ -1.0, 0.1 },
				{ -0.9, 0.125 },
				{ -0.5, 0.092 },
				{ -0.1, 0.092 },
				{ 0.1, 0.115 },
				{ 0.14, 0.09 },
			}, { sides = if far then 6 else 12, crisp = 60, colour = c.second, bottom = false })
			if not far then
				Cut.split(grip, function(_, y)
					return if y > 0 or y < -0.86 then -0.1 else 0.012 - abs((y + 0.045) % 0.13 - 0.065)
				end, mix(c.second, black, 0.45))
				Cut.split(grip, function(x, y, z)
					return 0.032 - sqrt((y + 0.93) ^ 2 + x * x + (if z > 0 then 1 else 0))
				end, black)
			end
			held:Put(grip, own("grip"))
			held:Put(
				w.Loft.make({
					{ 0.12, 0.05 },
					{ 0.13, 0.062 },
					{ 0.24, 0.062 },
					{ 0.25, 0.2 },
					{ 0.31, 0.215 },
					{ 0.32, 0.1 },
				}, {
					sides = if far then 6 else 14,
					crisp = 50,
					colour = c.metal,
					bottom = false,
					top = false,
				}),
				own("cap", { finish = "satin", line = 0.028 })
			)

			-- ── The roll: paper with fine lines, and the end of it stands off ──
			local roll = w.Loft.make({
				{ LOW - 0.01, R - 0.06 },
				{ LOW, R },
				{ LOW + 0.33, R },
				{ LOW + 0.66, R },
				{ HIGH, R },
				{ HIGH + 0.01, R - 0.05 },
				{ HIGH - 0.03, R - 0.09 },
				{ HIGH - 0.03, 0.01 },
			}, { sides = if far then 8 else 18, crisp = 50, colour = c.main, bottom = false, top = false })
			if not far then
				local paper, line = mix(c.main, 0xFFFFFF, 0.5), mix(c.second, c.main, 0.4)
				local seed = 0
				Cut.split(roll, function()
					return 1
				end, function(x, y, z)
					local r = sqrt(x * x + z * z)
					if y > HIGH - 0.035 and r < R - 0.02 then
						return if r > R - 0.075
							then c.accent
							elseif r < 0.06 then black
							else mix(c.second, black, 0.35)
					end
					local a = atan2(x, z)
					local d = (y + a * 0.035) / 0.15
					if d - floor(d) < 0.1 then
						return line
					end
					-- What has stuck to it already: hairs, crumbs.
					local n = math.noise(a * 3.1, y * 9, 5 + seed)
					if abs(n) < 0.016 and math.noise(a * 2, y * 3, 9) > 0.1 then
						return mix(c.second, black, 0.55)
					elseif math.noise(a * 9, y * 26, 2) > 0.66 then
						return c.second
					end
					return paper
				end)
			end
			local top = 2
			held:Put(roll, own("roll", { tones = false }), top)
			-- A place on it: degrees around (0 = away from her), height. A slab put there looks out.
			local function on(degrees: number, y: number, out: number): CFrame
				local a = rad(degrees)
				local way = V(sin(a), 0, -cos(a))
				local p = way * (R + out) + V(0, y, 0)
				return CFrame.lookAt(p, p + way)
			end
			local function round(r: number, many: number): any
				local list = {}
				for i = 0, many - 1 do
					local a = 2 * math.pi * i / many
					list[i + 1] = { sin(a) * r, cos(a) * r }
				end
				return list
			end
			if not far then
				held:Put(
					Clay.roll(
						w,
						{
							V(0.02, HIGH - 0.02, -R - 0.005),
							V(0.1, HIGH - 0.4, -R - 0.03),
							V(0.03, LOW + 0.12, -R - 0.005),
						},
						0.012,
						{
							colour = c.accent,
							uneven = 0,
							sides = 4,
							ink = 3,
							ends = 1,
						}
					),
					own("thread", { line = 0.012, tones = false, at = CFrame.Angles(0, rad(-64), 0) }),
					top
				)
			end
			if not far then -- (from afar only the duck is left of it all)
				-- A button.
				local button = Small.slab(w, round(0.135, 14), {
					thick = 0.06,
					rim = 0.2,
					side = c.accent,
					border = c.accent,
					face = mix(c.accent, 0xFFFFFF, 0.22),
				})
				do
					Cut.split(button, function(x, y)
						return 0.022 - sqrt((abs(x) - 0.037) ^ 2 + (abs(y) - 0.037) ^ 2)
					end, black)
				end
				held:Put(
					button,
					own(
						"button",
						{ at = on(24, 1.06, 0.01) * CFrame.Angles(0, 0, 0.4), line = 0.024, tones = false }
					),
					top
				)
				-- A coin.
				local coin = Small.slab(w, round(0.1, 12), {
					thick = 0.045,
					rim = 0.2,
					side = c.metal,
					border = c.metal,
					face = mix(c.metal, 0xFFFFFF, 0.5),
				})
				do
					Cut.split(coin, function(x, y)
						-- (A paw on it, as on all money here.)
						local pad = 0.03 - sqrt(x * x + ((y + 0.02) * 1.3) ^ 2)
						local toe = 0.013 - sqrt((abs(abs(x) - 0.022) - 0.012) ^ 2 + (y - 0.026) ^ 2)
						return math.max(pad, toe)
					end, mix(c.metal, black, 0.6))
				end
				held:Put(coin, own("coin", { at = on(-128, 0.62, 0.008), line = 0.022, tones = false }), top)
				-- A feather.
				local feather = Small.slab(w, {
					{ 0, -0.24, true },
					{ 0.055, -0.1 },
					{ 0.075, 0.06 },
					{ 0.03, 0.22 },
					{ -0.02, 0.27, true },
					{ -0.05, 0.12 },
					{ -0.045, -0.08 },
				}, {
					thick = 0.03,
					rim = 0.3,
					side = c.second,
					border = c.second,
					face = mix(c.second, 0xFFFFFF, 0.4),
				})
				held:Put(
					feather,
					own(
						"feather",
						{
							at = on(150, 0.92, 0.03) * CFrame.Angles(0.22, 0, -0.5),
							line = 0.02,
							tones = false,
						}
					),
					top
				)
			end
			-- The duck. It sits at the upper end and looks out.
			local duck = w.Shape.new()
			local white = mix(c.main, 0xFFFFFF, 0.6)
			duck:Add(
				w.Loft.make({
					{ -0.1, 0.03 },
					{ -0.08, 0.1, 0.13, 0.13 },
					{ 0, 0.125, 0.16, 0.17 },
					{ 0.07, 0.08, 0.1, 0.14 },
					{ 0.09, 0.02 },
				}, {
					sides = if far then 6 else 10,
					crisp = 180,
					colour = white,
				}),
				CFrame.identity
			)
			local head = Small.ball(w, 0.095, white, { sides = 10, rows = 6 })
			if not far then
				Cut.split(head, function(x, y, z)
					return if z > 0 then -0.1 else 0.02 - sqrt((abs(x) - 0.045) ^ 2 + (y - 0.018) ^ 2)
				end, black)
			end
			duck:Add(head, CFrame.new(0, 0.14, -0.08))
			duck:Add(
				w.Loft.make({ { 0, 0.036, 0.02 }, { 0.05, 0.046, 0.02 }, { 0.08, 0.03, 0.012 } }, {
					sides = if far then 4 else 7,
					crisp = 60,
					colour = c.accent,
				}),
				CFrame.new(0, 0.12, -0.155) * CFrame.Angles(rad(-90), 0, 0)
			)
			held:Put(duck, own("duck", { at = on(-46, HIGH - 0.2, 0.1), line = 0.022, tones = false }), top)
		end)
	end,
}
