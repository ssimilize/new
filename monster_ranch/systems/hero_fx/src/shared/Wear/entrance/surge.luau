--!native
--[[
	Lit: a candle as fat as a barrel drops out of the sky, somebody lights it, it burns down in one second, and she is what was
	burning. Three seconds.
]]
local Build = script.Parent.Parent.Parent.Build
local Candle = require(Build.Candle)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, clamp = math.sin, math.cos, math.clamp

local LAND, LIT, BURN, OPEN, FREE = 0.36, 0.66, 0.95, 1.5, 1.72
local FAT, TALL = 2.05, 5.9
local FACE = FAT / 0.325

local function body(kit: any): any
	return Toon.thing(kit, "surge.big", function(w, c)
		return w.Shape.lathe({
			{ 0, 0 },
			{ FAT * 1.1, 0 },
			{ FAT * 1.16, 0.3 },
			{ FAT * 1.03, 1.15 },
			{ FAT, 0.6 * TALL },
			{ FAT * 0.97, TALL - 0.1 },
			{ 0, TALL },
		}, { sides = 30, smooth = 3, colour = c.second, soft = 75 })
	end, { line = 0.07, tones = { level = 0.02, depth = 0.8 } })
end

local function cap(kit: any): any
	return Toon.thing(kit, "surge.cap", function(w, c)
		local shape = w.Shape.new()
		Candle.wax(w, shape, w.Colour.mix(c.second, c.accent, 0.35), FAT * 0.97, 0, {
			{ 24, 0.95, 0.24 },
			{ 58, 1.6, 0.27 },
			{ 95, 1.0, 0.24 },
			{ 128, 1.85, 0.28 },
			{ 165, 1.1, 0.25 },
			{ 200, 1.7, 0.28 },
			{ 236, 1.05, 0.24 },
			{ 268, 1.9, 0.28 },
			{ 304, 1.2, 0.26 },
			{ 338, 0.8, 0.24 },
		}, 0.26, true)
		return shape:Add(
			w.Shape.tube(
				{ { 0, 0.1, 0 }, { 0.03, 0.4, 0 }, { 0.12, 0.72, 0 } },
				0.13,
				{ sides = 8, colour = c.metal, soft = 90 }
			)
		)
	end, { line = 0.07, tones = { level = 0.02, depth = 0.8 } })
end

return {
	id = "surge",
	slot = "entrance",
	name = "Lit",
	line = "A fat candle drops in, burns down in a second, and there you are.",
	set = "surge",
	tier = 2,
	seconds = 3,
	channels = { "second", "main", "tip", "accent", "glow", "metal" },
	budget = { particles = 40, parts = 20, lights = 1 },
	start = function(kit)
		local c = kit.colours
		local state: any = {
			body = body(kit),
			cap = cap(kit),
			faces = Toon.flip(
				kit,
				{ Candle.face(kit, "sad"), Candle.face(kit, "oh"), Candle.face(kit, "joy") }
			),
			fire = Toon.flip(kit, { Candle.flame(kit, 1, true), Candle.flame(kit, -1, true) }),
			pool = Candle.pool(kit),
			drops = {},
			low = kit:Point(),
			spot = kit:Point(),
			done = {},
		}
		for i = 1, if kit.own then 8 else 4 do
			state.drops[i] = Toon.thing(kit, "surge.drop" .. i % 2, function(w)
				return w.Shape.lathe({
					{ 0, -0.26 },
					{ 0.2, -0.16 },
					{ 0.22, 0.02 },
					{ 0.1, 0.24 },
					{ 0, 0.38 + 0.1 * (i % 2) },
				}, {
					sides = 10,
					smooth = 3,
					colour = if i % 2 == 0 then c.second else c.tip,
					soft = 90,
				})
			end, { line = 0.05, tones = { level = 0, depth = 0.8 } })
		end
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 14,
			life = { 0.4, 0.7 },
			speed = { 6, 12 },
			size = { { 0, 0.5 }, { 1, 0.1 } },
			colour = { c.second, c.accent },
			from = "up",
			spread = 70,
			gravity = 26,
			turn = 200,
			glow = 0,
		})
		state.sparks = kit:Spray(state.spot, {
			sprite = "spark",
			n = 22,
			life = { 0.4, 0.9 },
			speed = { 4, 13 },
			size = { { 0, 0.7 }, { 1, 0 } },
			colour = { 0xFFFFFF, c.glow },
			from = "ball",
			drag = 3,
			glow = 0.8,
		})
		state.light =
			kit:Light(state.low, { range = 14, strength = 0, colour = kit.mix(c.glow, 0xFFFFFF, 0.2) })
		kit.hero:Show(0)
		return state
	end,
	step = function(state, dt)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		local feet = hero:Feet()
		local ground = feet.Position
		local function once(name: string, at: number): boolean
			if t >= at and not state.done[name] then
				state.done[name] = true
				return true
			end
			return false
		end
		local function sound(name: string)
			if kit.stage then
				kit.stage.Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })
			end
		end

		-- How high it is and how much of it is left.
		local fall = 1 - Ease.at(t, 0, LAND)
		local high = 30 * fall * (0.35 + 0.65 * fall)
		local wide, tall = Ease.squash(t - LAND, 0.42)
		if t < LAND then
			wide, tall = 0.9, 1.14
		end
		local burnt = Ease.soft(Ease.at(t, BURN, OPEN))
		local melted = Ease.soft(Ease.at(t, FREE, FREE + 0.3))
		local top = TALL * (1 - 0.62 * burnt) * tall
		wide *= 1 + 0.06 * burnt - 0.12 * melted
		local shake = if t > BURN and t < OPEN then 0.03 * sin(t * 60) else 0
		-- What is left of it sinks into its own pool; it does not lie there like a plate.
		local foot = CFrame.new(ground + V(shake, high + 0.02 - 3.3 * melted, 0)) * feet.Rotation
		if melted < 0.98 then
			state.body:Put(foot, V(wide, top / TALL, wide))
			state.cap:Put(foot * CFrame.new(0, top, 0), V(wide, clamp((top - 0.3) / 1.6, 0.12, 1), wide))
		else
			state.body:Hide()
			state.cap:Hide()
		end
		if top > 3.3 then
			local much = clamp((top - 3.3) / 0.8, 0, 1)
			local mood = if t < LIT then 1 elseif t < BURN then 2 else 3
			local at = foot * CFrame.new(0, top - 2.2 * tall - 0.55 * FACE * much * tall, 0)
			state.faces:Show(mood, at, V(FACE * wide, FACE * much * tall, FACE * wide))
		else
			state.faces:Hide()
		end

		-- The flame grows while the wax goes, swallows the place where she is, and stays as her hair.
		local lit = Ease.pop(t - LIT, 0.9)
		if lit > 0 and t < OPEN + 0.3 then
			local size = 1.9 * lit
				+ 3.9 * Ease.into(Ease.at(t, LIT + 0.15, OPEN))
				+ 0.7 * Ease.hop(Ease.at(t, OPEN, OPEN + 0.12))
			local at = (foot * CFrame.new(0, top + 0.3, 0)).Position
			local gone = Ease.soft(Ease.at(t, OPEN + 0.1, OPEN + 0.3))
			size *= 1 - gone
			at = at:Lerp(hero:Head().Position + V(0, 0.9, 0), gone)
			local lean = V(0.18 * sin(t * 13), 1, 0.1 * cos(t * 11))
			local near = Toon.upright(kit, at, lean) * CFrame.new(0, -0.1 * size, -1.6 * (1 - gone))
			state.fire:Show(1 + math.floor(t * 7) % 2, near, V(size * 0.95, size, 1))
		else
			state.fire:Hide()
		end

		-- She shakes the last of it off.
		for i, drop in state.drops do
			local s = t - FREE - 0.16
			if s < 0 then
				continue
			end
			local a = i * 2.4 + 0.5
			local fly = V(
				cos(a) * (3.4 + i % 3) * s,
				1.1 + (5.4 + i % 2 * 1.6) * s - 15 * s * s,
				sin(a) * (3.4 + i % 3) * s
			)
			if fly.Y < 0.1 then
				-- It is a small flat thing now, and then it is nothing.
				drop.lies = (drop.lies or 0) + dt
				drop.at = drop.at or ground + V(fly.X, 0.08, fly.Z)
				local left = 1 - Ease.at(drop.lies, 0.2, 0.6)
				drop:Put(CFrame.new(drop.at), V(1.7, 0.25, 1.7) * left)
			else
				drop:Put(CFrame.new(ground + fly) * CFrame.Angles(s * 5, a, s * 4))
			end
		end

		local pool = Ease.soft(Ease.at(t, BURN, OPEN)) * 2.7 + 0.5 * melted
		pool *= 1 - Ease.into(Ease.at(t, 2.3, 2.95))
		state.pool:Put(CFrame.new(ground + V(0, 0.02, 0)) * feet.Rotation, V(pool, 1, pool))

		kit:Put(state.low, feet * CFrame.new(0, 2.4, -3))
		state.light.Brightness = 1.4 * clamp(lit, 0, 1) * (1 - Ease.at(t, 2.2, 2.9))
		if once("land", LAND) then
			sound("thud")
			kit:Put(state.spot, CFrame.new(ground + V(0, 0.3, 0)))
			state.crumbs:Burst(14)
			if kit.own and kit.stage then
				kit.stage.Camera:Shake(0.25)
			end
		elseif once("lit", LIT) then
			sound("flick")
		elseif once("burn", BURN) then
			sound("sizzle")
			hero:Pose("tuck")
		elseif once("open", OPEN) then
			hero:Show(1)
			hero:Pose("cheer")
			hero.Lift = 1
			sound("fire")
			kit:Put(state.spot, CFrame.new(ground + V(0, 3.6, 0)))
			state.sparks:Burst(22)
		elseif once("free", FREE + 0.1) then
			sound("pop")
		elseif once("wave", 2.1) then
			hero:Pose("wave")
		end
		if t > OPEN then
			hero.Lift = 1 - Ease.soft(Ease.at(t, OPEN + 0.2, 2.4))
		end
	end,
	stop = function(state)
		state.kit.hero.Lift = 0
		state.kit.hero:Show(1)
	end,
}
