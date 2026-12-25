-- Copier: the rules of what comes out of the copier. The numbers: Config.COPIER.
local Copier = {}

-- Who has come to look stands in a ring about the paper one, not on it: the n places of it.
function Copier.round(x: number, z: number, n: number, radius: number): { { x: number, z: number } }
	local list = {}
	for index = 1, n do
		local a = index / n * 2 * math.pi
		list[index] = { x = x + math.cos(a) * radius, z = z + math.sin(a) * radius }
	end
	return list
end

--[[
	Her own team as the other side of a fight, the way Ring:Start takes it: at most three, the first one leads, and it fights as she does.
	A rival: nothing is paid for beating it. nil when she has nobody.
]]
function Copier.foe(team: { any }, size: number, habit: any?): any
	local first = team[1]
	if not first then
		return nil
	end
	local list = {}
	for index = 1, math.min(#team, 3) do
		local one = team[index]
		list[index] = { line = one.line, stuff = one.stuff, coat = one.coat or false }
	end
	return {
		kind = "rival",
		key = false,
		line = first.line,
		stuff = first.stuff,
		coat = first.coat or false,
		size = size,
		team = list,
		habit = habit,
	}
end

return Copier
