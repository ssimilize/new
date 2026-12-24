--[[
	Hics: what one sees and hears of somebody with the hiccups (shared/Hic). At each hic something comes out of it, with a smaller one
	in it; while a kitten creeps up behind it her own heart beats in rings around her feet, wider and more golden the nearer she is
	to the moment, and stands still when it is there: now one can grow.

		local hics = Hics.new(ctx)
		hics:Step(at, beat, was, dt)        every frame, in every land          hics:Clear()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Beat = require(Shared.Beat)
local Hic = require(Shared.Hic)

local Hics = {}
Hics.__index = Hics

local SEE = 220
local GOLD, SOFT = Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 160, 210)
local OUT = {
	bubblin = { fx = "bubbles", colour = Color3.fromRGB(255, 150, 210) },
	staticat = { fx = "ring", colour = Color3.fromRGB(255, 240, 120) },
	mudpuff = { fx = "splash", colour = Color3.fromRGB(150, 110, 80) },
	cindlet = { fx = "ring", colour = Color3.fromRGB(255, 130, 60) },
}

function Hics.new(ctx: any): any
	return setmetatable({ ctx = ctx, acts = {}, crept = 0, speed = 0 }, Hics)
end

function Hics:_out(row: any)
	local Stage = self.ctx.Stage
	local out = OUT[row.line] or OUT.bubblin
	local mouth = Vector3.new(row.x, row.y + row.studs * 0.7, row.z)
		+ Vector3.new(-math.sin(row.r), 0.2, -math.cos(row.r)) * row.studs * 0.5
	Stage.Sound:Play("squeak", { at = mouth, pitch = 1.5 })
	Stage.Fx:Burst(out.fx, mouth, { size = row.studs * 0.35, colour = out.colour })
	Stage.Fx:Burst(
		out.fx,
		mouth + Vector3.new(0, row.studs * 0.4, 0),
		{ size = row.studs * 0.16, colour = out.colour }
	)
end

function Hics:Step(at: Vector3, beat: number, was: number, dt: number)
	local Wild, Mount = self.ctx:Get("Wild"), self.ctx:Get("Mount")
	if not Wild then
		return
	end
	if self.at then
		local speed = ((at - self.at) * Vector3.new(1, 0, 1)).Magnitude / math.max(dt, 1e-3)
		self.speed += (speed - self.speed) * math.min(1, dt * 6)
	end
	self.at = at
	if beat // 1 ~= was // 1 then
		self.near = Wild:Near(at, SEE)
	end
	local sneaks = false
	for _, row in self.near or {} do
		if row.way == Hic.WAY then
			local act = row.act
			if act == "boing" and self.acts[row.key] ~= "boing" then
				self:_out(row)
			end
			self.acts[row.key] = act
			sneaks = sneaks or Hic.sneaks(at.X - row.x, at.Z - row.z, row.r, Mount:Size(), self.speed)
		end
	end
	local before = self.crept
	self.crept = if sneaks then self.crept + dt else math.max(0, self.crept - dt * 3)
	local share = math.min(1, self.crept / Hic.CREEP)
	if not sneaks then
		return
	end
	local Stage = self.ctx.Stage
	if before < Hic.CREEP and share == 1 then
		Stage.Sound:Play("ready", { volume = 0.5 })
		Stage.Fx:Burst("ring", at + Vector3.new(0, 0.3, 0), { size = 4, colour = GOLD })
	elseif share < 1 and Beat.passed(was, beat, 1) then
		Stage.Buzz("light")
		Stage.Fx:Burst(
			"ring",
			at + Vector3.new(0, 0.3, 0),
			{ size = 0.8 + 2 * share, colour = SOFT:Lerp(GOLD, share) }
		)
	end
end

function Hics:Clear()
	table.clear(self.acts)
	self.near, self.crept = nil, 0
end

return Hics
