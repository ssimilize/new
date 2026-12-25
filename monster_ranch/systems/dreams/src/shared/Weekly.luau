--[[
	Weekly: the dream of the week (design/wild/NUMBERS.md, "The dream of the week"): the same three sleepers, rooms and lights for everybody, from the
	number of the week. It starts on floor 1 and has no last floor: one sees how deep one gets. Each floor leaves a little less time than the
	one before; what lies in the side room makes the most wakeful sleeper sleep a little sounder again.

	  Weekly.of(week) -> { seed, place, trouble, wish, sleepers = { { line, stuff, size } } }       week = Calendar.week
	  Weekly.kit() -> kit                 what every floor of it is made for (Make.floor)
	  Weekly.fits(kit) -> boolean         can this team ride it? Else it dreams its own dream
	  Weekly.seconds(floor) -> n          so long nobody gets restless
	  Weekly.board(week) -> key           of the ranking store: the deepest floor of each player
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)
local Places = require(script.Parent.Places)
local Troubles = require(script.Parent.Troubles)
local Wishes = require(script.Parent.Wishes)

local WEEK = Config.WEEK

local Weekly = {}

function Weekly.of(week: number): any
	local seed = Rng.seed("dream of the week", week)
	local rng = Rng.new(seed)
	local all = {}
	for _, land in Lands.List do
		for _, line in land.homes do
			table.insert(all, { line = line, stuff = land.stuff })
		end
	end
	rng:Shuffle(all)
	local sleepers = {}
	for index, size in WEEK.sizes do
		sleepers[index] = { line = all[index].line, stuff = all[index].stuff, size = size }
	end
	return {
		seed = seed,
		place = Places.of(sleepers[1].line).id,
		trouble = Troubles.ById[Lines.ById[sleepers[2].line].trick].id,
		wish = Wishes.of(sleepers[3].line).id,
		sleepers = sleepers,
	}
end

function Weekly.kit(): any
	local team = {}
	for index, hold in WEEK.holds do
		team[index] = { hold = hold, stuff = "none" } -- no way may ask for a stuff: not everybody has it
	end
	return { lights = WEEK.lights, team = team, calls = {} } -- and no way may ask for a call
end

function Weekly.fits(kit: any): boolean
	local holds = {}
	for _, one in kit.team do
		table.insert(holds, one.hold)
	end
	table.sort(holds, function(a, b)
		return a > b
	end)
	for index, hold in WEEK.holds do
		if (holds[index] or -1) < hold then
			return false
		end
	end
	return kit.lights >= WEEK.lights
end

function Weekly.seconds(floor: number): number
	return math.max(WEEK.least, WEEK.long - WEEK.less * (floor - 1))
end

function Weekly.board(week: number): string
	return "dream_" .. week
end

return Weekly
