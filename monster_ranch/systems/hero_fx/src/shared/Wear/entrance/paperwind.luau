--!native
--[[
	Cut Out: a folded piece of paper drops down, somebody has cut it out: it falls open to a chain of paper dolls, hand in hand.
	The one in the middle turns on its edge, and when it comes round it is her. The others wave, fold up and fly off as cranes.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Paper = require(Build.Paper)

local V = Vector3.new
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local at, soft, out = Ease.at, Ease.soft, Ease.out

local LAND, OPEN, SPIN, HER, WAVE, FOLD, GONE = 0.24, 0.4, 1.05, 1.38, 1.6, 2.35, 2.7
local HAND = 1.3

return {
	id = "paperwind",
	slot = "entrance",
	name = "Cut Out",
	line = "A chain of paper dolls unfolds, and the one in the middle is you.",
	set = "paperwind",
	tier = 2,
	seconds = 3.5,
	channels = { "main", "second", "tip", "accent", "glow", "metal" },
	budget = { particles = 30, parts = 24, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { done = {}, dolls = {}, cranes = {} }
		for i = 1, 5 do
			state.dolls[i] = Paper.doll(kit, i)
		end
		for i = 1, if kit.own then 4 else 2 do
			state.cranes[i] = Paper.crane(kit, (i - 1) % 3 + 1)
		end
		state.curl = Paper.curl(kit)
		state.spot = kit:Point()
		state.bits = kit:Spray(state.spot, {
			sprite = "paper",
			n = 22,
			life = { 0.6, 1.1 },
			speed = { 5, 12 },
			size = { { 0, 0.34 }, { 0.8, 0.3 }, { 1, 0 } },
			colour = { c.tip, c.accent },
			from = "ball",
			gravity = 9,
			drag = 2.4,
			turn = 300,
			glow = 0,
			behind = 1,
		})
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		local feet = hero:Feet()
		local ground = feet.Position
		local function once(name: string, when: number): boolean
			if t >= when and not state.done[name] then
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

		-- The chain stands as she stands. How far it is folded: 86 degrees is shut, a little is left when it is open.
		local fall = 1 - at(t, 0, LAND)
		local swing = Ease.pop(t - OPEN, 0.62)
		local angle = 87 - 69 * math.min(swing, 1.2)
		angle += 64 * soft(at(t, FOLD, GONE))
		local half = HAND * cos(rad(angle))
		local _, tall = Ease.squash(t - LAND, 0.34)
		local high = 24 * fall * (0.4 + 0.6 * fall)
		for i, doll in state.dolls do
			local n = i - 3
			local mine = angle * (if i % 2 == 0 then -1 else 1)
			local x = n * 2 * half
			local hop = 0
			local place = CFrame.new(ground) * feet.Rotation
			if n == 0 then
				if t >= HER then
					doll:Hide()
					continue
				end
				-- Round and round on its edge, faster and faster.
				local s = at(t, SPIN, HER)
				mine += 360 * 2.25 * s * s
				-- It is painted on one side: seen from behind it is the same doll.
				if cos(rad(mine)) < 0 then
					mine += 180
				end
				hop = 0.5 * Ease.hop(s)
			else
				if t > GONE then
					doll:Hide()
					continue
				end
				if t > WAVE and t < FOLD then
					hop = 0.45 * math.abs(sin((t - WAVE) * 8.4 + i * 1.3)) * Ease.bump(t, WAVE, FOLD, 0.15)
				end
				-- She takes her place: they make room.
				x += math.sign(n) * 0.95 * soft(at(t, SPIN + 0.1, HER))
			end
			local lean = if t > WAVE and t < FOLD then 0.09 * sin((t - WAVE) * 8.4 + i) else 0
			doll:Put(
				place
					* CFrame.new(x, high + hop + 0.02, 0.35 * math.abs(n))
					* CFrame.Angles(0, rad(mine), lean),
				V(1, tall, 1) * (if n == 0 then 1 else 1 - 0.35 * soft(at(t, FOLD, GONE)))
			)
		end

		-- Where the last dolls stood, cranes rise and fly away over her.
		for i, crane in state.cranes do
			local side = if i % 2 == 0 then 1 else -1
			local s = (t - GONE + 0.02 + (i > 2 and -0.06 or 0)) / 0.8
			if s <= 0 or s >= 1 then
				crane:Hide()
				continue
			end
			local x = side * (1.6 + (if i > 2 then 1.7 else 0) + 5 * s * s)
			local place = (CFrame.new(ground) * feet.Rotation) * V(x, 2.2 + 8.5 * s * s + s, 0.4 - 1.4 * s)
			local ahead = feet:VectorToWorldSpace(V(side * (0.5 + s), 0.5 + s, -0.7))
			crane:Put(
				CFrame.lookAt(place, place + ahead),
				1.15 * Ease.pop(s * 0.8, 1) * (1 - Ease.into(clamp((s - 0.6) / 0.4, 0, 1))),
				0.85 + 0.55 * sin(t * 26 + i)
			)
		end

		-- One drawn gust opens the chain, one takes it away.
		local first, second = at(t, OPEN - 0.05, OPEN + 0.5), at(t, FOLD + 0.05, FOLD + 0.7)
		local s = if first > 0 and first < 1 then first elseif second > 0 and second < 1 then second else nil
		if s then
			local x = -5 + 10 * out(s)
			local flat = kit:Facing(ground + V(0, 3.4, 0))
			state.curl:Put(flat * CFrame.new(-x, 3.3, 0.6), V(1.5, 1.4 * Ease.bump(s, 0, 1, 0.25) + 0.01, 1))
		else
			state.curl:Hide()
		end

		if once("land", LAND) then
			sound("tap")
		elseif once("open", OPEN) then
			sound("unwrap")
		elseif once("open2", OPEN + 0.18) then
			sound("flap")
		elseif once("spin", SPIN) then
			sound("spin")
			hero:Pose("tuck")
		elseif once("her", HER) then
			hero:Show(1)
			hero:Pose("star")
			hero:Face("joy")
			sound("pop")
			kit:Put(state.spot, CFrame.new(ground + V(0, 3, 0)))
			state.bits:Burst(22)
		elseif once("wave", WAVE + 0.25) then
			hero:Pose("wave")
		elseif once("fold", FOLD) then
			sound("flick")
		elseif once("gone", GONE) then
			sound("gust")
		end
	end,
	stop = function(state)
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
