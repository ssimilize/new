--!native
--[[
	The Hoard: her treasure flies. Odd socks with felt wings and button eyes go round her in a slanting ring, low before her, high
	behind her, and each one tries to catch the one before it by the heel. Where she stands still the rest of the hoard comes
	out of the ground at her feet. In the air they follow her in a long wavy line.
]]
local Build = script.Parent.Parent.Parent.Build
local Pack = require(Build.Pack)
local Socks = require(Build.Socks)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, pi, abs, exp = math.sin, math.cos, math.pi, math.abs, math.exp

return {
	id = "dragonlord",
	slot = "aura",
	name = "The Hoard",
	line = "Odd socks with wings go round you and snap at each other's heels.",
	set = "dragonlord",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 14, parts = 45, lights = 1 },
	start = function(kit)
		local state: any = { ones = {}, still = 0 }
		for i = 1, if kit.own then 4 else 2 do
			state.ones[i] = {
				body = Toon.flip(kit, {
					Socks.puppet(kit, i, false),
					Socks.puppet(kit, i, true),
					Socks.puppet(kit, i, false, true),
					Socks.puppet(kit, i, true, true),
				}),
				wing = Toon.flip(kit, { Socks.wing(kit, i), Socks.wing(kit, i, true) }),
				side = 1,
			}
			Toon.rest()
		end
		state.heap = Socks.heap(kit, 3)
		state.pack = Pack.new(kit, {}, "float")
		state.low = kit:Point()
		state.low.Size = V(5, 1, 5)
		state.sparks = kit:Spray(state.low, {
			sprite = "glow",
			rate = 4,
			life = { 0.9, 1.7 },
			speed = { 0.8, 2 },
			size = { { 0, 0 }, { 0.2, 0.17 }, { 0.8, 0.1 }, { 1, 0 } },
			colour = { kit.colours.glow, kit.colours.metal },
			from = "up",
			spread = 24,
			glow = 0.9,
		})
		state.light = kit:Light(state.low, { range = 9, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local many = #state.ones
		local here, eye = pack.here, pack.eye
		local side = V(eye.Z, 0, -eye.X)
		local back = CFrame.Angles(0, pack.look, 0)
		local function angle(i: number): number
			return t * 1.15 + i * 2 * pi / many + 0.36 * sin(t * 1.7 + i * 2.4)
		end
		for i, one in state.ones do
			local a = angle(i)
			local place
			if pack.air then
				local far = 0.9 + i * 0.75
				place = here
					+ back
						* V(2.3 * sin(t * 2.2 - i * 1.5), -1.0 - 0.3 * i + 0.4 * cos(t * 4.4 - i * 3), far)
			else
				-- Low before her, high behind her: her face stays free.
				place = here
					+ side * (3.0 * cos(a))
					+ eye * (2.0 * sin(a))
					+ V(0, 2.9 - 1.95 * sin(a) + 0.2 * sin(t * 5 + i), 0)
			end
			local old = one.place or place
			local now = old:Lerp(place, 1 - exp(-dt * (if pack.air then 13 else 9)))
			if (now - place).Magnitude > 14 then
				now = place
			end
			one.place = now
			local face = Toon.upright(kit, now)
			local go = (now - old) / math.max(dt, 1e-3)
			local right = -go:Dot(face.RightVector)
			if abs(right) > 0.7 then
				one.side = if right > 0 then 1 else -1
			end
			-- It snaps when the one before it is near.
			local gap = (angle(i % many + 1) - a) % (2 * pi)
			local snap = not pack.air and gap < 2 * pi / many - 0.2 and sin(t * 17) > 0
			local size = 0.92 * shown * (0.6 + 0.4 * much)
			if size < 0.05 then
				one.body:Hide()
				one.wing:Hide()
				continue
			end
			local beat = sin(t * (if pack.air then 15 else 11) + i * 1.9)
			local lean = one.side * (0.16 * beat - 0.1) + (if snap then -0.12 * one.side else 0)
			local own = face * CFrame.new(0, 0.1 * -beat, 0) * CFrame.Angles(0, 0, lean)
			one.body:Show((if one.side > 0 then 1 else 3) + (if snap then 1 else 0), own, size)
			one.wing:Show(
				if one.side > 0 then 1 else 2,
				own
					* CFrame.new(one.side * 0.18 * size, -0.02 * size, -0.2)
					* CFrame.Angles(0, 0, one.side * 0.5 * beat),
				V(size * 0.95, size * (0.62 + 0.38 * beat), 0.3)
			)
		end
		-- The rest of the hoard.
		state.still += ((if pack.quiet and pack.floor then 1 else 0) - state.still) * (1 - exp(-dt * 7))
		local up = state.still * shown * (0.5 + 0.5 * much)
		if up > 0.04 then
			local ground = V(here.X, pack.floor or here.Y, here.Z) - eye * 0.9
			state.heap:Put(Toon.upright(kit, ground), V(2.5 * (0.7 + 0.3 * up), 2.7 * up, 0.5))
		else
			state.heap:Hide()
		end
		state.sparks:Rate(much * shown)
		kit:Put(state.low, CFrame.new(here + V(0, 0.6, 0)))
		state.light.Brightness = 0.55 * much * shown
	end,
}
