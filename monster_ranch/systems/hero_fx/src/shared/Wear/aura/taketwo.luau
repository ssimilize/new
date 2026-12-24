--!native
--[[
	Old Stock: scratches, hairs and dust hang about her as on every old film, and a round white light on the ground that is always
	a little late. A cat has found out that whoever stands in the light is the star. It runs once round, sits down in the
	light, looks at us. Then the film slips: everything jumps back a second, and the cat has to do all of that again.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Nitrate = require(Build.Nitrate)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, floor, pi = math.sin, math.cos, math.exp, math.floor, math.pi
local at, soft = Ease.at, Ease.soft

local SIT, LOOK, SLIP, FRIGHT, ROUND = 4.2, 5.4, 6.8, 7.0, 7.9
local WIDE, NEAR = 3.1, 2.1 -- the way of the cat round her
local LINES =
	{ { x = -2.6, tall = 4.6, up = 0.2 }, { x = 2.9, tall = 5.4, up = 0 }, { x = 1.9, tall = 3.4, up = 1.4 } }

return {
	id = "taketwo",
	slot = "aura",
	name = "Old Stock",
	line = "Scratches, dust, and a light that is always late. A cat has noticed the light.",
	set = "taketwo",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 14, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { busy = 0, lines = {} }
		state.spot, state.cat, state.left = Nitrate.spot(kit), Nitrate.cat(kit), Nitrate.cat(kit, true)
		Toon.rest()
		for i = 1, if kit.own then 3 else 1 do
			state.lines[i] = Nitrate.scratch(kit)
		end
		state.hair = Nitrate.hair(kit)
		state.pack = Pack.new(kit, {
			{ at = V(0, 0, 0), run = V(0, 0, 0.4), air = V(0, -1.5, 1.5), late = 0.3 },
			{ at = V(0, 0, 0), run = V(1.6, 0, 2.4), air = V(-1.6, -0.4, 3), late = 0.1 },
		}, "glide")
		state.air = kit:Point()
		state.air.Size = V(6, 5, 4)
		state.dust = kit:Spray(state.air, {
			sprite = "crumb",
			rate = 9,
			life = { 0.35, 0.8 },
			speed = { 0.2, 0.9 },
			size = { { 0, 0.13 }, { 1, 0.13 } },
			colour = { kit.colours.second, kit.colours.main, kit.colours.glow },
			from = "ball",
			glow = 0,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t = kit.time
		local tick = Nitrate.tick(t)
		local size0 = pack.shown * (0.5 + 0.5 * pack.much)
		local air = pack.air
		state.busy += ((if air or pack.speed > 4 then 1 else 0) - state.busy) * (1 - exp(-dt * 5))
		local busy = state.busy > 0.5
		local out = pack.eye
		local right = V(0, 1, 0):Cross(out)
		local floorY = pack.floor or pack.here.Y

		-- ─── The light. Somebody up there turns it by hand ───
		local lit = pack.ones[1].place
		local place = V(lit.X, 0, lit.Z)
		if not state.light or (place - state.light).Magnitude > 14 then
			state.light = place
		end
		state.light = state.light:Lerp(place, 1 - exp(-dt * 2.4))
		local drift = right * (0.5 * sin(t * 0.9)) + out * (0.3 * cos(t * 0.7))
		local r = 2.7 * size0 * (1 + 0.02 * ((tick * 12) % 2))
		if r > 0.05 and pack.floor and not air then
			local spot = state.light + drift
			state.spot:Put(CFrame.new(spot.X, floorY + 0.05, spot.Z), V(r, 1, r))
		else
			state.spot:Hide()
		end

		-- ─── The cat ───
		local clock = t % ROUND
		local own = if clock > SLIP then clock - 5.6 else clock -- (the film has slipped)
		if clock > FRIGHT then
			own = 99
		end
		own = Nitrate.tick(own)
		local n = floor(tick * 12) % 4 + 1
		local where, from, back
		if busy then
			where = pack.ones[2].place
			if not air then
				where = V(where.X, floorY, where.Z)
			end
			local way = where - (state.last or where)
			if way.Magnitude > 0.02 then
				state.back = way:Dot(right) < 0
			end
			state.last = where
			back = state.back
		else
			state.last = nil
			-- Round her, behind her too, and then into the middle of the light before her.
			local s = at(own, 0.3, SIT)
			local a = -pi / 2 + 2 * pi * s * 1.0 + 0.4
			from = V(cos(a) * WIDE, 0, sin(a) * NEAR * -1 + 0.2)
			local seat = V(1.5, 0, 2.2)
			local go = soft(at(own, SIT - 0.7, SIT))
			from = from:Lerp(seat, go)
			back = -sin(a) < 0 -- (whether it runs to the left)
			if go > 0 then
				back = from.X > seat.X
			end
			if own >= LOOK and own < 90 then
				n = 6
			elseif own >= SIT and own < 90 then
				n = 5
			elseif own > 90 then
				-- Back where it began, and it does not know how.
				from, n = V(3, 0, 0.4), 7
				back = false
			end
			where = V(state.light.X, floorY, state.light.Z):Lerp(V(pack.here.X, floorY, pack.here.Z), 0.6)
				+ right * from.X
				+ out * from.Z
		end
		local size = 0.86 * size0
		if size > 0.04 then
			local jump = if n == 7 then 0.4 * Ease.hop(at(clock, FRIGHT, FRIGHT + 0.3)) else 0
			local look = Toon.upright(kit, where + V(0, 0.05 + jump, 0))
			back = back and n < 5
			state.cat:Show(if back then 0 else n, look, V(size, size, 0.3))
			state.left:Show(if back then n else 0, look, V(size, size, 0.3))
		else
			state.cat:Hide()
			state.left:Hide()
		end

		-- ─── What lies on the film: each stands for one picture or for a few ───
		local beat = floor(t * 12)
		for i, line in state.lines do
			local row = LINES[i]
			local shown = (beat * 7 + i * 5) % 11 < 4
			if shown and size0 > 0.3 then
				local x = row.x + 0.25 * sin(beat * 3.1 + i)
				line:Put(
					Toon.upright(
						kit,
						V(pack.here.X, pack.here.Y + row.up, pack.here.Z) + right * x + out * 0.6
					),
					V(1.6, row.tall * size0, 0.3)
				)
			else
				line:Hide()
			end
		end
		local h = beat // 9
		if h % 3 ~= 0 and size0 > 0.3 then
			local side = if h % 2 == 0 then 1 else -1
			state.hair:Put(
				Toon.upright(
					kit,
					pack.here
						+ right * (side * (2.3 + 0.4 * sin(h * 2.3)))
						+ out * 0.8
						+ V(0, 2.4 + 1.6 * sin(h * 1.7), 0)
				) * CFrame.Angles(0, 0, h * 1.9 + 0.1 * (beat % 2)),
				V(0.9, 0.9, 0.3) * size0
			)
		else
			state.hair:Hide()
		end
		kit:Put(state.air, CFrame.new(pack.here + V(0, 2.6, 0)))
		state.dust:Rate(if size0 > 0.5 then 1 else 0)
	end,
}
