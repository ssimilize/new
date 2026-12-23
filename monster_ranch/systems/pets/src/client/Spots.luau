--[[
	Spots: where on the ranch each pet is at home, in the frame of the plot (content/Ranch). Pure.

		Spots.arrange(pets, before) -> { [line] = Vector3 }
			pets    { line, studs, place = "jump" | "fly" | nil }      before: the last answer; who still fits stays

	The team waits near the seesaw, small ones share the meadow, whoever is a giant lives behind the fence, the biggest
	in the middle. Nobody stands in the way of the things of the ranch, and nobody inside another.
]]

local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)

local Spots = {}

local GOLDEN = math.pi * (3 - math.sqrt(5))
local TRIES = 260

-- { middle, radius }: kept free.
local FREE = {
	{ Ranch.PAD, Ranch.PAD_RADIUS + 3 },
	{ Ranch.CRADLE, 7 },
	{ Ranch.JAR, 9 },
	{ Ranch.PILE, 8 },
	{ Ranch.RULER, 5 },
	{ Ranch.HILL, Ranch.HILL_RADIUS },
	{ Ranch.GATE, 9 },
	{ Vector3.new(51.5, 0, -49.5), 10 }, -- the medal shelf (milestones/Config.WALL)
}

-- Room on the ground a body of this height needs around its feet.
function Spots.room(studs: number): number
	return 0.7 + 0.48 * studs
end

local HOMES = {
	jump = Vector3.new(-14, 0, -14),
	fly = Vector3.new(17, 0, -16),
	meadow = Ranch.MEADOW,
	back = Vector3.new(0, 0, 68),
}

local function homeOf(pet: any): string
	return if pet.studs >= Ranch.GIANT then "back" else pet.place or "meadow"
end
Spots.home = homeOf

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function allowed(home: string, at: Vector3, room: number): boolean
	if home == "back" then
		return at.Z - room >= 63 and at.Z <= Ranch.BACK.Z + Ranch.BACK_RADIUS and math.abs(at.X) <= 62
	end
	-- Inside the fence, and off the run-up and the plank.
	if math.abs(at.X) + room > 56 or at.Z + room > 57 or at.Z - room < -25 then
		return false
	end
	for _, thing in FREE do
		if flat(at, thing[1]) < thing[2] + room then
			return false
		end
	end
	return true
end

function Spots.arrange(pets: { any }, before: { [string]: Vector3 }?): { [string]: Vector3 }
	local list = table.clone(pets)
	table.sort(list, function(a, b)
		return if a.studs ~= b.studs then a.studs > b.studs else a.line < b.line
	end)
	local placed: { any } = {}
	local spots: { [string]: Vector3 } = {}
	local function free(at: Vector3, room: number): boolean
		for _, other in placed do
			if flat(at, other.at) < other.room + room then
				return false
			end
		end
		return true
	end
	local function put(pet: any, at: Vector3)
		spots[pet.line] = at
		table.insert(placed, { at = at, room = Spots.room(pet.studs) })
	end
	local open = {}
	for _, pet in list do
		local home, room = homeOf(pet), Spots.room(pet.studs)
		local old = before and before[pet.line]
		local reach = if home == "meadow" then 60 else 24 + room
		if
			old
			and allowed(home, old, room)
			and free(old, room)
			and (home == "meadow" or flat(old, HOMES[home]) <= reach + room)
		then
			put(pet, old)
		else
			table.insert(open, pet)
		end
	end
	for _, pet in open do
		local home, room = homeOf(pet), Spots.room(pet.studs)
		local middle = HOMES[home]
		if home == "back" then
			middle += Vector3.new(0, 0, room)
		end
		-- From the middle of her home outwards; a crowded ranch squeezes a little rather than sending one away.
		local found
		for _, squeeze in { 1, 0.7, 0.4 } do
			for step = 0, TRIES do
				local far, angle = 2.6 * math.sqrt(step), step * GOLDEN
				local at = middle + Vector3.new(math.cos(angle) * far, 0, math.sin(angle) * far)
				if allowed(home, at, room) and free(at, room * squeeze) then
					found = at
					break
				end
			end
			if found then
				break
			end
		end
		put(pet, found or middle)
	end
	return spots
end

return Spots
