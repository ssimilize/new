--[[
	Avatar: the character of Roblox that carries a player around is never seen, nobody's, not for a frame and not from afar: neither
	its body nor the name of its account. Who one is here is the hero (design/wild/HERO.md 6). It stays what walks and what others
	ask for; only its picture is gone.

		local avatar = Avatar.new(character, mine?)     unseen from now on, with everything that is still coming (hats arrive late)
		avatar:Step(dt)                                 mine: the camera of Roblox writes to the same property
		avatar:Destroy()                                lets go of it; it stays unseen
]]

local Avatar = {}
Avatar.__index = Avatar

local AGAIN = { mine = 0.3, theirs = 3 } -- seconds

local function hide(one: any)
	if one:IsA("BasePart") then
		one.LocalTransparencyModifier = 1
	elseif one:IsA("Humanoid") then
		-- Of how far names are read says the one who looks; both are told, so it does not matter which it is.
		one.NameDisplayDistance, one.HealthDisplayDistance = 0, 0
	elseif
		(
			one:IsA("ParticleEmitter")
			or one:IsA("Light")
			or one:IsA("Fire")
			or one:IsA("Sparkles")
			or one:IsA("Smoke")
		) and one:FindFirstAncestorWhichIsA("Accoutrement")
	then
		one.Enabled = false -- some hats of Roblox burn
	end
end

function Avatar.new(character: any, mine: boolean?): any
	local self = setmetatable({
		_character = character,
		_every = if mine then AGAIN.mine else AGAIN.theirs,
		_left = 0,
		_link = character.DescendantAdded:Connect(hide),
	}, Avatar)
	self:Step(0)
	return self
end

function Avatar:Step(dt: number)
	self._left -= dt
	if self._left <= 0 then
		self._left = self._every
		for _, one in self._character:GetDescendants() do
			hide(one)
		end
	end
end

function Avatar:Destroy()
	self._link:Disconnect()
end

return Avatar
