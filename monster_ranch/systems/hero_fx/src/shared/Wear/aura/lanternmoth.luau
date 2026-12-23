--!native
--[[
	House of Moths: a small paper lantern goes with her, asleep. Moths of the same paper circle round it; now and then one gets
	tired and sits down on her head, and one on the lantern, which opens its eyes, looks, and falls asleep again. When she runs
	they come after the light in a row, in the air as well.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Moths = require(Build.Moths)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, abs, exp, clamp = math.sin, math.cos, math.abs, math.exp, math.clamp
local soft, bump = Ease.soft, Ease.bump

local ROUND = 11
local FLY = {
	{ far = 1.05, tall = 0.35, pace = 1.9, coat = 1, size = 0.36 },
	{ far = 1.35, tall = 0.6, pace = -1.5, coat = 3, size = 0.31 },
	{ far = 0.95, tall = -0.45, pace = 2.2, coat = 2, size = 0.28 },
	{ far = 1.6, tall = 0.9, pace = 1.25, coat = 1, size = 0.33 },
	{ far = 1.45, tall = -0.7, pace = -1.7, coat = 3, size = 0.27 },
}

return {
	id = "lanternmoth",
	slot = "aura",
	name = "House of Moths",
	line = "Paper moths circle your lantern. One of them likes your hair.",
	set = "lanternmoth",
	tier = 3,
	channels = { "main", "second", "accent", "glow" },
	budget = { particles = 8, parts = 24, lights = 1 },
	start = function(kit)
		local state: any = { moths = {}, face = 1 }
		state.pack = Pack.new(kit, { { at = V(2.75, 3.9, -0.2), air = V(2.3, -0.3, 2.0) } }, "float")
		state.lantern = Toon.flip(
			kit,
			{ Moths.lantern(kit, "sleep"), Moths.lantern(kit, "wake"), Moths.lantern(kit, "wink") }
		)
		Toon.rest()
		for i = 1, if kit.own then 5 else 3 do
			state.moths[i] = { wings = Moths.wings(kit, FLY[i].coat), body = Moths.body(kit) }
		end
		state.low = kit:Point()
		state.dust = kit:Spray(state.low, {
			sprite = "spark",
			rate = 4,
			life = { 0.8, 1.5 },
			speed = { 0.2, 0.7 },
			size = { { 0, 0 }, { 0.3, 0.2 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFF6D8 },
			from = "ball",
			gravity = 0.8,
			glow = 0.6,
		})
		state.light = kit:Light(state.low, { range = 9, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local hero, t = kit.hero, kit.time
		local shown = pack.shown
		local one = pack.ones[1]
		local place = one.place
		local view = Toon.upright(kit, place)
		local right = -view.RightVector
		local out = view.LookVector
		local swing = 0.1 * sin(t * 1.9) + clamp(-one.fast:Dot(right) * 0.03, -0.4, 0.4)
		local size = 0.58 * shown * (0.75 + 0.25 * pack.much)
		-- Two of them have a rest: number 1 on her head, number 2 on the lantern.
		local p = t % ROUND
		local calm = if pack.quiet and not pack.air then 1 else 0
		state.calm = (state.calm or 0) + (calm - (state.calm or 0)) * (1 - exp(-dt * 6))
		local hair = bump(p, 2.2, 6.4, 0.7) * state.calm
		local roof = bump(p, 5.0, 9.4, 0.7) * state.calm
		local mood = if roof > 0.95 and p > 6 and p < 8.6 then (if p > 7.5 then 3 else 2) else 1
		local nod = 0.05 * roof * sin(p * 9) * (if p < 6.2 then 1 else 0)
		if size > 0.03 then
			state.lantern:Show(
				mood,
				view * CFrame.Angles(0, 0, -swing),
				V(size * (1 + nod), size * (1 - nod), 0.4)
			)
		else
			state.lantern:Hide()
		end
		local middle = (view * CFrame.Angles(0, 0, -swing) * CFrame.new(0, -1.42 * size, 0)).Position
		for i, moth in state.moths do
			local own = FLY[i]
			local a = t * own.pace + i * 2.1
			local want = middle
				+ right * (own.far * cos(a) * 1.2)
				+ out * (own.far * sin(a) * 0.8)
				+ V(0, own.tall * 0.8 + 0.22 * sin(a * 2.3 + i) + 0.1 * sin(t * 7 + i), 0)
			if i == 3 or i == 5 then
				-- These two like her better than the lamp.
				local b = t * own.pace * 0.55 + i * 2.4
				want = pack.here
					+ right * (2.3 * cos(b))
					+ out * (1.8 * sin(b))
					+ V(
						0,
						(if pack.air then 0.2 else (if i == 3 then 2.2 else 4.6))
							+ 0.5 * sin(b * 1.7 + i)
							+ 0.1 * sin(t * 7 + i),
						0
					)
			end
			local sit = 0
			if i == 1 then
				sit = soft(hair)
				local head = hero:Head()
				want = want:Lerp(head.Position + V(0, 1.12, 0) + right * -0.42 + out * 0.5, sit)
			elseif i == 2 then
				sit = soft(roof)
				want = want:Lerp(place + V(0, 0.02, 0) + out * 0.12, sit)
			end
			local at = moth.place or want
			if (want - at).Magnitude > 14 then
				at = want
			end
			-- They come after the light, one later than the other.
			local now = at:Lerp(want, 1 - exp(-dt * (if sit > 0.9 then 26 else 13 - i * 1.4)))
			local fast = (now - at) / math.max(dt, 1e-3)
			moth.place = now
			moth.lean = (moth.lean or 0)
				+ (clamp(fast:Dot(right) * 0.12, -0.7, 0.7) - (moth.lean or 0)) * (1 - exp(-dt * 8))
			local flap = if sit > 0.9
				then 0.62 + 0.38 * sin(t * 2.2 + i)
				else 0.3 + 0.7 * abs(cos(t * 13 + i * 1.7))
			local big = 1.3 * own.size * shown * (0.8 + 0.2 * pack.much)
			if big > 0.03 then
				local cf = Toon.upright(kit, now)
					* CFrame.Angles(0, 0, moth.lean + (if sit > 0.5 then 0.16 else 0))
				moth.wings:Put(cf, V(big * flap, big, 0.3))
				moth.body:Put(moth.wings:On(cf, V(big, big, 0.3)), V(big, big, 0.3))
			else
				moth.wings:Hide()
				moth.body:Hide()
			end
		end
		state.light.Brightness = 0.9 * shown * pack.much * (1 + 0.06 * sin(t * 5.3))
		kit:Put(state.low, CFrame.new(middle))
		state.dust:Rate(shown * pack.much)
	end,
}
