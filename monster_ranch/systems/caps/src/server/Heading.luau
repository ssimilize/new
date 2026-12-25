--[[
	Heading: is she on her way to it? Whatever calls somebody and then ends or moves asks here first: nobody runs to something that is gone when she
	arrives (the first long play in Studio, previews/reports/studio_night_1.md).

	  local heading = Heading.new()
	  heading:Step(player, at, now)                   once a second; at = { x, z } | nil when she is nowhere
	  heading:Toward(player, x, z) -> boolean         in the last SPAN seconds she has come nearer, and within 45 degrees of straight to it;
	                                                  or she is there (HERE)
	  heading:Keep(id, x, z, players, now) -> boolean     true: do not end it now. MORE seconds from the first time somebody was on her way, once for
	                                                  each id; then false. `id` = this thing this time: another one tomorrow needs another id
	  heading:Forget(player)
]]

local SPAN = 10 -- seconds
local NEARER = 15 -- studs in that time; less is standing about
local HERE = 60 -- studs
local FAR = 1200 -- studs: nobody walks farther to something small
local WITHIN = math.cos(math.rad(45))
local JUMP = 150 -- studs in a second: she was put there, that is no way
local MORE = 90 -- seconds
local KEEPS = 900 -- seconds until an id is forgotten

local Heading = {}
Heading.__index = Heading
Heading.MORE = MORE

function Heading.new(): any
	return setmetatable({ trails = {}, held = {} }, Heading)
end

function Heading:Step(player: any, at: any, now: number)
	local trail = self.trails[player] or {}
	self.trails[player] = trail
	local last = trail[#trail]
	if not at or last and (at.x - last.x) ^ 2 + (at.z - last.z) ^ 2 > JUMP ^ 2 then
		table.clear(trail)
	end
	if at then
		table.insert(trail, { x = at.x, z = at.z, at = now })
	end
	while trail[1] and now - trail[1].at > SPAN do
		table.remove(trail, 1)
	end
end

function Heading:Toward(player: any, x: number, z: number): boolean
	local trail = self.trails[player]
	local first, last = trail and trail[1], trail and trail[#trail]
	if not last then
		return false
	end
	local dx, dz = x - last.x, z - last.z
	local far = math.sqrt(dx * dx + dz * dz)
	if far <= HERE then
		return true
	elseif far > FAR then
		return false
	end
	local wx, wz = last.x - first.x, last.z - first.z
	local way = math.sqrt(wx * wx + wz * wz)
	local before = math.sqrt((x - first.x) ^ 2 + (z - first.z) ^ 2)
	return before - far >= NEARER and (wx * dx + wz * dz) >= WITHIN * way * far
end

function Heading:Keep(id: string, x: number, z: number, players: { any }, now: number): boolean
	local from = self.held[id]
	if from and now - from >= MORE then
		return false
	end
	for _, player in players do
		if self:Toward(player, x, z) then
			if not from then
				for other, since in self.held do
					if now - since > KEEPS then
						self.held[other] = nil
					end
				end
				self.held[id] = now
			end
			return true
		end
	end
	return false
end

function Heading:Forget(player: any)
	self.trails[player] = nil
end

return Heading
