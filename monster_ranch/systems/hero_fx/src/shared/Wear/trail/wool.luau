--!native
--[[
	Almost Got It: a ball of wool has rolled off with her and gets smaller and smaller, and at the other end of the thread there
	is a kitten. It runs, it jumps, it has it, it is pulled along on its belly and very happy, it lets go. Again.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max, floor = math.sin, math.abs, math.min, math.max, math.floor
local CARD = { line = 0, tones = false }

local function thread(kit: any, side: number): any
	return Toon.thing(kit, "wool.thread" .. side, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local way = {
			{ 0, 0 },
			{ 0.04 * side, -0.12 },
			{ 0.32 * side, -0.32 },
			{ 0.32 * side, -0.62 },
			{ 0.04 * side, -0.88 },
			{ 0, -1 },
		}
		card:Line(way, 0.2, k.ink, 4)
		card:Line(way, 0.115, k.accent, 4)
		for i = 1, 7 do
			local s = i / 8
			local u = 0.36 * side * math.sin(s * math.pi) ^ 1.6
			card:Line({ { u - 0.045, -s + 0.03 }, { u + 0.045, -s - 0.03 } }, 0.03, k.deep, 1)
		end
		return card.shape
	end, CARD)
end

local function ball(kit: any): any
	return Toon.thing(kit, "wool.ball", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 1.08, 1.08), k.ink)
		card:Fill(Toon.oval(0, 0, 0.98, 0.98), k.accent)
		card:Fill(Toon.oval(-0.22, 0.26, 0.66, 0.6), w.Colour.mix(k.accent, 0xFFFFFF, 0.22))
		for i = -2, 2 do
			local u = i * 0.27
			card:Line(
				{ { u - 0.5, -0.56 + 0.12 * abs(i) }, { u + 0.05, 0.02 }, { u + 0.32, 0.72 - 0.14 * abs(i) } },
				0.06,
				w.Colour.mix(k.accent, k.ink, 0.5),
				3
			)
		end
		for i = -1, 1 do
			card:Line({
				{ -0.86 + 0.1 * abs(i), 0.1 + i * 0.26 },
				{ -0.4, 0.3 + i * 0.2 },
				{ 0.02, 0.16 + i * 0.24 },
			}, 0.055, k.soft, 3)
		end
		return card.shape
	end, CARD)
end

-- 1, 2 running, 3 in the air with both paws, 4 pulled along
local function kitten(kit: any, pose: number): any
	return Toon.thing(kit, "wool.kitten" .. pose, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat, pale = 0xFFB45E, 0xFFE9CC
		local function limb(points: { { number } }, wide: number)
			card:Line(points, wide + 0.15, k.ink, 3)
		end
		local limbs: { { { number } } }
		local tail = { { 0.3, -0.75 }, { 0.8, -0.8 }, { 0.92, -0.3 }, { 0.75, -0.05 } }
		if pose <= 2 then
			local s = if pose == 1 then 1 else -1
			limbs = {
				{ { -0.3, -0.7 }, { -0.42 - 0.18 * s, -1.02 } },
				{ { 0.3, -0.7 }, { 0.42 - 0.18 * s, -1.02 } },
				{ { -0.38, -0.3 }, { -0.62, -0.34 + 0.3 * s } },
				{ { 0.38, -0.3 }, { 0.62, -0.34 - 0.3 * s } },
			}
		elseif pose == 3 then
			tail = { { 0.2, -0.95 }, { 0.5, -1.2 }, { 0.8, -1.1 }, { 0.85, -0.8 } }
			limbs = {
				{ { -0.3, -0.8 }, { -0.62, -1.15 } },
				{ { 0.3, -0.8 }, { 0.5, -1.2 } },
				{ { -0.4, -0.2 }, { -0.86, 0.42 } },
				{ { 0.4, -0.2 }, { 0.86, 0.42 } },
			}
		else
			tail = { { 0, -1.5 }, { 0.2, -1.85 }, { -0.1, -2.1 }, { 0.12, -2.35 } }
			limbs = {
				{ { -0.3, -1.2 }, { -0.56, -1.75 } },
				{ { 0.3, -1.2 }, { 0.56, -1.75 } },
				{ { -0.34, -0.2 }, { -0.4, 0.5 }, { -0.1, 0.98 } },
				{ { 0.34, -0.2 }, { 0.4, 0.5 }, { 0.1, 0.98 } },
			}
		end
		local body = if pose == 4
			then Pals.box(-0.46, -1.5, 0.46, 0.1, 0.4)
			else Pals.box(-0.46, -1.0, 0.46, 0.1, 0.36)
		limb(tail, 0.17)
		for i = 1, 2 do
			limb(limbs[i], 0.24)
		end
		card:Rim(body, 0.08, k.ink)
		card:Line(tail, 0.17, coat, 3)
		for i = 1, 2 do
			card:Line(limbs[i], 0.24, coat, 3)
		end
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, -0.55, 0.28, 0.36), pale)
		if pose < 3 then
			for i = 3, 4 do
				limb(limbs[i], 0.24)
				card:Line(limbs[i], 0.24, coat, 3)
			end
		end
		Pals.head(card, w, {
			kind = "cat",
			y = 0.42,
			size = 0.76,
			mood = if pose == 4 then "happy" elseif pose == 3 then "open" else "smile",
			ink = k.ink,
		})
		if pose >= 3 then
			for i = 3, 4 do
				limb(limbs[i], 0.26)
				card:Line(limbs[i], 0.26, coat, 3)
				local p = limbs[i][#limbs[i]]
				card:Fill(Toon.oval(p[1], p[2], 0.09, 0.08), 0xFFA9BC)
			end
		end
		return card.shape
	end, CARD)
end

return {
	id = "wool",
	slot = "trail",
	name = "Almost Got It",
	line = "A ball of wool rolls off with you. Somebody wants it back.",
	tier = 3,
	channels = { "main", "accent" },
	budget = { particles = 14, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, thread = {} }
		state.wake = Wake.new(kit, { every = 2.4, long = if kit.own then 19 else 15, flow = 14, from = 2.1 })
		for i = 1, 10 do
			state.thread[i] = thread(kit, if i % 2 == 0 then 1 else -1)
		end
		state.ball = ball(kit)
		Toon.rest()
		state.kitten = Toon.flip(kit, { kitten(kit, 1), kitten(kit, 2), kitten(kit, 3), kitten(kit, 4) })
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 14,
			rate = 12,
			life = { 0.3, 0.6 },
			speed = { 1, 3 },
			size = { { 0, 0.3 }, { 0.4, 0.6 }, { 1, 0 } },
			see = { { 0, 0.1 }, { 1, 1 } },
			colour = { 0xFFFFFF, 0xFFE9CC },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		if wake.shown == 0 then
			wake:Band(state.thread, { wide = 1 })
			state.ball:Hide()
			state.kitten:Hide()
			state.puffs:Rate(0)
			return
		end
		-- Its day, over and over: run, jump, have it, lose it.
		local p = t % 4.2
		local pose, reach, up = 1, 0, 0
		if p < 1.7 then
			pose = floor(t * 9) % 2 + 1
			reach = -1.9 + 0.8 * Ease.soft(p / 1.7)
			up = 0.35 * abs(sin(t * 14))
		elseif p < 2.05 then
			pose = 3
			local s = (p - 1.7) / 0.35
			reach = -1.1 + 1.1 * s
			up = 1.1 * Ease.hop(s)
		elseif p < 3.7 then
			pose = 4
			reach = 0
		else
			pose = 3
			local s = (p - 3.7) / 0.5
			reach = -1.9 * Ease.out(s)
			up = 0.5 * Ease.hop(s)
		end
		local to = max(long - 2.6 * scale, long * 0.5)
		wake:Band(state.thread, {
			wide = function(_, _, share)
				return (if pose == 4 then 1.0 else 1.7) * share
			end,
			to = to,
		})
		local grown = min(1, long / 2) * scale
		local size = 0.86 + 0.08 * sin(t * 0.7)
		state.ball:Put(
			Toon.upright(kit, wake:At(0.1 * scale).Position)
				* CFrame.Angles(0, 0, t * 11)
				* CFrame.new(0, 0, -0.35),
			V(size, size, 0.3) * grown
		)
		local late = min(1, max(0, long / scale - 5) / 3) * scale
		if late < 0.03 then
			state.kitten:Hide()
			state.puffs:Rate(0)
			return
		end
		local own
		if pose == 4 then
			-- It hangs on the thread and swings.
			own = wake:At(to + 0.75 * scale) * CFrame.Angles(0, 0, 0.16 * sin(t * 9))
			state.puffs:Rate(1)
		else
			own = wake:Upright(to + (0.9 - reach) * scale, 0, up * scale)
				* CFrame.Angles(0, 0, 0.12 * sin(t * 14))
			state.puffs:Rate(0)
		end
		state.kitten:Show(pose, own * CFrame.new(0, 0, -0.3), V(1.2, 1.2, 0.3) * late)
		kit:Put(state.spot, own * CFrame.new(0, -1.6 * scale, 0))
	end,
}
