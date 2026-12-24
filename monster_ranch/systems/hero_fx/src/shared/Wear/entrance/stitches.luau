--!native
--[[
	Sewn On: a needle comes along and sews somebody into the air, once round. Cloth flaps down, quite flat, and not amused. Cotton:
	one, two, and a third one that is really too much. Then the needle wants to look closer. That was not a good idea, or it was
	a very good one: cotton everywhere, and she stands there. Her button comes down last.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Plush = require(Build.Plush)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, abs, min = math.sin, math.exp, math.abs, math.min
local at, into, soft, out3, pop = Ease.at, Ease.into, Ease.soft, Ease.out, Ease.pop

local SEWN, CLOTH, FEED, LOOK, OUT, GONE = 0.86, 0.96, { 1.3, 1.52, 1.76 }, 2.06, 2.38, 3.2
-- Where the thread has got to when it goes round.
local PATH = {
	{ 0, 0.5 },
	{ 1.0, 0.2 },
	{ 0.9, 1.7 },
	{ 2.0, 1.8 },
	{ 1.5, 3.6 },
	{ 1.5, 5.8 },
	{ 0, 4.9 },
	{ -1.5, 5.8 },
	{ -1.5, 3.6 },
	{ -2.0, 1.8 },
	{ -0.9, 1.7 },
	{ -1.0, 0.2 },
	{ 0, 0.5 },
}

return {
	id = "stitches",
	slot = "entrance",
	name = "Sewn On",
	line = "A needle, some cloth, and rather too much cotton. Then the needle wants to look closer.",
	set = "stitches",
	tier = 3,
	seconds = 3.6,
	channels = { "main" },
	budget = { particles = 60, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), cotton = {} }
		local stages = {}
		for i = 1, 6 do
			stages[i] = Plush.figure(kit, i)
			Toon.rest()
		end
		state.figure = Toon.flip(kit, stages)
		state.needle = Plush.needle(kit)
		for i = 1, #FEED do
			state.cotton[i] = Plush.cotton(kit)
		end
		state.button = Plush.button(kit, 1)
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 26,
			life = { 0.5, 1.1 },
			speed = { 6, 15 },
			size = { { 0, 0.5 }, { 0.3, 1.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xF6EEF8 },
			drag = 2.8,
		})
		state.hearts = kit:Spray(state.spot, {
			sprite = "heart",
			n = 12,
			life = { 0.6, 1.1 },
			speed = { 5, 11 },
			size = { { 0, 0 }, { 0.2, 0.5 }, { 0.8, 0.4 }, { 1, 0 } },
			colour = { 0xFF7AB0, 0x9FE2C8, 0xFFD674 },
			drag = 1.6,
			spin = { -60, 60 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t

		-- ─── Somebody, first only a line ───
		if t < OUT and t > 0.14 then
			local which, w, h, roll = 1, 1, 1, 0
			local fed = 0
			for _, when in FEED do
				if t > when then
					fed += 1
				end
			end
			if t < CLOTH then
				local e = at(t, 0.14, SEWN)
				which = min(1 + math.floor(e * 3), 3)
			elseif fed == 0 then
				which = 4
				-- Cloth without anything in it does not stand well.
				local e = t - CLOTH
				h = 1 - 0.5 * exp(-e * 7) * abs(math.cos(e * 16))
				roll = 0.1 * exp(-e * 3) * sin(e * 14)
			else
				which = if fed < 2 then 5 else 6
				local e = t - FEED[fed]
				local much = 1 + 0.06 * fed + (if fed == 3 then 0.1 else 0)
				w = much + 0.2 * exp(-e * 9) * sin(e * 40)
				h = 1 + 0.02 * fed - 0.12 * exp(-e * 9) * sin(e * 40)
			end
			if t > LOOK + 0.12 then
				-- It knows.
				roll = 0.05 * sin(t * 80)
				w += 0.12 * at(t, LOOK + 0.12, OUT)
			end
			state.figure:Show(which, come:At(0, 0.05, 0.1) * CFrame.Angles(0, 0, roll), V(w, h, 0.3))
		else
			state.figure:Hide()
		end
		state.shade:Put(come:Flat(0, 0), V(1.7, 1, 1) * min(at(t, 0.1, 0.8), 1))

		-- ─── The needle ───
		local size = min(pop(t, 0.8), 1.1) * (1 - into(at(t, OUT + 0.5, OUT + 0.8)))
		if size > 0.04 then
			local x, up, roll = 0, 0, 0
			if t < SEWN then
				local e = at(t, 0.14, SEWN) * (#PATH - 1)
				local i = min(math.floor(e) + 1, #PATH - 1)
				local a, b, q = PATH[i], PATH[i + 1], e - (i - 1)
				x, up = a[1] + (b[1] - a[1]) * q, a[2] + (b[2] - a[2]) * q
				roll = -0.7 + 0.35 * sin(t * 50)
			elseif t < LOOK then
				local e = soft(at(t, SEWN, SEWN + 0.24))
				x, up, roll = 3.0 * e, 0.5 + 2.6 * e + 0.12 * sin(t * 6), -0.7 + 0.4 * e
			elseif t < OUT then
				-- Closer.
				local e = at(t, LOOK, OUT)
				x, up = 3.0 - 1.9 * into(e) + 0.4 * sin(e * 3.14), 3.1 - 0.5 * e
				roll = -0.3 - 1.0 * soft(e)
			else
				-- It has not been here.
				local e = out3(at(t, OUT, OUT + 0.7))
				x, up, roll = 1.1 + 4.4 * e, 2.6 + 2.6 * e, -1.3 - 7 * e
			end
			state.needle:Put(come:At(x, up, 0.9) * CFrame.Angles(0, 0, roll), V(size, size, 0.3))
		else
			state.needle:Hide()
		end

		-- ─── Cotton ───
		for i, cotton in state.cotton do
			local e = at(t, FEED[i] - 0.3, FEED[i])
			if e > 0 and e < 1 then
				local side = if i == 2 then 1 else -1
				local big = (0.7 + 0.2 * i) * (1 - 0.6 * into(e))
				cotton:Put(
					come:At(side * 4.6 * (1 - e), 2.2 + 2.4 * sin(e * 3.14), 0.6)
						* CFrame.Angles(0, 0, e * 5 * side),
					V(big, big, 0.3)
				)
			else
				cotton:Hide()
			end
		end

		-- ─── What flew highest ───
		if t > OUT then
			local e = t - OUT
			local x, up, roll, r = 2.4 * min(e / 0.62, 1), 3.9 + 15 * e - 34 * e * e, e * 9, 0.42
			if e > 0.62 then
				local q = e - 0.62
				x, up = 2.4 + 3 * q, 0.44 + 0.8 * abs(sin(q * 10)) * exp(-q * 5)
				roll = 5.6 - q * 7
			end
			r *= 1 - into(at(t, GONE, GONE + 0.26))
			if r > 0.02 then
				state.button:Put(come:At(x, math.max(up, r), 0.9) * CFrame.Angles(0, 0, -roll), V(r, r, 0.2))
			else
				state.button:Hide()
			end
		else
			state.button:Hide()
		end

		kit:Put(state.spot, come:At(0, 2.8, 0.8))
		if come:Once("sew", 0.14) then
			come:Sound("ratchet", 0.6)
		elseif come:Once("cloth", CLOTH) then
			come:Sound("flap")
		elseif come:Once("near", LOOK) then
			come:Sound("near", 0.7)
		elseif come:Once("out", OUT) then
			come:Here("cheer", "laugh", 1)
			come:Sound("pop")
			come:Sound("fanfare", 0.7)
			state.puffs:Burst(26)
			state.hearts:Burst(12)
		elseif come:Once("plink", OUT + 0.62) then
			come:Sound("plink")
		end
		for i, when in FEED do
			if come:Once("feed" .. i, when) then
				come:Sound("poof", 0.4 + 0.2 * i)
			end
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
