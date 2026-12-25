--[[
	Bell: by day it hangs in the middle of my own ranch, from the step on at which there are nights. As long as she has never rung it, it trembles
	by itself every few seconds: something is on its way.

		local bell = Bell.new(ctx)
		bell:Set(at | false, turn, wants)     where it stands (a CFrame's place), or away with it; wants = it trembles by itself
		bell:Step(dt)      bell:Destroy()
]]

local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, exp = math.rad, math.sin, math.exp
local EVERY = 5 -- seconds between two trembles

local Bell = {}
Bell.__index = Bell

function Bell.new(ctx: any): any
	return setmetatable(
		{ ctx = ctx, thing = nil, at = nil, wants = false, swing = 0, wait = 1, clock = 0 },
		Bell
	)
end

function Bell:Set(at: Vector3 | false, turn: number?, wants: boolean?)
	if not at then
		if self.thing then
			self.ctx.World.Kit:Drop(self.thing)
			self.thing, self.at = nil, nil
		end
		return
	end
	self.wants = wants == true
	local stand = CF(at) * A(0, turn or 0, 0)
	if not self.thing then
		self.thing = self.ctx.World.Kit:Put("night/bell", stand, { parent = workspace })
		self.wait = 1
	elseif (self.at.Position - at).Magnitude > 0.1 then
		self.thing:PivotTo(stand) -- something was built where it stood
	end
	self.at = stand
end

function Bell:Step(dt: number)
	if not self.thing then
		return
	end
	self.clock += dt
	self.wait -= dt
	if self.wants and self.wait <= 0 then
		self.wait, self.swing = EVERY, 0.7
		self.ctx.Stage.Sound:Play("bell", { at = self.at.Position + V(0, 7, 0), volume = 0.4 })
	end
	if self.swing > 0 then
		self.swing *= exp(-dt * 1.6)
		if self.swing < 0.01 then
			self.swing = 0
		end
		self.thing:PivotTo(self.at * A(rad(sin(self.clock * 23) * 5 * self.swing), 0, 0))
	end
end

function Bell:Destroy()
	self:Set(false)
end

return Bell
