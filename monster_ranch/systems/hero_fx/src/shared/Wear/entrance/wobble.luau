--!native
--[[
	Turned Out: a mould of tin comes down upside down on a plate. A spoon knocks on it: once, twice, and once properly. It is
	lifted, it does not want to let go, plop: there stands a jelly as large as she is, and she is in it. It wobbles, she wobbles a
	beat after it. Then she takes a breath, and it lies on the plate. The cherry from the top comes down last.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Mould = require(Build.Mould)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, min, max, sqrt = math.sin, math.cos, math.exp, math.min, math.max, math.sqrt
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local FALL, CLUNK, LIFT, FREE, BURST = 0.08, 0.44, 1.5, 1.72, 2.46
local KNOCKS = { 0.76, 1.0, 1.32 }
local LAND, STAY, GONE = 3.0, 3.16, 3.5
local TOP = 6.7

return {
	id = "wobble",
	slot = "entrance",
	name = "Turned Out",
	line = "Upside down on a plate, one knock with the spoon, and hope that all of you comes out.",
	set = "wobble",
	tier = 3,
	seconds = 3.7,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 40, parts = 20, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { come = Come.new(kit), lean = {}, tall = {}, she = {}, stem = {} }
		state.tin, state.plate, state.spoon = Mould.tin(kit), Mould.plate(kit), Mould.spoon(kit)
		Toon.rest()
		state.pudding, state.cherry = Mould.pudding(kit), Mould.cherry(kit)
		state.ring, state.shade = Mould.ring(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(3, 3, 3)
		state.bits = {}
		for i, colour in { c.main, c.accent } do
			state.bits[i] = kit:Spray(state.spot, {
				sprite = "drop",
				n = 14,
				life = { 0.5, 0.95 },
				speed = { 9, 18 },
				size = { { 0, 0.55 }, { 0.7, 0.45 }, { 1, 0 } },
				colour = colour,
				from = "up",
				spread = 75,
				gravity = 34,
				glow = 0,
			})
		end
		state.bubbles = kit:Spray(state.spot, {
			sprite = "bubble",
			n = 10,
			life = { 0.7, 1.2 },
			speed = { 2, 5 },
			size = { { 0, 0.1 }, { 0.3, 0.4 }, { 0.9, 0.45 }, { 1, 0 } },
			colour = { c.glow, 0xFFFFFF },
			from = "ball",
			drag = 2,
			glow = 0,
		})
		return state
	end,
	step = function(state, dt)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t

		local plate = 4.3 * min(pop(t, 0.7), 1.12) * (1 - into(at(t, STAY, GONE)))
		if plate > 0.05 then
			state.plate:Put(come:Flat(0, 0), V(plate, 1, plate))
		else
			state.plate:Hide()
		end

		-- ─── The tin ───
		if t > FALL and t < FREE + 0.5 then
			local s = at(t, FALL, CLUNK)
			local up = 13 * (1 - s * s)
			local shake, tall = 0, 1
			if t > CLUNK then
				tall = 1 - 0.13 * exp(-(t - CLUNK) * 11) * cos((t - CLUNK) * 34)
			end
			for i, when in KNOCKS do
				local since = t - when
				if since > 0 then
					shake += (0.035 + 0.03 * i) * exp(-since * 9) * sin(since * 50)
					up += (if i == 3 then 0.5 else 0.12 * i) * hop(at(since, 0, 0.12 + 0.03 * i))
				end
			end
			if t > LIFT then
				-- It sticks; then it does not.
				up = 0.8 * out(at(t, LIFT, FREE)) + 0.12 * sin(t * 60) * at(t, LIFT, LIFT + 0.05)
				if t > FREE then
					local fly = t - FREE
					up = 0.8 + 16 * fly + 26 * fly * fly
					shake = 1.9 * fly
				end
			end
			state.tin:Put(
				come:At(if t > FREE then -3 * (t - FREE) else 0, 0.1 + up, 0) * CFrame.Angles(0, 0, shake),
				V(1 / sqrt(tall), tall, 1 / sqrt(tall))
			)
			state.shade:Put(come:Flat(0, 0), V(3.4, 1, 3.4) * max(s * (1 - at(t, FREE, FREE + 0.3)), 0.01))
		else
			state.tin:Hide()
			state.shade:Hide()
		end

		-- ─── The spoon: it swings from the right, its handle in nobody's hand ───
		if t > KNOCKS[1] - 0.3 and t < LIFT + 0.4 then
			local comes = soft(at(t, KNOCKS[1] - 0.3, KNOCKS[1] - 0.08))
				* (1 - into(at(t, LIFT + 0.05, LIFT + 0.4)))
			local swing = 0.42
			for i, when in KNOCKS do
				local back = if i == 3 then 0.95 else 0.42
				local before = KNOCKS[i - 1] or 0
				if t <= when and t > before then
					-- Back, and down on it.
					swing = back
						* soft(at(t, before + 0.02, when - 0.07))
						* (1 - into(at(t, when - 0.08, when)))
					if i == 1 then
						swing = back * (1 - into(at(t, when - 0.09, when)))
					end
				end
			end
			if t > KNOCKS[3] then
				swing = 0.6 * soft(at(t, KNOCKS[3] + 0.03, LIFT))
			end
			-- (it turns round the end of its handle)
			local hold = come:At(9.6 + 7 * (1 - comes), 8.6, 1.4)
			state.spoon:Put(hold * CFrame.Angles(0, 0, 0.86 - swing) * CFrame.new(0, -7.4, 0), V(1, 1, 0.3))
		else
			state.spoon:Hide()
		end

		-- ─── The jelly, she in it ───
		local lean = Mould.spring(state.lean, 0, dt, 11.5, 0.1)
		local goal = if t < FREE then 1 + 0.12 * at(t, LIFT, FREE) else 1
		local tall = Mould.spring(state.tall, goal, dt, 17, 0.13)
		if t >= LIFT and t < BURST + 0.75 then
			local fallen = into(at(t, BURST, BURST + 0.2))
			local high = max(tall * (1 - 0.9 * fallen), 0.05)
			if t > BURST + 0.2 then
				high = 0.1 * (1 + 0.3 * exp(-(t - BURST - 0.2) * 5) * sin((t - BURST) * 30))
			end
			local gone = 1 - into(at(t, BURST + 0.4, BURST + 0.75))
			local wide = (1 / sqrt(max(tall, 0.4)) * (1 - fallen) + 1.24 * fallen) * gone
			if wide > 0.03 then
				state.pudding:Show(
					1,
					come:At(0, 0.08, 0) * CFrame.Angles(0, 0, lean * (1 - fallen)),
					V(wide, high, wide)
				)
			else
				state.pudding:Hide()
			end
			if t < BURST then
				-- Late: she still leans to the one side when it is on the other.
				local own = Mould.spring(state.she, lean, dt, 10, 0.2)
				come:She(
					0,
					0.1,
					CFrame.fromAxisAngle(come.place:VectorToObjectSpace(come.face.LookVector), -own * 0.8)
				)
			elseif not state.home then
				state.home = true
				come:Home()
			end
		else
			state.pudding:Hide()
		end
		if t > BURST and t < STAY then
			come:She(0, 1.5 * hop(at(t, BURST, BURST + 0.4)))
		elseif t >= STAY and state.home ~= "down" then
			state.home = "down"
			come:Home()
		end

		-- ─── The cherry sat on top. It is told last ───
		if t > FREE - 0.1 and t < GONE + 0.15 then
			local place, mood, squash = nil, 1, 1
			if t < BURST then
				local top = TOP * tall
				local sway = Mould.spring(state.stem, lean, dt, 9, 0.12)
				place = come:At(0, 0.08, 0)
					* CFrame.Angles(0, 0, lean)
					* CFrame.new(0, top - 0.1, 0)
					* CFrame.Angles(0, 0, sway * 1.6)
			else
				-- It hangs in the air until it has noticed; then down beside her.
				local s = at(t, BURST + 0.14, LAND)
				local x = 2.6 * out(s)
				local y = if s < 1 then 6.6 + 1.2 * hop(min(s * 2, 1)) - 6.5 * into(s) else 0.1
				mood = if t < STAY then 1 else 3
				if s >= 1 then
					squash = 1 - 0.4 * exp(-(t - LAND) * 8) * cos((t - LAND) * 28)
				end
				place = come:At(x, y, 1.6 * s) * CFrame.Angles(0, 0, -2 * math.pi * soft(s))
			end
			local size = 1.0
				* min(pop(t - FREE + 0.1, 0.5), 1.1)
				* (1 - into(at(t, GONE - 0.05, GONE + 0.15)))
			if size > 0.04 then
				state.cherry:Show(mood, place, V(size / sqrt(squash), size * squash, 0.3))
			else
				state.cherry:Hide()
			end
		else
			state.cherry:Hide()
		end

		-- The ring that runs off when it is let go, and once more when it falls.
		local wave = if t > BURST
			then t - BURST
			elseif t > FREE then t - FREE
			elseif t > CLUNK then t - CLUNK
			else -1
		if wave >= 0 and wave < 0.55 then
			local size = 2.6 + 4.4 * out(wave / 0.55)
			state.ring:Fade(0.1 + 0.9 * soft(wave / 0.55))
			state.ring:Put(come:Flat(0, 0) * CFrame.new(0, 0.05, 0), V(size, 1, size))
		else
			state.ring:Hide()
		end

		kit:Put(state.spot, come:At(0, if t < BURST then 1.2 else 2.6, 0.4))
		if come:Once("plate", 0) then
			come:Sound("slide", 0.7)
		elseif come:Once("fall", FALL) then
			come:Sound("fall")
		elseif come:Once("clunk", CLUNK) then
			come:Sound("clank")
		elseif come:Once("one", KNOCKS[1]) then
			come:Sound("tap")
		elseif come:Once("two", KNOCKS[2]) then
			come:Sound("tap", 1.2)
		elseif come:Once("three", KNOCKS[3]) then
			come:Sound("clank", 0.8)
			come:Sound("bell", 0.5)
		elseif come:Once("lift", LIFT) then
			come:Sound("gulp")
		elseif come:Once("free", FREE) then
			state.lean.x, state.lean.v = 0, 3.4
			state.tall.v = -4.5
			come:Sound("pop")
			come:Sound("wobble")
			state.bubbles:Burst(10)
		elseif come:Once("she", FREE + 0.07) then
			-- (Not before: her spoon would look out through the tin.)
			come:Here("stand", "shy", 0.3)
		elseif come:Once("hold", FREE + 0.36) then
			kit.hero:Face("wobble", 0.5)
		elseif come:Once("burst", BURST) then
			kit.hero:Pose("star")
			kit.hero:Face("joy", 0.9)
			come:Sound("splat")
			come:Sound("poof")
			for _, bits in state.bits do
				bits:Burst(14)
			end
		elseif come:Once("land", LAND) then
			come:Sound("plink")
		elseif come:Once("stay", STAY) then
			kit.hero:Pose("wave")
			kit.hero:Face("wink", 0.5)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
