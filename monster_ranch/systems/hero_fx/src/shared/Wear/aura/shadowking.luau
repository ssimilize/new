--!native
--[[
	Nap Court: her shadow has the ears of a cat, and eyes. Three small ones live in it: they rise out of the floor, look who is
	there, yawn, fall asleep and sink back. When she runs they follow her like small sharks, ears and eyes only. In the air the
	shadow is a carpet, and they ride on it.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)
local Umbra = require(Build.Umbra)

local V = Vector3.new
local sin, rad, exp, clamp = math.sin, math.rad, math.exp, math.clamp

local ROWS = {
	{ at = V(-1.95, 0, -0.9), air = V(-1.35, 0, 2.3), size = 0.6, kind = 1, turn = rad(-10) },
	{ at = V(2.45, 0, 0.25), air = V(1.4, 0, 2.0), size = 0.7, kind = 2, turn = rad(10) },
	{ at = V(0.95, 0, -2.3), air = V(0.1, 0, 3.0), size = 0.5, kind = 3, turn = rad(4) },
}
-- One turn of a cat: when it is up, what it does.
local ROUND = { up = 0.4, look = 2.3, yawn = 3.25, nap = 5.6, down = 6.1, cycle = 7.4 }

return {
	id = "shadowking",
	slot = "aura",
	name = "Nap Court",
	line = "Three shadow cats live in your shadow and nap at your feet.",
	set = "shadowking",
	tier = 3,
	channels = { "main", "second", "accent", "glow", "metal" },
	budget = { particles = 16, parts = 24, lights = 1 },
	start = function(kit)
		local state: any = { ones = {}, open = 0, wide = 1 }
		local count = if kit.own then 3 else 2
		local rows = {}
		for i = 1, count do
			local row = ROWS[i]
			rows[i] = row
			state.ones[i] = {
				body = Umbra.small(kit, row.kind),
				face = Toon.flip(kit, {
					Umbra.face(kit, "gulp"),
					Umbra.face(kit, "yawn"),
					Umbra.face(kit, "nap"),
					Umbra.face(kit, "proud"),
				}),
				hole = Umbra.puddle(kit),
				out = 0,
				late = (i - 1) * 2.45,
			}
		end
		state.pack = Pack.new(kit, rows, "glide")
		state.floor = Umbra.floor(kit)
		state.eyes = Toon.flip(kit, { Umbra.floorEyes(kit, "nap"), Umbra.floorEyes(kit, "wide") })
		state.low, state.spot = kit:Point(), kit:Point()
		state.zeds = kit:Spray(state.spot, {
			sprite = "z",
			rate = 1.1,
			life = { 1.3, 1.7 },
			speed = { 0.7, 1.1 },
			size = { { 0, 0 }, { 0.25, 0.42 }, { 0.8, 0.55 }, { 1, 0 } },
			colour = kit.mix(kit.colours.accent, 0xFFFFFF, 0.45),
			from = "up",
			spread = 14,
			glow = 0.4,
		})
		state.stars = kit:Spray(state.low, {
			sprite = "star",
			rate = 2.5,
			life = { 1.2, 2 },
			speed = { 0.6, 1.6 },
			size = { { 0, 0 }, { 0.3, 0.26 }, { 1, 0 } },
			colour = { kit.colours.accent, 0xFFFFFF },
			from = "up",
			spread = 24,
			glow = 0.6,
		})
		state.low.Size = V(3, 0.2, 3)
		state.light = kit:Light(state.low, { range = 8, strength = 0, colour = kit.colours.accent })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local air, here = pack.air, pack.here
		local run = clamp((pack.speed - 3) / 6, 0, 1)

		-- Her shadow. It looks at who looks at it; on the way it is drawn out behind her.
		local carpet: CFrame
		if air then
			local feet = kit.hero:Feet()
			local way = Pack.yaw(feet.LookVector)
			local place = here + V(0, -0.75 + 0.12 * sin(t * 2.2), 0)
			carpet = CFrame.new(place)
				* CFrame.Angles(0, way, 0)
				* CFrame.Angles(rad(-6 + 4 * sin(t * 3.1)), 0, rad(5) * sin(t * 2.3))
				* CFrame.new(0, 0, 1.7)
		else
			local floor = pack.floor or here.Y
			local to = if pack.quiet then Pack.yaw(pack.eye) else pack.look + math.pi
			state.turn = Pack.turn(state.turn or to, to, 1 - exp(-dt * 6))
			-- The ears point away from who looks.
			carpet = CFrame.new(here.X, floor + 0.03, here.Z) * CFrame.Angles(0, state.turn, 0)
			carpet *= CFrame.new(0, 0, if pack.quiet then 0.35 else -0.7 * run)
		end
		state.wide += ((if air then 1.05 else 1) - state.wide) * (1 - exp(-dt * 7))
		local size = 2.45 * state.wide * shown * (0.35 + 0.65 * much)
		local pulse = 1 + 0.02 * sin(t * 2.1)
		if shown > 0.03 then
			local scale = V(size * pulse * (1 - 0.14 * run), 1, size * (2 - pulse) * (1 + 0.3 * run))
			state.floor:Put(carpet, scale)
			-- Mostly it sleeps; now and then it looks, and when she walks it has to.
			state.look = (state.look or 0) + dt
			local awake = run > 0.2 or air or state.look % 6.5 > 4.3
			local blink = Ease.bump(t % 2.7, 0, 0.16, 0.07)
			state.eyes:Show(
				if awake and blink < 0.5 then 2 else 1,
				carpet * CFrame.new(0, 0.05, 0),
				V(scale.X, 1, scale.Z)
			)
		else
			state.floor:Hide()
			state.eyes:Hide()
		end

		local sleeper: Vector3? = nil
		for i, one in state.ones do
			local mine = pack.ones[i]
			local row = mine.row
			local r = (t + one.late) % ROUND.cycle
			local mood, want = 1, 0
			if air then
				want = 1
				mood = if (t + one.late) % 5 < 3.6 then 4 else 2
			elseif run > 0.15 then
				-- Ears and eyes only: small sharks.
				want, mood = 0.5, 1
			elseif r < ROUND.down then
				want = 1
				mood = if r < ROUND.look then (if r > 1.5 then 4 else 1) elseif r < ROUND.yawn then 2 else 3
			end
			-- Up quickly and a little too far, down slowly.
			local pull = if want > one.out then 70 else 22
			one.speed = ((one.speed or 0) + (want - one.out) * pull * dt)
				* exp(-dt * (if want > one.out then 9 else 8))
			one.out = clamp(one.out + one.speed * dt * 3, 0, 1.15)
			local up = one.out * shown
			local s = row.size * (0.5 + 0.5 * much)
			local foot: CFrame
			if air then
				foot = carpet * CFrame.new(row.air.X, 0.05, row.air.Z - 2.6)
			else
				foot = CFrame.new(mine.place + V(0, 0.03, 0))
			end
			if up > 0.04 then
				local stand = foot.Position + V(0, s * (-0.95 + 2.45 * math.min(up, 1.15)), 0)
				local tall = if mood == 2
					then 1 + 0.12 * sin(clamp((r - ROUND.look) / 0.95, 0, 1) * math.pi)
					else 1
				tall *= 1 + 0.025 * sin(t * 3 + i * 2)
				local lean = if mood == 3 and not air
					then 0.13 * sin(t * 1.4 + i)
					else 0.05 * sin(t * 2.4 + i)
				local top = V(0, 1, 0) + pack.eye * 0
				if air then
					top = V(0, 1, 0) + mine.fast * 0.004
				end
				local own = Toon.upright(kit, stand, top) * CFrame.Angles(0, 0, lean)
				local scale = V(s / math.sqrt(tall), s * tall, 0.3)
				one.body:Put(own, scale)
				one.face:Show(mood, one.body:On(own, scale), scale)
				if mood == 3 and up > 0.8 and not sleeper then
					sleeper = stand + V(0, s * 0.9, 0)
				end
			else
				one.body:Hide()
				one.face:Hide()
			end
			-- Where it comes out of the floor.
			local hole = s * 1.05 * clamp(up * 2.4, 0, 1)
			if hole > 0.05 and not air then
				one.hole:Put(foot, V(hole, 1, hole * 0.8))
			else
				one.hole:Hide()
			end
		end
		state.zeds:Rate(if sleeper then shown else 0)
		if sleeper then
			kit:Put(state.spot, CFrame.new(sleeper))
		end
		state.stars:Rate(much * shown)
		kit:Put(state.low, CFrame.new(here + V(0, 0.4, 0)))
		state.light.Brightness = 0.55 * much * shown
	end,
}
