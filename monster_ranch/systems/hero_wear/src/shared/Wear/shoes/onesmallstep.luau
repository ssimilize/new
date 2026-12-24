--!native
--[[
	One Small Step: thick boots with three rings around the shaft, on soles that have been broken out of the moon: golden below, with
	pores. Two crumbs circle each ankle; when she lands they jump up and take their time to come down. Page: design/hero/lands/moon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Lunar = require(Build.Lunar)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, clamp = math.rad, math.sin, math.cos, math.abs, math.clamp

local X = 0.36

local function min0(speed: number): number
	return math.min(speed, 24)
end

return {
	id = "onesmallstep",
	slot = "shoes",
	name = "One Small Step",
	set = "fallsup",
	tier = 4,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local far, Move = w.far, w.Move
		local k = Lunar.colours(w)
		for side = 1, -1, -2 do
			local cx = X * side
			local bind = Foot.bind(w, { ankle = 0.4, soft = 0.1, toe = 0.2 })
			local plain = if side > 0 then k.day else k.night
			local function put(shape: any, name: string, how: any, more: any?)
				local own = {
					name = name,
					bind = how,
					line = 0.032,
					thin = false,
					far = true,
					finish = "matt",
					tones = false,
				}
				for key, v in more or {} do
					(own :: any)[key] = v
				end
				w:Put(shape, own)
			end

			-- ── The sole ──
			local sole = w.Loft.make({
				{ 0.0, 0.2, 0.4, 0.27, cx, -0.05 },
				{ 0.02, 0.27, 0.5, 0.33, cx, -0.05 },
				{ 0.1, 0.3, 0.535, 0.36, cx, -0.05 },
				{ 0.17, 0.285, 0.52, 0.345, cx, -0.05 },
				{ 0.18, 0.2, 0.4, 0.26, cx, -0.05 },
			}, {
				sides = if far then 9 else 22,
				crisp = 50,
				top = false,
				wave = function(degrees, row)
					return if row == 2 or row == 3 then 1 + 0.045 * Lunar.rough(degrees, 5 + side) else 1
				end,
				colour = k.crust,
			})
			if not far then
				w.Cut.split(sole, function()
					return 1
				end, function(x, y, z)
					if y > 0.145 then
						return plain -- (dust on its upper edge)
					end
					return Lunar.crust(w, x, y, z)
				end)
			end
			put(sole, "sole", bind)

			-- ── The boot: a round toe, a shaft of three rings ──
			local boot = w.Loft.make({
				{ 0.14, 0.255, 0.48, 0.3, cx, -0.05 },
				{ 0.24, 0.265, 0.49, 0.31, cx, -0.05 },
				{ 0.34, 0.25, 0.42, 0.295, cx, -0.04 },
				{ 0.42, 0.225, 0.28, 0.27, cx, -0.01 },
			}, { sides = if far then 9 else 20, crisp = 180, colour = plain, bottom = false, top = false })
			if not far then
				Lunar.on(w, boot, { side = side, size = 0.3, seed = 31 + side })
			end
			put(boot, "boot", bind)
			local rows = {}
			for i = 0, if far then 1 else 2 do
				local y = 0.36 + i * 0.125
				for _, one in
					if far
						then { { 0, 0.22 }, { 0.07, 0.27 } }
						else { { 0, 0.215 }, { 0.025, 0.262 }, { 0.06, 0.275 }, { 0.1, 0.262 } }
				do
					local r = one[2] + 0.012 * i
					table.insert(rows, { y + one[1], r, r * 1.03, r * 1.06, cx, 0 })
				end
			end
			table.insert(rows, { rows[#rows][1] + 0.025, 0.2, 0.205, 0.21, cx, 0 })
			local shaft = w.Loft.make(rows, {
				sides = if far then 7 else 16,
				crisp = 60,
				colour = plain,
				bottom = false,
				top = false,
			})
			if not far then
				Lunar.on(w, shaft, {
					side = side,
					size = 0.34,
					seed = 34 + side,
					first = function(_, y)
						-- The uppermost one is gold; between them it is dark.
						local d = (y - 0.36) % 0.125
						if d < 0.012 or d > 0.113 then
							return w.ink
						end
						return if y > 0.61 then k.gold else nil
					end,
				})
			end
			put(shaft, "shaft", w.Bind.limb("leg", side), { line = 0.028 })

			-- ── What circles it ──
			local ankle = (if side > 0 then "right" else "left") .. "ankle"
			local middle = V(cx, 0.5, 0)
			local chain = w:Chain({
				name = "stones" .. side,
				kind = "own",
				above = ankle,
				points = { middle, middle + V(0, 0.3, 0) },
				move = function(_, s)
					local own, dt = s.own, s.dt
					own.turn = (own.turn or 0) + (34 + min0(s.speed) * 5) * math.min(dt, 0.1)
					-- She lands, and they do not think of it.
					local up = Move.spring(own, "up", clamp(abs(s.jolt.Y) * 0.0045, 0, 0.42), 5, 0.24, dt)
					return CFrame.new(0, up + 0.03 * sin(s.time * 1.3 + side), 0)
						* CFrame.Angles(rad(9 * side), rad(own.turn * side), 0)
				end,
			})
			if not far then
				for i, one in { { 40, 0.44, 0.075, 0.02 }, { 205, 0.4, 0.05, 0.14 } } do
					local a = rad(one[1])
					put(
						Small.move(
							w,
							Lunar.crumb(w, one[3], { seed = i + 5 * side, side = side }),
							CFrame.new(cx + sin(a) * one[2] * side, 0.5 + one[4], -cos(a) * one[2])
								* CFrame.Angles(i, 1, i)
						),
						"stone",
						w.Hair.pin(chain, 1),
						{ line = 0.018 }
					)
				end
			end
		end
		w:Cover(w.Field.pair(w.Field.column({
			{ -0.1, 0.24, 0.44, 0.3, X, -0.05 },
			{ 0.34, 0.22, 0.36, 0.28, X, -0.05 },
			{ 0.7, 0.19, 0.2, 0.21, X, 0 },
		}, 0.02)))
	end,
}
