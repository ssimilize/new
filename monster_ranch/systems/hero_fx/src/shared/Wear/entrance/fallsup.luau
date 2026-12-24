--!native
--[[
	Soft Landing, Twice: a shadow on the ground, for a long time. A pebble sits in the middle of it and wonders. It looks up, and moves over.
	Then she comes down, *pomm*: a ring of dust, a hole, and she bounces, high and slow, and once more. The pebble bounced
	as well; it needs a little longer, there is not much here that pulls.
]]
local Build = script.Parent.Parent.Parent.Build
local Biscuit = require(Build.Biscuit)
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, max = math.sin, math.cos, math.exp, math.max
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local LOOK, OVER, SEEN, LAND, TWICE, STAND = 0.66, 0.92, 0.8, 1.34, 2.16, 2.62
local BACK, STAY, GONE = 3.05, 3.15, 3.55
-- What was lying about: right, near, which, how high it goes, how large.
local STONES = {
	{ x = -2.2, z = 0.9, crumb = 2, up = 3.4, size = 0.6 },
	{ x = -3.2, z = -0.6, crumb = 1, up = 4.6, size = 0.7 },
	{ x = 2.9, z = -0.9, crumb = 3, up = 4.0, size = 0.62 },
	{ x = 1.5, z = 1.7, crumb = 1, up = 2.6, size = 0.5 },
}

return {
	id = "fallsup",
	slot = "entrance",
	name = "Soft Landing, Twice",
	line = "A shadow, for a long time. Then you, and after you bounce, everything that was lying there.",
	set = "fallsup",
	tier = 3,
	seconds = 3.6,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 40, parts = 30, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { come = Come.new(kit), stones = {}, puffs = {}, rings = {} }
		state.shade, state.crater = Toon.shade(kit), Biscuit.crater(kit)
		state.pebble = Biscuit.pebble(kit)
		Toon.rest()
		for i, row in STONES do
			state.stones[i] = Biscuit.crumb(kit, row.crumb)
		end
		for i = 1, 2 do
			state.puffs[i], state.rings[i] = Biscuit.puff(kit, i == 2), Biscuit.ring(kit)
		end
		state.spot = kit:Point()
		state.spot.Size = V(4, 0.2, 4)
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 18,
			life = { 0.9, 1.5 },
			speed = { 5, 9 },
			size = { { 0, 0.5 }, { 0.4, 0.9 }, { 1, 0 } },
			colour = { c.main, c.metal },
			from = "up",
			spread = 80,
			drag = 3,
			gravity = 2,
			glow = 0,
		})
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 18,
			life = { 1.0, 1.7 },
			speed = { 6, 12 },
			size = { { 0, 0.34 }, { 0.8, 0.26 }, { 1, 0 } },
			colour = { c.accent, c.glow },
			from = "up",
			spread = 55,
			gravity = 11,
			glow = 0,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local gone = 1 - into(at(t, STAY, GONE))

		-- ─── How high she is ───
		local up = 0
		if t < LAND then
			up = 13 * (1 - at(t, SEEN, LAND) ^ 1.5)
		elseif t < TWICE then
			up = 3.3 * hop(at(t, LAND, TWICE))
		elseif t < STAND then
			up = 0.85 * hop(at(t, TWICE, STAND))
		end
		if state.here then
			if t < STAND then
				-- Up there she swings a little, as if somebody carried her.
				local lean = if t > LAND and t < TWICE then 0.16 * sin(at(t, LAND, TWICE) * 6.28) else 0
				come:She(
					0,
					up,
					CFrame.fromAxisAngle(come.place:VectorToObjectSpace(come.face.LookVector), lean)
				)
			elseif not state.home then
				state.home = true
				come:Home()
			end
		end
		local dark = 0.5 + 2.1 * soft(at(t, 0, SEEN)) - 0.5 * at(t, SEEN, LAND)
		if t > LAND then
			dark = 1.7 - 0.22 * up
		end
		state.shade:Put(
			come:Flat(0, 0) * CFrame.new(0, 0.06, 0),
			V(dark, 1, dark) * max(pop(t, 0.5) * gone, 0.01)
		)

		-- ─── The hole, the dust ───
		if t > LAND and gone > 0.03 then
			local wide = 2.7 * pop(t - LAND, 1.2) * gone
			state.crater:Put(come:Flat(0, 0) * CFrame.new(0, 0.03, 0), V(wide, 1, wide))
		else
			state.crater:Hide()
		end
		for i, ring in state.rings do
			local s = (t - (if i == 1 then LAND else TWICE)) / (if i == 1 then 0.8 else 0.55)
			if s > 0 and s < 1 then
				local wide = 2 + (if i == 1 then 5 else 2.4) * out(s)
				ring:Fade(s * s)
				ring:Put(come:Flat(0, 0) * CFrame.new(0, 0.09, 0), V(wide, 1, wide))
			else
				ring:Hide()
			end
		end
		for i, puff in state.puffs do
			local s = at(t, LAND, LAND + 0.75)
			if s > 0 and s < 1 then
				local side = if i == 1 then 1 else -1
				local high = 1.5 * hop(0.12 + 0.88 * s) + 0.05
				puff:Put(come:At(side * (1 + 2.2 * out(s)), 0.05, 0.5), V(0.7 + 0.7 * out(s), high, 0.3))
			else
				puff:Hide()
			end
		end

		-- ─── What was lying there goes up and takes its time ───
		for i, stone in state.stones do
			local row = STONES[i]
			local size = row.size * pop(t - 0.05 * i, 0.8) * gone
			local long = 0.24 * math.sqrt(row.up) + 0.62
			local s = at(t, LAND + 0.03 * i, LAND + 0.03 * i + long)
			local again = at(t, LAND + 0.03 * i + long, LAND + 0.03 * i + long * 1.5)
			local high = row.up * hop(s) + 0.16 * row.up * hop(again)
			if size > 0.03 then
				stone:Put(
					come:At(row.x * (1 + 0.25 * soft(s)), 0.3 * row.size + high, row.z)
						* CFrame.Angles(0, 0, (s * 4 + again) * (if i % 2 == 0 then 1 else -1)),
					V(size, size, 0.4)
				)
			else
				stone:Hide()
			end
		end

		-- ─── The pebble ───
		local x, high, mood, tall, turn = 0, 0, 1, 1, 0
		if t < LOOK then
			mood = if t > 0.4 then 4 else 1
			turn = 0.09 * sin(t * 16) * at(t, 0.3, 0.4)
		elseif t < LAND then
			mood = 2
			local s = at(t, OVER, OVER + 0.26)
			x, high = 2.2 * s, 0.9 * hop(s)
			tall = if t < OVER then 1 + 0.25 * pop(t - LOOK, 1) - 0.4 * at(t, OVER - 0.1, OVER) else 1
		else
			-- Up it goes. It has time to look at everything.
			local s = at(t, LAND, BACK)
			x, high = 2.2 + 0.7 * s, 6.4 * hop(s)
			mood = if t > BACK then 1 elseif s > 0.45 then 3 else 2
			turn = -6.283 * soft(s)
			if t > BACK then
				tall = 1 - 0.45 * exp(-(t - BACK) * 8) * cos((t - BACK) * 28)
			end
		end
		local size = 0.95 * pop(t - 0.02, 0.9) * (1 - into(at(t, STAY + 0.15, GONE)))
		if size > 0.03 then
			state.pebble:Show(
				mood,
				come:At(x, high, 1.5)
					* CFrame.new(0, 0.5 * size, 0)
					* CFrame.Angles(0, 0, turn)
					* CFrame.new(0, -0.5 * size, 0),
				V(size / tall, size * tall, 0.3)
			)
		else
			state.pebble:Hide()
		end

		kit:Put(state.spot, come:At(0, 0.2, 0.3))
		if come:Once("hm", 0.4) then
			come:Sound("asks", 0.6)
		elseif come:Once("look", LOOK) then
			come:Sound("surprised", 0.6)
			come:Sound("fall")
		elseif come:Once("she", SEEN) then
			state.here = true
			come:She(0, 13)
			come:Here("fall", "surprised", 0.6)
		elseif come:Once("over", OVER) then
			come:Sound("jump", 0.5)
		elseif come:Once("land", LAND) then
			come:Sound("thud")
			come:Sound("poof")
			kit.hero:Pose("float")
			kit.hero:Face("laugh", 0.8)
			state.dust:Burst(18)
			state.crumbs:Burst(18)
		elseif come:Once("twice", TWICE) then
			come:Sound("bounce", 0.8)
			kit.hero:Pose("hop")
		elseif come:Once("stand", STAND) then
			come:Sound("land", 0.6)
			kit.hero:Pose("cheer")
			kit.hero:Face("joy", 0.6)
		elseif come:Once("back", BACK) then
			come:Sound("plink")
			kit.hero:Pose("wave")
			kit.hero:Face("wink", 0.5)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
