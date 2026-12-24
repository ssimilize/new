--!native
--[[
	Star: a small light over a friend who stands on a hill of a monster. The friend is a dot up there; this one is seen from every
	land, always as large as a fingertip, and gone when one is near enough to see who it is.

		local star = Star.new(parent, colour)
		star:Step(dt, at, eye)      at = her feet, or nil: nobody up there        star:Destroy()
	One part, no light of its own that falls on anything.
]]

local Star = {}
Star.__index = Star

local NEAR, FULL = 80, 170 -- studs: from here it begins, from here it is whole
local WIDE = 0.011 -- of the way to it
local OVER = 8.5 -- studs over her feet: over the highest hat
local rad, clamp, sin = math.rad, math.clamp, math.sin

function Star.new(parent: Instance?, colour: Color3?): any
	local part = Instance.new("Part")
	part.Name = "Star"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = colour or Color3.fromRGB(255, 214, 120)
	part.Transparency = 1
	part.Parent = parent
	return setmetatable({ part = part, time = 0, share = 0 }, Star)
end

function Star:Step(dt: number, at: Vector3?, eye: Vector3)
	local part = self.part
	local far = if at then (at - eye).Magnitude else 0
	local want = if at then clamp((far - NEAR) / (FULL - NEAR), 0, 1) else 0
	self.share += (want - self.share) * (1 - math.exp(-dt * 6))
	if self.share < 0.02 or not at then
		if part.Transparency < 1 then
			part.Transparency = 1
		end
		return
	end
	self.time += dt
	local wide = clamp(far * WIDE, 0.8, 9) * self.share * (1 + 0.12 * sin(self.time * 3))
	part.Transparency = 0
	part.Size = Vector3.new(wide, wide, wide)
	-- On its corner, turning: a cube that way is a star from every side.
	part.CFrame = CFrame.new(at + Vector3.new(0, OVER + wide * 0.6 + 0.4 * sin(self.time * 1.7), 0))
		* CFrame.Angles(0, self.time * 1.6, 0)
		* CFrame.Angles(rad(45), 0, rad(35.26))
end

function Star:Destroy()
	self.part:Destroy()
end

return Star
