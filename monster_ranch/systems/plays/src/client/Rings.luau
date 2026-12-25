--[[
	Rings: under everybody of a team lies its colour; my own ring breathes.
		rings:Step(row, clock)      rings:Bare()  all away
]]
local Thing = require(script.Parent.Thing)

local Rings = {}
Rings.__index = Rings

function Rings.new(view: any): any
	return setmetatable({ view = view, all = {} }, Rings)
end

function Rings:Step(row: any, clock: number)
	local view = self.view
	for key, who in row.who do
		local body = view:Body(key)
		if body and who.team then
			local ring = self.all[key]
			if ring and ring.team ~= who.team then
				ring.thing:Destroy()
				ring = nil
			end
			if not ring then
				ring = {
					team = who.team,
					thing = Thing.new(view.ctx, if who.team == 1 then "plays/ring_a" else "plays/ring_b"),
				}
				self.all[key] = ring
			end
			local at = body.at.Position
			ring.thing:Put(
				CFrame.new(at.X, view:Floor(at.X, at.Z) + 0.06, at.Z),
				1.1 + body.tall * 0.3 + (if body.mine then 0.12 * math.sin(clock * 6) + 0.3 else 0)
			)
		end
	end
	for key, ring in self.all do
		if not row.who[key] then
			ring.thing:Destroy()
			self.all[key] = nil
		end
	end
end

function Rings:Bare()
	for key, ring in self.all do
		ring.thing:Destroy()
		self.all[key] = nil
	end
end

return Rings
