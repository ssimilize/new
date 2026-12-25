--[[
	Bell: by day it hangs in the middle of my own ranch, from the step on at which there are nights. As long as she has never rung it, it trembles
	by itself every few seconds: something is on its way.

		local bell = Bell.new(ctx)
		bell:Set(at | false, turn, wants)     where it stands (a CFrame's place), or away with it; wants = it trembles by itself
		bell:Hat(on)       the hat of somebody who comes too early hangs on it, and wriggles (shared/Eve)
		bell:Tug()         somebody hops for it: the bell swings, the hat holds on
		bell:Step(dt)      bell:Destroy()
]]

local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, exp = math.rad, math.sin, math.exp
local EVERY = 5 -- seconds between two trembles
local HOOK = CF(1.25, 10.35, 0) * A(0, 0, rad(-14)) -- on top of the curled arm
local HAT = 2.1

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
		self:Hat(false)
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

function Bell:Hat(on: boolean)
	if on and self.thing and not self.hat then
		self.hat =
			self.ctx.World.Kit:Put("night/hat_nib", self.at * HOOK, { parent = workspace, scale = HAT })
	elseif not on and self.hat then
		self.ctx.World.Kit:Drop(self.hat)
		self.hat = nil
	end
end

function Bell:Tug()
	if self.thing then
		self.swing = 1
		self.ctx.Stage.Sound:Play("bell", { at = self.at.Position + V(0, 7, 0), volume = 0.6, pitch = 1.2 })
	end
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
	if self.hat then
		-- Every few seconds it wriggles by itself, as if it were looking for him.
		local t = self.clock % 4
		local alive = if t < 1.1 then sin(t / 1.1 * math.pi) else 0
		local turn = sin(self.clock * 19) * (alive * 9 + self.swing * 14)
		self.hat:PivotTo(
			self.at * HOOK * CF(0, alive * 0.25 * math.abs(sin(self.clock * 9)), 0) * A(0, 0, rad(turn))
		)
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
