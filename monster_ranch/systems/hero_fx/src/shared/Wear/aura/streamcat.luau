--!native
--[[
	The Chat: speech bubbles with faces pop up round her. Two of them disagree and get louder and louder, a third one looks on
	with wide eyes. Then both blush and turn into pixel hearts that fly away. In the air they hurry after her in a row.
]]
local Build = script.Parent.Parent.Parent.Build
local Chat = require(Build.Chat)
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, floor, clamp, max, abs = math.sin, math.floor, math.clamp, math.max, math.abs
local at, into, hop, pop = Ease.at, Ease.into, Ease.hop, Ease.pop

local ROWS = {
	{ at = V(-2.6, 4.35, 0.2), air = V(-1.8, 0.7, 2.6), size = 0.86, kind = 1, left = true },
	{ at = V(2.7, 4.0, 0.2), air = V(1.8, 0.4, 3.0), size = 0.92, kind = 2, left = false },
	{ at = V(1.9, 6.0, 0.6), air = V(0.1, -0.9, 4.4), size = 0.66, kind = 3, left = false },
}
-- A round: they come, talk, disagree, blush, are hearts, and are gone for a moment.
local ROUND, SECOND, CROSS, LOUD, SHY, HEART, AWAY = 9, 0.7, 2.0, 3.0, 5.0, 5.9, 7.4
local HI, ANGRY, LOVE, WOW, BLUSH = 1, 2, 3, 4, 5

return {
	id = "streamcat",
	slot = "aura",
	name = "The Chat",
	line = "Two speech bubbles argue until they blush and turn into hearts.",
	set = "streamcat",
	tier = 3,
	channels = { "main", "second", "accent", "glow", "tip" },
	budget = { particles = 14, parts = 30, lights = 1 },
	start = function(kit)
		local state: any = { ones = {}, hearts = {} }
		local rows = {}
		for i = 1, if kit.own then 3 else 2 do
			local row = ROWS[i]
			rows[i] = row
			local faces = {}
			for k, mood in { "hi", "cross", "love", "wow", "shy" } do
				faces[k] = Chat.bubble(kit, row.kind, mood, row.left)
			end
			state.ones[i] = Toon.flip(kit, faces)
			Toon.rest()
		end
		for i = 1, if kit.own then 4 else 2 do
			state.hearts[i] = Chat.heart(kit, if i % 2 == 0 then 3 else 1)
		end
		state.pack = Pack.new(kit, rows, "float")
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "heart",
			n = 8,
			life = { 0.5, 0.9 },
			speed = { 1.5, 4 },
			size = { { 0, 0 }, { 0.2, 0.34 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.glow, 0xFFFFFF },
			from = "ball",
			drag = 3,
			glow = 0.6,
			behind = 0.6,
		})
		state.light = kit:Light(state.spot, { range = 8, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local air = pack.air
		local p = t % ROUND
		for i, flip in state.ones do
			local mine = pack.ones[i]
			local own = mine.row.size * shown * (0.65 + 0.35 * much)
			local size, mood, lean, lift, push = own, HI, 0.05 * sin(t * 1.7 + i * 2), 0, 0
			if air then
				-- On the way all are wide awake, and they talk in turn.
				mood = if floor(t * 1.4) % 3 == i - 1 then HI else WOW
				size *= 1 + 0.12 * max(sin(t * 8.8), 0) * (if mood == HI then 1 else 0)
				lean += clamp(mine.fast.X * 0.01, -0.3, 0.3)
			elseif i == 3 then
				-- The one that only looks on.
				size *= pop(p - CROSS - 0.4, 0.8) * (1 - into(at(p, HEART + 0.6, HEART + 0.85)))
				mood = if p < SHY + 0.3 then WOW else LOVE
				lean += if p > LOUD and p < SHY then 0.16 * sin(p * 6.3) else 0
			else
				local other = i == 2
				size *= pop(p - (if other then SECOND else 0), 0.8) * (1 - into(at(p, HEART, HEART + 0.14)))
				local talks = floor((p - (if other then 0.4 else 0)) / 0.8) % 2 == 0
				if p > SHY then
					mood = if p > SHY + 0.45 then LOVE else BLUSH
					size *= 1 - 0.1 * hop(at(p, SHY, SHY + 0.4))
					push = -0.18 * at(p, SHY, SHY + 0.3)
				elseif p > CROSS then
					-- One after the other, and each time a little larger.
					local n = floor((p - CROSS) / 0.42)
					local s = (p - CROSS) % 0.42 / 0.42
					mood = ANGRY
					if (n % 2 == 0) ~= other then
						local loud = 0.12 + 0.045 * n
						size *= 1 + loud * hop(math.min(s * 1.5, 1))
						push = 0.55 * hop(math.min(s * 1.5, 1))
						lean += (if other then -1 else 1) * 0.12 * hop(s)
					end
				elseif talks then
					lift = 0.12 * abs(sin(p * 9))
				else
					mood = if other then WOW else HI
				end
			end
			if size < 0.05 then
				flip:Hide()
			else
				local side = if mine.row.at.X > 0 then 1 else -1
				local own2 = Toon.upright(kit, mine.place + V(0, lift, 0))
				-- Towards each other means towards her.
				flip:Show(
					mood,
					own2 * CFrame.new(side * push, 0, 0) * CFrame.Angles(0, 0, lean),
					V(size, size, 0.4)
				)
				if i <= 2 then
					state[i] = own2
				end
			end
		end
		-- What becomes of them: hearts that wobble away upwards.
		for i, heart in state.hearts do
			local from = state[(i - 1) % 2 + 1]
			local s = p - HEART - 0.05 - 0.22 * ((i - 1) // 2)
			if air or not from or s < 0 or p > AWAY + 0.3 then
				heart:Hide()
			else
				local side = if i % 2 == 0 then 1 else -1
				local far = at(s, 0, 1.5)
				local size = ROWS[(i - 1) % 2 + 1].size
					* (if i > 2 then 0.5 else 0.82)
					* pop(s, 0.8)
					* (1 - into(at(s, 1.1, 1.5)))
					* shown
				heart:Put(
					from
						* CFrame.new(
							-side * (if i > 2 then 0.7 else 0) - 0.3 * sin(s * 5 + i),
							2.3 * far * (0.5 + 0.5 * far),
							-0.1
						)
						* CFrame.Angles(0, 0, 0.2 * sin(s * 6 + i)),
					V(size, size, 0.4)
				)
			end
		end
		if p > HEART and state.last and state.last <= HEART and not air then
			state.stars:Burst(8)
		end
		state.last = p
		kit:Put(state.spot, CFrame.new(pack.here + V(0, if air then 0 else 3.6, 0)))
		state.light.Brightness = 0.35 * much * shown
	end,
}
