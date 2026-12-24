--[[
	Paw: when a hill falls and nothing stands behind it, a paw comes out of the slope and catches it before it reaches the neighbour; when
	it gets up again the paw pushes it upright and sinks back. A function of the time, like the row itself.

		local paw = Paw.new(host, hinge, way, tall)      host = Row's; hinge = where it tips over, way = where to (flat), tall = studs
		paw:Step(since, touch, back)                     seconds since it was touched, and when it lies in the palm; back = it gets up
		paw:Destroy()
		Paw.CAUGHT                                       so far a hill leans that it holds, radians
]]

local Paw = {}
Paw.__index = Paw

Paw.CAUGHT = math.rad(64)
local ALONG = 0.72 -- of its height: there the palm is
local MADE = 96
local COMES, TAKES = 0.6, 0.4 -- seconds before it is needed; seconds to rise
local CLOSES = 0.35 -- in its sound
local DEEP = 52

function Paw.new(host: any, hinge: Vector3, way: Vector3, tall: number): any
	local flat = way * math.sin(Paw.CAUGHT) * ALONG * tall
	local foot = hinge + flat
	return setmetatable({
		host = host,
		scale = tall / MADE,
		-- its palm looks back to where the thing stood
		at = CFrame.lookAt(foot, foot + way),
		thing = nil,
		heard = false,
	}, Paw)
end

function Paw:Step(since: number, touch: number, back: boolean)
	local share = math.clamp((since - (touch - COMES)) / TAKES, 0, 1)
	if share <= 0 then
		self:Destroy()
		return
	end
	local Kit, stage = self.host.kit, self.host.stage
	if not self.thing then
		self.thing = Kit:Put("toon/chain_paw", self.at, { scale = self.scale })
		stage.Fx:Burst("dust", self.at.Position, { size = 14 * self.scale })
	end
	if not back and not self.heard and since >= touch - CLOSES then
		self.heard = true
		stage.Sound:Play("chain.paw", { at = self.at.Position })
	end
	-- Up a little too far and back; when the weight comes it gives way, like somebody who catches an egg.
	local u = 1 - share
	local rise = 1 - u * u * (1 - 1.7 * share)
	local after = since - touch
	local gives = if after > 0 then 3.5 * math.exp(-after * 5) * math.sin(math.min(math.pi, after * 9)) else 0
	self.thing:PivotTo(self.at * CFrame.new(0, (-DEEP * (1 - rise) - gives) * self.scale, 0))
end

function Paw:Destroy()
	if self.thing then
		self.host.kit:Drop(self.thing)
		self.thing = nil
	end
end

return Paw
