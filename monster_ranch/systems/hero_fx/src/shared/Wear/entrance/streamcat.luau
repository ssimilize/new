--!native
--[[
	Now Loading: a bar and a very coarse picture of her: four blocks wide. It becomes finer, and finer. Then it stops at almost
	full: a corner is missing. A pointer comes, brings the corner, tries, moves it a little, click. She is there and stretches.
]]
local Build = script.Parent.Parent.Parent.Build
local Chat = require(Build.Chat)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, floor, min = math.sin, math.cos, math.exp, math.floor, math.min
local at, soft, into, pop = Ease.at, Ease.soft, Ease.into, Ease.pop

local FINE, FINER, STUCK, BRING, PLACE, CLICK, HERE, GONE = 0.45, 0.85, 1.1, 1.45, 2.05, 2.4, 2.5, 3.1
-- What the pointer holds the corner by, in the picture: right, up.
local HOLD = V(1.0, 3.75, 0)

return {
	id = "streamcat",
	slot = "entrance",
	name = "Now Loading",
	line = "First you are four blocks. Then a pointer brings the corner that is missing.",
	set = "streamcat",
	tier = 3,
	seconds = 3.6,
	channels = { "main", "second", "accent", "glow", "tip", "hair" },
	budget = { particles = 24, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { done = {} }
		state.she = Toon.flip(kit, { Chat.sprite(kit, 1), Chat.sprite(kit, 2), Chat.sprite(kit, 3) })
		state.corner, state.arrow = Chat.corner(kit), Chat.arrow(kit)
		state.bar, state.fill = Chat.bar(kit), Chat.fill(kit)
		state.face = Toon.flip(
			kit,
			{ Chat.bubble(kit, 3, "sleep"), Chat.bubble(kit, 3, "wow"), Chat.bubble(kit, 3, "love") }
		)
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(2, 4, 1)
		state.hearts = kit:Spray(state.spot, {
			sprite = "heart",
			n = 14,
			life = { 0.5, 1 },
			speed = { 3, 8 },
			size = { { 0, 0 }, { 0.15, 0.45 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.glow, 0xFFFFFF, kit.colours.main },
			from = "ball",
			drag = 3.5,
			glow = 0.6,
			behind = 0.8,
		})
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		state.ground = state.ground or hero:Feet().Position
		local ground = state.ground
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
		local face = Toon.upright(kit, ground)

		-- She, as a picture.
		local step = if t < FINE then 1 elseif t < FINER then 2 else 3
		local since = t - (if step == 1 then 0 elseif step == 2 then FINE else FINER)
		if t < HERE then
			local jolt = exp(-since * 11) * cos(since * 26)
			local up = if step == 1 then pop(t, 0.6) else 1
			state.she:Show(
				step,
				face * CFrame.new(0, 0.05, 0),
				V(1 + 0.1 * jolt, up * (1 - 0.08 * jolt), 0.4)
			)
		else
			state.she:Hide()
		end
		state.shade:Put(
			CFrame.new(ground + V(0, 0.03, 0)),
			V(1.5, 1, 1.1) * at(t, 0, 0.2) * (1 - at(t, HERE, GONE))
		)

		-- The bar over her head. It never gets to the end by itself.
		local shown = pop(t - 0.05, 0.6) * (1 - into(at(t, GONE, GONE + 0.25)))
		if shown > 0.03 and t > 0.05 then
			local full = 0.3 * soft(at(t, 0.1, FINE))
				+ 0.35 * soft(at(t, FINE, FINER))
				+ 0.31 * soft(at(t, FINER, STUCK + 0.15))
			full = if t > CLICK then 1 else floor(full * 14) / 14
			local shake = if t > STUCK + 0.15 and t < BRING then 0.05 * sin(t * 24) else 0
			local bump = if t > CLICK then 0.14 * exp(-(t - CLICK) * 8) * cos((t - CLICK) * 24) else 0
			local place = face * CFrame.new(shake, 6.35, 0.2)
			local much = V(0.92 * shown * (1 + bump), 0.92 * shown * (1 + bump), 0.3)
			state.bar:Put(place, much)
			if full > 0.01 then
				-- In the picture right is -X.
				state.fill:Put(
					state.bar:On(place, much) * CFrame.new(2.5 * much.X, 0, 0),
					V(5 * full * much.X, much.Y, 0.2)
				)
			else
				state.fill:Hide()
			end
			local mood = if t < STUCK + 0.15 then 1 elseif t < CLICK then 2 else 3
			local small = 0.62 * shown
			state.face:Show(
				mood,
				face
					* CFrame.new(-1.75, 7.45 + 0.06 * sin(t * 5), 0.15)
					* CFrame.Angles(0, 0, 0.06 * sin(t * 4)),
				V(small, small, 0.3)
			)
		else
			state.bar:Hide()
			state.fill:Hide()
			state.face:Hide()
		end

		-- The pointer brings the corner: past it, back, a little higher, there.
		if t > BRING - 0.1 and t < GONE + 0.2 then
			local off
			if t < PLACE then
				local s = Ease.out(at(t, BRING - 0.1, PLACE - 0.1))
				off = V(7.5 * (1 - s) - 0.45 * s, 2.6 * (1 - s) * (1 - s) - 0.4 * s, 0)
			elseif t < CLICK then
				local s = at(t, PLACE, CLICK - 0.06)
				off = V(-0.45, -0.4, 0)
					:Lerp(V(0.28, 0.2, 0), soft(min(s * 2, 1)))
					:Lerp(Vector3.zero, soft(math.max(s * 2 - 1, 0)))
			else
				off = V(6.5, -3.4, 0) * into(at(t, HERE + 0.1, GONE + 0.1))
			end
			local press = if t > CLICK - 0.05 and t < CLICK + 0.12 then 0.86 else 1
			local pick = HOLD + off
			state.arrow:Put(face * CFrame.new(-pick.X, pick.Y, -0.6), V(1.05 * press, 1.05 * press, 0.3))
			if t < HERE then
				local tilt = 0.1 * sin(t * 9) * (1 - at(t, PLACE, CLICK - 0.06))
				state.corner:Put(
					face
						* CFrame.new(-pick.X, pick.Y, -0.3)
						* CFrame.Angles(0, 0, tilt)
						* CFrame.new(HOLD.X, -HOLD.Y + 0.05, 0),
					V(1, 1, 0.3)
				)
			else
				state.corner:Hide()
			end
		else
			state.arrow:Hide()
			state.corner:Hide()
		end
		kit:Put(state.spot, face * CFrame.new(0, 2.6, 0.5))

		if once("on", 0.02) then
			sound("tap")
		elseif once("fine", FINE) or once("finer", FINER) then
			sound("tick")
		elseif once("stuck", STUCK + 0.15) then
			sound("nope")
		elseif once("bring", BRING) then
			sound("slide")
		elseif once("click", CLICK) then
			sound("press")
		elseif once("here", HERE) then
			hero:Show(1)
			hero:Pose("cheer")
			hero:Face("yawn", 0.7)
			state.hearts:Burst(14)
			sound("ding")
			sound("pop")
		elseif once("glad", HERE + 0.7) then
			hero:Pose("wave")
			hero:Face("joy", 0.7)
		end
	end,
	stop = function(state)
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
