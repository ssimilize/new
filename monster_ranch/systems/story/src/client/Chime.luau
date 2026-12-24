--[[
	Chime: what stays for good once the mill of Toon Meadows is whole: it strikes the hours, every third one, one to four strokes.
	Each stroke lets a breath of leaves go from the sails. Heard over the whole land, softer from far away.

		local chime = Chime.new(ctx, mill)      mill = Minute/Mill
		chime:Step(dt, hour, eye)               hour 0..24 (Land:Hour); eye = where the camera is
]]

local EVERY = 3 -- hours
local APART = 1.1 -- seconds from stroke to stroke
local HEARD = 1100 -- studs
local NOTES = { 0, 4, 7, 12 } -- half tones over the first stroke

local Chime = {}
Chime.__index = Chime

function Chime.new(ctx: any, mill: any): any
	return setmetatable({ ctx = ctx, mill = mill, left = 0, wait = 0, stroke = 0 }, Chime)
end

-- 3 = one stroke, 6 = two, 9 = three, 12 = four; the same in the evening.
function Chime.strokes(hour: number): number
	return (math.floor(hour / EVERY) - 1) % 4 + 1
end

function Chime:_strike(eye: Vector3)
	local Stage, hub = self.ctx.Stage, self.mill:Hub()
	local way = hub - eye
	local far = way.Magnitude
	self.stroke += 1
	if far > HEARD then
		return
	end
	Stage.Sound:Play("bell", {
		at = eye + (if far > 1 then way.Unit else Vector3.yAxis) * math.min(far, 34),
		volume = math.max(0.12, 1 - far / HEARD),
		pitch = 0.5 * 2 ^ (NOTES[self.stroke] / 12),
	})
	Stage.Fx:Burst("petals", hub, { size = 9 })
end

function Chime:Step(dt: number, hour: number, eye: Vector3)
	local now = math.floor(hour / EVERY)
	if self.last and self.last ~= now then
		self.left, self.wait, self.stroke = Chime.strokes(hour), 0, 0
	end
	self.last = now
	if self.left > 0 then
		self.wait -= dt
		if self.wait <= 0 then
			self.left -= 1
			self.wait = APART
			self:_strike(eye)
		end
	end
end

return Chime
