--[[
	How a tower sways: more the higher and thinner it is, on the beat; it leans to where you walk; and when something new is put on
	top it leans far over, thinks about it, and stays. It never falls by itself. Pure numbers, in degrees at its tip.

		Sway.breath(high, wide, beat) -> degrees          to and fro along one line
		Sway.lean(high, wide, away) -> degrees            towards somebody `away` studs from its rim
		Sway.think(since) -> -1 .. 1                      since = seconds after something was put on it; 0 when it is over
		Sway.joint(total, joints) -> degrees              what each thing leans on the one below: the tower bends, it does not tip
]]

local Sway = {}

Sway.MOST = 9 -- degrees at the tip, all together
Sway.THINK = 6 -- degrees
Sway.LONG = 4 -- seconds until it has thought enough
Sway.REACH = 70 -- studs: so far it notices somebody

local function thin(high: number, wide: number): number
	return high / math.max(wide, 0.5)
end

function Sway.breath(high: number, wide: number, beat: number): number
	local slow = if high > 60 then 8 else 4 -- beats to one side and back
	return math.min(2.5, 0.25 * thin(high, wide)) * math.sin(beat / slow * math.pi)
end

function Sway.lean(high: number, wide: number, away: number): number
	local share = math.clamp(1 - math.max(0, away) / Sway.REACH, 0, 1)
	return math.min(2, 0.2 * thin(high, wide)) * share * share
end

function Sway.think(since: number): number
	if since < 0 or since >= Sway.LONG then
		return 0
	elseif since < 0.45 then
		local u = since / 0.45
		return u * u * (3 - 2 * u)
	elseif since < 1.15 then
		return 1 + 0.05 * math.sin((since - 0.45) * 38) -- hm.
	end
	local t = since - 1.15
	return math.cos(t * 7) * math.exp(-t * 1.9) * (1 - t / (Sway.LONG - 1.15))
end

function Sway.joint(total: number, joints: number): number
	return math.clamp(total, -Sway.MOST, Sway.MOST) / math.max(1, joints)
end

return Sway
