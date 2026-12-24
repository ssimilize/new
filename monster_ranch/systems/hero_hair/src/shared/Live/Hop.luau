--!native
--[[
	Hop: one emitter for many places. It stands at another tip every time, so twenty burning locks cost one emitter.

		local hop = Hop.new(kit, spots, rate, row)      rate a second at much = 1; row as for kit:Spray
		hop:Step(dt, much, more?)                       more: a step away from the spot, in the axes of the piece
		hop:Throw(count, at)                            all at once, from one place
	The order of the spots is a fixed one that never looks like a row: no random number, two screens show the same.
]]

local Hop = {}
Hop.__index = Hop

function Hop.new(kit: any, spots: { any }, rate: number, row: any): any
	local life = row.life or { 0.5, 1 }
	row.n = row.n or math.ceil(rate * (life[1] + life[2]) / 2)
	local point = kit:Point(CFrame.new(0, -500, 0))
	local spray = kit:Spray(point, row)
	return setmetatable({
		kit = kit,
		spots = spots,
		rate = rate * (spray.share or 1),
		point = point,
		spray = spray,
		due = 0,
		turn = 0,
	}, Hop)
end

function Hop:Step(dt: number, much: number, more: Vector3?)
	local count = #self.spots
	self.due = math.min(self.due + dt * self.rate * much, 2)
	if count == 0 or self.due < 1 then
		return
	end
	self.due -= 1
	self.turn += 1
	local spot = self.spots[math.floor(self.turn * 0.618034 % 1 * count) + 1]
	self.point.CFrame = CFrame.new(self.kit:Where(spot, more))
	self.spray:Burst(1)
end

function Hop:Throw(count: number, at: Vector3)
	self.point.CFrame = CFrame.new(at)
	self.spray:Burst(count)
end

return Hop
