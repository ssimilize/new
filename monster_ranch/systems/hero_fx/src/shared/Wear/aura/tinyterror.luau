--!native
--[[
	Tiny City: cardboard houses stand round her feet, a car goes round and round, a helicopter circles about her head. Every now
	and then all houses get a fright at once. When she runs they grow legs and hurry after her. In the air the helicopter comes
	along; it has the car on a rope.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)
local Toys = require(Build.Toys)

local V = Vector3.new
local sin, cos, floor, clamp, pi, exp = math.sin, math.cos, math.floor, math.clamp, math.pi, math.exp
local at, hop = Ease.at, Ease.hop

local ROWS = {
	{ at = V(-1.75, 0, -1.15), air = V(0, -2, 3), size = 1.0, kind = 1 },
	{ at = V(1.85, 0, -0.75), air = V(0, -2, 3), size = 1.05, kind = 2 },
	{ at = V(-2.35, 0, 0.75), air = V(0, -2, 3), size = 1.15, kind = 4 },
	{ at = V(2.45, 0, 0.95), air = V(0, -2, 3), size = 1.0, kind = 3 },
	{ at = V(0.35, 0, 2.3), air = V(0, -2, 3), size = 1.2, kind = 2 },
}
local ROUND, FRIGHT = 7, 4.4
local CALM, OH, RUN = 1, 2, 3

return {
	id = "tinyterror",
	slot = "aura",
	name = "Tiny City",
	line = "Cardboard houses round your feet. When you run, they run too.",
	set = "tinyterror",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 12, parts = 40, lights = 1 },
	start = function(kit)
		local state: any = { ones = {}, shades = {}, in_air = 0 }
		local rows = {}
		for i = 1, if kit.own then 5 else 3 do
			local row = ROWS[i]
			rows[i] = row
			state.ones[i] = Toon.flip(kit, {
				Toys.house(kit, row.kind, "calm"),
				Toys.house(kit, row.kind, "oh"),
				Toys.house(kit, row.kind, "run1"),
				Toys.house(kit, row.kind, "run2"),
			})
			state.shades[i] = Toon.shade(kit)
			Toon.rest()
		end
		state.cars = {}
		for i = 1, if kit.own then 2 else 1 do
			state.cars[i] = Toon.flip(kit, { Toys.car(kit, i), Toys.car(kit, i, true) })
		end
		state.copter = Toon.flip(
			kit,
			{ Toys.copter(kit, 1), Toys.copter(kit, 2), Toys.copter(kit, 1, true), Toys.copter(kit, 2, true) }
		)
		state.rope = Toon.thing(kit, "tinyterror.rope", function(w, c)
			local card, k = Toon.card(w), Toys.colours(w, c)
			card:Fill({ -0.05, 0, 0.05, 0, 0.05, -1, -0.05, -1 }, k.ink)
			return card.shape
		end, { line = 0, tones = false })
		state.pack = Pack.new(kit, rows, "hop")
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 5,
			life = { 0.3, 0.6 },
			speed = { 1, 2.5 },
			size = { { 0, 0.15 }, { 0.4, 0.4 }, { 1, 0 } },
			colour = { 0xE8D3B0, 0xD9B07A },
			from = "ring",
			drag = 4,
			glow = 0,
		})
		state.light = kit:Light(state.spot, { range = 8, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local floorY = pack.floor
		state.in_air += ((if pack.air then 1 else 0) - state.in_air) * (1 - exp(-dt * 9))
		local ground = 1 - state.in_air
		local p = t % ROUND
		local afraid = pack.quiet and p > FRIGHT and p < FRIGHT + 1.3
		for i, flip in state.ones do
			local mine = pack.ones[i]
			local row = mine.row
			local size = row.size * shown * (0.7 + 0.3 * much) * ground
			if size < 0.05 or not floorY then
				flip:Hide()
				state.shades[i]:Hide()
				continue
			end
			local wide, tall = mine.wide, mine.tall
			local lift = mine.lift
			local mood = CALM
			if pack.speed > 2.5 or mine.hop < 1 then
				mood = RUN + floor(t * 9 + i) % 2
			elseif afraid then
				-- One after the other they jump, then they tremble.
				local s = p - FRIGHT - 0.05 * i
				mood = if s > 0 then OH else CALM
				lift += 0.5 * hop(at(s, 0, 0.28))
				tall *= 1 + 0.2 * hop(at(s, 0, 0.28))
				wide *= if s > 0.3 then 1 + 0.04 * sin(t * 45 + i) else 1
			end
			local place = V(mine.place.X, floorY + 0.03 + lift, mine.place.Z)
			local lean = clamp(-mine.fast:Dot(kit:Facing(pack.here).RightVector) * 0.02, -0.25, 0.25)
			flip:Show(
				mood,
				Toon.upright(kit, place) * CFrame.Angles(0, 0, lean),
				V(size * wide, size * tall, 0.4)
			)
			state.shades[i]:Put(
				CFrame.new(place.X, floorY + 0.03, place.Z),
				V(0.62, 1, 0.4) * size * (1 - 0.4 * lift)
			)
		end

		-- The car goes round. It is seen from the side: to the right before her, to the left behind her.
		local here = pack.here
		local view = Toon.upright(kit, here)
		local right = -view.RightVector -- the right of the picture
		local out = view.LookVector -- towards who looks
		local copter
		if pack.air then
			-- The helicopter behind her, on its right side because she flies away; the car hangs from it.
			local back = pack.way * -0.05
			copter = here
				+ V(0, 0.4 + 0.25 * sin(t * 2), 0)
				+ (if back.Magnitude > 3 then back.Unit * 3 else back)
				+ right * (1.9 + 0.3 * sin(t * 1.3))
			state.copter_at = if state.copter_at
				then state.copter_at:Lerp(copter, 1 - exp(-dt * 12))
				else copter
			copter = state.copter_at
			local swing = 0.35 * sin(t * 2.6)
			local size = 0.62 * shown * much
			local hook = copter - V(0, 0.42 * size, 0)
			local low = hook + (right * sin(swing) - V(0, cos(swing), 0)) * 1.1
			state.rope:Put(Toon.along(kit, hook, low), V(1, 1.1, 0.3))
			state.cars[1]:Show(
				1,
				Toon.upright(kit, low - V(0, 0.62 * size, 0)) * CFrame.Angles(0, 0, swing),
				V(0.55, 0.55, 0.3) * shown
			)
			if state.cars[2] then
				state.cars[2]:Hide()
			end
			state.copter:Show(
				floor(t * 14) % 2 + 1,
				Toon.upright(kit, copter) * CFrame.Angles(0, 0, 0.08 * sin(t * 3)),
				V(size, size, 0.4)
			)
		else
			state.copter_at = nil
			state.rope:Hide()
			local small = shown * (0.7 + 0.3 * much) * (if pack.speed > 6 then 0 else 1)
			state.small = (state.small or 0) + (small - (state.small or 0)) * (1 - exp(-dt * 7))
			for i, car in state.cars do
				local a = t * 1.15 + (i - 1) * pi
				local far = 3.25
				local place = here + right * (cos(a) * far) + out * (-sin(a) * far)
				local along = -sin(a) -- how fast to the right
				local wide = clamp(along * 2.2, -1, 1)
				local size = 0.42 * state.small
				local bob = 1 + 0.05 * sin(t * 22 + i)
				if floorY and size > 0.04 and math.abs(wide) > 0.03 then
					-- (it turns on its way: seen from before or behind it is narrow)
					car:Show(
						if wide > 0 then 1 else 2,
						Toon.upright(kit, V(place.X, floorY + 0.11, place.Z)),
						V(size * math.abs(wide), size * bob, 0.25)
					)
				else
					car:Hide()
				end
			end
			local a = -t * 0.9
			local size = 0.62 * state.small
			copter = here + right * (cos(a) * 2.5) + out * (sin(a) * 1.9) + V(0, 4.9 + 0.3 * sin(t * 1.7), 0)
			if size > 0.04 then
				local way = if sin(a) > 0 then 1 else -1
				state.copter:Show(
					floor(t * 14) % 2 + (if way > 0 then 1 else 3),
					Toon.upright(kit, copter) * CFrame.Angles(0, 0, -0.12 * way),
					V(size, size, 0.4)
				)
			else
				state.copter:Hide()
			end
		end
		if afraid and not state.was then
			state.dust:Burst(5)
		end
		state.was = afraid
		kit:Put(state.spot, CFrame.new(here.X, (floorY or here.Y) + 0.5, here.Z))
		state.light.Brightness = 0.35 * much * shown * ground
	end,
}
