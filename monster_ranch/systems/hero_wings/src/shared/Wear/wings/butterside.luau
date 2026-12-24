--!native
--[[
	Butter Side Out: two slices of golden toast as large as her back, a pat of butter melting on each; one has been tried
	already. Standing the butter slides down very slowly, until the toaster jumps (the same nine seconds as hat/toasterhood) and
	the slices with it. In the flight they beat like shutters, in a dive they lie flat on her back.
]]
local Puff = require(script.Parent.Parent.Parent.Build.Puff)
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)

local V = Vector3.new

local THICK = 0.27
local ROOT = V(0.42, 1.72, 1.02)
-- Her right slice as one sees it from behind, clockwise, from the lower inner corner.
local LOW = {
	{ 0.06, 1.6 },
	{ 0.05, 2.2 },
	{ 0.07, 2.86 },
	{ 0.2, 3.2 },
	{ 0.5, 3.48 },
	{ 0.95, 3.69 },
	{ 1.4, 3.75 },
}
local WHOLE = { { 1.85, 3.68 }, { 2.17, 3.46 }, { 2.35, 3.14 }, { 2.33, 2.84 } }
local TRIED = {
	{ 1.59, 3.745 },
	{ 1.6, 3.6 },
	{ 1.7, 3.48 },
	{ 1.86, 3.45 },
	{ 1.8, 3.29 },
	{ 1.88, 3.17 },
	{ 2.03, 3.16 },
	{ 2.03, 3.03 },
	{ 2.13, 2.94 },
	{ 2.31, 2.97 },
	{ 2.31, 2.8 },
}
local HIGH = {
	{ 2.12, 2.52 },
	{ 1.97, 2.26 },
	{ 1.94, 1.9 },
	{ 1.92, 1.64 },
	{ 1.76, 1.53 },
	{ 1.45, 1.61 },
	{ 1.12, 1.65 },
	{ 0.8, 1.54 },
	{ 0.5, 1.44 },
	{ 0.2, 1.43 },
}
local MELT = {
	{ 0.86, 2.85 },
	{ 0.84, 2.66 },
	{ 0.93, 2.56 },
	{ 1.03, 2.6 },
	{ 1.09, 2.5 },
	{ 1.11, 2.22 },
	{ 1.18, 2.12 },
	{ 1.26, 2.2 },
	{ 1.27, 2.44 },
	{ 1.34, 2.42 },
	{ 1.37, 2.32 },
	{ 1.43, 2.27 },
	{ 1.49, 2.34 },
	{ 1.5, 2.54 },
	{ 1.63, 2.63 },
	{ 1.66, 2.82 },
	{ 1.5, 3.0 },
	{ 1.0, 3.02 },
}

return {
	id = "butterside",
	slot = "wings",
	name = "Butter Side Out",
	set = "toasted",
	tier = 3,
	channels = { "second", "accent", "glow" },
	make = function(w)
		local Cut, Colour, Move = w.Cut, w.Colour, w.Move
		local c = w.colours
		local bread, crust, butter = c.second, c.accent, c.glow
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local place = CFrame.new(0, 0, 0.98 + THICK / 2) * CFrame.Angles(0, math.rad(-9 * side), 0)
			local face = place:Inverse()
			-- (Cut where it hangs: what is painted on a shape does not travel with it.)
			local function flat(frame: CFrame, rule: any): any
				return function(x: number, y: number, z: number): number
					local p = frame * V(x, y, z)
					return rule(p.X, p.Y)
				end
			end
			-- Counter-clockwise for the kit; the mirror turns the way round by itself.
			local function line(...: any): { { number } }
				local out = {}
				for _, list in { ... } do
					for _, p in list do
						table.insert(out, { p[1] * side, p[2] })
					end
				end
				if side > 0 then
					local back = {}
					for n = #out, 1, -1 do
						table.insert(back, out[n])
					end
					return back
				end
				return out
			end
			local slice = line(LOW, if side > 0 then TRIED else WHOLE, HIGH)
			local melt = {}
			for n, p in MELT do
				melt[n] = { p[1] * side, p[2] }
			end
			if side < 0 then
				local back = {}
				for n = #melt, 1, -1 do
					table.insert(back, melt[n])
				end
				melt = back
			end
			local edge, pool = Cut.poly(slice), Cut.poly(melt)

			local chain = w:Chain({
				name = "toast",
				kind = "own",
				side = side,
				above = "waist",
				points = { ROOT * flip, V(1.2, 2.8, 1.25) * flip, V(1.7, 3.5, 1.3) * flip },
				from = { 0, 1 },
				move = function(i: number, s: any): CFrame
					local own, dt, flat, k = s.own, s.dt, s.flat, s.side
					local t = (s.time - (if k > 0 then 0 else 0.07)) % 9
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					if i == 2 then
						-- The butter: it slips, and the jump of the toaster throws it back up.
						local slid = if t < 6 then t / 6 else 0
						local fall = math.clamp(s.jolt.Y * 0.004, -0.1, 0.1)
						local at =
							Move.spring(own, "slid", slid * 0.13 + fall, if t > 6 then 16 else 7, 0.3, dt)
						return CFrame.new(0, -at, 0)
					end
					-- The jump: up out of the slot, one a little later than the other.
					local jump = if t > 6 and t < 6.6 then math.sin((t - 6) / 0.6 * math.pi) else 0
					local up = Move.spring(own, "up", jump * (1 - flat) + s.open * 0.4, 18, 0.35, dt)
					local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.05 * k, -8, 8), 8, 0.5, dt)
					local lift = Move.spring(own, "lift", math.clamp(s.jolt.Y * 0.06, -10, 12), 11, 0.35, dt)
					local tilt = Move.spring(own, "tilt", flat * (52 - 44 * dive), 9, 0.6, dt)
					local stroke = Move.beat(s.phase) * flat * (1 - dive) * (s.beat / 24)
					local calm = math.sin(s.time * 1.4 + k * 0.5) * (1 - flat)
					return CFrame.new(0, 0.3 * up, 0.14 * flat)
						* Move.turn(tilt, 0, 0)
						* Move.turn(
							0,
							-k * (4 * flat + 7 * calm * 0.3),
							k * (lift + lean + 17 * stroke + 1.4 * calm - 6 * up + 5 * flat)
						)
				end,
			})
			local stiff, soft = w.Bind.bone(chain.bones[1]), w.Bind.bone(chain.bones[2])

			-- ── The bread ──
			local toast = Puff.make({
				line = slice,
				deep = THICK,
				rim = 0.8,
				steps = if w.far then { 0.5 } else { 0.9, 0.5 },
				middle = { 1.1 * side, 2.55 },
				colour = bread,
				crisp = 50,
			})
			toast = Puff.at(toast, place)
			Cut.split(
				toast,
				flat(face, function(x, y)
					return 0.15 - edge(x, y)
				end),
				crust
			)
			-- A golden brown between crumb and crust, and the shine of the butter around the pool.
			if not w.far then
				Cut.split(
					toast,
					flat(face, function(x, y)
						return pool(x, y) + 0.03
					end),
					Colour.mix(crust, bread, 0.35)
				)
			end
			w:Put(toast, {
				name = "toast",
				bind = stiff,
				line = 0.038,
				thin = false,
				far = true,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local p = face * V(x, y, z)
						-- Only the crust has a dark side: below, and where the slice turns away.
						return math.min(0.155 - edge(p.X, p.Y), 0.03 - edge(p.X + 0.03, p.Y - 0.085))
					end,
				},
			})

			-- ── The butter: a pool that runs, the pat on top; both go through the slice and show on either side ──
			local pond = Puff.make({
				line = melt,
				deep = THICK + 0.1,
				rim = 0.86,
				steps = if w.far then { 0.5 } else { 0.78, 0.4 },
				middle = { 1.27 * side, 2.72 },
				colour = Colour.mix(butter, bread, 0.62),
				crisp = 40,
			})
			w:Put(Puff.at(pond, place), {
				name = "melt",
				bind = soft,
				line = false,
				thin = false,
				far = true,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local p = face * V(x, y, z)
						return 0.03 - pool(p.X, p.Y - 0.035)
					end,
				},
			})
			local HALF = 0.31
			local square = {}
			for n, q in
				{
					{ -1, -0.82 },
					{ -0.82, -1 },
					{ 0.82, -1 },
					{ 1, -0.82 },
					{ 1, 0.82 },
					{ 0.82, 1 },
					{ -0.82, 1 },
					{ -1, 0.82 },
				}
			do
				square[n] = { q[1] * HALF, q[2] * HALF }
			end
			local pat = Puff.make({
				line = square,
				deep = THICK + 0.32,
				rim = 0.86,
				steps = { 0.84 },
				colour = function(_: number, _: number, share: number): number
					return if share > 0.95 then Colour.mix(butter, bread, 0.45) else butter
				end,
				crisp = 30,
			})
			local on = place * CFrame.new(1.25 * side, 2.92, 0) * CFrame.Angles(0, 0, math.rad(-15 * side))
			local from = on:Inverse()
			pat = Puff.at(pat, on)
			Cut.split(
				pat,
				flat(from, function(x, y)
					-- One white light in the upper corner.
					return math.min(0.035 - math.abs(x * side + y * 0.2 + 0.19), 0.12 - math.abs(y - 0.08))
				end),
				Colour.mix(butter, 0xFFFFFF, 0.75)
			)
			w:Put(pat, {
				name = "butter",
				bind = soft,
				line = 0.022,
				thin = false,
				far = true,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local p = from * V(x, y, z)
						return -0.24 - p.Y
					end,
				},
			})
		end
	end,
}
