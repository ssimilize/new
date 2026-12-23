--[[
	Buzz: the phone or the pad answers. buzz("light"), buzz("medium"), buzz("heavy"). Silent on devices without a
	motor, when Prefs.Haptics is off, and for a second buzz in the same moment, unless it is a stronger one.
]]

local KINDS = { light = "UIClick", medium = "GameplayCollision", heavy = "GameplayExplosion" }
local STRENGTH = { light = 1, medium = 2, heavy = 3 }
local AGAIN = 0.06

return function(prefs: any): (string) -> ()
	local effects: { [string]: any } = {}
	local last, strength = -math.huge, 0
	return function(kind: string)
		local now = os.clock()
		if not prefs.Haptics() or (now - last < AGAIN and STRENGTH[kind] <= strength) then
			return
		end
		last, strength = now, STRENGTH[kind]
		local effect = effects[kind]
		if effect == nil then
			local ok, made = pcall(function()
				local new = Instance.new("HapticEffect" :: any) :: any
				new.Type = (Enum :: any).HapticEffectType[KINDS[kind]]
				new.Parent = workspace
				return new
			end)
			effect = ok and made
			effects[kind] = effect
		end
		if effect then
			effect:Play()
		end
	end
end
