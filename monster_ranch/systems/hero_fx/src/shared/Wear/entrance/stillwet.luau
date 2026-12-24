--!native
--[[
	Splat: an empty page flaps open, one drop falls on it, and there is a blot. By accident it has got two legs. And two arms. It has
	got a hat? Two eyes open in it, look left and right whether anybody has seen that, and the blot gets up from the page. It
	shakes itself like a wet dog, the ink flies off, printer's dots run up from the feet, yellow, red and blue, and she is in
	colour. One drop does not want to go.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Inkwell = require(Build.Inkwell)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, pi, min, floor = math.sin, math.cos, math.exp, math.pi, math.min, math.floor
local at, out, into, pop, hop = Ease.at, Ease.out, Ease.into, Ease.pop, Ease.hop

local FALL, LAND, LIMBS, HER, LOOK, RISE = 0.2, 0.54, 0.9, 1.18, 1.4, 1.66
local SHAKE, DOTS, HERE, STAY, GONE = 2.08, 2.22, 2.54, 3.1, 3.45
local LEANS, FRONT = math.rad(27), 1.0 -- how far back the page leans, how far before her its foot is
-- Three drops of what flies off: how far, how high, how large.
local OFF = { { -3.9, 2.6, 0.62 }, { 4.3, 3.2, 0.55 }, { 2.7, 2.0, 0.72 } }

return {
	id = "stillwet",
	slot = "entrance",
	name = "Splat",
	line = "A blot. By accident it looks like you. Then it gets up.",
	set = "stillwet",
	tier = 3,
	seconds = 3.7,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 44, parts = 48, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { come = Come.new(kit), drops = {} }
		state.fall, state.shade = Inkwell.drop(kit), Toon.shade(kit)
		state.shape, state.eyes = Inkwell.shape(kit), Inkwell.eyes(kit)
		Toon.rest()
		state.crown, state.puddle = Inkwell.crown(kit), Inkwell.puddle(kit, 1)
		state.rows, state.page = Inkwell.rows(kit), Inkwell.page(kit, 1)
		for i = 1, 3 do
			state.drops[i] = Inkwell.drop(kit, if i == 3 then "open" else nil)
		end
		state.spot = kit:Point()
		state.spot.Size = V(1.6, 0.2, 1.6)
		state.ink = kit:Spray(state.spot, {
			sprite = "drop",
			n = 24,
			life = { 0.45, 0.9 },
			speed = { 9, 19 },
			size = { { 0, 0.5 }, { 0.7, 0.4 }, { 1, 0 } },
			colour = { c.second, c.tip },
			from = "up",
			spread = 60,
			gravity = 40,
			glow = 0,
		})
		state.bits = {}
		for i, colour in { c.metal, c.accent, c.glow } do
			state.bits[i] = kit:Spray(state.spot, {
				sprite = "drop",
				n = 6,
				life = { 0.5, 0.9 },
				speed = { 8, 15 },
				size = { { 0, 0.42 }, { 0.7, 0.36 }, { 1, 0 } },
				colour = colour,
				from = "up",
				spread = 70,
				gravity = 26,
				glow = 0,
			})
		end
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t

		-- The page. When somebody gets up from it, it falls over backwards.
		local leans = LEANS + (pi / 2 - LEANS) * (1 - min(pop(t, 0.62), 1.1))
		local fell = at(t, RISE + 0.06, RISE + 0.36)
		leans += (pi / 2 - 0.02 - LEANS) * into(fell)
		if fell == 1 then
			leans -= 0.09 * hop(at(t, RISE + 0.36, RISE + 0.52))
		end
		local sheet = come:At(0, 0.05, FRONT) * CFrame.Angles(leans, 0, 0)
		local away = 1 - into(at(t, STAY - 0.1, GONE))
		if away > 0.04 then
			state.page:Show(1, sheet * CFrame.Angles(0, 0, 0.04), V(away, away, 0.3) * min(1, 0.4 + 5 * t))
		else
			state.page:Hide()
		end

		-- The drop.
		if t > FALL and t < LAND then
			local s = at(t, FALL, LAND)
			state.fall:Put(come:At(0, 3 + 12 * (1 - s * s), 0.9), V(1.3, 1.5 + 0.7 * s, 0.3))
			state.shade:Put(
				sheet * CFrame.new(0, 3.1, -0.12) * CFrame.Angles(-pi / 2, 0, 0),
				V(1.5, 1, 1.5) * s
			)
		else
			state.fall:Hide()
			state.shade:Hide()
		end

		-- The blot, on the page as on a drawing board; then it gets up on its feet.
		if t >= LAND and t < HERE then
			local n = if t < LIMBS then 1 elseif t < HER then 2 else 3
			local since = t - (if n == 1 then LAND elseif n == 2 then LIMBS else HER)
			local swell = if n == 1
				then min(pop(since, 0.7), 1.2)
				else 1 + 0.2 * exp(-since * 9) * cos(since * 28)
			local up = min(pop(t - RISE, 0.42), 1.2)
			if t < RISE then
				-- It pushes itself up once before that works.
				up = 0.4 * hop(at(t, LOOK + 0.1, RISE))
			end
			local stands = math.clamp(up, 0, 1)
			local shiver = if t > SHAKE
				then 0.13 * sin((t - SHAKE) * 62) * (1 - 0.4 * at(t, SHAKE, HERE))
				else 0
			local jelly = if t > RISE + 0.14
				then 0.16 * exp(-(t - RISE - 0.14) * 6) * sin((t - RISE - 0.14) * 24)
				else 0
			local wide, tall =
				swell * (1 + jelly * 0.7 + 0.03 * sin(t * 13)), swell * (1 - jelly + 0.03 * sin(t * 11))
			-- (before the page as long as that stands, or it would cut her feet; then back to where she will be)
			local near = FRONT + 0.25 * stands - 0.95 * Ease.soft(at(t, RISE + 0.3, RISE + 0.5))
			local place = come:At(0, 0.06, near)
				* CFrame.Angles(LEANS * (1 - up), 0, shiver)
				* CFrame.new(0, 0.35 * (1 - stands), -0.14)
			state.shape:Show(n, place, V(wide, tall, 0.3))
			if n == 3 and since > 0.1 then
				local shut = t < HER + 0.16 or t > RISE - 0.06 and t < RISE + 0.1 or t > SHAKE
				local aside = t > LOOK and t < RISE - 0.06
				state.eyes:Show(
					if shut then 2 elseif not aside then 1 elseif t > LOOK + 0.13 then 3 else 4,
					place * CFrame.new(0, 3.5 * tall, -0.32),
					V(1.1, 1.1, 0.3)
				)
			else
				state.eyes:Hide()
			end
			local under = min(pop(t - RISE - 0.1, 0.5), 1.1)
			if under > 0.04 then
				state.puddle:Put(come:Flat(0, 0.2), V(2.1 + 0.1 * sin(t * 9), 1, 1.5) * under)
			end
		else
			state.shape:Hide()
			state.eyes:Hide()
			local dry = 1 - into(at(t, HERE + 0.1, HERE + 0.6))
			if t >= HERE and dry > 0.04 then
				state.puddle:Put(come:Flat(0, 0.2), V(2.6, 1, 1.9) * dry)
			else
				state.puddle:Hide()
			end
		end

		-- What jumps up when she has shaken it off.
		local wave = t - HERE
		if wave >= 0 and wave < 0.42 then
			local n = min(floor(wave / 0.13) + 1, 3)
			state.crown:Show(n, come:At(0, 0, -0.9), V(3.4, if n == 3 then 2.2 else 2.5, 0.3))
		else
			state.crown:Hide()
		end

		-- Colour, from the feet up: the dots come, and go the same way.
		if t > DOTS and t < HERE + 0.6 then
			state.rows:Sweep(t, DOTS, HERE, function(up, near)
				return come:At(0, up, near)
			end)
		else
			state.rows:Hide()
		end

		-- Three drops fly off. The last one stays, and has a look at her.
		for i, drop in state.drops do
			local row = OFF[i]
			local s = at(t, HERE - 0.05, HERE + 0.42 + 0.05 * i)
			local x = row[1] * out(s)
			if s <= 0 then
				drop:Hide()
			elseif s < 1 then
				drop:Put(
					come:At(x, 2.4 * (1 - s) + row[2] * hop(s) + 0.4, 0.6)
						* CFrame.Angles(0, 0, 0.8 * (1 - 2 * s) * math.sign(x)),
					V(row[3], row[3] * 1.15, 0.3)
				)
			else
				local since = t - HERE - 0.42 - 0.05 * i
				local wide, tall = Ease.squash(since, 0.6)
				local last = if i == 3
					then 1 - into(at(t, STAY + 0.15, GONE))
					else 1 - into(at(since, 0.02, 0.16))
				local jump = if i == 3 then 0.7 * hop(at(t, STAY, STAY + 0.22)) else 0
				if last > 0.05 then
					drop:Put(come:At(x, 0.42 * tall * last + jump, 0.6), V(wide, tall, 0.4) * (row[3] * last))
				else
					drop:Hide()
				end
			end
		end

		kit:Put(state.spot, come:At(0, if t < 1.5 then 2.9 else 2.4, 0.6))
		if come:Once("page", 0) then
			come:Sound("page")
		elseif come:Once("fall", FALL) then
			come:Sound("fall")
		elseif come:Once("land", LAND) then
			come:Sound("splat")
			come:Sound("splash", 0.6)
			state.ink:Burst(12)
		elseif come:Once("limbs", LIMBS) then
			come:Sound("bubble")
		elseif come:Once("her", HER) then
			come:Sound("pop")
		elseif come:Once("look", LOOK) then
			come:Sound("blip", 0.6)
		elseif come:Once("rise", RISE) then
			come:Sound("grow")
		elseif come:Once("flop", RISE + 0.36) then
			come:Sound("flap")
		elseif come:Once("shake", SHAKE) then
			come:Sound("wobble")
		elseif come:Once("off", SHAKE + 0.14) then
			state.ink:Burst(24)
			come:Sound("splash")
		elseif come:Once("here", HERE) then
			come:Here("star", "joy", 1)
			come:Sound("poof")
			for _, bits in state.bits do
				bits:Burst(6)
			end
		elseif come:Once("ring", HERE + 0.14) then
			come:Sound("ding")
		elseif come:Once("stand", STAY) then
			kit.hero:Pose("wave")
			kit.hero:Face("wink", 0.6)
			come:Sound("plink", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
