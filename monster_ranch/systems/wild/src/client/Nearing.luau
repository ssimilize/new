--[[
	Nearing: which wild one is she about to meet? Its bodies, all four sizes, are made before those of every herd (Critters.Foe), so that
	no sleeping bun steps into a fight or into her hands (bus 6, 24 Dec 2026: forty seconds of it).

		local nearing = Nearing.new()
		nearing:Pick(list, her, now) -> row | nil      three times a second. her = { x, z, run = studs a second she can run, eyeX, eyeZ =
		                                               where the camera looks (any length) }

	Counted is the time until she would be there: the way at her run, longer when she would have to turn round. Her way says where she is
	going; when she stands, her eye does. One that bows to her or is held beside her comes first; a sleeping one counts double, but it
	counts: she may be on her way to wake it. Whoever was chosen stays it until somebody else is clearly sooner, or she has left it.
]]

local Herd = require(game:GetService("ReplicatedStorage").Systems.Wild.Herd)

local ACTS = Herd.ACTS
local HELD, BOW = Herd.CODE.held, Herd.CODE.bow

local SECONDS = 4 -- of her run: whoever is so near is hers to meet
local LEAST = 120 -- studs: a kitten looks at least so far ahead
local GOES = 3 -- studs a second: from here on her way counts, not her eye
local KEEP = 0.6 -- the chosen one counts so much sooner: every change throws away what is half made
local HOLD = 1.5 -- seconds it stays the chosen one, whatever the others do
local LEFT = 1.4 -- so many times the reach away, and it is over
local LAP = 40 -- studs: one that is held so near may be in her own hands

local sqrt, max, exp = math.sqrt, math.max, math.exp

local Nearing = {}
Nearing.__index = Nearing

function Nearing.new(): any
	return setmetatable({ key = nil :: string?, since = -math.huge, vx = 0, vz = 0 }, Nearing)
end

function Nearing:_way(her: any, now: number): (number, number)
	local dt = if self.at then now - self.at else 0
	if dt > 0 then
		if dt < 1.5 then
			local k = 1 - exp(-dt * 5)
			self.vx += ((her.x - self.x) / dt - self.vx) * k
			self.vz += ((her.z - self.z) / dt - self.vz) * k
		else
			self.vx, self.vz = 0, 0
		end
	end
	self.at, self.x, self.z = now, her.x, her.z
	local x, z = self.vx, self.vz
	if sqrt(x * x + z * z) < GOES then
		x, z = her.eyeX, her.eyeZ
	end
	local long = max(sqrt(x * x + z * z), 1e-6)
	return x / long, z / long
end

-- Seconds until she would be there, as a measure only.
function Nearing:_soon(row: any, her: any, wx: number, wz: number, reach: number): number?
	local act = ACTS[row.act]
	if not row.line or not act or row.hidden or row.veiled and row.act ~= HELD then
		return nil
	end
	local dx, dz = row.x - her.x, row.z - her.z
	local far = sqrt(dx * dx + dz * dz)
	local way = max(far - row.studs / 2, 0)
	if way > (if row.key == self.key then reach * LEFT else reach) then
		return nil
	end
	-- 1 straight ahead, 2.5 to the side, 4 behind her; who is right beside her has no side.
	local turn = if way < 6 then 1 else 2.5 - 1.5 * (dx * wx + dz * wz) / max(far, 1e-6)
	local soon = (way + 4) / her.run * turn
	if row.act == HELD then
		soon *= if way < LAP then 0.2 else 2
	elseif row.act == BOW then
		soon *= 0.4
	elseif act.act == "sleep" then
		soon *= 2
	end
	return if row.key == self.key then soon * KEEP else soon
end

function Nearing:Pick(list: { any }, her: any, now: number): any
	local wx, wz = self:_way(her, now)
	local reach = max(LEAST, SECONDS * her.run)
	local best, least, same = nil, math.huge, nil
	for _, row in list do
		local soon = self:_soon(row, her, wx, wz, reach)
		if soon then
			if row.key == self.key then
				same = row
			end
			if soon < least then
				best, least = row, soon
			end
		end
	end
	if same and best ~= same and now - self.since < HOLD and best.act ~= BOW and best.act ~= HELD then
		return same
	end
	if best and best.key ~= self.key then
		self.since = now
	end
	self.key = best and best.key
	return best
end

function Nearing:Forget()
	self.key = nil
end

return Nearing
