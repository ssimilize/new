--!native
--[[
	Put Down Gently: a shadow with ears slides over the ground and opens its eyes; a great paw comes out of it and holds her by
	the scruff. It puts her down, pats her head twice, and goes home. Three seconds and a half.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
local Umbra = require(Build.Umbra)
require(Build.Moves)

local V = Vector3.new
local sin = math.sin
local at, soft, out = Ease.at, Ease.soft, Ease.out

local LOOK, RISE, TOP, DOWN, LET = 0.32, 0.5, 1.05, 1.62, 1.72
local PAT, PAT2, LEAVE, GONE = 1.98, 2.3, 2.62, 3.1

return {
	id = "shadowking",
	slot = "entrance",
	name = "Put Down Gently",
	line = "A great paw comes out of a shadow and puts you down by the scruff.",
	set = "shadowking",
	tier = 3,
	seconds = 3.5,
	channels = { "main", "second", "accent", "glow", "metal" },
	budget = { particles = 24, parts = 12, lights = 1 },
	start = function(kit)
		local c = kit.colours
		local state: any = { done = {} }
		state.floor = Umbra.floor(kit)
		state.eyes = Toon.flip(kit, { Umbra.floorEyes(kit, "nap"), Umbra.floorEyes(kit, "wide") })
		state.arm = Umbra.arm(kit)
		state.low, state.spot = kit:Point(), kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "star",
			n = 12,
			life = { 0.4, 0.8 },
			speed = { 4, 9 },
			size = { { 0, 0.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, c.accent },
			from = "up",
			spread = 80,
			drag = 3,
			glow = 0.7,
		})
		state.hearts = kit:Spray(state.spot, {
			sprite = "heart",
			n = 3,
			life = { 0.7, 1.0 },
			speed = { 2, 3 },
			size = { { 0, 0 }, { 0.3, 0.6 }, { 0.8, 0.6 }, { 1, 0 } },
			colour = kit.mix(c.accent, 0xFF7AB8, 0.5),
			from = "up",
			spread = 40,
			drag = 2,
			glow = 0.4,
		})
		state.light = kit:Light(state.low, { range = 12, strength = 0, colour = c.accent })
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
		local facing = kit:Facing(ground + V(0, 3, 0))
		local look = facing.LookVector * V(1, 0, 1)
		look = if look.Magnitude > 0.05 then look.Unit else V(0, 0, 1)
		local right = facing.RightVector -- to the left in the picture

		-- The shadow slides in from the side and stays.
		local come = out(at(t, 0, 0.34))
		local go = Ease.into(at(t, GONE, 3.45))
		local size = 3.6 * (0.25 + 0.75 * come) * (1 - go)
		local slide = 7 * (1 - come) + 1.7 * soft(at(t, LEAVE, GONE))
		local lies = Umbra.lie(kit, ground + V(0, 0.03, 0) + right * (slide + 0.45) - look * 0.3)
		if size > 0.05 then
			local scale = V(size * (1 + 0.5 * (1 - come)), 1, size * (1 - 0.3 * (1 - come)))
			state.floor:Put(lies, scale)
			local open = t > LOOK and t < LEAVE and Ease.bump(t % 1.3, 0.9, 1.04, 0.05) < 0.5
			state.eyes:Show(if open then 2 else 1, lies * CFrame.new(0, 0.05, 0), scale)
		else
			state.floor:Hide()
			state.eyes:Hide()
		end

		-- How high she hangs, and how she swings.
		local up = soft(at(t, RISE, TOP))
		local down = soft(at(t, TOP + 0.05, DOWN))
		local high = -7.2 + 9.4 * up - 2.2 * down
		local swing = 0.3 * sin((t - RISE) * 6.5) * (1 - down) * up
		if t < LET then
			hero.Shift = CFrame.new(0, high, 0) * CFrame.Angles(0, 0.5 * sin(t * 4) * (1 - down), swing)
		elseif hero.Shift then
			hero.Shift = nil
		end

		-- The paw behind her neck, later on her head.
		local head = (feet * CFrame.new(0, 5.15, 0)).Position
		local lift, near = if t < LET then high + 0.15 else 0, -0.95
		if t >= LET then
			-- Up over her head, and to the front, where one sees it.
			local over = soft(at(t, LET, LET + 0.2))
			lift, near = 3.1 * over, -0.95 + 2.5 * over
			for _, when in { PAT, PAT2 } do
				lift -= 1.7 * Ease.hop(at(t, when - 0.13, when + 0.17))
			end
			lift -= 14 * Ease.into(at(t, LEAVE, GONE + 0.1))
		end
		if t > RISE - 0.05 and t < GONE + 0.1 then
			local flat = kit:Facing(head)
			local leave = soft(at(t, LEAVE, GONE))
			local place = head + V(0, lift, 0) + look * near + right * (0.1 + 1.9 * leave)
			state.arm:Put(
				CFrame.new(place) * flat.Rotation * CFrame.Angles(0, 0, 0.35 * swing - 0.12 * leave),
				V(1.05, 1.05, 0.5)
			)
		else
			state.arm:Hide()
		end

		kit:Put(state.low, CFrame.new(ground + V(0, 1.5, 0) + look * 2))
		state.light.Brightness = 0.9 * come * (1 - go)
		if once("slide", 0.02) then
			sound("slide")
		elseif once("eyes", LOOK) then
			sound("blip")
		elseif once("rise", RISE) then
			hero:Show(1)
			hero:Pose("dangle")
			sound("whoosh")
		elseif once("down", DOWN) then
			hero:Pose("land", 0.45)
			hero:Face("blink", 0.3)
			sound("land")
			kit:Put(state.spot, CFrame.new(ground + V(0, 0.2, 0)))
			state.dust:Burst(12)
		elseif once("let", LET + 0.08) then
			hero:Pose("stand")
			hero:Face("surprised", 0.25)
		elseif once("pat", PAT) then
			hero:Pose("patted")
			hero:Face("happy")
			sound("bump")
		elseif once("back", PAT + 0.17) then
			hero:Pose("stand")
		elseif once("pat2", PAT2) then
			hero:Pose("patted")
			sound("purr")
			kit:Put(state.spot, CFrame.new(head + V(0, 0.8, 0)))
			state.hearts:Burst(3)
		elseif once("wave", LEAVE - 0.05) then
			hero:Pose("wave")
			hero:Face("joy")
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
