--[[
	Back: where somebody stands who comes back in the middle of her first evening, before she has a home to wake up in. A quiet place first: near
	what is next, looking at it, and so far from everything that begins by itself that her first steps begin nothing.

		Back.to(player, shelf) -> x, z, r | nil      shelf = { ctx, Land, save }; nil = home knows better (Home puts her there)
		Back.spot(env, at, dangers) -> x, z, r       env = { Height, Water, Things } of Land; at = { x, z }: what is next; dangers = { { x, z } };
		                                             r = her face towards it
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Story.Config)

local QUIET = 44 -- studs from anybody who could start something
local RINGS = { 62, 54, 74, 88, 104, 124 } -- so far from what is next: near enough to see it
local TURNS = 16
local WET = 0.4
local ROOM = 9 -- studs without a thing around her
local SEES = 400 -- studs in which the wild ones count

local Back = {}

local function between(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

local function facing(x: number, z: number, at: any): number
	return math.atan2(x - at.x, z - at.z) -- a body looks along -z
end

function Back.spot(env: any, at: any, dangers: { any }): (number, number, number)
	local bx, bz, best = at.x, at.z + RINGS[1], -math.huge
	for ring, far in RINGS do
		for turn = 0, TURNS - 1 do
			local a = turn / TURNS * 2 * math.pi
			local x, z = at.x + math.sin(a) * far, at.z + math.cos(a) * far
			local land = Lands.at(x, z)
			if
				land
				and Lands.open(land)
				and env.Water(x, z) - env.Height(x, z) < WET
				and #env.Things(x, z, ROOM) == 0
			then
				local least = QUIET
				for _, one in dangers do
					least = math.min(least, between(one, { x = x, z = z }))
				end
				-- Quiet first, then near; and level: up a slope she would look into the ground.
				local good = least * 3 - ring * 2 - math.abs(env.Height(at.x, at.z) - env.Height(x, z)) * 0.5
				if good > best then
					bx, bz, best = x, z, good
				end
			end
		end
	end
	return bx, bz, facing(bx, bz, at)
end

-- The nearest open task that is a mouse hole, or that is none: what the light on her shoulder shows at these two steps.
local function open(ctx: any, hole: boolean): any
	local tasks = ctx:GetSystem("Tasks")
	local best, least = nil, math.huge
	for _, row in if tasks then tasks:Open("toon") else {} do
		local far = between(row, Config.BANK)
		if (row.kind == "hole") == hole and far < least then
			best, least = row, far
		end
	end
	return best
end

function Back.to(player: any, shelf: any): (number?, number?, number?)
	local ctx, seen = shelf.ctx, shelf.save.seen
	if not seen.mama or seen.place then
		return nil
	elseif not seen.friend then
		local at = Config.SNEEZE -- the grass on which he sneezed, and the gold leads from there
		return at.x, at.z, facing(at.x, at.z, Config.BARON)
	end
	local at: any
	if not seen.touch then
		at = Config.BANK
	elseif not seen.gap or not seen.hole then
		at = open(ctx, seen.gap == true) or Config.BANK
	elseif not seen.pocket then
		at = Config.WASHING
	else
		local Home = ctx:GetSystem("Home")
		at = Home and Home:Site(player)
	end
	if not at then
		return nil
	end
	local Land, Wild = shelf.Land, ctx:GetSystem("Wild")
	return Back.spot({
		Height = function(x, z)
			return Land:Height(x, z)
		end,
		Water = function(x, z)
			return Land:Water(x, z)
		end,
		Things = function(x, z, reach)
			return Land:Things(x, z, reach)
		end,
	}, at, if Wild then Wild:Near(at.x, at.z, SEES) else {})
end

return Back
