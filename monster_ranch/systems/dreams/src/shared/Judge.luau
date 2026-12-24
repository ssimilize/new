--[[
	Judge: what the server sees of a room. Pure: bodies in, answers out. Which walls and holes one gets past is a matter of bodies and is
	shown on the device; what opens for all, who is thrown back and what counts as done is decided here.

	  bodies = { { user = userId | false, size, right, ahead, stuff, rider = boolean } }      places as in Make.inside
	  Judge.open(room, bodies, toy, power?, copies?) -> boolean      a gate that something heavy holds open (plate, scale)
	  Judge.wakes(room, body, power?) -> boolean                     this step wakes the little sleepers of a hush
	  Judge.guard(room, turn, size) -> "won" | "lost" | "same"        against his body number `turn`
	  Judge.past(room, body) -> boolean                              out at the other end
	  Judge.helps(power, room) -> boolean                             a borrowed power has something to do here
	  Judge.over(room, body) -> boolean                              whoever needs no gate: hill, plush, moon
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Config = require(script.Parent.Config)

local Judge = {}

-- Where things are in a room: studs from its beginning; the builder of the room uses the same.
Judge.AT = {
	plate = { right = -48, ahead = 50, reach = 26 }, -- plate, and the pan of the scale
	gate = 118,
	hush = { 36, 134 },
	guard = { ahead = 92, reach = 62 },
}

local function weighs(size: number): number
	return Config.BODY.weight[size + 1]
end

function Judge.on(body: any): boolean
	local plate = Judge.AT.plate
	local dx, dz = body.right - plate.right, body.ahead - plate.ahead
	local reach = plate.reach + Config.BODY.wide[body.size + 1] / 4
	return dx * dx + dz * dz <= reach * reach
end

function Judge.open(room: any, bodies: { any }, toy: number?, power: string?, copies: { any }?): boolean
	if room.id == "plate" and power == "slam" then
		return true
	end
	local heavy = 0
	-- What is said twice weighs twice as much: a body bigger.
	local function weight(size: number): number
		return weighs(if power == "echo" then math.min(size + 1, 3) else size)
	end
	if power == "copy" then -- the double stands there for whoever has called it
		for _, body in bodies do
			if body.rider and not Judge.on(body) then
				heavy = weighs(body.size)
				break
			end
		end
	end
	for _, list in { bodies, copies or {} } do
		for _, body in list do
			if Judge.on(body) then
				heavy = if room.exact then heavy + weight(body.size) else math.max(heavy, weight(body.size))
			end
		end
	end
	if toy then
		heavy = if room.exact then heavy + weight(toy) else math.max(heavy, weight(toy))
	end
	if room.exact then
		return heavy == room.weight
	end
	return heavy >= room.weight
end

function Judge.wakes(room: any, body: any, power: string?): boolean
	if body.stuff == "fluff" or body.size == 3 or power == "cloud" or power == "copy" then
		return false
	end
	local from, to = Judge.AT.hush[1], Judge.AT.hush[2]
	return body.ahead > from and body.ahead < to and weighs(body.size) >= room.loud
end

function Judge.guard(room: any, turn: number, size: number): string
	local clash = Big.clash(size, room.bodies[turn])
	return if clash == 1 then "won" elseif clash == 0 then "same" else "lost"
end

function Judge.past(_room: any, body: any): boolean
	return body.ahead >= Config.ROOM.long - 6 and math.abs(body.right) <= Config.ROOM.wide
end

-- Is there anything for this power to do here? If not, the sleeper keeps it.
local ONLY: { [string]: { [string]: boolean } } = {
	slam = { plate = true },
	cloud = { hush = true },
	copy = { plate = true, scale = true, hush = true },
	blackhole = { march = true, gust = true },
}
function Judge.helps(power: string, room: any): boolean
	return ONLY[power] == nil or ONLY[power][room.id] == true
end

-- Who needs no gate: a hill strides over the wall of a weight room, plush climbs any wall, moon jumps over it.
function Judge.over(room: any, body: any): boolean
	return room.weight ~= nil and body.size == 3 or body.stuff == "plush" or body.stuff == "moon"
end

return Judge
