--!native
--[[
	Hung Out to Dry: two poles stuck into her hair, a washing line between them behind her head, and on it the washing of somebody who is
	as tall as a thumb: a sock, a shirt with one button, a pair of trousers. It flies when she runs. Page: design/hero/lands/fluff.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Fluff = require(Systems.HeroWear.Build.Fluff)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Small = require(Build.Small)
local Tube = require(Build.Tube)
local V = Vector3.new
local rad, sin, clamp, abs, floor, sqrt, max =
	math.rad, math.sin, math.clamp, math.abs, math.floor, math.sqrt, math.max

-- Counted from the middle of the head. Static keeps the line off her hair.
local POLE = V(1.42, 1.5, 0.62)
local FOOT = V(1.0, 0.3, 0.12)
-- (The wool reaches 1.36 back at the height of the line and 1.51 where the washing ends: all of it hangs behind that.)
local LINE = {
	V(1.42, 1.42, 0.62),
	V(1.12, 1.32, 1.24),
	V(0.42, 1.24, 1.66),
	V(-0.42, 1.24, 1.66),
	V(-1.12, 1.32, 1.24),
	V(-1.42, 1.42, 0.62),
}
-- The washing: { place on the line, how far it is turned }
local WASH = { { V(-1.05, 1.3, 1.3), -42 }, { V(0, 1.215, 1.7), 0 }, { V(1.05, 1.3, 1.3), 42 } }

return {
	id = "hungout",
	slot = "hat",
	name = "Hung Out to Dry",
	set = "tumbledry",
	tier = 4,
	channels = { "second", "accent", "main", "metal" },
	make = function(w)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local list: { any } = { { "hat", V(0, 0.5, 0.2), Act.loose({ much = 0.7 }) } }
		for i, one in WASH do
			list[i + 1] = {
				"wash" .. i,
				one[1],
				function(s: any, own: any): CFrame
					-- It hangs by its pegs: what it does is swing around the line, late, and flutter.
					local fast = clamp((s.speed - 4) / 22, 0, 1)
					local out = Act.spring(
						own,
						"o",
						clamp(s.air.Z * 2.4 - s.jolt.Z * 0.05 - s.jolt.Y * 0.06, -24, 78),
						9,
						0.14,
						s.dt
					)
					out += fast * 9 * sin(s.time * 17 + i * 1.9) + 5 * sin(s.time * 1.5 + i)
					local side =
						Act.spring(own, "s", clamp(s.jolt.X * 0.06 - s.turn * 0.05, -20, 20), 10, 0.16, s.dt)
					local turn = CFrame.Angles(0, rad(one[2]), 0)
					return turn * CFrame.Angles(rad(-out), 0, rad(side)) * turn:Inverse()
				end,
				"hat",
			}
		end
		local act = Act.new(w, list)
		Fluff.soft(w, function()
			local wood = mix(c.accent, c.main, 0.62)
			local dark = mix(wood, w.ink, 0.6)
			local function put(name: string, shape: any, place: any, more: any?)
				local own = table.clone(place)
				own.name, own.line, own.far, own.thin, own.finish = name, 0.026, true, false, "matt"
				for k, v in more or {} do
					own[k] = v
				end
				w:Put(shape, own)
			end
			local here = Small.at(w, Vector3.zero)
			here.bind = act.hat

			-- ── The poles: clothes props with a fork ──
			for side = 1, -1, -2 do
				local foot, top = V(FOOT.X * side, FOOT.Y, FOOT.Z), V(POLE.X * side, POLE.Y, POLE.Z)
				local way = (top - foot).Unit
				put("pole", (Tube.make(w, {
					path = { foot, foot:Lerp(top, 0.5) + V(0.03 * side, 0, 0), top + way * 0.06 },
					wide = { 0.05, 0.056, 0.05 },
					sides = 7,
					rings = 5,
					blunt = true,
					colour = wood,
				})), here)
				-- A ball of wool on its end, so that nobody hurts anybody.
				local ball = Fluff.ball(
					w,
					0.135,
					{ seed = 3 + side, size = 0.12, deep = 0.02, rows = if far then 4 else 6 }
				)
				local pom = ball:Loft({ sides = if far then 6 else 11, colour = c.accent })
				ball:Paint(pom, { colour = c.accent, shade = mix(c.accent, c.second, 0.42) })
				local place = Small.at(w, top + way * 0.14)
				place.bind = act.hat
				put("pom", pom, place)
			end

			-- ── The line ──
			put(
				"line",
				(Tube.make(w, { path = LINE, wide = 0.024, sides = 4, rings = 15, colour = c.metal })),
				here,
				{ line = 0.016 }
			)

			-- ── The washing ──
			local function cloth(outline: any, colour: number, middle: any): any
				return Small.slab(w, outline, {
					thick = 0.07,
					rim = 0.16,
					side = colour,
					border = colour,
					face = colour,
					middle = middle,
				})
			end
			local function on(shape: any, over: any)
				if not far then
					w.Cut.split(shape, function()
						return 1
					end, over)
				end
			end
			-- (Each hangs below its place on the line: y 0 is the line.)
			local sock = cloth({
				{ -0.13, 0.03, true },
				{ 0.13, 0.03, true },
				{ 0.14, -0.3 },
				{ 0.17, -0.43 },
				{ 0.1, -0.55 },
				{ -0.06, -0.58 },
				{ -0.26, -0.56 },
				{ -0.31, -0.45 },
				{ -0.24, -0.37 },
				{ -0.13, -0.33 },
			}, c.accent, { 0.0, -0.4 })
			on(sock, function(x, y)
				if y < -0.33 and (x > 0.06 or x < -0.2) then
					return c.second
				elseif y > -0.05 then
					return c.second
				end
				return if (y * 9) % 1 < 0.45 then c.main else c.accent
			end)
			local shirt = cloth({
				{ -0.17, 0.03, true },
				{ -0.06, -0.02 },
				{ 0.06, -0.02 },
				{ 0.17, 0.03, true },
				{ 0.42, -0.13, true },
				{ 0.35, -0.3, true },
				{ 0.21, -0.22, true },
				{ 0.23, -0.6, true },
				{ -0.23, -0.6, true },
				{ -0.21, -0.22, true },
				{ -0.35, -0.3, true },
				{ -0.42, -0.13, true },
			}, c.main, { 0, -0.18 })
			on(shirt, function(x, y, _)
				if abs(y + 0.52) < 0.022 then
					return c.second
				elseif abs(x) < 0.17 and y > -0.05 + 0.0 and sqrt(x * x + (y - 0.03) ^ 2) < 0.095 then
					return c.second
				end
				-- On it a heart, as large as the shirt allows.
				local p, q = abs(x) / 0.12, (y + 0.3) / 0.12
				local heart = p * p + (q - 0.62 * sqrt(max(p, 0))) ^ 2
				return if heart < 0.82 then c.accent else c.main
			end)
			local pants = cloth({
				{ -0.2, 0.03, true },
				{ 0.2, 0.03, true },
				{ 0.27, -0.55, true },
				{ 0.05, -0.57, true },
				{ 0, -0.26, true },
				{ -0.05, -0.57, true },
				{ -0.27, -0.55, true },
			}, c.second, { 0, -0.12 })
			on(pants, function(x, y)
				if y > -0.045 then
					return dark
				elseif (x - 0.13) ^ 2 + (y + 0.37) ^ 2 < 0.0042 then
					return c.accent -- (patched, by somebody who cannot sew)
				end
				local u, v = (x + 0.02) * 11, y * 11
				return if (u - floor(u) - 0.5) ^ 2 + (v - floor(v) - 0.5) ^ 2 < 0.045
					then c.main
					else c.second
			end)
			for i, shape in { sock, shirt, pants } do
				local one = WASH[i]
				local turn = CFrame.Angles(0, rad(one[2]), 0)
				local place = Small.at(w, one[1], turn)
				place.bind = act["wash" .. i]
				put("wash", shape, place, { line = 0.024, tones = false })
				-- Pegs: a head above the line, two legs below it.
				for _, x in if far then {} else (if i == 1 then { 0 } else { -0.13, 0.13 }) do
					local peg = w.Loft.make({
						{ -0.13, 0.03, 0.05 },
						{ -0.02, 0.04, 0.062 },
						{ 0.06, 0.034, 0.05 },
						{ 0.1, 0.045, 0.055 },
						{ 0.15, 0.02, 0.025 },
					}, {
						sides = if far then 4 else 6,
						crisp = 60,
						colour = if i == 2 then wood else c.main,
					})
					local spot = Small.at(w, one[1], turn * CFrame.new(x, 0, 0))
					spot.bind = act["wash" .. i]
					put("peg", peg, spot, { line = 0.018, tones = false })
				end
			end
		end)
	end,
}
