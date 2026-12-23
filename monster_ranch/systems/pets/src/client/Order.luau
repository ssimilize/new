-- Order: changing a team by hand. Pure; a team is { jump = { line }, fly = { line } } and never has holes.
local Rules = require(game:GetService("ReplicatedStorage").Systems.Pets.Rules)

local Order = {}

local function copy(team: any): any
	return { jump = table.clone(team.jump), fly = table.clone(team.fly) }
end

-- Where she is: group, slot.
function Order.find(team: any, line: string): (string?, number?)
	for _, group in { "jump", "fly" } do
		local slot = table.find(team[group], line)
		if slot then
			return group, slot
		end
	end
	return nil, nil
end

-- She takes that place. Whoever had it takes hers, or goes home when she had none.
function Order.put(team: any, line: string, group: string, slot: number): any
	local new = copy(team)
	local from, at = Order.find(new, line)
	slot = math.min(slot, #new[group] + 1)
	local had = new[group][slot]
	if had == line then
		return new
	end
	if from and at then
		if had then
			new[from][at] = had
		else
			table.remove(new[from], at)
			slot = math.min(slot, #new[group] + 1)
		end
	end
	new[group][slot] = line
	return if #new.jump == 0 then copy(team) else new
end

-- She goes home. The last jumper stays: somebody has to jump.
function Order.remove(team: any, line: string): any
	local new = copy(team)
	local group, slot = Order.find(new, line)
	if group and slot and not (group == "jump" and #new.jump == 1) then
		table.remove(new[group], slot)
	end
	return new
end

-- The heaviest jump. The crew stays as far as it can; empty seats go to those who shine most.
function Order.best(pets: { [string]: any }, team: any, places: number, seats: number): any
	local list = {}
	for line in pets do
		table.insert(list, line)
	end
	local function by(value: (string) -> number)
		table.sort(list, function(a, b)
			local x, y = value(a), value(b)
			return if x ~= y then x > y else a < b
		end)
	end
	by(function(line)
		return Rules.kg(pets[line])
	end)
	local new = { jump = {}, fly = {} }
	for index = 1, math.min(places, #list) do
		new.jump[index] = list[index]
	end
	for _, line in team.fly do
		if pets[line] and not table.find(new.jump, line) and #new.fly < seats then
			table.insert(new.fly, line)
		end
	end
	by(function(line)
		return Rules.shine(line, pets[line].twins)
	end)
	for _, line in list do
		if #new.fly < seats and not Order.find(new, line) then
			table.insert(new.fly, line)
		end
	end
	return new
end

return Order
