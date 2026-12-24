--!native
--[[
	The Last Bit: a tube of paint, rolled up from below down to the very last. Somebody lives in the last bit: a sausage of coral with
	two eyes. It looks out, comes out farther when nobody asks for it, and is back in the tube at once when she flies off.
	Page: design/hero/lands/painted.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Paint = require(Build.Paint)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, abs, min, max, sqrt, clamp =
	math.rad, math.sin, math.abs, math.min, math.max, math.sqrt, math.clamp

local NECK = 1.16 -- where the tube ends
local GLAD = { use = 1.4, star = 1.2, cheer = 1.6, love = 1.6, laugh = 1.2, gift = 1.4 }

return {
	id = "lastbit",
	slot = "hand",
	name = "The Last Bit",
	set = "nearlydone",
	tier = 4,
	sound = "splat",
	channels = { "metal", "accent", "glow", "main" },
	make = function(w)
		local c, mix, Move, Cut = w.colours, w.Colour.mix, w.Move, w.Cut
		local far = w.far
		local held
		held = Held.new(w, {
			lean = 12,
			bones = { { at = V(0, NECK, 0) }, { at = V(0, NECK + 0.3, 0), from = 2 } },
			move = function(i, s)
				local own, dt, t = s.own, s.dt, s.time
				local joy = GLAD[s.event]
				local glad = joy ~= nil and s.since < joy
				if i == 1 then
					local bold = (t * 0.12) % 1 > 0.55
					local want = if glad then 0.34 elseif s.flat > 0.5 then -0.4 elseif bold then 0.16 else 0
					local out = Move.spring(own, "out", want, if glad then 13 else 7, 0.3, dt)
					local side =
						Move.spring(own, "side", clamp(s.jolt.X * 0.07 - s.turn * 0.08, -16, 16), 9, 0.14, dt)
					return CFrame.new(0, out, 0) * CFrame.Angles(0, rad(16 * sin(t * 0.7)), rad(side * 0.4))
				end
				-- The part that looks out bends: it looks about, and dances when something good happens.
				local x =
					Move.spring(own, "x", clamp(s.jolt.Z * 0.08 - s.jolt.Y * 0.04, -20, 20), 10, 0.12, dt)
				local z = Move.spring(own, "z", clamp(s.jolt.X * 0.09 - s.turn * 0.1, -26, 26), 10, 0.12, dt)
				local dance = if glad then 20 * sin(t * 13) else 0
				return CFrame.Angles(
					rad(x + 5 * sin(t * 1.3)),
					rad(22 * sin(t * 0.55)),
					rad(z + 9 * sin(t * 1.9) + dance)
				)
			end,
		})
		local tin, dark = c.metal, mix(c.metal, w.ink, 0.4)
		local function own(name: string, more: any?): any
			local put = { name = name, line = 0.03, thin = false, far = true, finish = "satin" } :: any
			for k, v in more or {} do
				put[k] = v
			end
			return put
		end

		-- ── The tube: flat where it is empty, fat where the last bit is ──
		local tube = w.Loft.make({
			{ -0.42, 0.25, 0.03, 0.03 },
			{ -0.2, 0.15, 0.06, 0.06 },
			{ 0.02, 0.12, 0.075, 0.075 },
			{ 0.2, 0.25, 0.09, 0.09 },
			{ 0.42, 0.31, 0.18, 0.18 },
			{ 0.68, 0.3, 0.26, 0.26 },
			{ 0.95, 0.29, 0.29, 0.29 },
			{ 1.0, 0.27, 0.27, 0.27 },
			{ 1.04, 0.16, 0.16, 0.16 },
			{ 1.08, 0.17, 0.17, 0.17 },
			{ NECK + 0.02, 0.17, 0.17, 0.17 },
			{ NECK + 0.03, 0.13, 0.13, 0.13 },
			{ NECK - 0.02, 0.1, 0.1, 0.1 },
		}, {
			sides = if far then 7 else 16,
			crisp = 55,
			top = false,
			colour = function(row)
				return if row >= 12 then w.ink else tin
			end,
		})
		if not far then
			-- Creases where it has been pressed.
			Cut.split(tube, function(x, y, _)
				local best = -0.1
				for i, one in { { 0.1, 0.5 }, { 0.24, -0.35 }, { 0.36, 0.25 }, { -0.12, -0.3 } } do
					local d = abs(y - one[1] - x * one[2] - 0.02 * sin(x * 14 + i))
					best = max(best, 0.013 * (1 - (x / 0.28) ^ 2) - d)
				end
				return best
			end, dark)
			Cut.split(tube, function(x, y, z)
				return if y > 0.42 or z > 0 then -0.1 else min(0.028 - abs(x - 0.07 - y * 0.14), y + 0.35)
			end, 0xFFFFFF)
			-- The label: what is in it, and a pencil line under the name nobody can read.
			local function label(grow: number): any
				return function(_: number, y: number): number
					return 0.17 + grow - abs(y - 0.68)
				end
			end
			Cut.split(tube, label(0.012), mix(c.glow, w.ink, 0.7))
			Cut.split(tube, label(0), c.glow)
			Cut.split(tube, function(x, y, z)
				local u, v = math.atan2(x, abs(z)) * 0.28, y - 0.7
				return min(0.085 - abs(v - u * 0.2), u + 0.16, 0.15 + 0.03 * sin(v * 70) - u)
			end, c.accent)
			Cut.split(tube, function(x, y, z)
				local u = math.atan2(x, abs(z)) * 0.28
				return min(0.008 - abs(y - 0.565 - 0.012 * sin(u * 50)), 0.15 - abs(u))
			end, mix(c.glow, w.ink, 0.6))
			-- Fine ribs around the neck, and one light on the shoulder.
			Cut.split(tube, function(_, y)
				return if y < 1.06 then -0.1 else 0.008 - abs((y - 1.07) % 0.034 - 0.017)
			end, dark)
			Cut.split(tube, function(x, y, z)
				return min(0.05 - abs(math.atan2(x, -z) * 0.28 - 0.12), 0.055 - abs(y - 0.925))
			end, 0xFFFFFF)
		end
		held:Put(tube, own("tube"))
		-- Rolled up from below: three turns.
		held:Put(
			Small.move(
				w,
				w.Loft.make({ { -0.29, 0.075 }, { -0.28, 0.105 }, { 0.28, 0.105 }, { 0.29, 0.075 } }, {
					sides = if far then 6 else 10,
					crisp = 40,
					colour = tin,
				}),
				CFrame.new(0, -0.47, -0.05) * CFrame.Angles(0, 0, rad(90))
			),
			own("roll")
		)

		-- ── The last bit ──
		local bones = held.chain.bones
		local soft = w.Bind.soft
		local path = {}
		for i = 0, (if far then 3 else 7) do
			local t = i / (if far then 3 else 7)
			path[i + 1] = V(0.03 * sin(t * 4), NECK - 0.36 + 1.0 * t, 0)
		end
		local END = path[#path]
		local bit = Clay.roll(w, path, function(t)
			return 0.118 + 0.022 * sin(t * 15) * (1 - t) + 0.055 * max(t - 0.55, 0) ^ 0.6
		end, { colour = c.accent, uneven = 0, sides = 12, ink = 9, ends = 0.82 })
		if not far then
			local tone = Paint.tone(c.accent)
			-- Pressed out in rings; a hard light along its side.
			Cut.split(bit, function(x, _, z)
				return -0.35 + (x * 0.8 - z * 0.3) * -7
			end, tone)
			Cut.split(bit, function(x, y, z)
				return if z > 0
					then -0.1
					else 0.017 - sqrt((x - 0.075) ^ 2 + max(abs(y - END.Y + 0.3) - 0.1, 0) ^ 2)
			end, 0xFFFFFF)
			local ey, ex = END.Y - 0.055, 0.075
			local function eye(r: number, dx: number, dy: number, high: number): any
				return function(x: number, y: number, z: number): number
					return if z > 0
						then -0.1
						else r - sqrt((abs(x) - ex - dx) ^ 2 + ((y - ey - dy) / high) ^ 2)
				end
			end
			Cut.split(bit, eye(0.066, 0, 0, 1.3), w.ink)
			Cut.split(bit, eye(0.053, 0, 0, 1.36), 0xFFFFFF)
			Cut.split(bit, eye(0.032, -0.008, -0.008, 1.3), w.ink)
			Cut.split(bit, eye(0.011, 0.004, 0.018, 1), 0xFFFFFF)
			Cut.split(bit, function(x, y, z)
				local d = sqrt(x * x + (y - ey + 0.085) ^ 2)
				return if z > 0 or y > ey - 0.09 then -0.1 else 0.036 - d
			end, mix(c.accent, w.ink, 0.72))
		end
		held:Put(
			bit,
			own("bit", {
				line = 0.028,
				tones = false,
				bind = function(_: number, y: number, _: number, out: { number }): number
					local share = soft(NECK + 0.14, NECK + 0.42, y)
					out[1], out[2], out[3], out[4] = bones[2], 1 - share, bones[3], share
					return 2
				end,
			})
		)
		-- And a little that has stuck to the rim.
		if not far then
			held:Put(
				Paint.drop(w, V(0.15, NECK + 0.02, -0.08), 0.24, 0.05, c.accent),
				own("run", { line = 0.02, tones = false })
			)
		end
	end,
}
