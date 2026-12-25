--[[
	Glad: at home and beside a friend she rests with a smile, and she looks at whoever comes or moves: a friend who carries a bed in, a kitten
	that runs past. Eyes first, then the head (Core/Hero/Mind), one after the other, and never the same one again at once.

		Glad.start(ctx, system) -> step(dt)          every hero on this screen, one of them a frame
]]

local Glad = {}

local HOME = 70 -- studs around the middle of my ranch
local FRIEND = 16 -- studs: as near as that somebody is with her
local REACH = 26 -- studs she sees whoever moves
local MOVES = 2 -- studs a second
local SLOW = 2.5 -- studs a second she goes herself: faster she looks where she goes
local FRONT = -0.2 -- cosine: further behind her she hears nobody
local GONE = 8 -- seconds out of sight, and whoever comes back arrives again
local AGAIN = 7 -- seconds until she looks at the same one again
local LEAST, MOST = 1.6, 2.6 -- seconds of a look
local FLAT = Vector3.new(1, 0, 1)

type Known = { seen: { [any]: number }, looked: { [any]: number }, at: Vector3?, when: number, free: number }

function Glad.start(ctx: any, system: any): (number) -> ()
	local chance = Random.new()
	local known: { [any]: Known } = setmetatable({}, { __mode = "k" }) :: any
	local time, turn = 0, 0
	local weak = { __mode = "k" }

	-- How worth a look: whoever has just come before whoever moves, the near before the far. nil: not at all.
	local function worth(own: Known, thing: any, at: Vector3, speed: number, here: CFrame): number?
		local way = (at - here.Position) * FLAT
		local far = way.Magnitude
		if far > REACH or far < 0.5 then
			return nil
		end
		local new = time - (own.seen[thing] or -GONE) >= GONE
		own.seen[thing] = time
		if not new and speed < MOVES or time - (own.looked[thing] or -AGAIN) < AGAIN then
			return nil
		elseif way.Unit:Dot(here.LookVector) < FRONT then
			return nil
		end
		return (if new then 2 else 1) - far / REACH
	end

	local function visit(walker: any, all: { any }, mine: any)
		local hero = walker.Hero
		if hero._gone or not hero:Ready() or not hero.Glad then
			return
		end
		local here = hero:Feet()
		local own = known[walker]
		local first = own == nil
		if first then
			own = {
				seen = setmetatable({}, weak) :: any,
				looked = setmetatable({}, weak) :: any,
				when = time,
				free = 0,
			}
			known[walker] = own
		end
		local gone = math.max(time - own.when, 1 / 60)
		local speed = if own.at then ((here.Position - own.at) * FLAT).Magnitude / gone else 0
		own.at, own.when = here.Position, time
		walker.pace = speed

		local glad = false
		if walker == mine then
			local Home = ctx:Get("Home")
			local middle = Home and Home.Where and Home:Where()
			glad = middle ~= nil and ((middle - here.Position) * FLAT).Magnitude < HOME
		end
		local best, score, look = nil, 0, nil
		local function try(thing: any, at: Vector3, fast: number, head: () -> Vector3?)
			local much = worth(own, thing, at, fast, here)
			if much and much > score then
				best, score, look = thing, much, head
			end
		end
		for _, other in all do
			if other ~= walker and not other.Hero._gone and other.Hero:Ready() and other:Away() ~= nil then
				local at = other.Hero:Feet().Position
				glad = glad or ((at - here.Position) * FLAT).Magnitude < FRIEND
				try(other, at, other.pace or 0, function()
					return if other.Hero._gone then nil else other.Hero:Head().Position
				end)
			end
		end
		hero:Glad(glad)
		-- Whoever was here before her has not come.
		if not first and (speed > SLOW or time < own.free or walker:Shows()) then
			return
		end
		local how = walker:Carried()
		local mount = how and how.ride and how.ride.critter
		for _, critter in if ctx.Critters then ctx.Critters.Near(here.Position, REACH) else {} do
			if critter ~= mount and not critter.gone then
				try(critter, critter.place.Position, critter.speed or 0, function()
					return if critter.gone
						then nil
						else critter.place.Position + Vector3.new(0, critter.height * 0.7, 0)
				end)
			end
		end
		if best and look and not first then
			local long = chance:NextNumber(LEAST, MOST)
			own.looked[best], own.free = time, time + long + chance:NextNumber(0.3, 1.4)
			walker.Mind:Notice(look, long, 0.5)
		end
	end

	return function(dt: number)
		time += dt
		local all = system:All()
		if #all == 0 then
			return
		end
		turn = turn % #all + 1
		visit(all[turn], all, system:Of())
	end
end

return Glad
